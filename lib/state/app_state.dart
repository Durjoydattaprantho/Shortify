import 'dart:math';
import 'package:flutter/material.dart';
import '../models/short_link.dart';
import '../services/url_shortener_service.dart';

class AppState extends ChangeNotifier {
  final List<ShortLink> _links = List<ShortLink>.from(kInitialLinks);

  int _currentTab = 0;
  ShortLink? _selectedLink;
  ThemeMode _themeMode = ThemeMode.light;
  String _language = 'EN';
  bool _milestoneAlerts = true;
  bool _expirationReminders = true;
  bool _anonymizeIps = true;
  double _cacheMb = 14.2;
  final int _extraLinkCount = 44; // Keeps baseline KPI at 48 total links.
  final int _extraActiveCount = 39; // Keeps baseline KPI at 42 active links.
  final int _extraClicksCount = 9276; // Keeps baseline KPI at 12,480 total clicks.

  List<ShortLink> get links => List.unmodifiable(_links);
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

  int get totalLinksCount => _links.length + _extraLinkCount;
  int get activeLinksCount =>
      _links.where((l) => l.isActive).length + _extraActiveCount;
  int get totalClicksCount =>
      _links.fold<int>(0, (sum, l) => sum + l.clicks) + _extraClicksCount;

  String t(String en, String bn) => isBangla ? bn : en;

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
  }

  void setLanguage(String code) {
    if (_language == code) return;
    _language = code;
    notifyListeners();
  }

  void setMilestoneAlerts(bool value) {
    _milestoneAlerts = value;
    notifyListeners();
  }

  void setExpirationReminders(bool value) {
    _expirationReminders = value;
    notifyListeners();
  }

  void setAnonymizeIps(bool value) {
    _anonymizeIps = value;
    notifyListeners();
  }

  void clearCache() {
    _cacheMb = 0.0;
    notifyListeners();
  }

  ShortLink addLink({
    required String destinationUrl,
    String? title,
    String? customAlias,
    String expiryLabel = '30 days (Jan 22, 2027)',
    String expiryShort = '30d',
    String urlType = 'Web URL',
    String? liveShortUrl,
    String? providerName,
    List<ShortenStep> processSteps = const [],
  }) {
    final normalizedUrl = destinationUrl.trim().isEmpty
        ? 'https://flutter.dev/docs/get-started/install'
        : destinationUrl.trim();

    final slug = (customAlias?.trim().isNotEmpty ?? false)
        ? customAlias!.trim().toLowerCase().replaceAll(' ', '-')
        : _generateSlug();

    final displayTitle = (title?.trim().isNotEmpty ?? false)
        ? title!.trim()
        : _titleFromUrl(normalizedUrl, urlType);

    final expiresDate = _extractDate(expiryLabel);

    final existingIdx = _links.indexWhere((l) => l.slug == slug);
    final newLink = ShortLink(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: displayTitle,
      slug: slug,
      destinationUrl: normalizedUrl,
      clicks: 0,
      status: LinkStatus.active,
      createdLabel: 'Dec 24',
      createdFull: 'Dec 24, 2026',
      expiresFull: expiresDate,
      expiryShort: expiryShort,
      urlType: urlType,
      liveShortUrl: liveShortUrl,
      providerName: providerName,
      processSteps: processSteps,
    );

    if (existingIdx != -1) {
      _links[existingIdx] = newLink;
    } else {
      _links.insert(0, newLink);
    }
    notifyListeners();
    return newLink;
  }

  ShortLink? incrementClicks(String id) {
    final idx = _links.indexWhere((l) => l.id == id);
    if (idx == -1) return null;
    final updated = _links[idx].copyWith(clicks: _links[idx].clicks + 1);
    _links[idx] = updated;
    if (_selectedLink?.id == id) {
      _selectedLink = updated;
    }
    notifyListeners();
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
    }
  }

  void deleteLink(String id) {
    final idx = _links.indexWhere((l) => l.id == id);
    if (idx != -1) {
      _links.removeAt(idx);
      if (_selectedLink?.id == id) {
        _selectedLink = null;
      }
      notifyListeners();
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

  String _extractDate(String expiryLabel) {
    final start = expiryLabel.indexOf('(');
    final end = expiryLabel.indexOf(')');
    if (start != -1 && end != -1 && end > start + 1) {
      return expiryLabel.substring(start + 1, end);
    }
    return 'Never';
  }
}
