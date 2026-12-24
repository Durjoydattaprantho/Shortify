import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/short_link.dart';
import '../services/url_shortener_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/redirect_preview_sheet.dart';
import '../widgets/shorten_process_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});
  final AppState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _urlController = TextEditingController();
  UrlInspection? _liveInspection;
  List<ShortenStep> _processSteps = const [];
  bool _isShortening = false;
  ShortLink? _lastCreatedLink;
  String? _lastUrlType;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _onUrlChanged(String value) {
    setState(() {
      _liveInspection =
          value.trim().isEmpty ? null : UrlShortenerService.inspect(value);
    });
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    if (data?.text != null && data!.text!.trim().isNotEmpty) {
      final pasted = data.text!.trim();
      setState(() {
        _urlController.text = pasted;
        _urlController.selection = TextSelection.fromPosition(
          TextPosition(offset: pasted.length),
        );
        _liveInspection = UrlShortenerService.inspect(pasted);
      });
      showShortifyToast(
        context,
        _liveInspection!.isValid
            ? 'Detected ${_liveInspection!.category} URL'
            : 'Text pasted — please check URL format',
      );
    } else {
      showShortifyToast(context, 'Clipboard is empty');
    }
  }

  Future<void> _shortenNow() async {
    if (_isShortening) return;
    final raw = _urlController.text;
    FocusScope.of(context).unfocus();

    setState(() {
      _isShortening = true;
      _lastCreatedLink = null;
      _lastUrlType = null;
    });

    final result = await UrlShortenerService.shorten(
      rawInput: raw,
      useLiveApi: true,
      onProgress: (steps) {
        if (!mounted) return;
        setState(() {
          _processSteps = steps;
          if (steps.length > 1 && steps[1].badge != null) {
            _lastUrlType = steps[1].badge;
          }
        });
      },
    );

    if (!mounted) return;

    if (result.success) {
      final created = widget.state.addLink(
        destinationUrl: result.inspection.normalizedUrl,
        title: result.inspection.extractedTitle,
        customAlias: result.slug,
        urlType: result.inspection.category,
        liveShortUrl: result.liveShortUrl,
        providerName: result.providerName,
        processSteps: result.steps,
      );
      setState(() {
        _isShortening = false;
        _lastCreatedLink = created;
        _lastUrlType = result.inspection.category;
        _urlController.clear();
        _liveInspection = null;
      });
      copyTextWithToast(
        context,
        created.bestShortUrl,
        label: result.isLive
            ? 'Live short URL copied: ${created.bestShortUrl}'
            : 'Short alias copied: ${created.shortUrl}',
      );
    } else {
      setState(() {
        _isShortening = false;
        _lastUrlType = result.inspection.category;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final p = AppPalette.of(context);
    final recent = state.links.take(3).toList();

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
                  const SizedBox(height: 6),
                  // Quick Shorten Card
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              state.t('Shorten a link', 'লিংক শর্ট করুন'),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: p.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              state.t('Instant', 'তাৎক্ষণিক'),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: p.surfaceMuted,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: _liveInspection != null &&
                                      !_liveInspection!.isValid
                                  ? p.expiredText
                                  : p.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 12),
                              Icon(
                                _liveInspection?.isValid == true
                                    ? _liveInspection!.icon
                                    : Icons.link_rounded,
                                size: 19,
                                color: _liveInspection?.isValid == true
                                    ? _liveInspection!.color
                                    : p.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _urlController,
                                  onChanged: _onUrlChanged,
                                  keyboardType: TextInputType.url,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => _shortenNow(),
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: p.textPrimary,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    hintText: state.t(
                                      'Paste your long URL here...',
                                      'এখানে আপনার লম্বা ইউআরএল পেস্ট করুন...',
                                    ),
                                    hintStyle: TextStyle(
                                      fontSize: 13.5,
                                      color: p.textMuted,
                                    ),
                                  ),
                                ),
                              ),
                              if (_urlController.text.isNotEmpty)
                                IconButton(
                                  onPressed: () {
                                    _urlController.clear();
                                    _onUrlChanged('');
                                  },
                                  tooltip: 'Clear',
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 17,
                                    color: p.textSecondary,
                                  ),
                                ),
                              IconButton(
                                onPressed: _pasteFromClipboard,
                                tooltip: 'Paste',
                                icon: const Icon(
                                  Icons.assignment_outlined,
                                  size: 19,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_liveInspection != null) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              UrlTypeBadge(inspection: _liveInspection!),
                              if (_liveInspection!.bracketNote != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.primaryTint,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    _liveInspection!.bracketNote!,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              if (_liveInspection!.isValid &&
                                  _liveInspection!.bracketNote == null &&
                                  _liveInspection!.extractedUrl !=
                                      _liveInspection!.normalizedUrl)
                                Text(
                                  'Auto-adds ${_liveInspection!.schemeLabel.toLowerCase()}://',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: p.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 12),
                        PrimaryButton(
                          icon: _isShortening
                              ? Icons.hourglass_top_rounded
                              : Icons.bolt_rounded,
                          label: _isShortening
                              ? state.t('Shortening...', 'শর্ট করা হচ্ছে...')
                              : state.t('Shorten URL', 'ইউআরএল শর্ট করুন'),
                          height: 46,
                          borderRadius: 11,
                          onPressed: _shortenNow,
                        ),
                      ],
                    ),
                  ),
                  if (_processSteps.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ShortenProcessCard(
                      steps: _processSteps,
                      isRunning: _isShortening,
                      urlType: _lastUrlType,
                      liveShortUrl: _lastCreatedLink?.liveShortUrl,
                      brandedShortUrl: _lastCreatedLink?.shortUrl,
                      onClose: () => setState(() {
                        _processSteps = const [];
                        _lastCreatedLink = null;
                      }),
                      onCopy: _lastCreatedLink == null
                          ? null
                          : () => copyTextWithToast(
                                context,
                                _lastCreatedLink!.bestShortUrl,
                              ),
                      onQr: _lastCreatedLink == null
                          ? null
                          : () => showQrStudioSheet(
                                context,
                                _lastCreatedLink!.bestShortUrl,
                              ),
                      onTestRedirect: _lastCreatedLink == null
                          ? null
                          : () => showRedirectPreviewSheet(
                                context,
                                link: _lastCreatedLink!,
                                state: state,
                              ),
                      onViewDetails: _lastCreatedLink == null
                          ? null
                          : () => state.openLinkDetails(_lastCreatedLink!),
                    ),
                  ],
                  const SizedBox(height: 14),
                  // 3 KPI Stat Cards
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _KpiCard(
                            label: state.t('Total Links', 'মোট লিংক'),
                            value: ShortLink.formatCount(state.totalLinksCount),
                            icon: Icons.link_rounded,
                            iconColor: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _KpiCard(
                            label: state.t('Total\nClicks', 'মোট\nক্লিক'),
                            value: ShortLink.formatCount(state.totalClicksCount),
                            icon: Icons.ads_click_rounded,
                            iconColor: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _KpiCard(
                            label: state.t('Active', 'সক্রিয়'),
                            value: ShortLink.formatCount(state.activeLinksCount),
                            icon: Icons.check_circle_outline_rounded,
                            iconColor: const Color(0xFF16A34A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Quick QR Generator Banner
                  AppCard(
                    onTap: () {
                      if (recent.isNotEmpty) {
                        showQrStudioSheet(context, recent.first.bestShortUrl);
                      } else {
                        showShortifyToast(
                          context,
                          state.t(
                            'Shorten a link first to generate a QR code',
                            'কিউআর কোড তৈরি করতে আগে একটি লিংক শর্ট করুন',
                          ),
                        );
                      }
                    },
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: p.primaryTint,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(
                            Icons.qr_code_2_rounded,
                            color: p.textPrimary,
                            size: 23,
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.t(
                                  'Quick QR Generator',
                                  'কুইক কিউআর জেনারেটর',
                                ),
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                state.t(
                                  'Create & download scannable codes',
                                  'স্ক্যানযোগ্য কোড তৈরি ও ডাউনলোড করুন',
                                ),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: p.textSecondary,
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Recent Links header
                  Row(
                    children: [
                      Text(
                        state.t('Recent Links', 'সাম্প্রতিক লিংক'),
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => state.setTab(1),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          state.t('View All Links', 'সব লিংক দেখুন'),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Recent Link cards (live from Firebase)
                  if (recent.isEmpty)
                    AppCard(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.link_rounded,
                              size: 34,
                              color: p.textMuted,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              state.t(
                                'No shortened links yet',
                                'এখনো কোনো শর্ট লিংক নেই',
                              ),
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: p.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              state.t(
                                'Paste any URL above to create and sync your first link in Firebase.',
                                'ফায়ারবেসে সংরক্ষণ করতে উপরে যেকোনো ইউআরএল পেস্ট করুন।',
                              ),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    for (int i = 0; i < recent.length; i++) ...[
                      LinkCard(
                        link: recent[i],
                        onTap: () => state.openLinkDetails(recent[i]),
                      ),
                      if (i != recent.length - 1) const SizedBox(height: 12),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return AppCard(
      padding: const EdgeInsets.all(12),
      borderRadius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: p.textSecondary,
                    height: 1.25,
                  ),
                ),
              ),
              Icon(icon, size: 17, color: iconColor),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: p.textPrimary,
                letterSpacing: -0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
