import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/short_link.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

void copyTextWithToast(BuildContext context, String text, {String? label}) {
  Clipboard.setData(ClipboardData(text: text));
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(label ?? 'Copied $text'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.textPrimaryLight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
}

void showShortifyToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.textPrimaryLight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
}

/// Horizontal Shortify brand lockup switching cleanly between light and dark logos.
class ShortifyBrandLogo extends StatelessWidget {
  const ShortifyBrandLogo({super.key, this.height = 36});
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(isDark ? 8 : 0),
      child: Image.asset(
        isDark
            ? 'assets/brand/shortify_logo_dark.png'
            : 'assets/brand/shortify_logo_light_transparent.png',
        height: height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShortifyLogoIcon(size: height, radius: height * 0.27),
            const SizedBox(width: 9),
            Text(
              'Shortify',
              style: TextStyle(
                fontSize: height * 0.5,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : AppColors.textPrimaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Official Shortify app icon asset used across headers, splash, and modals.
class ShortifyLogoIcon extends StatelessWidget {
  const ShortifyLogoIcon({
    super.key,
    this.size = 40,
    this.radius = 11,
  });

  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        'assets/brand/shortify_icon.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: const Color(0xFF3D35C9),
            borderRadius: BorderRadius.circular(radius),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.link_rounded,
            color: Colors.white,
            size: size * 0.56,
          ),
        ),
      ),
    );
  }
}

/// Shared top header:
/// - Home page (`useFullLogo: false`): shows `Shortify_icon` on top-left + title.
/// - All other pages (`useFullLogo: true`): shows the full `Shortify` horizontal logo.
class ShortifyAppHeader extends StatelessWidget {
  const ShortifyAppHeader({
    super.key,
    required this.state,
    this.useFullLogo = false,
  });

  final AppState state;
  final bool useFullLogo;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        children: [
          if (useFullLogo) ...[
            const Flexible(
              child: Align(
                alignment: Alignment.centerLeft,
                child: ShortifyBrandLogo(height: 40),
              ),
            ),
          ] else ...[
            const ShortifyLogoIcon(size: 40, radius: 11),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Shortify',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                      height: 1.15,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    state.t('Smart URL Shortener', 'স্মার্ট ইউআরএল শর্টেনার'),
                    style: TextStyle(
                      fontSize: 12,
                      color: p.textSecondary,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(width: 8),
          InkWell(
            onTap: () => showShortifyToast(
              context,
              state.t(
                'You have 2 new link milestone alerts',
                'আপনার ২টি নতুন লিংক অ্যালার্ট রয়েছে',
              ),
            ),
            borderRadius: BorderRadius.circular(22),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: p.surface,
                shape: BoxShape.circle,
                border: Border.all(color: p.border),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    size: 20,
                    color: p.textPrimary,
                  ),
                  Positioned(
                    top: 9,
                    right: 10,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: p.surface, width: 1),
                      ),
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

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 16,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final card = Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor ?? p.border),
        boxShadow: p.isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.025),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(borderRadius),
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );
    return card;
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.isActive});
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? p.activeBg : p.expiredBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isActive ? 'Active' : 'Expired',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: isActive ? p.activeText : p.expiredText,
        ),
      ),
    );
  }
}

class LinkCard extends StatelessWidget {
  const LinkCard({
    super.key,
    required this.link,
    required this.onTap,
    this.showDateAndActions = false,
    this.onDelete,
  });

  final ShortLink link;
  final VoidCallback onTap;
  final bool showDateAndActions;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  link.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(isActive: link.isActive),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Flexible(
                child: Text(
                  link.displayShortUrl,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
              if (link.hasLiveUrl) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: p.primaryTint,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Live',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '${ShortLink.formatCount(link.clicks)} clicks',
                style: TextStyle(
                  fontSize: 12,
                  color: p.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (showDateAndActions) ...[
                const SizedBox(width: 8),
                Text(
                  link.createdLabel,
                  style: TextStyle(
                    fontSize: 12,
                    color: p.textMuted,
                  ),
                ),
              ],
              const Spacer(),
              _SmallActionButton(
                icon: Icons.copy_rounded,
                label: 'Copy',
                onTap: () => copyTextWithToast(
                  context,
                  link.bestShortUrl,
                ),
              ),
              if (showDateAndActions) ...[
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => showShortifyToast(
                    context,
                    'Ready to share ${link.shortUrl}',
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 30,
                    height: 28,
                    decoration: BoxDecoration(
                      color: p.surfaceMuted,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: p.border),
                    ),
                    child: Icon(
                      Icons.share_outlined,
                      size: 14,
                      color: p.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                SizedBox(
                  width: 26,
                  height: 28,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    iconSize: 18,
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: p.textSecondary,
                      size: 18,
                    ),
                    onSelected: (value) {
                      if (value == 'details') {
                        onTap();
                      } else if (value == 'qr') {
                        showQrStudioSheet(context, link.bestShortUrl);
                      } else if (value == 'delete' && onDelete != null) {
                        onDelete!();
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'details',
                        child: Text('View Details'),
                      ),
                      PopupMenuItem(
                        value: 'qr',
                        child: Text('QR Code'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete',
                          style: TextStyle(color: AppColors.expiredText),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallActionButton extends StatelessWidget {
  const _SmallActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: p.surfaceMuted,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: p.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13.5, color: p.textPrimary),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: p.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ensures QR codes always encode a valid full URL so phone cameras open it directly.
String normalizeQrUrl(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return 'https://shortify-url-shortener.web.app';
  if (trimmed.startsWith('http://') ||
      trimmed.startsWith('https://') ||
      trimmed.startsWith('mailto:') ||
      trimmed.startsWith('tel:') ||
      trimmed.startsWith('sms:') ||
      trimmed.startsWith('whatsapp:') ||
      trimmed.startsWith('upi:')) {
    return trimmed;
  }
  return 'https://$trimmed';
}

/// Real ISO/IEC 18004 scannable QR code powered by `qr_flutter`.
class QrCodePreview extends StatelessWidget {
  const QrCodePreview({
    super.key,
    required this.data,
    this.size = 104,
  });

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    final payload = normalizeQrUrl(data);
    final pad = (size * 0.06).clamp(6.0, 14.0);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: QrImageView(
        data: payload,
        version: QrVersions.auto,
        size: size - (pad * 2),
        padding: EdgeInsets.zero,
        backgroundColor: Colors.white,
        errorCorrectionLevel: QrErrorCorrectLevel.M,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Color(0xFF0F172A),
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Color(0xFF0F172A),
        ),
      ),
    );
  }
}

void showQrStudioSheet(BuildContext context, String shortUrl) {
  final p = AppPalette.of(context);
  final fullUrl = normalizeQrUrl(shortUrl);
  final displayUrl = fullUrl.replaceFirst(RegExp(r'^https?://'), '');

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: p.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: p.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const ShortifyLogoIcon(size: 42, radius: 12),
              const SizedBox(height: 10),
              Text(
                'QR Studio',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                displayUrl,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 18),
              QrCodePreview(data: fullUrl, size: 224),
              const SizedBox(height: 14),
              Text(
                'Scan with any camera or QR scanner to open this link',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: p.textSecondary),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        copyTextWithToast(context, fullUrl);
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copy URL'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        foregroundColor: p.textPrimary,
                        side: BorderSide(color: p.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        copyTextWithToast(
                          context,
                          fullUrl,
                          label: 'Copied scannable link: $fullUrl',
                        );
                      },
                      icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                      label: const Text('Share Link'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Click Activity gradient area line chart matching Analytics screenshot.
class ClickActivityChart extends StatelessWidget {
  const ClickActivityChart({
    super.key,
    required this.values,
    required this.labels,
    required this.highlightIndex,
  });

  final List<double> values;
  final List<String> labels;
  final int highlightIndex;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      children: [
        SizedBox(
          height: 118,
          width: double.infinity,
          child: CustomPaint(
            painter: _LineChartPainter(
              values: values,
              highlightIndex: highlightIndex,
              gridColor: p.border,
              pointBorderColor: p.surface,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(labels.length, (i) {
            final selected = i == highlightIndex;
            return Text(
              labels[i],
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.primary : p.textSecondary,
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.values,
    required this.highlightIndex,
    required this.gridColor,
    required this.pointBorderColor,
  });

  final List<double> values;
  final int highlightIndex;
  final Color gridColor;
  final Color pointBorderColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    const topPad = 14.0;
    const bottomPad = 8.0;
    final chartH = size.height - topPad - bottomPad;

    // Horizontal dashed gridlines.
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.75)
      ..strokeWidth = 1;

    for (final frac in [0.15, 0.52, 0.90]) {
      final y = topPad + chartH * frac;
      double x = 0;
      while (x < size.width) {
        canvas.drawLine(Offset(x, y), Offset(x + 4, y), gridPaint);
        x += 8;
      }
    }

    final points = <Offset>[];
    final stepX = size.width / (values.length - 1);
    for (int i = 0; i < values.length; i++) {
      final x = i * stepX;
      final y = topPad + chartH * (1 - values[i].clamp(0.0, 1.0));
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.primary.withValues(alpha: 0.22),
          AppColors.primary.withValues(alpha: 0.01),
        ],
      ).createShader(Rect.fromLTWH(0, topPad, size.width, chartH + bottomPad));

    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, strokePaint);

    if (highlightIndex >= 0 && highlightIndex < points.length) {
      final pt = points[highlightIndex];
      canvas.drawCircle(pt, 5.5, Paint()..color = pointBorderColor);
      canvas.drawCircle(pt, 4.0, Paint()..color = AppColors.primary);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.highlightIndex != highlightIndex ||
      oldDelegate.gridColor != gridColor;
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.height = 48,
    this.borderRadius = 12,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18),
              const SizedBox(width: 7),
            ],
            Text(
              label,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 7),
              Icon(trailingIcon, size: 18),
            ],
          ],
        ),
      ),
    );
  }
}
