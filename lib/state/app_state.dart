import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/short_link.dart';
import '../services/firebase_sync_service.dart';
import '../services/url_shortener_service.dart';

class AppState extends ChangeNotifier {
  AppState({List<ShortLink>? initialLinks, List<ClickEvent>? initialEvents}) {
    if (initialLinks != null) _links.addAll(initialLinks);
    if (initialEvents != null) _clickEvents.addAll(initialEvents);
  }

  final List<ShortLink> _links = [];
  final List<ClickEvent> _clickEvents = [];

  FirebaseSyncService? _firebase;
  StreamSubscription<List<ShortLink>>? _linksSub;
  StreamSubscription<List<ClickEvent>>? _eventsSub;
  StreamSubscription<Map<String, dynamic>?>? _settingsSub;
  bool _cloudConnected = false;
  bool _cloudSyncing = false;
  bool _linksLoaded = false;

  int _currentTab = 0;
  ShortLink? _selectedLink;
  ThemeMode _themeMode = ThemeMode.light;
  String _language = 'EN';
  bool _milestoneAlerts = true;
  bool _expirationReminders = true;
  bool _anonymizeIps = true;
  double _cacheMb = 0.0;

  List<ShortLink> get links => List.unmodifiable(_links);
  List<ClickEvent> get clickEvents => List.unmodifiable(_clickEvents);
  int get currentTab => _currentTab;
  ShortLink? get selectedLink => _selectedLink;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  String get language => _language;
  bool get isBangla => _language == 'BN';
  bool get milestoneAlerts => _milestoneAlerts;
  bool get expirationReminders => _expirationReminders;
  bool get anonymizeIps => _anonymizeIps;
  double get cacheMb => _cacheMb;
  bool get isCloudConnected => _cloudConnected;
  bool get isCloudSyncing => _cloudSyncing;
  bool get linksLoaded => _linksLoaded;

  /// Real counts derived exclusively from Firestore `links` (zero mock offsets).
  int get totalLinksCount => _links.length;
  int get activeLinksCount => _links.where((l) => l.isActive).length;
  int get totalClicksCount =>
      _links.fold<int>(0, (sum, l) => sum + l.clicks);

  /// Real analytics and activity graph computed live from Firebase `links` + `click_events`.
  AnalyticsSnapshot analyticsFor(String range) => AnalyticsSnapshot.fromLiveData(
        range: range,
        links: _links,
        events: _clickEvents,
      );

  String t(String en, String bn) => isBangla ? bn : en;

  /// Connects AppState to live Cloud Firestore for real-time links, click events,
  /// activity graph, and settings sync.
  Future<void> connectFirebase({FirebaseSyncService? service}) async {
    if (_firebase != null) return;
    _cloudSyncing = true;
    notifyListeners();

    try {
      final sync = service ?? FirebaseSyncService();
      _firebase = sync;

      _linksSub = sync.watchLinks().listen(
        (remoteLinks) {
          _links
            ..clear()
            ..addAll(remoteLinks);
          if (_selectedLink != null) {
            final match = _links.where((l) => l.id == _selectedLink!.id);
            _selectedLink = match.isNotEmpty ? match.first : null;
          }
          _cloudConnected = true;
          _cloudSyncing = false;
          _linksLoaded = true;
          notifyListeners();
        },
        onError: (_) {
          _cloudConnected = false;
          _cloudSyncing = false;
          _linksLoaded = true;
          notifyListeners();
        },
      );

      _eventsSub = sync.watchClickEvents().listen(
        (remoteEvents) {
          _clickEvents
            ..clear()
            ..addAll(remoteEvents);
          _cloudConnected = true;
          notifyListeners();
        },
        onError: (_) {},
      );

      _settingsSub = sync.watchSettings().listen(
        (data) {
          if (data == null) return;
          final mode = data['themeMode'] as String?;
          if (mode == 'dark') _themeMode = ThemeMode.dark;
          if (mode == 'light') _themeMode = ThemeMode.light;
          final lang = data['language'] as String?;
          if (lang == 'EN' || lang == 'BN') _language = lang!;
          if (data['milestoneAlerts'] is bool) {
            _milestoneAlerts = data['milestoneAlerts'] as bool;
          }
          if (data['expirationReminders'] is bool) {
            _expirationReminders = data['expirationReminders'] as bool;
          }
          if (data['anonymizeIps'] is bool) {
            _anonymizeIps = data['anonymizeIps'] as bool;
          }
          notifyListeners();
        },
        onError: (_) {},
      );
    } catch (_) {
      _cloudConnected = false;
      _cloudSyncing = false;
      _linksLoaded = true;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _linksSub?.cancel();
    _eventsSub?.cancel();
    _settingsSub?.cancel();
    super.dispose();
  }

  void _syncSettings() {
    final sync = _firebase;
    if (sync == null) return;
    unawaited(
      sync
          .saveSettings({
            'themeMode': _themeMode == ThemeMode.dark ? 'dark' : 'light',
            'language': _language,
            'milestoneAlerts': _milestoneAlerts,
            'expirationReminders': _expirationReminders,
            'anonymizeIps': _anonymizeIps,
            'updatedAtMs': DateTime.now().millisecondsSinceEpoch,
          })
          .catchError((_) {}),
    );
  }

  void setTab(int index) {
    _currentTab = index;
    if (index != 1) {
      _selectedLink = null;
    }
    notifyListeners();
  }

  void openLinkDetails(ShortLink link) {
    _selectedLink = link;
    _currentTab = 1;
    notifyListeners();
  }

  void closeLinkDetails() {
    _selectedLink = null;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    _syncSettings();
  }

  void setLanguage(String code) {
    if (_language == code) return;
    _language = code;
    notifyListeners();
    _syncSettings();
  }

  void setMilestoneAlerts(bool value) {
    _milestoneAlerts = value;
    notifyListeners();
    _syncSettings();
  }

  void setExpirationReminders(bool value) {
    _expirationReminders = value;
    notifyListeners();
    _syncSettings();
  }

  void setAnonymizeIps(bool value) {
    _anonymizeIps = value;
    notifyListeners();
    _syncSettings();
  }

  void clearCache() {
    _cacheMb = 0.0;
    notifyListeners();
  }

  ShortLink addLink({
    required String destinationUrl,
    String? title,
    String? customAlias,
    String expiryLabel = '30 days',
    String expiryShort = '30d',
    String urlType = 'Web URL',
    String? liveShortUrl,
    String? providerName,
    List<ShortenStep> processSteps = const [],
  }) {
    final now = DateTime.now();
    final normalizedUrl = destinationUrl.trim();

    final slug = (customAlias?.trim().isNotEmpty ?? false)
        ? customAlias!.trim().toLowerCase().replaceAll(' ', '-')
        : _generateSlug();

    final displayTitle = (title?.trim().isNotEmpty ?? false)
        ? title!.trim()
        : _titleFromUrl(normalizedUrl, urlType);

    final expiresDate = _extractDate(expiryLabel, now);

    final existingIdx = _links.indexWhere((l) => l.slug == slug);
    final docId = existingIdx != -1
        ? _links[existingIdx].id
        : now.microsecondsSinceEpoch.toString();

    final newLink = ShortLink(
      id: docId,
      title: displayTitle,
      slug: slug,
      destinationUrl: normalizedUrl,
      clicks: existingIdx != -1 ? _links[existingIdx].clicks : 0,
      status: LinkStatus.active,
      createdLabel: _formatShortDate(now),
      createdFull: _formatFullDate(now),
      expiresFull: expiresDate,
      expiryShort: expiryShort,
      urlType: urlType,
      liveShortUrl: liveShortUrl,
      providerName: providerName,
      processSteps: processSteps,
      createdAtMs: now.millisecondsSinceEpoch,
    );

    if (existingIdx != -1) {
      _links[existingIdx] = newLink;
    } else {
      _links.insert(0, newLink);
    }
    notifyListeners();

    final sync = _firebase;
    if (sync != null) {
      unawaited(sync.saveLink(newLink).catchError((_) {}));
    }
    return newLink;
  }

  ShortLink? incrementClicks(String id, {String source = 'Direct'}) {
    final idx = _links.indexWhere((l) => l.id == id);
    if (idx == -1) return null;
    final now = DateTime.now();
    final updated = _links[idx].copyWith(clicks: _links[idx].clicks + 1);
    _links[idx] = updated;
    if (_selectedLink?.id == id) {
      _selectedLink = updated;
    }

    final event = ClickEvent(
      id: '${now.microsecondsSinceEpoch}_$id',
      linkId: updated.id,
      shortUrl: updated.bestShortUrl,
      originalUrl: updated.destinationUrl,
      timestampMs: now.millisecondsSinceEpoch,
      dayKey: ClickEvent.formatDayKey(now),
      device: ClickEvent.detectDevice(),
      source: source,
      urlType: updated.urlType,
    );
    _clickEvents.insert(0, event);
    notifyListeners();

    final sync = _firebase;
    if (sync != null) {
      unawaited(sync.recordClick(updated, event).catchError((_) {}));
    }
    return updated;
  }

  void updateLink(ShortLink updated) {
    final idx = _links.indexWhere((l) => l.id == updated.id);
    if (idx != -1) {
      _links[idx] = updated;
      if (_selectedLink?.id == updated.id) {
        _selectedLink = updated;
      }
      notifyListeners();

      final sync = _firebase;
      if (sync != null) {
        unawaited(sync.saveLink(updated).catchError((_) {}));
      }
    }
  }

  void deleteLink(String id) {
    final idx = _links.indexWhere((l) => l.id == id);
    if (idx != -1) {
      _links.removeAt(idx);
      _clickEvents.removeWhere((e) => e.linkId == id);
      if (_selectedLink?.id == id) {
        _selectedLink = null;
      }
      notifyListeners();

      final sync = _firebase;
      if (sync != null) {
        unawaited(sync.deleteLink(id).catchError((_) {}));
      }
    }
  }

  String _generateSlug() {
    const chars = 'abcdefghjkmnpqrstuvwxyz23456789';
    final rand = Random();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  String _titleFromUrl(String url, String urlType) {
    final uri = Uri.tryParse(url);
    if (uri != null && uri.host.isNotEmpty) {
      final cleanHost = uri.host.replaceFirst('www.', '');
      return '${cleanHost[0].toUpperCase()}${cleanHost.substring(1)} Link';
    }
    if (urlType.isNotEmpty && urlType != 'Web URL') {
      return urlType;
    }
    return 'Shortened Link';
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String _formatShortDate(DateTime dt) =>
      '${_months[dt.month - 1]} ${dt.day.toString().padLeft(2, '0')}';

  String _formatFullDate(DateTime dt) =>
      '${_months[dt.month - 1]} ${dt.day.toString().padLeft(2, '0')}, ${dt.year}';

  String _extractDate(String expiryLabel, DateTime now) {
    final start = expiryLabel.indexOf('(');
    final end = expiryLabel.indexOf(')');
    if (start != -1 && end != -1 && end > start + 1) {
      return expiryLabel.substring(start + 1, end);
    }
    if (expiryLabel.startsWith('7')) {
      return _formatFullDate(now.add(const Duration(days: 7)));
    }
    if (expiryLabel.startsWith('30')) {
      return _formatFullDate(now.add(const Duration(days: 30)));
    }
    if (expiryLabel.startsWith('90')) {
      return _formatFullDate(now.add(const Duration(days: 90)));
    }
    return 'Never';
  }
}
