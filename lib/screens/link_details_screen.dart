import 'package:flutter/material.dart';
import '../models/short_link.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/redirect_preview_sheet.dart';
import '../widgets/shorten_process_card.dart';

class LinkDetailsScreen extends StatelessWidget {
  const LinkDetailsScreen({
    super.key,
    required this.state,
    required this.link,
  });

  final AppState state;
  final ShortLink link;

  void _showEditDialog(BuildContext context) {
    final titleCtrl = TextEditingController(text: link.title);
    final urlCtrl = TextEditingController(text: link.destinationUrl);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Link'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: urlCtrl,
              decoration: const InputDecoration(labelText: 'Destination URL'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              state.updateLink(
                link.copyWith(
                  title: titleCtrl.text.trim().isEmpty
                      ? link.title
                      : titleCtrl.text.trim(),
                  destinationUrl: urlCtrl.text.trim().isEmpty
                      ? link.destinationUrl
                      : urlCtrl.text.trim(),
                ),
              );
              Navigator.pop(ctx);
              showShortifyToast(context, 'Link updated');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Link?'),
        content: Text(
          'This will permanently remove ${link.shortUrl} and its analytics.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              state.deleteLink(link.id);
              showShortifyToast(context, 'Link deleted');
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.expiredText),
            ),
          ),
        ],
      ),
    );
  }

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
            ShortifyAppHeader(state: state),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  // Sub-header with back button, title & Edit button
                  Row(
                    children: [
                      InkWell(
                        onTap: state.closeLinkDetails,
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: p.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: p.border),
                          ),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            size: 19,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        state.t('Link Details', 'লিংকের বিস্তারিত'),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const Spacer(),
                      OutlinedButton.icon(
                        onPressed: () => _showEditDialog(context),
                        icon: const Icon(Icons.edit_outlined, size: 15),
                        label: Text(state.t('Edit', 'এডিট')),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: p.textPrimary,
                          backgroundColor: p.surface,
                          side: BorderSide(color: p.border),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          textStyle: const TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Primary Info Card
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          link.title,
                          style: TextStyle(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w800,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(isActive: link.isActive),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        link.hasLiveUrl
                            ? link.liveShortUrl!
                            : link.shortUrl,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: p.primaryTint,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          link.urlType,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (link.hasLiveUrl) ...[
                    const SizedBox(height: 3),
                    Text(
                      'Branded alias: ${link.shortUrl}${link.providerName != null ? ' • ${link.providerName}' : ''}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: p.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.surfaceMuted,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: p.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Destination URL',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          link.destinationUrl,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: p.textPrimary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 42,
                          child: ElevatedButton.icon(
                            onPressed: () => copyTextWithToast(
                              context,
                              link.bestShortUrl,
                            ),
                            icon: const Icon(Icons.copy_rounded, size: 16),
                            label: const Text('Copy Link'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              textStyle: const TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 42,
                          child: OutlinedButton.icon(
                            onPressed: () => showRedirectPreviewSheet(
                              context,
                              link: link,
                              state: state,
                            ),
                            icon: const Icon(Icons.open_in_new_rounded, size: 16),
                            label: const Text('Test Redirect'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: p.textPrimary,
                              side: BorderSide(color: p.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              textStyle: const TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // QR Code Preview Card
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'QR Code Preview',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Scan to open short link',
                          style: TextStyle(
                            fontSize: 13,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: () =>
                              showQrStudioSheet(context, link.bestShortUrl),
                          child: const Text(
                            'Open QR Studio',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => showQrStudioSheet(context, link.bestShortUrl),
                    child: QrCodePreview(data: link.bestShortUrl, size: 112),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // 2x2 Metadata Cards
            Row(
              children: [
                Expanded(
                  child: _MetaCard(
                    label: 'Total Clicks',
                    value: ShortLink.formatCount(link.clicks),
                    valueColor: p.textPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetaCard(
                    label: 'Link Status',
                    value: link.isActive ? 'Active' : 'Expired',
                    valueColor: link.isActive ? p.activeText : p.expiredText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MetaCard(
                    label: 'Created',
                    value: link.createdFull,
                    valueColor: p.textPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetaCard(
                    label: 'Expires',
                    value: link.expiresFull,
                    valueColor: p.textPrimary,
                  ),
                ),
              ],
            ),
            if (link.processSteps.isNotEmpty) ...[
              const SizedBox(height: 14),
              ShortenProcessCard(
                steps: link.processSteps,
                urlType: link.urlType,
              ),
            ],
            const SizedBox(height: 16),
            // Soft Red Delete Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => _confirmDelete(context),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: p.expiredText,
                ),
                label: Text(
                  'Delete Link',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: p.expiredText,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: p.expiredBg,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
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

class _MetaCard extends StatelessWidget {
  const _MetaCard({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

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
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: p.textSecondary,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            value,
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
