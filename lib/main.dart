import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  bool firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseReady = true;
  } catch (_) {
    // Gracefully stay in local mode if Firebase is unavailable on this platform.
  }
  runApp(ShortifyApp(enableFirebase: firebaseReady));
}

enum _AppStage { splash, onboarding, main }

class ShortifyApp extends StatefulWidget {
  const ShortifyApp({
    super.key,
    this.skipSplash = false,
    this.enableFirebase = false,
  });

  final bool skipSplash;
  final bool enableFirebase;

  @override
  State<ShortifyApp> createState() => _ShortifyAppState();
}

class _ShortifyAppState extends State<ShortifyApp> {
  final AppState _appState = AppState();
  late _AppStage _stage;

  @override
  void initState() {
    super.initState();
    _stage = widget.skipSplash ? _AppStage.main : _AppStage.splash;
    if (widget.enableFirebase) {
      unawaited(_appState.connectFirebase());
    }
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'Shortify',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _appState.themeMode,
          home: switch (_stage) {
            _AppStage.splash => SplashScreen(
                onFinished: () {
                  if (mounted) {
                    setState(() => _stage = _AppStage.onboarding);
                  }
                },
              ),
            _AppStage.onboarding => OnboardingScreen(
                onComplete: () {
                  if (mounted) {
                    setState(() => _stage = _AppStage.main);
                  }
                },
              ),
            _AppStage.main => MainShell(state: _appState),
          },
        );
      },
    );
  }
}
