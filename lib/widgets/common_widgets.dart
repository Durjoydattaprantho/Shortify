import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

/// Diagonal two-tone chain link mark matching the Splash screen icon.
class SplashLinkMark extends StatelessWidget {
  const SplashLinkMark({super.key, this.size = 44});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SplashLinkMarkPainter(),
    );
  }
}

class _SplashLinkMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.save();
    canvas.translate(w / 2, h / 2);
    canvas.rotate(-math.pi / 5.2);

    final stroke = w * 0.115;

    final darkPaint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final bluePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final leftRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(-w * 0.17, 0),
        width: w * 0.44,
        height: h * 0.25,
      ),
      Radius.circular(h * 0.13),
    );

    final rightRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.17, 0),
        width: w * 0.44,
        height: h * 0.25,
      ),
      Radius.circular(h * 0.13),
    );

    canvas.drawRRect(leftRect, darkPaint);
    canvas.drawRRect(rightRect, bluePaint);

    // Subtle cutout overlap effect for interlocked appearance.
    final gapPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke * 0.42
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(-w * 0.05, -h * 0.13),
      Offset(w * 0.05, -h * 0.13),
      gapPaint,
    );
    canvas.drawLine(
      Offset(-w * 0.05, h * 0.13),
      Offset(w * 0.05, h * 0.13),
      gapPaint,
    );

    // Re-stroke interlocking arcs cleanly.
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(-w * 0.075, 0),
        width: w * 0.25,
        height: h * 0.25,
      ),
      -math.pi / 2,
      math.pi,
      false,
      darkPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.075, 0),
        width: w * 0.25,
        height: h * 0.25,
      ),
      math.pi / 2,
      math.pi,
      false,
      bluePaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Compact rounded blue square containing the white link icon.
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
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.link_rounded,
        color: Colors.white,
        size: size * 0.56,
      ),
    );
  }
}

/// Shared top header shown on Home, Create, Links, Analytics, and Settings.
class ShortifyAppHeader extends StatelessWidget {
  const ShortifyAppHeader({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        children: [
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
          const SizedBox(height: 3),
          Row(
            children: [
              Flexible(
                child: Text(
                  link.hasLiveUrl
                      ? link.liveShortUrl!.replaceFirst(RegExp(r'^https?://'), '')
                      : link.shortUrl,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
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
          const SizedBox(height: 5),
          Text(
            link.destinationUrl,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              color: p.textSecondary,
            ),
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
                        showQrStudioSheet(context, link.shortUrl);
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

/// Crisp stylized QR code preview with signature blue center modules.
class QrCodePreview extends StatelessWidget {
  const QrCodePreview({
    super.key,
    required this.data,
    this.size = 92,
  });

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.1),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: CustomPaint(
        painter: _QrPainter(seed: data.hashCode),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter({required this.seed});
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    const grid = 9;
    final cell = size.width / grid;
    final darkPaint = Paint()..color = const Color(0xFF0F172A);
    final bluePaint = Paint()..color = AppColors.primary;

    void drawFinder(int x, int y) {
      final outer = RRect.fromRectAndRadius(
        Rect.fromLTWH(x * cell, y * cell, cell * 3, cell * 3),
        Radius.circular(cell * 0.45),
      );
      canvas.drawRRect(outer, darkPaint);
      final innerWhite = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          (x + 0.55) * cell,
          (y + 0.55) * cell,
          cell * 1.9,
          cell * 1.9,
        ),
        Radius.circular(cell * 0.25),
      );
      canvas.drawRRect(innerWhite, Paint()..color = Colors.white);
      final centerDot = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          (x + 1.0) * cell,
          (y + 1.0) * cell,
          cell * 1.0,
          cell * 1.0,
        ),
        Radius.circular(cell * 0.15),
      );
      canvas.drawRRect(centerDot, darkPaint);
    }

    drawFinder(0, 0);
    drawFinder(6, 0);
    drawFinder(0, 6);

    // Deterministic module dots including signature blue accents.
    const pattern = <List<int>>[
      [4, 0, 1],
      [4, 2, 0],
      [4, 4, 1],
      [3, 4, 0],
      [5, 4, 1],
      [6, 4, 0],
      [8, 4, 0],
      [4, 5, 1],
      [6, 5, 1],
      [4, 6, 0],
      [5, 7, 1],
      [7, 6, 0],
      [8, 6, 0],
      [6, 8, 0],
      [8, 8, 0],
      [0, 4, 0],
      [2, 4, 0],
      [4, 8, 0],
    ];

    for (final dot in pattern) {
      final isBlue = dot[2] == 1;
      final rx = dot[0] * cell + cell * 0.1;
      final ry = dot[1] * cell + cell * 0.1;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(rx, ry, cell * 0.8, cell * 0.8),
          Radius.circular(cell * 0.18),
        ),
        isBlue ? bluePaint : darkPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) =>
      oldDelegate.seed != seed;
}

void showQrStudioSheet(BuildContext context, String shortUrl) {
  final p = AppPalette.of(context);
  showModalBottomSheet<void>(
    context: context,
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
              const SizedBox(height: 18),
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
                shortUrl,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),
              QrCodePreview(data: shortUrl, size: 190),
              const SizedBox(height: 14),
              Text(
                'Scan this code to open the destination link',
                style: TextStyle(fontSize: 13, color: p.textSecondary),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        copyTextWithToast(context, 'https://$shortUrl');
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
                        showShortifyToast(
                          context,
                          'QR code PNG saved to device',
                        );
                      },
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('Download'),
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
