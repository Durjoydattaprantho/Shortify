import 'dart:async';
import 'package:flutter/material.dart';
import '../models/short_link.dart';
import '../services/http_text_client.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

/// Shows a real HTTP redirect check (when live) or local alias trace,
/// increments click analytics, and lets the user open the link in a browser.
void showRedirectPreviewSheet(
  BuildContext context, {
  required ShortLink link,
  required AppState state,
}) {
  state.incrementClicks(link.id);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppPalette.of(context).surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _RedirectPreviewContent(
      link: state.links.firstWhere(
        (l) => l.id == link.id,
        orElse: () => link,
      ),
    ),
  );
}

class _RedirectPreviewContent extends StatefulWidget {
  const _RedirectPreviewContent({required this.link});
  final ShortLink link;

  @override
  State<_RedirectPreviewContent> createState() =>
      _RedirectPreviewContentState();
}

class _RedirectPreviewContentState extends State<_RedirectPreviewContent> {
  int _completedSteps = 1;
  RedirectCheckResult? _liveCheck;
  bool _checking = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _runCheck();
  }

  Future<void> _runCheck() async {
    final link = widget.link;
    if (link.hasLiveUrl) {
      setState(() {
        _checking = true;
        _completedSteps = 1;
      });
      final shortUri = Uri.tryParse(link.liveShortUrl!);
      final result = shortUri != null
          ? await verifyRedirectTarget(shortUri)
          : const RedirectCheckResult(isWorking: false, error: 'Invalid URI');
      if (!mounted) return;
      setState(() {
        _liveCheck = result;
        _checking = false;
        _completedSteps = 4;
      });
    } else {
      _timer = Timer.periodic(const Duration(milliseconds: 240), (t) {
        if (!mounted) {
          t.cancel();
          return;
        }
        setState(() => _completedSteps++);
        if (_completedSteps >= 4) t.cancel();
      });
    }
  }

  Future<void> _openInBrowser() async {
    final url = widget.link.hasLiveUrl
        ? widget.link.liveShortUrl!
        : widget.link.destinationUrl;
    final launched = await openUrlExternally(url);
    if (!mounted) return;
    if (launched) {
      showShortifyToast(context, 'Opened in browser: $url');
    } else {
      copyTextWithToast(
        context,
        url,
        label: 'Copied $url — paste in browser to open',
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final link = widget.link;

    final statusDetail = link.hasLiveUrl
        ? (_checking
            ? 'Checking real HTTP redirect...'
            : _liveCheck?.isWorking == true
                ? 'HTTP ${_liveCheck?.statusCode ?? 301} — Verified working!'
                : 'Redirect check skipped (${_liveCheck?.error ?? 'unreachable'})')
        : (link.isActive
            ? 'Local alias only (use Live URL for external browsers)'
            : '410 Link Expired');

    final resolvedTarget = _liveCheck?.location?.isNotEmpty == true
        ? _liveCheck!.location!
        : link.destinationUrl;

    final hops = <(String, String)>[
      ('1. Short Link Request', 'GET ${link.bestShortUrl}'),
      (
        '2. Route Lookup',
        link.hasLiveUrl
            ? 'Provider: ${link.providerName ?? 'Live API'} (${link.urlType})'
            : 'Matched local alias ${link.shortUrl} (${link.urlType})',
      ),
      ('3. Redirect Status', statusDetail),
      ('4. Destination Target', resolvedTarget),
    ];

    final isHealthy = link.isActive &&
        (!link.hasLiveUrl || _checking || _liveCheck?.isWorking == true);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: p.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isHealthy ? p.activeBg : p.expiredBg,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    link.hasLiveUrl
                        ? Icons.verified_rounded
                        : Icons.open_in_new_rounded,
                    color: isHealthy ? p.activeText : p.expiredText,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        link.hasLiveUrl
                            ? 'Live Redirect Check'
                            : 'Local Redirect Preview',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                      Text(
                        'Click recorded • ${ShortLink.formatCount(link.clicks)} total clicks',
                        style: TextStyle(
                          fontSize: 12,
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (int i = 0; i < hops.length; i++) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: p.surfaceMuted,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: i < _completedSteps
                        ? (isHealthy
                            ? p.activeText.withValues(alpha: 0.35)
                            : p.expiredText.withValues(alpha: 0.35))
                        : p.border,
                  ),
                ),
                child: Row(
                  children: [
                    if (i == 2 && _checking)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    else
                      Icon(
                        i < _completedSteps
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 18,
                        color: i < _completedSteps
                            ? (isHealthy ? p.activeText : p.expiredText)
                            : p.textMuted,
                      ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hops[i].$1,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            hops[i].$2,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  i == 3 ? AppColors.primary : p.textSecondary,
                              fontWeight:
                                  i == 3 ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (i != hops.length - 1) const SizedBox(height: 8),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      copyTextWithToast(context, link.bestShortUrl);
                    },
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Copy URL'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                      foregroundColor: p.textPrimary,
                      side: BorderSide(color: p.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _openInBrowser,
                    icon: const Icon(Icons.open_in_browser_rounded, size: 18),
                    label: const Text('Open Browser'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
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
  }
}
