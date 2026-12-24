import 'package:flutter/material.dart';
import '../models/short_link.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key, required this.state});
  final AppState state;

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  static const _ranges = ['7 days', '30 days', '90 days', 'All Time'];
  String _selectedRange = '7 days';

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final p = AppPalette.of(context);
    final data = state.analyticsFor(_selectedRange);

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShortifyAppHeader(state: state, useFullLogo: true),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        state.t('Analytics', 'অ্যানালিটিক্স'),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: state.isCloudConnected
                              ? p.activeBg
                              : p.surfaceMuted,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.cloud_done_outlined,
                              size: 13,
                              color: state.isCloudConnected
                                  ? p.activeText
                                  : p.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              state.isCloudConnected ? 'Firebase Live' : 'Local',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: state.isCloudConnected
                                    ? p.activeText
                                    : p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Timeframe selector pills
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final range in _ranges) ...[
                          InkWell(
                            onTap: () => setState(() => _selectedRange = range),
                            borderRadius: BorderRadius.circular(999),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: _selectedRange == range
                                    ? AppColors.primary
                                    : p.surface,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: _selectedRange == range
                                      ? AppColors.primary
                                      : p.border,
                                ),
                              ),
                              child: Text(
                                range,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: _selectedRange == range
                                      ? Colors.white
                                      : p.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // 2x2 Real KPI Cards from Firebase
                  Row(
                    children: [
                      Expanded(
                        child: _MetricTile(
                          label: 'Total Clicks',
                          value: data.totalClicks,
                          badge: data.totalClicksBadge,
                          badgeColor: data.hasData
                              ? p.activeText
                              : p.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetricTile(
                          label: 'Active Links',
                          value: data.activeLinks,
                          badge: '${state.totalLinksCount} total',
                          badgeColor: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricTile(
                          label: "Today's Clicks",
                          value: data.todayClicks,
                          badge: data.todayClicks == '0' ? 'Waiting' : 'Live',
                          badgeColor: data.todayClicks == '0'
                              ? p.textSecondary
                              : AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetricTile(
                          label: 'Avg Daily Clicks',
                          value: data.avgDailyClicks,
                          badge: '/day',
                          badgeColor: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Live Click Activity Chart fetched directly from Firebase `click_events`
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Click Activity',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'From Firebase',
                              style: TextStyle(
                                fontSize: 12,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ClickActivityChart(
                          values: data.series,
                          labels: data.xLabels,
                          highlightIndex: data.highlightIndex,
                        ),
                        if (!data.hasData) ...[
                          const SizedBox(height: 10),
                          Text(
                            'No click events recorded in this period yet. Shorten a URL and tap "Test Redirect" or "Open Link" to log live Firebase activity.',
                            style: TextStyle(
                              fontSize: 12,
                              color: p.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Device Breakdown Card (real events only)
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Device Breakdown',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (data.devices.isEmpty)
                          Text(
                            'No device data yet.',
                            style: TextStyle(
                              fontSize: 13,
                              color: p.textSecondary,
                            ),
                          )
                        else
                          for (int i = 0; i < data.devices.length; i++) ...[
                            _DeviceProgressRow(
                              label: data.devices[i].label,
                              percent: data.devices[i].percent,
                              barColor: i == 0
                                  ? AppColors.primary
                                  : i == 1
                                      ? (p.isDark
                                          ? const Color(0xFFE2E8F0)
                                          : const Color(0xFF0F172A))
                                      : const Color(0xFF64748B),
                            ),
                            if (i != data.devices.length - 1)
                              const SizedBox(height: 13),
                          ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Real URL Types & Top Short Links row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _BreakdownCard(
                          title: 'URL Types',
                          items: data.urlTypes,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _BreakdownCard(
                          title: 'Top Links',
                          items: data.topLinks,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.badge,
    required this.badgeColor,
  });

  final String label;
  final String value;
  final String badge;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return AppCard(
      padding: const EdgeInsets.all(13),
      borderRadius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: p.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                badge,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: badgeColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeviceProgressRow extends StatelessWidget {
  const _DeviceProgressRow({
    required this.label,
    required this.percent,
    required this.barColor,
  });

  final String label;
  final int percent;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: p.textPrimary,
              ),
            ),
            const Spacer(),
            Text(
              '$percent%',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: p.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 8,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: p.surfaceMuted),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: (percent / 100).clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({
    required this.title,
    required this.items,
  });

  final String title;
  final List<BreakdownItem> items;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return AppCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Text(
              'No data yet',
              style: TextStyle(
                fontSize: 12.5,
                color: p.textSecondary,
              ),
            )
          else
            for (int i = 0; i < items.length; i++) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      items[i].label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: p.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${items[i].percent}%',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: p.textPrimary,
                    ),
                  ),
                ],
              ),
              if (i != items.length - 1) const SizedBox(height: 9),
            ],
        ],
      ),
    );
  }
}
