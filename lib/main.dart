import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/nothing_colors.dart';
import 'core/theme/nothing_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure system bars for pure AMOLED black immersion
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: NothingColors.black,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  runApp(
    const ProviderScope(
      child: NothingDialerApp(),
    ),
  );
}

class NothingDialerApp extends StatelessWidget {
  const NothingDialerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Nothing Dialer',
      debugShowCheckedModeBanner: false,
      theme: NothingTheme.darkTheme,
      darkTheme: NothingTheme.darkTheme,
      themeMode: ThemeMode.dark,
      routerConfig: appRouter,
    );
  }
}
