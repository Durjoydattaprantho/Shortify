import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onComplete});
  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Scaffold(
      backgroundColor: p.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with logo & Skip button.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 16, 8),
              child: Row(
                children: [
                  const ShortifyLogoIcon(size: 36, radius: 10),
                  const SizedBox(width: 10),
                  Text(
                    'Shortify',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: widget.onComplete,
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _page = index),
                children: [
                  _OnboardingPage(
                    illustration: _ShortenIllustration(palette: p),
                    title: 'Shorten Long URLs',
                    subtitle:
                        'Create short links instantly from any long\nweb address with custom aliases.',
                  ),
                  _OnboardingPage(
                    illustration: _AnalyticsIllustration(palette: p),
                    title: 'Track Clicks Live',
                    subtitle:
                        'Monitor real-time clicks, top devices,\ncountries, and traffic referrers.',
                  ),
                  _OnboardingPage(
                    illustration: _QrIllustration(palette: p),
                    title: 'Instant QR Codes',
                    subtitle:
                        'Generate and share scannable QR codes\nfor every short link in one tap.',
                  ),
                ],
              ),
            ),
            // Dot indicators.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final active = i == _page;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 24 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : p.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
              child: PrimaryButton(
                label: _page == 2 ? 'Get Started' : 'Next',
                trailingIcon: Icons.arrow_forward_rounded,
                height: 52,
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.illustration,
    required this.title,
    required this.subtitle,
  });

  final Widget illustration;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          illustration,
          const SizedBox(height: 32),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: p.textPrimary,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              color: p.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Exact illustration matching Page 2 of the design PDF.
class _ShortenIllustration extends StatelessWidget {
  const _ShortenIllustration({required this.palette});
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 244,
      height: 214,
      decoration: BoxDecoration(
        color: palette.isDark
            ? AppColors.surfaceMutedDark
            : const Color(0xFFF2F5FA),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Top long URL pill.
          Container(
            width: 170,
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: palette.border, width: 1.2),
            ),
            alignment: Alignment.centerLeft,
            child: Container(
              width: 98,
              height: 6,
              decoration: BoxDecoration(
                color: palette.isDark
                    ? const Color(0xFF475569)
                    : const Color(0xFF94A3B8),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Down arrow badge.
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: palette.primaryTint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.primary,
              size: 18,
            ),
          ),
          const SizedBox(height: 12),
          // Bottom shortened URL blue pill.
          Container(
            width: 138,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsIllustration extends StatelessWidget {
  const _AnalyticsIllustration({required this.palette});
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 244,
      height: 214,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: palette.isDark
            ? AppColors.surfaceMutedDark
            : const Color(0xFFF2F5FA),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: palette.border),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.border),
        ),
        child: const ClickActivityChart(
          values: [0.22, 0.45, 0.35, 0.72, 0.60, 0.88],
          labels: ['M', 'T', 'W', 'T', 'F', 'S'],
          highlightIndex: 5,
        ),
      ),
    );
  }
}

class _QrIllustration extends StatelessWidget {
  const _QrIllustration({required this.palette});
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 244,
      height: 214,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.isDark
            ? AppColors.surfaceMutedDark
            : const Color(0xFFF2F5FA),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: palette.border),
      ),
      child: const QrCodePreview(data: 'shortify-onboarding', size: 128),
    );
  }
}
