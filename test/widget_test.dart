import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_shortener/main.dart';
import 'package:url_shortener/services/url_shortener_service.dart';

void main() {
  group('UrlShortenerService bracket system & URL parsing', () {
    test('unwraps square, round, curly, angle, and Unicode brackets', () {
      final sq = UrlShortenerService.inspect('[https://example.com/path]');
      expect(sq.isValid, isTrue);
      expect(sq.normalizedUrl, 'https://example.com/path');
      expect(sq.bracketNote, contains('[]'));

      final rnd = UrlShortenerService.inspect('(www.google.com/search?q=flutter)');
      expect(rnd.isValid, isTrue);
      expect(rnd.normalizedUrl, 'https://www.google.com/search?q=flutter');
      expect(rnd.bracketNote, contains('()'));

      final curly = UrlShortenerService.inspect('{youtube.com/watch?v=abc123}');
      expect(curly.isValid, isTrue);
      expect(curly.normalizedUrl, 'https://youtube.com/watch?v=abc123');
      expect(curly.category, 'YouTube / Video');

      final angle = UrlShortenerService.inspect('<https://github.com/flutter/flutter>');
      expect(angle.isValid, isTrue);
      expect(angle.normalizedUrl, 'https://github.com/flutter/flutter');

      final unicode = UrlShortenerService.inspect('【https://flutter.dev/docs】');
      expect(unicode.isValid, isTrue);
      expect(unicode.normalizedUrl, 'https://flutter.dev/docs');
    });

    test('unwraps nested brackets cleanly', () {
      final nested =
          UrlShortenerService.inspect('([https://docs.google.com/document/d/123])');
      expect(nested.isValid, isTrue);
      expect(nested.normalizedUrl, 'https://docs.google.com/document/d/123');
      expect(nested.category, 'Docs / Drive');
    });

    test('extracts Markdown [Title](url) links and preserves title', () {
      final md = UrlShortenerService.inspect(
        '[Flutter Docs](https://flutter.dev/docs/get-started)',
      );
      expect(md.isValid, isTrue);
      expect(md.normalizedUrl, 'https://flutter.dev/docs/get-started');
      expect(md.extractedTitle, 'Flutter Docs');
      expect(md.bracketNote, contains('Markdown'));
    });

    test('preserves balanced inner parentheses like Wikipedia URLs', () {
      final plain = UrlShortenerService.inspect(
        'https://en.wikipedia.org/wiki/Flutter_(software)',
      );
      expect(plain.isValid, isTrue);
      expect(
        plain.normalizedUrl,
        'https://en.wikipedia.org/wiki/Flutter_(software)',
      );

      final wrapped = UrlShortenerService.inspect(
        '(https://en.wikipedia.org/wiki/Flutter_(software))',
      );
      expect(wrapped.isValid, isTrue);
      expect(
        wrapped.normalizedUrl,
        'https://en.wikipedia.org/wiki/Flutter_(software)',
      );
    });

    test('unwraps outer brackets while encoding inner query brackets', () {
      final queryBracket = UrlShortenerService.inspect(
        '[https://example.com/search?filter[0]=active]',
      );
      expect(queryBracket.isValid, isTrue);
      expect(
        queryBracket.normalizedUrl,
        'https://example.com/search?filter%5B0%5D=active',
      );
      expect(queryBracket.bracketNote, contains('encoded'));
    });

    test('detects YouTube URL without scheme', () {
      final info = UrlShortenerService.inspect('youtube.com/watch?v=dQw4w9WgXcQ');
      expect(info.isValid, isTrue);
      expect(info.normalizedUrl, 'https://youtube.com/watch?v=dQw4w9WgXcQ');
      expect(info.category, 'YouTube / Video');
    });

    test('extracts URL pasted inside text message', () {
      final info = UrlShortenerService.inspect(
        'Check this repo: [https://github.com/flutter/flutter]!',
      );
      expect(info.isValid, isTrue);
      expect(info.normalizedUrl, 'https://github.com/flutter/flutter');
      expect(info.category, 'GitHub / Dev');
    });

    test('detects localhost and private IP as Local / Dev URL', () {
      final local = UrlShortenerService.inspect('localhost:8000/api/shorten');
      expect(local.isValid, isTrue);
      expect(local.isLocalOrPrivate, isTrue);
      expect(local.normalizedUrl, 'http://localhost:8000/api/shorten');
      expect(local.category, 'Local / Dev URL');

      final lan = UrlShortenerService.inspect('(192.168.1.10:3000/dashboard)');
      expect(lan.isValid, isTrue);
      expect(lan.isLocalOrPrivate, isTrue);
      expect(lan.supportsPublicShortener, isFalse);
    });

    test('supports custom schemes like mailto and tel', () {
      final mail = UrlShortenerService.inspect('mailto:hi@shortify.app');
      expect(mail.isValid, isTrue);
      expect(mail.isCustomScheme, isTrue);
      expect(mail.category, 'Email Link');

      final tel = UrlShortenerService.inspect('tel:+8801700000000');
      expect(tel.isValid, isTrue);
      expect(tel.category, 'Phone / SMS');
    });

    test('rejects invalid input cleanly', () {
      final bad = UrlShortenerService.inspect('hello world not a url');
      expect(bad.isValid, isFalse);
      expect(bad.category, 'Invalid URL');
    });

    test('emits 5-step shortening progress', () async {
      final snapshots = <List<ShortenStep>>[];
      final result = await UrlShortenerService.shorten(
        rawInput: '[docs.google.com/document/d/abc?tab=1#top]',
        customAlias: 'My Demo Link',
        useLiveApi: false,
        verifyLiveRedirect: false,
        stepDelay: Duration.zero,
        onProgress: snapshots.add,
      );
      expect(result.success, isTrue);
      expect(result.slug, 'my-demo-link');
      expect(result.steps.length, 5);
      expect(snapshots.length, greaterThanOrEqualTo(5));
    });
  });

  testWidgets('Shortify splash transitions to onboarding and main shell',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShortifyApp());

    expect(find.bySemanticsLabel('Shortify'), findsOneWidget);
    expect(find.text('Long links, made short.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('Shorten Long URLs'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Shorten a link'), findsOneWidget);
    expect(find.text('Recent Links'), findsOneWidget);

    // Paste a bracket-wrapped localhost URL and verify live type + bracket note + 5 steps.
    await tester.enterText(
      find.byType(TextField).first,
      '[localhost:8000/docs?ref=app]',
    );
    await tester.pump();
    expect(find.textContaining('Local / Dev URL'), findsOneWidget);
    expect(find.textContaining('Unwrapped'), findsOneWidget);

    await tester.tap(find.text('Shorten URL'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();

    expect(find.text('Extract & Unwrap Brackets'), findsOneWidget);
    expect(find.text('Detect URL Type'), findsOneWidget);
    expect(find.text('Validate & Normalize'), findsOneWidget);
    expect(find.text('Generate Working Short URL'), findsOneWidget);
    expect(find.text('Verify Redirect & Save'), findsOneWidget);

    // Navigate through bottom nav tabs.
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Create Short URL'), findsOneWidget);
    expect(find.text('Short URL Ready'), findsOneWidget);

    await tester.tap(find.text('Links'));
    await tester.pumpAndSettle();
    expect(find.text('My Links'), findsOneWidget);

    await tester.tap(find.text('Product Launch Deck'));
    await tester.pumpAndSettle();
    expect(find.text('Link Details'), findsOneWidget);
    expect(find.text('QR Code Preview'), findsOneWidget);

    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('Click Activity'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance & Language'), findsOneWidget);
  });
}
