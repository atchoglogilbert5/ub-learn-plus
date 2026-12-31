import 'package:flutter/material.dart';
import 'home.dart';
import 'usage.dart';

void main() => runApp(const MathsReader());

class MathsReader extends StatelessWidget {
  const MathsReader({super.key});
  ThemeData _theme(Brightness brightness) => ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff38bdf8), brightness: brightness),
    scaffoldBackgroundColor: brightness == Brightness.dark ? Colors.black : Colors.white,
  );
  @override
  Widget build(BuildContext context) => UseCounter(child: MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'UB Read',
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    themeMode: ThemeMode.system,
    home: const HomeScreen(),
  ));
}
