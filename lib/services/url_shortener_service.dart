import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'http_text_client.dart';

enum ShortenStepStatus { pending, running, done, warning, error }

class ShortenStep {
  const ShortenStep({
    required this.index,
    required this.title,
    required this.status,
    required this.detail,
    this.badge,
  });

  final int index;
  final String title;
  final ShortenStepStatus status;
  final String detail;
  final String? badge;

  ShortenStep copyWith({
    ShortenStepStatus? status,
    String? detail,
    String? badge,
  }) {
    return ShortenStep(
      index: index,
      title: title,
      status: status ?? this.status,
      detail: detail ?? this.detail,
      badge: badge ?? this.badge,
    );
  }

  Map<String, dynamic> toMap() => {
        'index': index,
        'title': title,
        'status': status.name,
        'detail': detail,
        if (badge != null) 'badge': badge,
      };

  factory ShortenStep.fromMap(Map<String, dynamic> map) {
    final statusName = map['status'] as String? ?? 'done';
    final status = ShortenStepStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => ShortenStepStatus.done,
    );
    return ShortenStep(
      index: (map['index'] as num?)?.toInt() ?? 0,
      title: map['title'] as String? ?? '',
      status: status,
      detail: map['detail'] as String? ?? '',
      badge: map['badge'] as String?,
    );
  }
}

class UrlInspection {
  const UrlInspection({
    required this.rawInput,
    required this.extractedUrl,
    required this.normalizedUrl,
    required this.uri,
    required this.category,
    required this.icon,
    required this.color,
    required this.isLocalOrPrivate,
    required this.isCustomScheme,
    required this.isValid,
    this.bracketNote,
    this.extractedTitle,
    this.errorMessage,
  });

  final String rawInput;
  final String extractedUrl;
  final String normalizedUrl;
  final Uri? uri;
  final String category;
  final IconData icon;
  final Color color;
  final bool isLocalOrPrivate;
  final bool isCustomScheme;
  final bool isValid;
  final String? bracketNote;
  final String? extractedTitle;
  final String? errorMessage;

  bool get supportsPublicShortener =>
      isValid &&
      !isLocalOrPrivate &&
      !isCustomScheme &&
      uri != null &&
      (uri!.scheme == 'http' || uri!.scheme == 'https');

  String get schemeLabel =>
      uri?.scheme.isNotEmpty == true ? uri!.scheme.toUpperCase() : 'UNKNOWN';

  String get hostLabel {
    if (uri == null) return '';
    if (uri!.host.isNotEmpty) {
      return uri!.hasPort ? '${uri!.host}:${uri!.port}' : uri!.host;
    }
    return uri!.path;
  }
}

class ShortenProcessResult {
  const ShortenProcessResult({
    required this.success,
    required this.inspection,
    required this.steps,
    this.slug,
    this.liveShortUrl,
    this.providerName,
    this.isVerified = false,
    this.errorMessage,
  });

  final bool success;
  final UrlInspection inspection;
  final List<ShortenStep> steps;
  final String? slug;
  final String? liveShortUrl;
  final String? providerName;
  final bool isVerified;
  final String? errorMessage;

  String get brandedShortUrl => slug != null ? 'shrt.fy/$slug' : '';
  bool get isLive => liveShortUrl != null && liveShortUrl!.isNotEmpty;
}

class _BracketExtraction {
  const _BracketExtraction({
    required this.url,
    this.note,
    this.title,
  });

  final String url;
  final String? note;
  final String? title;
}

class UrlShortenerService {
  UrlShortenerService._();

  // Matches Markdown links like [Title](https://example.com) or [Title](example.com/path)
  static final RegExp _markdownLinkRegex = RegExp(
    r'\[([^\[\]]+)\]\(([^()]+(?:\([^()]*\)[^()]*)*)\)',
  );

  // Matches full URLs with scheme while stopping cleanly before closing wrapper brackets
  // only when they are unbalanced (handled in _trimUnbalancedTrailing).
  static final RegExp _urlInTextRegex = RegExp(
    r'((?:https?|ftp)://[^\s<>"`]+)',
    caseSensitive: false,
  );

  static final RegExp _bareDomainRegex = RegExp(
    r'^(localhost|(?:\d{1,3}\.){3}\d{1,3}|[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+)(:\d{1,5})?([/?#].*)?$',
    caseSensitive: false,
  );

  static final RegExp _customSchemeRegex = RegExp(
    r'^([a-zA-Z][a-zA-Z0-9+.-]*):(.+)$',
  );

  static final RegExp _ipv4Regex =
      RegExp(r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$');

  static const Map<String, String> _bracketPairs = {
    '[': ']',
    '(': ')',
    '{': '}',
    '<': '>',
    '"': '"',
    "'": "'",
    '“': '”',
    '‘': '’',
    '«': '»',
    '【': '】',
    '「': '」',
    '『': '』',
    '《': '》',
  };

  /// Quickly inspects any pasted text/URL (including bracketed/wrapped URLs)
  /// without network calls.
  static UrlInspection inspect(String rawInput) {
    final original = rawInput.trim();
    if (original.isEmpty) {
      return const UrlInspection(
        rawInput: '',
        extractedUrl: '',
        normalizedUrl: '',
        uri: null,
        category: 'Empty',
        icon: Icons.link_off_rounded,
        color: Color(0xFF94A3B8),
        isLocalOrPrivate: false,
        isCustomScheme: false,
        isValid: false,
        errorMessage: 'Please paste a URL first.',
      );
    }

    final extracted = _extractWithBrackets(original);
    final candidate = extracted.url;
    final noteParts = <String>[
      if (extracted.note != null) extracted.note!,
    ];

    // Handle special schemes like mailto:, tel:, whatsapp:, tg:, upi:, etc.
    // Skip bare host:port URLs (e.g. localhost:8000/api) so they are normalized as HTTP URLs.
    final schemeMatch = _customSchemeRegex.firstMatch(candidate);
    if (schemeMatch != null && !_looksLikeBareDomain(candidate)) {
      final scheme = schemeMatch.group(1)!.toLowerCase();
      if (scheme != 'http' && scheme != 'https' && scheme != 'ftp') {
        final uri = Uri.tryParse(candidate);
        final cat = _classifyCustomScheme(scheme);
        return UrlInspection(
          rawInput: rawInput,
          extractedUrl: candidate,
          normalizedUrl: candidate,
          uri: uri,
          category: cat.name,
          icon: cat.icon,
          color: cat.color,
          isLocalOrPrivate: false,
          isCustomScheme: true,
          isValid: uri != null && schemeMatch.group(2)!.trim().isNotEmpty,
          bracketNote: noteParts.isEmpty ? null : noteParts.join(' • '),
          extractedTitle: extracted.title,
          errorMessage: uri == null ? 'Could not parse $scheme: link.' : null,
        );
      }
    }

    // Add scheme automatically if missing (e.g. "[youtube.com/watch?v=...]", "(www.google.com)", "localhost:8000").
    String normalized = candidate;
    if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(normalized)) {
      if (_looksLikeBareDomain(normalized)) {
        final isLocal = _isLocalHostText(normalized);
        normalized = isLocal ? 'http://$normalized' : 'https://$normalized';
      } else {
        return UrlInspection(
          rawInput: rawInput,
          extractedUrl: candidate,
          normalizedUrl: '',
          uri: null,
          category: 'Invalid URL',
          icon: Icons.error_outline_rounded,
          color: const Color(0xFFDC2626),
          isLocalOrPrivate: false,
          isCustomScheme: false,
          isValid: false,
          bracketNote: noteParts.isEmpty ? null : noteParts.join(' • '),
          errorMessage:
              'Enter a valid URL (e.g. https://example.com, [youtube.com/...], (www.site.com), or localhost:8000).',
        );
      }
    }

    // Preserve inner query/path brackets cleanly by percent-encoding raw `[` and `]`
    // (required by RFC 3986 and public URL shorteners like TinyURL / is.gd / clck.ru).
    if (normalized.contains('[') || normalized.contains(']')) {
      normalized = normalized.replaceAll('[', '%5B').replaceAll(']', '%5D');
      noteParts.add('Inner [ ] encoded safely');
    }

    // Encode spaces or Unicode characters cleanly.
    Uri? uri = Uri.tryParse(normalized);
    if (uri == null || uri.host.isEmpty) {
      final encoded = Uri.encodeFull(normalized)
          .replaceAll('[', '%5B')
          .replaceAll(']', '%5D');
      uri = Uri.tryParse(encoded);
      if (uri != null) {
        normalized = encoded;
      }
    }

    if (uri == null || uri.host.isEmpty || !_hasValidHost(uri.host)) {
      return UrlInspection(
        rawInput: rawInput,
        extractedUrl: candidate,
        normalizedUrl: normalized,
        uri: uri,
        category: 'Invalid URL',
        icon: Icons.error_outline_rounded,
        color: const Color(0xFFDC2626),
        isLocalOrPrivate: false,
        isCustomScheme: false,
        isValid: false,
        bracketNote: noteParts.isEmpty ? null : noteParts.join(' • '),
        errorMessage:
            'The URL host appears invalid. Check spelling and try again.',
      );
    }

    final isLocal = _isPrivateOrLocalHost(uri.host);
    final cat = _classifyUri(uri, isLocal);

    return UrlInspection(
      rawInput: rawInput,
      extractedUrl: candidate,
      normalizedUrl: uri.toString(),
      uri: uri,
      category: cat.name,
      icon: cat.icon,
      color: cat.color,
      isLocalOrPrivate: isLocal,
      isCustomScheme: false,
      isValid: true,
      bracketNote: noteParts.isEmpty ? null : noteParts.join(' • '),
      extractedTitle: extracted.title,
    );
  }

  /// Smart bracket-aware extraction supporting:
  /// - Markdown: `[Title](https://example.com)`
  /// - Wrapper pairs: `[url]`, `(url)`, `{url}`, `<url>`, `"url"`, `'url'`, `«url»`, `【url】`, `「url」`, `《url》`
  /// - Nested wrappers: `([https://example.com])`
  /// - Preserving balanced inner brackets: `https://en.wikipedia.org/wiki/Foo_(bar)`
  static _BracketExtraction _extractWithBrackets(String input) {
    final trimmed = input.trim();

    // 1. Check Markdown link syntax first: [Title](url)
    final mdMatch = _markdownLinkRegex.firstMatch(trimmed);
    if (mdMatch != null) {
      final title = mdMatch.group(1)!.trim();
      final innerUrl = _unwrapOuterBrackets(mdMatch.group(2)!.trim()).url;
      if (_urlInTextRegex.hasMatch(innerUrl) ||
          _looksLikeBareDomain(innerUrl) ||
          _customSchemeRegex.hasMatch(innerUrl)) {
        return _BracketExtraction(
          url: _trimUnbalancedTrailing(innerUrl),
          note: 'Extracted from Markdown [Title](url)',
          title: title.isEmpty ? null : title,
        );
      }
    }

    // 2. Unwrap outer matching/nested brackets directly around the full string.
    final unwrapped = _unwrapOuterBrackets(trimmed);
    String candidate = unwrapped.url;
    final notes = <String>[
      if (unwrapped.note != null) unwrapped.note!,
    ];

    // 3. If still contains whitespace (e.g. pasted message like "Link: [https://foo.com/bar]"),
    //    extract the URL token and unwrap any brackets hugging it.
    final urlMatch = _urlInTextRegex.firstMatch(candidate);
    if (urlMatch != null) {
      final matched = urlMatch.group(1)!;
      final cleaned = _unwrapOuterBrackets(_trimUnbalancedTrailing(matched));
      if (cleaned.note != null && !notes.contains(cleaned.note)) {
        notes.add(cleaned.note!);
      }
      candidate = _trimUnbalancedTrailing(cleaned.url);
    } else if (candidate.contains(RegExp(r'\s'))) {
      final parts = candidate.split(RegExp(r'\s+'));
      for (final rawPart in parts) {
        final partUnwrapped = _unwrapOuterBrackets(_trimUnbalancedTrailing(rawPart));
        if (_looksLikeBareDomain(partUnwrapped.url)) {
          candidate = partUnwrapped.url;
          if (partUnwrapped.note != null && !notes.contains(partUnwrapped.note)) {
            notes.add(partUnwrapped.note!);
          }
          break;
        }
      }
    } else {
      candidate = _trimUnbalancedTrailing(candidate);
    }

    // Final safety pass in case extracting left outer brackets behind (e.g. "Check ([site.com])").
    final finalUnwrap = _unwrapOuterBrackets(candidate);
    if (finalUnwrap.note != null && !notes.contains(finalUnwrap.note)) {
      notes.add(finalUnwrap.note!);
    }

    return _BracketExtraction(
      url: finalUnwrap.url,
      note: notes.isEmpty ? null : notes.join(' • '),
    );
  }

  /// Iteratively peels outer matching bracket/quote pairs without breaking
  /// balanced inner brackets like `https://en.wikipedia.org/wiki/Foo_(bar)`.
  static _BracketExtraction _unwrapOuterBrackets(String input) {
    var s = input.trim();
    final peeled = <String>[];

    while (s.length >= 2) {
      final first = s[0];
      final expectedClose = _bracketPairs[first];
      if (expectedClose != null && s[s.length - 1] == expectedClose) {
        final inner = s.substring(1, s.length - 1).trim();
        // Verify this outer pair actually wraps the entire string (not e.g. "(a)+(b)").
        if (first == expectedClose || _isOuterPairBalanced(inner, first, expectedClose)) {
          peeled.add('$first$expectedClose');
          s = inner;
          continue;
        }
      }
      break;
    }

    // Strip any dangling single opening bracket at the very start (e.g. "[https://example.com").
    if (s.length > 1 && _bracketPairs.containsKey(s[0])) {
      final opener = s[0];
      final closer = _bracketPairs[opener]!;
      if (!s.contains(closer)) {
        peeled.add(opener);
        s = s.substring(1).trim();
      }
    }

    return _BracketExtraction(
      url: s,
      note: peeled.isEmpty ? null : 'Unwrapped ${peeled.join(' ')} brackets',
    );
  }

  static bool _isOuterPairBalanced(String inner, String open, String close) {
    int depth = 0;
    for (int i = 0; i < inner.length; i++) {
      final ch = inner[i];
      if (ch == open) {
        depth++;
      } else if (ch == close) {
        depth--;
        if (depth < 0) return false;
      }
    }
    return depth == 0;
  }

  /// Strips trailing sentence punctuation and ONLY unbalanced closing brackets,
  /// preserving valid URLs like `https://en.wikipedia.org/wiki/Flutter_(software)`.
  static String _trimUnbalancedTrailing(String input) {
    var s = input.trim();
    const closeToOpen = {
      ')': '(',
      ']': '[',
      '}': '{',
      '>': '<',
      '”': '“',
      '’': '‘',
      '»': '«',
      '】': '【',
      '」': '「',
      '』': '『',
      '》': '《',
    };

    while (s.isNotEmpty) {
      final last = s[s.length - 1];
      if ('.,;!?'.contains(last)) {
        s = s.substring(0, s.length - 1);
        continue;
      }
      if (last == '"' || last == "'") {
        s = s.substring(0, s.length - 1);
        continue;
      }
      final opener = closeToOpen[last];
      if (opener != null) {
        final opens = opener.allMatches(s).length;
        final closes = last.allMatches(s).length;
        if (closes > opens) {
          s = s.substring(0, s.length - 1);
          continue;
        }
      }
      break;
    }
    return s.trim();
  }

  /// Runs the full 5-step URL shortening pipeline and notifies [onProgress]
  /// after every step transition so the UI displays progress type by type.
  static Future<ShortenProcessResult> shorten({
    required String rawInput,
    String? customAlias,
    bool useLiveApi = true,
    bool verifyLiveRedirect = true,
    required void Function(List<ShortenStep> steps) onProgress,
    Duration stepDelay = const Duration(milliseconds: 220),
  }) async {
    final steps = <ShortenStep>[
      const ShortenStep(
        index: 1,
        title: 'Extract & Unwrap Brackets',
        status: ShortenStepStatus.pending,
        detail: 'Waiting for pasted input...',
      ),
      const ShortenStep(
        index: 2,
        title: 'Detect URL Type',
        status: ShortenStepStatus.pending,
        detail: 'Identify domain, protocol & link category',
      ),
      const ShortenStep(
        index: 3,
        title: 'Validate & Normalize',
        status: ShortenStepStatus.pending,
        detail: 'Check syntax, scheme, path & query parameters',
      ),
      const ShortenStep(
        index: 4,
        title: 'Generate Working Short URL',
        status: ShortenStepStatus.pending,
        detail: 'Try TinyURL → is.gd → v.gd → clck.ru',
      ),
      const ShortenStep(
        index: 5,
        title: 'Verify Redirect & Save',
        status: ShortenStepStatus.pending,
        detail: 'Check real HTTP redirect and save link',
      ),
    ];

    void emit() => onProgress(List<ShortenStep>.unmodifiable(steps));

    // Step 1: Extract & Unwrap Brackets
    steps[0] = steps[0].copyWith(
      status: ShortenStepStatus.running,
      detail: 'Cleaning whitespace & unwrapping brackets...',
    );
    emit();
    await Future<void>.delayed(stepDelay);

    final inspection = inspect(rawInput);
    if (rawInput.trim().isEmpty) {
      steps[0] = steps[0].copyWith(
        status: ShortenStepStatus.error,
        detail: 'No URL detected. Paste or type a link first.',
      );
      emit();
      return ShortenProcessResult(
        success: false,
        inspection: inspection,
        steps: List<ShortenStep>.unmodifiable(steps),
        errorMessage: 'Please paste a URL first.',
      );
    }

    final step1Detail = inspection.bracketNote != null
        ? '${inspection.bracketNote}\n${inspection.extractedUrl}'
        : (inspection.extractedUrl != rawInput.trim()
            ? 'Extracted: ${inspection.extractedUrl}'
            : 'Cleaned input: ${inspection.extractedUrl}');

    steps[0] = steps[0].copyWith(
      status: ShortenStepStatus.done,
      detail: step1Detail,
      badge: inspection.bracketNote != null ? 'Unwrapped' : 'Parsed',
    );
    emit();

    // Step 2: Detect URL Type
    steps[1] = steps[1].copyWith(
      status: ShortenStepStatus.running,
      detail: 'Analyzing URL type and protocol...',
    );
    emit();
    await Future<void>.delayed(stepDelay);

    if (!inspection.isValid) {
      steps[1] = steps[1].copyWith(
        status: ShortenStepStatus.error,
        detail: inspection.errorMessage ?? 'Unrecognized URL format.',
        badge: inspection.category,
      );
      emit();
      return ShortenProcessResult(
        success: false,
        inspection: inspection,
        steps: List<ShortenStep>.unmodifiable(steps),
        errorMessage: inspection.errorMessage,
      );
    }

    steps[1] = steps[1].copyWith(
      status: ShortenStepStatus.done,
      detail:
          '${inspection.category} • ${inspection.schemeLabel}${inspection.hostLabel.isNotEmpty ? ' • ${inspection.hostLabel}' : ''}',
      badge: inspection.category,
    );
    emit();

    // Step 3: Validate & Normalize
    steps[2] = steps[2].copyWith(
      status: ShortenStepStatus.running,
      detail: 'Checking URI structure and encoding special characters...',
    );
    emit();
    await Future<void>.delayed(stepDelay);

    final queryCount = inspection.uri?.queryParameters.length ?? 0;
    final hasFrag = inspection.uri?.hasFragment ?? false;
    final parts = <String>[
      if (inspection.extractedUrl != inspection.normalizedUrl)
        'Normalized cleanly'
      else
        'Valid format',
      if (queryCount > 0) '$queryCount query param${queryCount == 1 ? '' : 's'}',
      if (hasFrag) 'fragment kept',
    ];
    steps[2] = steps[2].copyWith(
      status: ShortenStepStatus.done,
      detail: '${parts.join(' • ')}\n${inspection.normalizedUrl}',
      badge: 'Valid',
    );
    emit();

    // Step 4: Generate Working Short URL via 4-provider fallback chain
    final slug = _sanitizeAlias(customAlias) ?? _generateSlug();
    steps[3] = steps[3].copyWith(
      status: ShortenStepStatus.running,
      detail: useLiveApi && inspection.supportsPublicShortener
          ? (kIsWeb
              ? 'Contacting live CORS shortener (clck.ru)...'
              : 'Contacting TinyURL → is.gd → v.gd → clck.ru...')
          : 'Generating short alias shrt.fy/$slug...',
    );
    emit();

    String? liveUrl;
    String? provider;
    String? triedNote;

    if (useLiveApi && inspection.supportsPublicShortener) {
      final live = await _tryCreateLiveShortUrl(inspection.normalizedUrl);
      liveUrl = live.$1;
      provider = live.$2;
      triedNote = live.$3;
    } else {
      await Future<void>.delayed(stepDelay);
    }

    if (liveUrl != null) {
      steps[3] = steps[3].copyWith(
        status: ShortenStepStatus.done,
        detail: 'Working URL: $liveUrl ($provider)\nAlias: shrt.fy/$slug',
        badge: provider ?? 'Live',
      );
    } else if (!inspection.supportsPublicShortener) {
      final reason = inspection.isLocalOrPrivate
          ? 'Local/private URL cannot use public redirect APIs'
          : 'Special link scheme kept as local alias';
      steps[3] = steps[3].copyWith(
        status: ShortenStepStatus.warning,
        detail: '$reason\nAlias: shrt.fy/$slug',
        badge: 'Local',
      );
    } else if (!useLiveApi) {
      steps[3] = steps[3].copyWith(
        status: ShortenStepStatus.done,
        detail: 'Generated alias: shrt.fy/$slug (offline mode)',
        badge: 'Alias',
      );
    } else if (kIsWeb) {
      steps[3] = steps[3].copyWith(
        status: ShortenStepStatus.warning,
        detail:
            'Live web API unreachable ($triedNote) — saved locally as shrt.fy/$slug',
        badge: 'Local Only',
      );
    } else {
      steps[3] = steps[3].copyWith(
        status: ShortenStepStatus.warning,
        detail:
            'All live providers failed (${triedNote ?? 'network offline'}) — saved as local alias shrt.fy/$slug',
        badge: 'Offline',
      );
    }
    emit();

    // Step 5: Verify Real HTTP Redirect & Save
    steps[4] = steps[4].copyWith(
      status: ShortenStepStatus.running,
      detail: liveUrl != null && verifyLiveRedirect
          ? 'Verifying live redirect for $liveUrl...'
          : 'Saving link and preparing QR code...',
    );
    emit();

    bool verified = false;
    if (liveUrl != null && verifyLiveRedirect) {
      final shortUri = Uri.tryParse(liveUrl);
      if (shortUri != null) {
        final check = await verifyRedirectTarget(shortUri);
        verified = check.isWorking;
        if (verified) {
          final codeText = check.statusCode != null ? 'HTTP ${check.statusCode}' : 'OK';
          steps[4] = steps[4].copyWith(
            status: ShortenStepStatus.done,
            detail:
                'Verified working redirect ($codeText)!\nTap Copy or Open Link to use $liveUrl',
            badge: 'Verified',
          );
        } else {
          steps[4] = steps[4].copyWith(
            status: ShortenStepStatus.warning,
            detail:
                'Short URL created ($liveUrl), redirect check skipped/slow. Saved to My Links.',
            badge: 'Saved',
          );
        }
      }
    } else {
      await Future<void>.delayed(
        Duration(milliseconds: stepDelay.inMilliseconds ~/ 2 + 60),
      );
      steps[4] = steps[4].copyWith(
        status: liveUrl != null
            ? ShortenStepStatus.done
            : ShortenStepStatus.warning,
        detail: liveUrl != null
            ? 'Ready! Copy, share, scan QR, or open $liveUrl'
            : 'Saved locally as shrt.fy/$slug (only opens inside Shortify unless internet API succeeds)',
        badge: liveUrl != null ? 'Ready' : 'Local Only',
      );
    }
    emit();

    return ShortenProcessResult(
      success: true,
      inspection: inspection,
      steps: List<ShortenStep>.unmodifiable(steps),
      slug: slug,
      liveShortUrl: liveUrl,
      providerName: provider,
      isVerified: verified,
    );
  }

  /// Tries multiple real public URL shorteners in order until one returns a valid URL.
  /// On Flutter Web, tries CORS-enabled `clck.ru` first so browser builds get real
  /// working short URLs too.
  static Future<(String?, String?, String)> _tryCreateLiveShortUrl(
    String longUrl,
  ) async {
    final encoded = Uri.encodeQueryComponent(longUrl);
    final providers = kIsWeb
        ? <(String, String)>[
            ('clck.ru', 'https://clck.ru/--?url=$encoded'),
          ]
        : <(String, String)>[
            ('TinyURL', 'https://tinyurl.com/api-create.php?url=$encoded'),
            ('is.gd', 'https://is.gd/create.php?format=simple&url=$encoded'),
            ('v.gd', 'https://v.gd/create.php?format=simple&url=$encoded'),
            ('clck.ru', 'https://clck.ru/--?url=$encoded'),
          ];

    final attempted = <String>[];
    for (final (name, endpoint) in providers) {
      attempted.add(name);
      final resp = await fetchPlainText(Uri.parse(endpoint));
      if (resp != null && _looksLikeValidShortUrlResponse(resp)) {
        return (resp.trim(), name, attempted.join(' → '));
      }
    }
    return (null, null, 'tried ${attempted.join(', ')}');
  }

  static bool _looksLikeValidShortUrlResponse(String body) {
    final trimmed = body.trim();
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      return false;
    }
    if (trimmed.contains('\n') || trimmed.contains(' ')) return false;
    if (trimmed.toLowerCase().contains('error')) return false;
    final uri = Uri.tryParse(trimmed);
    return uri != null && uri.host.contains('.') && uri.path.length > 1;
  }

  static String? _sanitizeAlias(String? alias) {
    if (alias == null) return null;
    final clean = alias
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9-_]+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    return clean.isEmpty ? null : clean;
  }

  static String _generateSlug() {
    const chars = 'abcdefghjkmnpqrstuvwxyz23456789';
    final rand = Random();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  static bool _looksLikeBareDomain(String input) {
    if (input.isEmpty || input.contains(' ')) return false;
    return _bareDomainRegex.hasMatch(input);
  }

  static bool _isLocalHostText(String input) {
    final lower = input.toLowerCase();
    return lower.startsWith('localhost') ||
        lower.startsWith('127.0.0.1') ||
        lower.startsWith('10.') ||
        lower.startsWith('192.168.');
  }

  static bool _hasValidHost(String host) {
    final lower = host.toLowerCase();
    if (lower == 'localhost') return true;
    final ipMatch = _ipv4Regex.firstMatch(lower);
    if (ipMatch != null) {
      for (int i = 1; i <= 4; i++) {
        final octet = int.tryParse(ipMatch.group(i)!) ?? 999;
        if (octet > 255) return false;
      }
      return true;
    }
    if (!lower.contains('.')) return false;
    final parts = lower.split('.');
    return parts.length >= 2 && parts.last.length >= 2;
  }

  static bool _isPrivateOrLocalHost(String host) {
    final lower = host.toLowerCase();
    if (lower == 'localhost' || lower.endsWith('.local')) return true;
    final ipMatch = _ipv4Regex.firstMatch(lower);
    if (ipMatch != null) {
      final a = int.parse(ipMatch.group(1)!);
      final b = int.parse(ipMatch.group(2)!);
      if (a == 127 || a == 10 || a == 0) return true;
      if (a == 192 && b == 168) return true;
      if (a == 172 && b >= 16 && b <= 31) return true;
    }
    return false;
  }

  static _CategoryMeta _classifyCustomScheme(String scheme) {
    return switch (scheme) {
      'mailto' => const _CategoryMeta(
          'Email Link',
          Icons.email_outlined,
          Color(0xFF0EA5E9),
        ),
      'tel' || 'sms' => const _CategoryMeta(
          'Phone / SMS',
          Icons.phone_outlined,
          Color(0xFF16A34A),
        ),
      'whatsapp' || 'tg' => const _CategoryMeta(
          'Messaging Link',
          Icons.chat_bubble_outline_rounded,
          Color(0xFF22C55E),
        ),
      'upi' => const _CategoryMeta(
          'Payment Link',
          Icons.payments_outlined,
          Color(0xFFF59E0B),
        ),
      _ => const _CategoryMeta(
          'App Deep Link',
          Icons.open_in_new_rounded,
          Color(0xFF6366F1),
        ),
    };
  }

  static _CategoryMeta _classifyUri(Uri uri, bool isLocal) {
    final host = uri.host.toLowerCase();
    if (isLocal) {
      return const _CategoryMeta(
        'Local / Dev URL',
        Icons.terminal_rounded,
        Color(0xFFF59E0B),
      );
    }
    if (host.contains('youtube.com') ||
        host.contains('youtu.be') ||
        host.contains('vimeo.com') ||
        host.contains('tiktok.com')) {
      return const _CategoryMeta(
        'YouTube / Video',
        Icons.play_circle_outline_rounded,
        Color(0xFFEF4444),
      );
    }
    if (host.contains('facebook.com') ||
        host.contains('fb.watch') ||
        host.contains('instagram.com') ||
        host.contains('twitter.com') ||
        host == 'x.com' ||
        host.endsWith('.x.com') ||
        host.contains('linkedin.com') ||
        host.contains('threads.net') ||
        host.contains('reddit.com')) {
      return const _CategoryMeta(
        'Social Media',
        Icons.share_rounded,
        Color(0xFF8B5CF6),
      );
    }
    if (host.contains('github.com') ||
        host.contains('gitlab.com') ||
        host.contains('pub.dev') ||
        host.contains('flutter.dev') ||
        host.contains('stackoverflow.com') ||
        host.contains('dart.dev')) {
      return const _CategoryMeta(
        'GitHub / Dev',
        Icons.code_rounded,
        Color(0xFF0F172A),
      );
    }
    if (host.contains('docs.google.com') ||
        host.contains('drive.google.com') ||
        host.contains('notion.so') ||
        host.contains('figma.com') ||
        host.contains('dropbox.com') ||
        host.startsWith('docs.')) {
      return const _CategoryMeta(
        'Docs / Drive',
        Icons.description_outlined,
        Color(0xFF0284C7),
      );
    }
    if (host.contains('maps.google') ||
        host.contains('maps.app.goo.gl') ||
        host.contains('openstreetmap.org') ||
        (host.contains('google.') && uri.path.startsWith('/maps'))) {
      return const _CategoryMeta(
        'Maps / Location',
        Icons.location_on_outlined,
        Color(0xFF16A34A),
      );
    }
    if (host.contains('amazon.') ||
        host.contains('daraz.') ||
        host.contains('ebay.') ||
        host.contains('shopify.') ||
        host.contains('aliexpress.') ||
        host.contains('store.')) {
      return const _CategoryMeta(
        'Shopping',
        Icons.shopping_bag_outlined,
        Color(0xFFEA580C),
      );
    }
    if (_ipv4Regex.hasMatch(host)) {
      return const _CategoryMeta(
        'IP Address URL',
        Icons.dns_outlined,
        Color(0xFF0891B2),
      );
    }
    if (uri.path.toLowerCase().endsWith('.pdf') ||
        uri.path.toLowerCase().endsWith('.zip') ||
        uri.path.toLowerCase().endsWith('.apk')) {
      return const _CategoryMeta(
        'File / Download',
        Icons.download_for_offline_outlined,
        Color(0xFF4F46E5),
      );
    }
    return const _CategoryMeta(
      'Web URL',
      Icons.public_rounded,
      Color(0xFF1B5FF0),
    );
  }
}

class _CategoryMeta {
  const _CategoryMeta(this.name, this.icon, this.color);
  final String name;
  final IconData icon;
  final Color color;
}
