import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/short_link.dart';
import '../services/url_shortener_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/redirect_preview_sheet.dart';
import '../widgets/shorten_process_card.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key, required this.state});
  final AppState state;

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final TextEditingController _urlController = TextEditingController(
    text: 'https://flutter.dev/docs/get-started/install',
  );
  final TextEditingController _titleController = TextEditingController(
    text: 'Flutter Setup Guide',
  );
  final TextEditingController _aliasController = TextEditingController(
    text: 'flutter-setup',
  );

  static const _expiryOptions = <Map<String, String>>[
    {'label': '7 days (Dec 31, 2026)', 'short': '7d'},
    {'label': '30 days (Jan 22, 2027)', 'short': '30d'},
    {'label': '90 days (Mar 24, 2027)', 'short': '90d'},
    {'label': 'Never expires', 'short': 'Never'},
  ];

  int _selectedExpiryIndex = 1;
  bool _showAdvanced = false;
  bool _useLiveApi = true;
  bool _trackUtm = true;
  bool _passwordProtect = false;

  UrlInspection? _liveInspection;
  List<ShortenStep> _processSteps = const [];
  bool _isGenerating = false;
  ShortLink? _createdLink;

  String _generatedShortUrl = 'shrt.fy/flutter-setup';
  String _generatedExpiryShort = '30d';

  @override
  void initState() {
    super.initState();
    _liveInspection = UrlShortenerService.inspect(_urlController.text);
  }

  @override
  void dispose() {
    _urlController.dispose();
    _titleController.dispose();
    _aliasController.dispose();
    super.dispose();
  }

  Future<void> _pasteUrl() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    if (data?.text != null && data!.text!.trim().isNotEmpty) {
      final text = data.text!.trim();
      setState(() {
        _urlController.text = text;
        _liveInspection = UrlShortenerService.inspect(text);
      });
      showShortifyToast(
        context,
        _liveInspection!.isValid
            ? 'Detected ${_liveInspection!.category} URL'
            : 'Pasted text — check URL format',
      );
    } else {
      showShortifyToast(context, 'Clipboard is empty');
    }
  }

  Future<void> _generate() async {
    if (_isGenerating) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _isGenerating = true;
      _createdLink = null;
    });

    final expiry = _expiryOptions[_selectedExpiryIndex];
    final result = await UrlShortenerService.shorten(
      rawInput: _urlController.text,
      customAlias: _aliasController.text,
      useLiveApi: _useLiveApi,
      onProgress: (steps) {
        if (!mounted) return;
        setState(() => _processSteps = steps);
      },
    );

    if (!mounted) return;

    if (result.success) {
      final effectiveTitle = result.inspection.extractedTitle ??
          (_titleController.text.trim().isEmpty
              ? null
              : _titleController.text.trim());
      if (result.inspection.extractedTitle != null) {
        _titleController.text = result.inspection.extractedTitle!;
      }
      final created = widget.state.addLink(
        destinationUrl: result.inspection.normalizedUrl,
        title: effectiveTitle,
        customAlias: result.slug,
        expiryLabel: expiry['label']!,
        expiryShort: expiry['short']!,
        urlType: result.inspection.category,
        liveShortUrl: result.liveShortUrl,
        providerName: result.providerName,
        processSteps: result.steps,
      );
      setState(() {
        _isGenerating = false;
        _createdLink = created;
        _generatedShortUrl = created.bestShortUrl;
        _generatedExpiryShort = created.expiryShort;
      });
      showShortifyToast(
        context,
        result.isLive
            ? 'Live short URL ready: ${created.bestShortUrl}'
            : 'Short URL ready: ${created.shortUrl}',
      );
    } else {
      setState(() => _isGenerating = false);
      showShortifyToast(
        context,
        result.errorMessage ?? 'Could not shorten URL',
      );
    }
  }

  void _openPreview() {
    final target = _createdLink ??
        ShortLink(
          id: 'preview',
          title: _titleController.text.trim().isEmpty
              ? 'Preview Link'
              : _titleController.text.trim(),
          slug: _aliasController.text.trim().isEmpty
              ? 'flutter-setup'
              : _aliasController.text.trim(),
          destinationUrl: _liveInspection?.normalizedUrl.isNotEmpty == true
              ? _liveInspection!.normalizedUrl
              : _urlController.text.trim(),
          clicks: 0,
          status: LinkStatus.active,
          createdLabel: 'Dec 24',
          createdFull: 'Dec 24, 2026',
          expiresFull: 'Jan 22, 2027',
          expiryShort: _generatedExpiryShort,
          urlType: _liveInspection?.category ?? 'Web URL',
        );
    showRedirectPreviewSheet(context, link: target, state: widget.state);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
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
                    state.t('Create Short URL', 'নতুন শর্ট ইউআরএল'),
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
                      'Configure a custom alias, expiration date, and tracking options.',
                      'কাস্টম অ্যালিয়াস, মেয়াদ এবং ট্র্যাকিং অপশন সেট করুন।',
                    ),
                    style: TextStyle(
                      fontSize: 13.5,
                      color: p.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Form Card
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel(
                          state.t('Original URL', 'মূল ইউআরএল'),
                        ),
                        const SizedBox(height: 7),
                        Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: p.surface,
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
                                size: 18,
                                color: _liveInspection?.isValid == true
                                    ? _liveInspection!.color
                                    : p.textSecondary,
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _urlController,
                                  keyboardType: TextInputType.url,
                                  onChanged: (v) => setState(() {
                                    _liveInspection = v.trim().isEmpty
                                        ? null
                                        : UrlShortenerService.inspect(v);
                                  }),
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: p.textPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    hintText: 'https://example.com/long-path',
                                    hintStyle: TextStyle(color: p.textMuted),
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: _pasteUrl,
                                tooltip: 'Paste URL',
                                icon: const Icon(
                                  Icons.assignment_outlined,
                                  size: 18,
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
                            ],
                          ),
                        ],
                        const SizedBox(height: 14),
                        _FieldLabel(
                          state.t(
                            'Link title (optional)',
                            'লিংকের শিরোনাম (ঐচ্ছিক)',
                          ),
                        ),
                        const SizedBox(height: 7),
                        _StyledInput(
                          controller: _titleController,
                          hintText: 'e.g. Product Launch Deck',
                        ),
                        const SizedBox(height: 14),
                        _FieldLabel(
                          state.t('Custom alias', 'কাস্টম অ্যালিয়াস'),
                        ),
                        const SizedBox(height: 7),
                        Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(color: p.border),
                          ),
                          child: Row(
                            children: [
                              Container(
                                height: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: p.surfaceMuted,
                                  borderRadius: const BorderRadius.horizontal(
                                    left: Radius.circular(10),
                                  ),
                                  border: Border(
                                    right: BorderSide(color: p.border),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'shrt.fy/',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _aliasController,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: p.textPrimary,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    hintText: 'my-alias',
                                    hintStyle: TextStyle(color: p.textMuted),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        _FieldLabel(
                          state.t('Expiration date', 'মেয়াদের তারিখ'),
                        ),
                        const SizedBox(height: 7),
                        Container(
                          height: 46,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(color: p.border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: _selectedExpiryIndex,
                              isExpanded: true,
                              dropdownColor: p.surface,
                              icon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: p.textSecondary,
                              ),
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 13.5,
                                color: p.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedExpiryIndex = val);
                                }
                              },
                              items: List.generate(
                                _expiryOptions.length,
                                (i) => DropdownMenuItem(
                                  value: i,
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today_outlined,
                                        size: 16,
                                        color: p.textSecondary,
                                      ),
                                      const SizedBox(width: 9),
                                      Flexible(
                                        child: Text(
                                          _expiryOptions[i]['label']!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Expandable Advanced Settings
                        InkWell(
                          onTap: () =>
                              setState(() => _showAdvanced = !_showAdvanced),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Text(
                                  state.t(
                                    'Advanced settings',
                                    'অ্যাডভান্সড সেটিংস',
                                  ),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: p.textPrimary,
                                  ),
                                ),
                                const Spacer(),
                                Icon(
                                  _showAdvanced
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  color: p.textPrimary,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_showAdvanced) ...[
                          const Divider(height: 12),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: Text(
                              'Real live short URL (TinyURL / is.gd)',
                              style: TextStyle(
                                fontSize: 13,
                                color: p.textPrimary,
                              ),
                            ),
                            value: _useLiveApi,
                            activeTrackColor: AppColors.primary,
                            onChanged: (v) => setState(() => _useLiveApi = v),
                          ),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: Text(
                              'UTM campaign tracking',
                              style: TextStyle(
                                fontSize: 13,
                                color: p.textPrimary,
                              ),
                            ),
                            value: _trackUtm,
                            activeTrackColor: AppColors.primary,
                            onChanged: (v) => setState(() => _trackUtm = v),
                          ),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: Text(
                              'Password protection',
                              style: TextStyle(
                                fontSize: 13,
                                color: p.textPrimary,
                              ),
                            ),
                            value: _passwordProtect,
                            activeTrackColor: AppColors.primary,
                            onChanged: (v) =>
                                setState(() => _passwordProtect = v),
                          ),
                        ],
                        const SizedBox(height: 10),
                        PrimaryButton(
                          icon: _isGenerating
                              ? Icons.hourglass_top_rounded
                              : Icons.bolt_rounded,
                          label: _isGenerating
                              ? state.t('Generating...', 'তৈরি হচ্ছে...')
                              : state.t(
                                  'Generate Short URL',
                                  'শর্ট ইউআরএল তৈরি করুন',
                                ),
                          height: 46,
                          borderRadius: 11,
                          onPressed: _generate,
                        ),
                      ],
                    ),
                  ),
                  if (_processSteps.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    ShortenProcessCard(
                      steps: _processSteps,
                      isRunning: _isGenerating,
                      urlType: _createdLink?.urlType ??
                          _liveInspection?.category,
                      liveShortUrl: _createdLink?.liveShortUrl,
                      brandedShortUrl: _createdLink?.shortUrl,
                      onClose: () => setState(() => _processSteps = const []),
                    ),
                  ],
                  const SizedBox(height: 14),
                  // Result Card ("Short URL Ready")
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    borderColor: p.successBorder,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 19,
                              color: Color(0xFF16A34A),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              state.t(
                                'Short URL Ready',
                                'শর্ট ইউআরএল প্রস্তুত',
                              ),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: p.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            const StatusBadge(isActive: true),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: p.surfaceMuted,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(color: p.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _generatedShortUrl.replaceFirst(
                                    RegExp(r'^https?://'),
                                    '',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _generatedExpiryShort,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 42,
                                child: ElevatedButton.icon(
                                  onPressed: () => copyTextWithToast(
                                    context,
                                    _generatedShortUrl.startsWith('http')
                                        ? _generatedShortUrl
                                        : 'https://$_generatedShortUrl',
                                  ),
                                  icon: const Icon(Icons.copy_rounded, size: 16),
                                  label: Text(state.t('Copy', 'কপি')),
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
                              child: _SecondaryActionBtn(
                                icon: Icons.share_outlined,
                                label: state.t('Share', 'শেয়ার'),
                                onTap: () => showShortifyToast(
                                  context,
                                  'Share sheet opened for $_generatedShortUrl',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _SecondaryActionBtn(
                                icon: Icons.qr_code_2_rounded,
                                label: state.t('Generate QR', 'কিউআর তৈরি'),
                                onTap: () => showQrStudioSheet(
                                  context,
                                  _generatedShortUrl,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _SecondaryActionBtn(
                                icon: Icons.open_in_new_rounded,
                                label: state.t('Open Link', 'লিংক খুলুন'),
                                onTap: _openPreview,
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
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Text(
      text,
      style: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: p.textSecondary,
      ),
    );
  }
}

class _StyledInput extends StatelessWidget {
  const _StyledInput({
    required this.controller,
    required this.hintText,
  });

  final TextEditingController controller;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: p.border),
      ),
      child: TextField(
        controller: controller,
        style: TextStyle(
          fontSize: 13.5,
          color: p.textPrimary,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          hintText: hintText,
          hintStyle: TextStyle(color: p.textMuted),
        ),
      ),
    );
  }
}

class _SecondaryActionBtn extends StatelessWidget {
  const _SecondaryActionBtn({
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
    return SizedBox(
      height: 40,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 16),
        label: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
        style: OutlinedButton.styleFrom(
          foregroundColor: p.textPrimary,
          backgroundColor: p.surface,
          side: BorderSide(color: p.border),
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
    );
  }
}
