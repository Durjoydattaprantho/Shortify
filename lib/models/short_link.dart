import 'package:flutter/foundation.dart';
import '../services/url_shortener_service.dart';

/// Base URL of the live Firebase-backed Shortify redirect endpoint.
const String kShortifyRedirectBase = 'https://shortify-url-shortener.web.app/s';

enum LinkStatus { active, expired }

class ShortLink {
  const ShortLink({
    required this.id,
    required this.title,
    required this.slug,
    required this.destinationUrl,
    required this.clicks,
    required this.status,
    required this.createdLabel,
    required this.createdFull,
    required this.expiresFull,
    required this.expiryShort,
    this.urlType = 'Web URL',
    this.liveShortUrl,
    this.providerName,
    this.processSteps = const [],
    this.createdAtMs = 0,
  });

  final String id;
  final String title;
  final String slug;
  /// Full original URL stored in Firebase (`originalUrl` & `destinationUrl`).
  final String destinationUrl;
  final int clicks;
  final LinkStatus status;
  final String createdLabel;
  final String createdFull;
  final String expiresFull;
  final String expiryShort;
  final String urlType;
  /// Real shortened URL returned by provider (saved in Firebase as `shortUrl`).
  final String? liveShortUrl;
  final String? providerName;
  final List<ShortenStep> processSteps;
  final int createdAtMs;

  String get originalUrl => destinationUrl;
  String get shortUrl => 'shortify-url-shortener.web.app/s/$slug';
  bool get isActive => status == LinkStatus.active;
  bool get hasLiveUrl => liveShortUrl != null && liveShortUrl!.isNotEmpty;

  /// Canonical real working shortened URL served by Firebase Hosting `/s/<slug>`.
  String get bestShortUrl =>
      hasLiveUrl ? liveShortUrl! : '$kShortifyRedirectBase/$slug';

  /// Clean display string for the shortened URL without verbose scheme prefix.
  String get displayShortUrl =>
      bestShortUrl.replaceFirst(RegExp(r'^https?://'), '');

  ShortLink copyWith({
    String? title,
    String? slug,
    String? destinationUrl,
    int? clicks,
    LinkStatus? status,
    String? createdLabel,
    String? createdFull,
    String? expiresFull,
    String? expiryShort,
    String? urlType,
    String? liveShortUrl,
    String? providerName,
    List<ShortenStep>? processSteps,
    int? createdAtMs,
  }) {
    return ShortLink(
      id: id,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      destinationUrl: destinationUrl ?? this.destinationUrl,
      clicks: clicks ?? this.clicks,
      status: status ?? this.status,
      createdLabel: createdLabel ?? this.createdLabel,
      createdFull: createdFull ?? this.createdFull,
      expiresFull: expiresFull ?? this.expiresFull,
      expiryShort: expiryShort ?? this.expiryShort,
      urlType: urlType ?? this.urlType,
      liveShortUrl: liveShortUrl ?? this.liveShortUrl,
      providerName: providerName ?? this.providerName,
      processSteps: processSteps ?? this.processSteps,
      createdAtMs: createdAtMs ?? this.createdAtMs,
    );
  }

  Map<String, dynamic> toMap({int? createdAtMsOverride}) => {
        'id': id,
        'title': title,
        'slug': slug,
        'originalUrl': destinationUrl,
        'destinationUrl': destinationUrl,
        'shortUrl': bestShortUrl,
        'liveShortUrl': liveShortUrl,
        'clicks': clicks,
        'status': status.name,
        'createdLabel': createdLabel,
        'createdFull': createdFull,
        'expiresFull': expiresFull,
        'expiryShort': expiryShort,
        'urlType': urlType,
        'providerName': providerName,
        'processSteps': processSteps.map((s) => s.toMap()).toList(),
        'createdAtMs': createdAtMsOverride ??
            (createdAtMs > 0
                ? createdAtMs
                : DateTime.now().millisecondsSinceEpoch),
      };

  factory ShortLink.fromMap(String docId, Map<String, dynamic> map) {
    final rawSteps = map['processSteps'];
    final parsedSteps = rawSteps is List
        ? rawSteps
            .whereType<Map>()
            .map((e) => ShortenStep.fromMap(Map<String, dynamic>.from(e)))
            .toList()
        : const <ShortenStep>[];

    final statusStr = map['status'] as String? ?? 'active';
    final fullUrl = (map['originalUrl'] as String?) ??
        (map['destinationUrl'] as String?) ??
        '';
    final rawShort =
        (map['liveShortUrl'] as String?) ?? (map['shortUrl'] as String?);
    final slug = map['slug'] as String? ?? docId;
    final cleanLive = (rawShort != null &&
            rawShort.isNotEmpty &&
            !rawShort.contains('shrt.fy/'))
        ? rawShort
        : '$kShortifyRedirectBase/$slug';

    return ShortLink(
      id: docId,
      title: map['title'] as String? ?? 'Shortened Link',
      slug: slug,
      destinationUrl: fullUrl,
      clicks: (map['clicks'] as num?)?.toInt() ?? 0,
      status: statusStr == 'expired' ? LinkStatus.expired : LinkStatus.active,
      createdLabel: map['createdLabel'] as String? ?? '',
      createdFull: map['createdFull'] as String? ?? '',
      expiresFull: map['expiresFull'] as String? ?? 'Never',
      expiryShort: map['expiryShort'] as String? ?? '30d',
      urlType: map['urlType'] as String? ?? 'Web URL',
      liveShortUrl: cleanLive,
      providerName: map['providerName'] as String?,
      processSteps: parsedSteps,
      createdAtMs: (map['createdAtMs'] as num?)?.toInt() ?? 0,
    );
  }

  static String formatCount(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) {
        buf.write(',');
      }
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

/// Real click event persisted to Firebase `click_events` for live graphs & analytics.
class ClickEvent {
  const ClickEvent({
    required this.id,
    required this.linkId,
    required this.shortUrl,
    required this.originalUrl,
    required this.timestampMs,
    required this.dayKey,
    required this.device,
    required this.source,
    this.urlType = 'Web URL',
  });

  final String id;
  final String linkId;
  final String shortUrl;
  final String originalUrl;
  final int timestampMs;
  final String dayKey;
  final String device;
  final String source;
  final String urlType;

  Map<String, dynamic> toMap() => {
        'linkId': linkId,
        'shortUrl': shortUrl,
        'originalUrl': originalUrl,
        'timestampMs': timestampMs,
        'dayKey': dayKey,
        'device': device,
        'source': source,
        'urlType': urlType,
      };

  factory ClickEvent.fromMap(String docId, Map<String, dynamic> map) {
    final ts = (map['timestampMs'] as num?)?.toInt() ?? 0;
    final dt = DateTime.fromMillisecondsSinceEpoch(ts);
    return ClickEvent(
      id: docId,
      linkId: map['linkId'] as String? ?? '',
      shortUrl: map['shortUrl'] as String? ?? '',
      originalUrl: map['originalUrl'] as String? ?? '',
      timestampMs: ts,
      dayKey: (map['dayKey'] as String?) ?? formatDayKey(dt),
      device: map['device'] as String? ?? 'Desktop',
      source: map['source'] as String? ?? 'Direct',
      urlType: map['urlType'] as String? ?? 'Web URL',
    );
  }

  static String formatDayKey(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  static String detectDevice() {
    if (kIsWeb) return 'Desktop';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android || TargetPlatform.iOS => 'Mobile',
      _ => 'Desktop',
    };
  }
}

class BreakdownItem {
  const BreakdownItem({required this.label, required this.percent});
  final String label;
  final int percent;
}

class AnalyticsSnapshot {
  const AnalyticsSnapshot({
    required this.totalClicks,
    required this.totalClicksBadge,
    required this.uniqueLinksClicked,
    required this.activeLinks,
    required this.todayClicks,
    required this.avgDailyClicks,
    required this.series,
    required this.xLabels,
    required this.highlightIndex,
    required this.rawCounts,
    required this.devices,
    required this.urlTypes,
    required this.topLinks,
    required this.hasData,
  });

  final String totalClicks;
  final String totalClicksBadge;
  final String uniqueLinksClicked;
  final String activeLinks;
  final String todayClicks;
  final String avgDailyClicks;
  final List<double> series;
  final List<String> xLabels;
  final int highlightIndex;
  final List<int> rawCounts;
  final List<BreakdownItem> devices;
  final List<BreakdownItem> urlTypes;
  final List<BreakdownItem> topLinks;
  final bool hasData;

  /// Builds real analytics and activity graph series directly from Firebase
  /// `links` and `click_events` — zero hardcoded/mock numbers.
  static AnalyticsSnapshot fromLiveData({
    required String range,
    required List<ShortLink> links,
    required List<ClickEvent> events,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final todayKey = ClickEvent.formatDayKey(current);

    final int? windowDays = switch (range) {
      '7 days' => 7,
      '30 days' => 30,
      '90 days' => 90,
      _ => null,
    };

    final cutoffMs = windowDays != null
        ? DateTime(current.year, current.month, current.day)
            .subtract(Duration(days: windowDays - 1))
            .millisecondsSinceEpoch
        : 0;

    final filtered = events
        .where((e) => e.timestampMs >= cutoffMs)
        .toList();

    final todayCount = events.where((e) => e.dayKey == todayKey).length;
    final activeCount = links.where((l) => l.isActive).length;
    final uniqueLinks = filtered.map((e) => e.linkId).where((id) => id.isNotEmpty).toSet().length;
    final totalInRange = filtered.length;

    // Build real bucketed click activity series.
    final xLabels = <String>[];
    final counts = <int>[];
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    if (range == '7 days') {
      for (int i = 6; i >= 0; i--) {
        final day = DateTime(current.year, current.month, current.day)
            .subtract(Duration(days: i));
        final key = ClickEvent.formatDayKey(day);
        xLabels.add(weekdays[day.weekday - 1]);
        counts.add(filtered.where((e) => e.dayKey == key).length);
      }
    } else if (range == '30 days') {
      for (int b = 5; b >= 0; b--) {
        final end = DateTime(current.year, current.month, current.day)
            .subtract(Duration(days: b * 5));
        final start = end.subtract(const Duration(days: 4));
        final startMs = start.millisecondsSinceEpoch;
        final endMs = end.add(const Duration(days: 1)).millisecondsSinceEpoch;
        xLabels.add('${end.day} ${months[end.month - 1]}');
        counts.add(
          filtered.where((e) => e.timestampMs >= startMs && e.timestampMs < endMs).length,
        );
      }
    } else if (range == '90 days') {
      for (int b = 5; b >= 0; b--) {
        final end = DateTime(current.year, current.month, current.day)
            .subtract(Duration(days: b * 15));
        final start = end.subtract(const Duration(days: 14));
        final startMs = start.millisecondsSinceEpoch;
        final endMs = end.add(const Duration(days: 1)).millisecondsSinceEpoch;
        xLabels.add('${end.day} ${months[end.month - 1]}');
        counts.add(
          filtered.where((e) => e.timestampMs >= startMs && e.timestampMs < endMs).length,
        );
      }
    } else {
      // All Time: last 6 calendar months from real events.
      for (int b = 5; b >= 0; b--) {
        final mDate = DateTime(current.year, current.month - b, 1);
        final nextM = DateTime(mDate.year, mDate.month + 1, 1);
        xLabels.add(months[mDate.month - 1]);
        counts.add(
          events
              .where((e) =>
                  e.timestampMs >= mDate.millisecondsSinceEpoch &&
                  e.timestampMs < nextM.millisecondsSinceEpoch)
              .length,
        );
      }
    }

    final maxCount = counts.fold<int>(0, (m, c) => c > m ? c : m);
    final series = maxCount == 0
        ? List<double>.filled(counts.length, 0.0)
        : counts.map((c) => (c / maxCount).clamp(0.0, 1.0)).toList();

    int peakIdx = counts.length - 1;
    if (maxCount > 0) {
      peakIdx = counts.indexOf(maxCount);
    }

    final divisor = windowDays ?? 30;
    final avg = totalInRange == 0 ? 0 : (totalInRange / divisor).round();

    List<BreakdownItem> toPercentList(Map<String, int> map, int total) {
      if (map.isEmpty || total == 0) return const [];
      final sorted = map.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      return sorted
          .take(3)
          .map(
            (e) => BreakdownItem(
              label: e.key,
              percent: ((e.value / total) * 100).round(),
            ),
          )
          .toList();
    }

    final deviceMap = <String, int>{};
    final typeMap = <String, int>{};
    final linkMap = <String, int>{};
    for (final e in filtered) {
      deviceMap[e.device] = (deviceMap[e.device] ?? 0) + 1;
      typeMap[e.urlType] = (typeMap[e.urlType] ?? 0) + 1;
      final label = e.shortUrl.replaceFirst(RegExp(r'^https?://'), '');
      if (label.isNotEmpty) {
        linkMap[label] = (linkMap[label] ?? 0) + 1;
      }
    }

    return AnalyticsSnapshot(
      totalClicks: ShortLink.formatCount(totalInRange),
      totalClicksBadge: totalInRange > 0 ? 'Live' : '0',
      uniqueLinksClicked: ShortLink.formatCount(uniqueLinks),
      activeLinks: ShortLink.formatCount(activeCount),
      todayClicks: ShortLink.formatCount(todayCount),
      avgDailyClicks: ShortLink.formatCount(avg),
      series: series,
      xLabels: xLabels,
      highlightIndex: peakIdx,
      rawCounts: counts,
      devices: toPercentList(deviceMap, totalInRange),
      urlTypes: toPercentList(typeMap, totalInRange),
      topLinks: toPercentList(linkMap, totalInRange),
      hasData: totalInRange > 0,
    );
  }
}
