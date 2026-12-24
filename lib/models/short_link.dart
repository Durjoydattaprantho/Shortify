import '../services/url_shortener_service.dart';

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
  });

  final String id;
  final String title;
  final String slug;
  final String destinationUrl;
  final int clicks;
  final LinkStatus status;
  final String createdLabel;
  final String createdFull;
  final String expiresFull;
  final String expiryShort;
  final String urlType;
  final String? liveShortUrl;
  final String? providerName;
  final List<ShortenStep> processSteps;

  String get shortUrl => 'shrt.fy/$slug';
  bool get isActive => status == LinkStatus.active;
  bool get hasLiveUrl => liveShortUrl != null && liveShortUrl!.isNotEmpty;

  /// Copyable/openable URL: prefers real public short URL when available.
  String get bestShortUrl => hasLiveUrl ? liveShortUrl! : 'https://$shortUrl';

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

class BreakdownItem {
  const BreakdownItem({required this.label, required this.percent});
  final String label;
  final int percent;
}

class AnalyticsSnapshot {
  const AnalyticsSnapshot({
    required this.totalClicks,
    required this.totalClicksDelta,
    required this.uniqueVisitors,
    required this.uniqueVisitorsDelta,
    required this.todayClicks,
    required this.avgDailyClicks,
    required this.series,
    required this.xLabels,
    required this.highlightIndex,
    required this.devices,
    required this.countries,
    required this.referrers,
  });

  final String totalClicks;
  final String totalClicksDelta;
  final String uniqueVisitors;
  final String uniqueVisitorsDelta;
  final String todayClicks;
  final String avgDailyClicks;
  final List<double> series;
  final List<String> xLabels;
  final int highlightIndex;
  final List<BreakdownItem> devices;
  final List<BreakdownItem> countries;
  final List<BreakdownItem> referrers;
}

const List<ShortLink> kInitialLinks = [
  ShortLink(
    id: '1',
    title: 'Product Launch Deck',
    slug: 'launch-q4',
    destinationUrl: 'https://docs.shortify.app/presentations/q4-roadmap-final',
    clicks: 1428,
    status: LinkStatus.active,
    createdLabel: 'Dec 12',
    createdFull: 'Dec 12, 2026',
    expiresFull: 'Jan 31, 2027',
    expiryShort: '38d',
    urlType: 'Docs / Drive',
  ),
  ShortLink(
    id: '2',
    title: 'Portfolio Case Study',
    slug: 'ux-2026',
    destinationUrl: 'https://arifrahman.design/work/fintech-mobile-redesign',
    clicks: 842,
    status: LinkStatus.active,
    createdLabel: 'Dec 08',
    createdFull: 'Dec 08, 2026',
    expiresFull: 'Mar 08, 2027',
    expiryShort: '74d',
    urlType: 'Web URL',
  ),
  ShortLink(
    id: '3',
    title: 'Flutter API Docs',
    slug: 'api-v2',
    destinationUrl: 'https://api.shortify.app/v2/reference/endpoints',
    clicks: 619,
    status: LinkStatus.active,
    createdLabel: 'Dec 03',
    createdFull: 'Dec 03, 2026',
    expiresFull: 'Jun 03, 2027',
    expiryShort: '161d',
    urlType: 'GitHub / Dev',
  ),
  ShortLink(
    id: '4',
    title: 'Winter Promo Flyer',
    slug: 'dec-sale',
    destinationUrl: 'https://store.shortify.app/campaigns/winter-essentials',
    clicks: 315,
    status: LinkStatus.expired,
    createdLabel: 'Nov 29',
    createdFull: 'Nov 29, 2026',
    expiresFull: 'Dec 19, 2026',
    expiryShort: 'Expired',
    urlType: 'Shopping',
  ),
];

const Map<String, AnalyticsSnapshot> kAnalyticsByRange = {
  '7 days': AnalyticsSnapshot(
    totalClicks: '3,842',
    totalClicksDelta: '+14.2%',
    uniqueVisitors: '2,914',
    uniqueVisitorsDelta: '+9.8%',
    todayClicks: '418',
    avgDailyClicks: '549',
    series: [0.22, 0.36, 0.29, 0.62, 0.54, 0.84, 0.74],
    xLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    highlightIndex: 5,
    devices: [
      BreakdownItem(label: 'Mobile', percent: 68),
      BreakdownItem(label: 'Desktop', percent: 27),
      BreakdownItem(label: 'Tablet', percent: 5),
    ],
    countries: [
      BreakdownItem(label: 'USA', percent: 42),
      BreakdownItem(label: 'Bangladesh', percent: 24),
      BreakdownItem(label: 'UK', percent: 16),
    ],
    referrers: [
      BreakdownItem(label: 'Direct', percent: 46),
      BreakdownItem(label: 'LinkedIn', percent: 28),
      BreakdownItem(label: 'GitHub', percent: 16),
    ],
  ),
  '30 days': AnalyticsSnapshot(
    totalClicks: '12,480',
    totalClicksDelta: '+22.6%',
    uniqueVisitors: '9,106',
    uniqueVisitorsDelta: '+18.4%',
    todayClicks: '418',
    avgDailyClicks: '416',
    series: [0.30, 0.44, 0.52, 0.48, 0.71, 0.65, 0.89],
    xLabels: ['W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'Now'],
    highlightIndex: 6,
    devices: [
      BreakdownItem(label: 'Mobile', percent: 64),
      BreakdownItem(label: 'Desktop', percent: 30),
      BreakdownItem(label: 'Tablet', percent: 6),
    ],
    countries: [
      BreakdownItem(label: 'USA', percent: 39),
      BreakdownItem(label: 'Bangladesh', percent: 27),
      BreakdownItem(label: 'UK', percent: 18),
    ],
    referrers: [
      BreakdownItem(label: 'Direct', percent: 42),
      BreakdownItem(label: 'LinkedIn', percent: 31),
      BreakdownItem(label: 'GitHub', percent: 19),
    ],
  ),
  '90 days': AnalyticsSnapshot(
    totalClicks: '34,910',
    totalClicksDelta: '+31.0%',
    uniqueVisitors: '24,820',
    uniqueVisitorsDelta: '+25.1%',
    todayClicks: '418',
    avgDailyClicks: '388',
    series: [0.18, 0.35, 0.49, 0.68, 0.60, 0.80, 0.76],
    xLabels: ['Oct', 'Mid', 'Nov', 'Mid', 'Dec', 'Mid', 'Now'],
    highlightIndex: 5,
    devices: [
      BreakdownItem(label: 'Mobile', percent: 62),
      BreakdownItem(label: 'Desktop', percent: 32),
      BreakdownItem(label: 'Tablet', percent: 6),
    ],
    countries: [
      BreakdownItem(label: 'USA', percent: 37),
      BreakdownItem(label: 'Bangladesh', percent: 29),
      BreakdownItem(label: 'UK', percent: 15),
    ],
    referrers: [
      BreakdownItem(label: 'Direct', percent: 40),
      BreakdownItem(label: 'LinkedIn', percent: 33),
      BreakdownItem(label: 'GitHub', percent: 17),
    ],
  ),
  'All Time': AnalyticsSnapshot(
    totalClicks: '89,420',
    totalClicksDelta: '+48.5%',
    uniqueVisitors: '61,390',
    uniqueVisitorsDelta: '+41.2%',
    todayClicks: '418',
    avgDailyClicks: '492',
    series: [0.12, 0.28, 0.42, 0.56, 0.74, 0.88, 0.92],
    xLabels: ['Q1', 'Q2', 'Q3', 'Q4', '25', '26', 'Now'],
    highlightIndex: 6,
    devices: [
      BreakdownItem(label: 'Mobile', percent: 66),
      BreakdownItem(label: 'Desktop', percent: 28),
      BreakdownItem(label: 'Tablet', percent: 6),
    ],
    countries: [
      BreakdownItem(label: 'USA', percent: 41),
      BreakdownItem(label: 'Bangladesh', percent: 25),
      BreakdownItem(label: 'UK', percent: 17),
    ],
    referrers: [
      BreakdownItem(label: 'Direct', percent: 44),
      BreakdownItem(label: 'LinkedIn', percent: 29),
      BreakdownItem(label: 'GitHub', percent: 18),
    ],
  ),
};
