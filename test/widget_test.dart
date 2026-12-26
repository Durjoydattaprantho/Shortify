import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_shortener/main.dart';
import 'package:url_shortener/models/short_link.dart';
import 'package:url_shortener/services/url_shortener_service.dart';
import 'package:url_shortener/state/app_state.dart';
import 'package:url_shortener/widgets/common_widgets.dart';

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
    });

    test('detects localhost and private IP as Local / Dev URL', () {
      final local = UrlShortenerService.inspect('localhost:8000/api/shorten');
      expect(local.isValid, isTrue);
      expect(local.isLocalOrPrivate, isTrue);
      expect(local.normalizedUrl, 'http://localhost:8000/api/shorten');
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
    });
  });

  group('Firebase live schema & analytics computation', () {
    test('ShortLink stores both originalUrl and shortUrl', () {
      final link = ShortLink(
        id: 'abc',
        title: 'Claude Chat',
        slug: 'claude',
        destinationUrl: 'https://claude.ai/chat/123',
        clicks: 2,
        status: LinkStatus.active,
        createdLabel: 'Dec 24',
        createdFull: 'Dec 24, 2026',
        expiresFull: 'Jan 23, 2027',
        expiryShort: '30d',
        liveShortUrl: 'https://tinyurl.com/29mw9m2r',
      );
      final map = link.toMap();
      expect(map['originalUrl'], 'https://claude.ai/chat/123');
      expect(map['shortUrl'], 'https://tinyurl.com/29mw9m2r');

      final restored = ShortLink.fromMap('abc', map);
      expect(restored.originalUrl, 'https://claude.ai/chat/123');
      expect(restored.bestShortUrl, 'https://tinyurl.com/29mw9m2r');
    });

    test('AppState starts empty with zero mock data and updates live graph', () {
      final state = AppState();
      expect(state.links, isEmpty);
      expect(state.totalLinksCount, 0);
      expect(state.activeLinksCount, 0);
      expect(state.totalClicksCount, 0);

      final emptySnap = state.analyticsFor('7 days');
      expect(emptySnap.hasData, isFalse);
      expect(emptySnap.totalClicks, '0');
      expect(emptySnap.devices, isEmpty);

      final created = state.addLink(
        destinationUrl: 'https://flutter.dev/docs',
        customAlias: 'flutter',
        liveShortUrl: 'https://tinyurl.com/flutter',
      );
      state.incrementClicks(created.id);
      expect(state.totalLinksCount, 1);
      expect(state.totalClicksCount, 1);

      final liveSnap = state.analyticsFor('7 days');
      expect(liveSnap.hasData, isTrue);
      expect(liveSnap.totalClicks, '1');
      expect(liveSnap.todayClicks, '1');
      expect(liveSnap.topLinks.first.label, 'tinyurl.com/flutter');
      state.dispose();
    });
  });

  testWidgets('QrCodePreview renders a real scannable QrImageView',
      (WidgetTester tester) async {
    expect(
      normalizeQrUrl('shortify-url-shortener.web.app/s/v73fm4'),
      'https://shortify-url-shortener.web.app/s/v73fm4',
    );
    expect(
      normalizeQrUrl('https://shortify-url-shortener.web.app/s/v73fm4'),
      'https://shortify-url-shortener.web.app/s/v73fm4',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: QrCodePreview(
            data: 'https://shortify-url-shortener.web.app/s/v73fm4',
            size: 200,
          ),
        ),
      ),
    );
    expect(find.byType(QrImageView), findsOneWidget);
  });

  testWidgets('Shortify renders clean empty state and live workflow',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShortifyApp());

    expect(find.bySemanticsLabel('Shortify'), findsOneWidget);
    expect(find.text('Long links, made short.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('Shorten Long URLs'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    // No random mock links shown on Home.
    expect(find.text('No shortened links yet'), findsOneWidget);
    expect(find.text('Product Launch Deck'), findsNothing);

    // Create a local link and verify only the shortened URL is shown on Home card.
    await tester.enterText(
      find.byType(TextField).first,
      '[localhost:8000/docs?ref=app]',
    );
    await tester.pump();
    expect(find.textContaining('Local / Dev URL'), findsOneWidget);

    await tester.tap(find.text('Shorten URL'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();

    expect(find.text('Extract & Unwrap Brackets'), findsOneWidget);
    expect(find.text('No shortened links yet'), findsNothing);

    // Navigate through bottom nav tabs.
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Create Short URL'), findsOneWidget);
    expect(find.text('Short URL Ready'), findsNothing);

    await tester.tap(find.text('Links'));
    await tester.pumpAndSettle();
    expect(find.text('My Links'), findsOneWidget);

    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('Click Activity'), findsOneWidget);
    expect(find.text('From Firebase'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Firebase Cloud Sync'), findsOneWidget);
  });
}
