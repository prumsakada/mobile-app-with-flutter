import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/landing_page.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
  );
  runApp(const YummyApp());
}

class YummyApp extends StatefulWidget {
  const YummyApp({super.key});

  @override
  State<YummyApp> createState() => _YummyAppState();
}

class _YummyAppState extends State<YummyApp> {
  final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'Yummy',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const LandingPage(),
      ),
    );
  }
}
