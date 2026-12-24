import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);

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
                  Text(
                    state.t('Settings', 'সেটিংস'),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    state.t(
                      'Appearance, language, notifications, and storage preferences.',
                      'থিম, ভাষা, নোটিফিকেশন এবং স্টোরেজ পছন্দসমূহ।',
                    ),
                    style: TextStyle(
                      fontSize: 13.5,
                      color: p.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _SectionHeading(
                    state.t('Appearance & Language', 'থিম ও ভাষা'),
                  ),
                  const SizedBox(height: 8),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: p.primaryTint,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Icon(
                                  Icons.contrast_rounded,
                                  size: 20,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.t('Theme', 'থিম'),
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      state.isDarkMode
                                          ? state.t('Dark mode', 'ডার্ক মোড')
                                          : state.t('Light mode', 'লাইট মোড'),
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _SegmentedToggle(
                                leftLabel: 'Light',
                                rightLabel: 'Dark',
                                isLeftSelected: !state.isDarkMode,
                                onSelectLeft: () =>
                                    state.setThemeMode(ThemeMode.light),
                                onSelectRight: () =>
                                    state.setThemeMode(ThemeMode.dark),
                              ),
                            ],
                          ),
                        ),
                        Divider(height: 1, color: p.border),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: p.primaryTint,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Icon(
                                  Icons.translate_rounded,
                                  size: 20,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.t('Language', 'ভাষা'),
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      state.isBangla ? 'বাংলা' : 'English',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _SegmentedToggle(
                                leftLabel: 'EN',
                                rightLabel: 'বাংলা',
                                isLeftSelected: !state.isBangla,
                                onSelectLeft: () => state.setLanguage('EN'),
                                onSelectRight: () => state.setLanguage('BN'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _SectionHeading(
                    state.t('Notifications & Privacy', 'নোটিফিকেশন ও প্রাইভেসি'),
                  ),
                  const SizedBox(height: 8),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _CheckboxSettingRow(
                          icon: Icons.notifications_none_rounded,
                          title: state.t(
                            'Click Milestone Alerts',
                            'ক্লিক মাইলস্টোন অ্যালার্ট',
                          ),
                          subtitle: 'Notify at 100, 500, and 1K clicks',
                          value: state.milestoneAlerts,
                          onChanged: state.setMilestoneAlerts,
                        ),
                        Divider(height: 1, color: p.border),
                        _CheckboxSettingRow(
                          icon: Icons.schedule_rounded,
                          title: state.t(
                            'Link Expiration Reminders',
                            'মেয়াদোত্তীর্ণ রিমাইন্ডার',
                          ),
                          subtitle: 'Alert 24 hours before expiry',
                          value: state.expirationReminders,
                          onChanged: state.setExpirationReminders,
                        ),
                        Divider(height: 1, color: p.border),
                        _CheckboxSettingRow(
                          icon: Icons.shield_outlined,
                          title: state.t(
                            'Anonymize Visitor IPs',
                            'ভিজিটর আইপি গোপন রাখুন',
                          ),
                          subtitle: 'Strip full IP addresses in analytics',
                          value: state.anonymizeIps,
                          onChanged: state.setAnonymizeIps,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _SectionHeading(
                    state.t('Storage & About', 'স্টোরেজ ও সম্পর্কে'),
                  ),
                  const SizedBox(height: 8),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Icon(
                                Icons.cleaning_services_outlined,
                                size: 21,
                                color: p.textSecondary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.t('Clear Cache', 'ক্যাশ পরিষ্কার'),
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      '${state.links.length} links synced',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  state.clearCache();
                                  showShortifyToast(
                                    context,
                                    'Cache cleared successfully',
                                  );
                                },
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.surfaceMuted,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: p.border),
                                  ),
                                  child: Text(
                                    state.t('Clear', 'ক্লিয়ার'),
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Divider(height: 1, color: p.border),
                        InkWell(
                          onTap: () => showShortifyToast(
                            context,
                            'Shortify Privacy Policy',
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.policy_outlined,
                                  size: 21,
                                  color: p.textSecondary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    state.t('Privacy Policy', 'প্রাইভেসি পলিসি'),
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: p.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Divider(height: 1, color: p.border),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Icon(
                                Icons.cloud_done_outlined,
                                size: 21,
                                color: state.isCloudConnected
                                    ? const Color(0xFF16A34A)
                                    : p.textSecondary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.t(
                                        'Firebase Cloud Sync',
                                        'ফায়ারবেস ক্লাউড সিঙ্ক',
                                      ),
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      state.isCloudConnected
                                          ? 'Live • shortify-url-shortener'
                                          : state.isCloudSyncing
                                              ? 'Connecting...'
                                              : 'Local offline mode',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: state.isCloudConnected
                                      ? p.activeBg
                                      : p.surfaceMuted,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  state.isCloudConnected
                                      ? 'Live'
                                      : state.isCloudSyncing
                                          ? 'Syncing'
                                          : 'Offline',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: state.isCloudConnected
                                        ? p.activeText
                                        : p.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Divider(height: 1, color: p.border),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              const ShortifyLogoIcon(size: 32, radius: 9),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.t(
                                        'About Shortify',
                                        'শর্টিফাই সম্পর্কে',
                                      ),
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      'Flutter + Firebase Edition',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                'v1.0.0',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Text(
      text,
      style: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: p.textSecondary,
      ),
    );
  }
}

class _SegmentedToggle extends StatelessWidget {
  const _SegmentedToggle({
    required this.leftLabel,
    required this.rightLabel,
    required this.isLeftSelected,
    required this.onSelectLeft,
    required this.onSelectRight,
  });

  final String leftLabel;
  final String rightLabel;
  final bool isLeftSelected;
  final VoidCallback onSelectLeft;
  final VoidCallback onSelectRight;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SegOption(
            label: leftLabel,
            selected: isLeftSelected,
            onTap: onSelectLeft,
          ),
          _SegOption(
            label: rightLabel,
            selected: !isLeftSelected,
            onTap: onSelectRight,
          ),
        ],
      ),
    );
  }
}

class _SegOption extends StatelessWidget {
  const _SegOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? p.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: selected && !p.isDark
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? p.textPrimary : p.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _CheckboxSettingRow extends StatelessWidget {
  const _CheckboxSettingRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, size: 21, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: p.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: p.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: value ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: value ? AppColors.primary : p.border,
                  width: 1.6,
                ),
              ),
              child: value
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
