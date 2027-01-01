import 'dart:io';
import 'windows_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'desktop.dart';
import 'home.dart';
import 'usage.dart';

Future<void> main(List<String> args) async {
  if (Platform.isWindows && args.isNotEmpty && args.first.startsWith('com.ub.ublearnplus:')) {
    await WindowsAuthCallback.forward(args.first);
    exit(0);
  }
  runApp(const MathsReader());
}

class MathsReader extends StatelessWidget {
  const MathsReader({super.key});
  ThemeData _theme(Brightness brightness) => ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff38bdf8), brightness: brightness),
    scaffoldBackgroundColor: brightness == Brightness.dark ? Colors.black : Colors.white,
  );
  ThemeData _desktopTheme() {
    final theme = _theme(Brightness.dark);
    return theme.copyWith(
      colorScheme: theme.colorScheme.copyWith(surface: Colors.black, surfaceContainer: Colors.black,
        surfaceContainerLow: Colors.black, surfaceContainerHigh: Colors.black, surfaceContainerHighest: Colors.black,
        surfaceContainerLowest: Colors.black, surfaceTint: Colors.transparent, primary: const Color(0xff38bdf8)),
      canvasColor: Colors.black, cardColor: Colors.black, dividerColor: const Color(0xff303030),
      textTheme: theme.textTheme.apply(fontFamily: 'Segoe UI'),
      splashFactory: NoSplash.splashFactory, hoverColor: Colors.transparent,
      appBarTheme: const AppBarTheme(backgroundColor: Colors.black, surfaceTintColor: Colors.transparent),
      dialogTheme: const DialogThemeData(backgroundColor: Colors.black, surfaceTintColor: Colors.transparent),
      popupMenuTheme: const PopupMenuThemeData(color: Colors.black, surfaceTintColor: Colors.transparent),
    );
  }
  @override
  Widget build(BuildContext context) => UseCounter(child: MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Copilot',
    theme: _theme(Brightness.light),
    darkTheme: defaultTargetPlatform == TargetPlatform.windows ? _desktopTheme() : _theme(Brightness.dark),
    themeMode: defaultTargetPlatform == TargetPlatform.windows ? ThemeMode.dark : ThemeMode.system,
    home: defaultTargetPlatform == TargetPlatform.windows ? const DesktopHome() : const HomeScreen(),
  ));
}
