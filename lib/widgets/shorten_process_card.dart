import 'package:flutter/material.dart';
import '../services/url_shortener_service.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

/// Compact live URL type pill displayed under URL inputs as the user types/pastes.
class UrlTypeBadge extends StatelessWidget {
  const UrlTypeBadge({
    super.key,
    required this.inspection,
  });

  final UrlInspection inspection;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final isErr = !inspection.isValid && inspection.rawInput.trim().isNotEmpty;
    final tint = isErr
        ? p.expiredBg
        : inspection.color.withValues(alpha: p.isDark ? 0.22 : 0.12);
    final fg = isErr ? p.expiredText : inspection.color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(inspection.icon, size: 13.5, color: fg),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              inspection.isValid
                  ? '${inspection.category} • ${inspection.schemeLabel}'
                  : inspection.category,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Step-by-step live shortening process card showing every stage type by type.
class ShortenProcessCard extends StatelessWidget {
  const ShortenProcessCard({
    super.key,
    required this.steps,
    this.isRunning = false,
    this.liveShortUrl,
    this.brandedShortUrl,
    this.urlType,
    this.onClose,
    this.onCopy,
    this.onQr,
    this.onTestRedirect,
    this.onViewDetails,
  });

  final List<ShortenStep> steps;
  final bool isRunning;
  final String? liveShortUrl;
  final String? brandedShortUrl;
  final String? urlType;
  final VoidCallback? onClose;
  final VoidCallback? onCopy;
  final VoidCallback? onQr;
  final VoidCallback? onTestRedirect;
  final VoidCallback? onViewDetails;

  bool get _hasError => steps.any((s) => s.status == ShortenStepStatus.error);
  bool get _isDone =>
      steps.isNotEmpty &&
      steps.every(
        (s) =>
            s.status == ShortenStepStatus.done ||
            s.status == ShortenStepStatus.warning,
      );

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final borderColor = _hasError
        ? p.expiredText.withValues(alpha: 0.45)
        : _isDone
            ? p.successBorder
            : p.border;

    return AppCard(
      padding: const EdgeInsets.all(14),
      borderColor: borderColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isRunning
                    ? Icons.sync_rounded
                    : _hasError
                        ? Icons.error_outline_rounded
                        : Icons.route_rounded,
                size: 18,
                color: _hasError
                    ? p.expiredText
                    : _isDone
                        ? p.activeText
                        : AppColors.primary,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  isRunning
                      ? 'Processing URL...'
                      : _hasError
                          ? 'Process Stopped'
                          : 'Shortening Process Complete',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
              ),
              if (urlType != null && urlType!.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(right: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: p.primaryTint,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    urlType!,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              if (onClose != null && !isRunning)
                InkWell(
                  onTap: onClose,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: Icon(
                      Icons.close_rounded,
                      size: 17,
                      color: p.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < steps.length; i++)
            _StepTimelineRow(
              step: steps[i],
              isLast: i == steps.length - 1,
            ),
          if (_isDone &&
              (onCopy != null ||
                  onQr != null ||
                  onTestRedirect != null ||
                  onViewDetails != null)) ...[
            const SizedBox(height: 12),
            if (liveShortUrl != null || (brandedShortUrl?.isNotEmpty ?? false))
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: p.surfaceMuted,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          liveShortUrl != null
                              ? 'Live Working Short URL'
                              : 'Local Short Alias',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: liveShortUrl != null
                                ? p.activeText
                                : p.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        if (liveShortUrl != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: p.activeBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Live',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: p.activeText,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    SelectableText(
                      liveShortUrl ?? 'https://$brandedShortUrl',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    if (liveShortUrl != null &&
                        (brandedShortUrl?.isNotEmpty ?? false)) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Alias: $brandedShortUrl',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (onCopy != null)
                  _ProcessChipButton(
                    icon: Icons.copy_rounded,
                    label: 'Copy Short URL',
                    primary: true,
                    onTap: onCopy!,
                  ),
                if (onTestRedirect != null)
                  _ProcessChipButton(
                    icon: Icons.open_in_new_rounded,
                    label: 'Test Redirect',
                    onTap: onTestRedirect!,
                  ),
                if (onQr != null)
                  _ProcessChipButton(
                    icon: Icons.qr_code_2_rounded,
                    label: 'QR',
                    onTap: onQr!,
                  ),
                if (onViewDetails != null)
                  _ProcessChipButton(
                    icon: Icons.info_outline_rounded,
                    label: 'Details',
                    onTap: onViewDetails!,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StepTimelineRow extends StatelessWidget {
  const _StepTimelineRow({required this.step, required this.isLast});
  final ShortenStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final (Color color, Widget icon) = switch (step.status) {
      ShortenStepStatus.pending => (
          p.border,
          Text(
            '${step.index}',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: p.textSecondary,
            ),
          ),
        ),
      ShortenStepStatus.running => (
          AppColors.primary,
          const SizedBox(
            width: 11,
            height: 11,
            child: CircularProgressIndicator(
              strokeWidth: 1.8,
              color: Colors.white,
            ),
          ),
        ),
      ShortenStepStatus.done => (
          const Color(0xFF16A34A),
          const Icon(Icons.check_rounded, size: 13, color: Colors.white),
        ),
      ShortenStepStatus.warning => (
          const Color(0xFFD97706),
          const Icon(Icons.priority_high_rounded,
              size: 13, color: Colors.white),
        ),
      ShortenStepStatus.error => (
          AppColors.expiredText,
          const Icon(Icons.close_rounded, size: 13, color: Colors.white),
        ),
    };

    final activeTitle = step.status != ShortenStepStatus.pending;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 21,
                  height: 21,
                  decoration: BoxDecoration(
                    color: step.status == ShortenStepStatus.pending
                        ? p.surfaceMuted
                        : color,
                    shape: BoxShape.circle,
                    border: step.status == ShortenStepStatus.pending
                        ? Border.all(color: p.border)
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: icon,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.8,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      color: step.status == ShortenStepStatus.done
                          ? const Color(0xFF16A34A).withValues(alpha: 0.45)
                          : p.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          step.title,
                          style: TextStyle(
                            fontSize: 12.8,
                            fontWeight: activeTitle
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: activeTitle ? p.textPrimary : p.textMuted,
                          ),
                        ),
                      ),
                      if (step.badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: step.status == ShortenStepStatus.warning
                                ? const Color(0xFFFEF3C7)
                                : step.status == ShortenStepStatus.error
                                    ? p.expiredBg
                                    : p.primaryTint,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            step.badge!,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: step.status == ShortenStepStatus.warning
                                  ? const Color(0xFFB45309)
                                  : step.status == ShortenStepStatus.error
                                      ? p.expiredText
                                      : AppColors.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    step.detail,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.32,
                      color: step.status == ShortenStepStatus.error
                          ? p.expiredText
                          : p.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProcessChipButton extends StatelessWidget {
  const _ProcessChipButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: primary ? AppColors.primary : p.surface,
          borderRadius: BorderRadius.circular(9),
          border: primary ? null : Border.all(color: p.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: primary ? Colors.white : p.textPrimary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: primary ? Colors.white : p.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
