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
                  const ShortifyBrandLogo(height: 36),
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

/// Onboarding hero card showcasing the official Shortify logo image.
class _ShortenIllustration extends StatelessWidget {
  const _ShortenIllustration({required this.palette});
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 276,
      height: 214,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      decoration: BoxDecoration(
        color: palette.isDark
            ? const Color(0xFF17153B)
            : const Color(0xFFF3F4FE),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: palette.isDark
              ? const Color(0xFF3D35C9).withValues(alpha: 0.45)
              : const Color(0xFF3D35C9).withValues(alpha: 0.16),
        ),
        boxShadow: palette.isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF3D35C9).withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            palette.isDark
                ? 'assets/brand/shortify_logo_dark.png'
                : 'assets/brand/shortify_logo_light_transparent.png',
            width: 224,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            semanticLabel: 'Shortify',
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: palette.isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.bolt_rounded,
                  size: 14,
                  color: Color(0xFF3D35C9),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'Long URL',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 13,
                    color: palette.textSecondary,
                  ),
                ),
                Flexible(
                  child: Text(
                    'Short Link',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: palette.textSecondary,
                    ),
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
      child: const QrCodePreview(
        data: 'https://shortify-url-shortener.web.app',
        size: 136,
      ),
    );
  }
}
