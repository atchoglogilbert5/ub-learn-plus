import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'look.dart';
import 'pace_panel.dart';

/// The settings of this computer: the theme, and whether the app opens together with Windows.
class AppSettings {
  static const themeKey = 'desktop.theme';
  /// Dark as before, until something else is chosen.
  static final theme = ValueNotifier<ThemeMode>(ThemeMode.dark);
  static Future<void> load() async => theme.value = ThemeMode.values.asNameMap()[(await SharedPreferences.getInstance()).getString(themeKey)] ?? ThemeMode.dark;
  static Future<void> setTheme(ThemeMode mode) async {
    theme.value = mode;
    await (await SharedPreferences.getInstance()).setString(themeKey, mode.name);
  }

  /// Whether a concept that is scrolled past without a mark becomes red. Off until it is turned on.
  static const autoRedKey = 'reader.autoRed';
  static final autoRed = ValueNotifier(false);
  static void setAutoRed(bool on) {
    autoRed.value = on;
    unawaited(SharedPreferences.getInstance().then((prefs) => prefs.setBool(autoRedKey, on)));
  }

  // Windows opens every program of this list after the sign-in. It belongs to this user only, so no administrator is needed.
  static const _run = r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run', _name = 'Copilot.UBLearnPlus';
  static Future<ProcessResult> Function(List<String> arguments) registry = (arguments) => Process.run('reg', arguments);
  static Future<bool> opensAtStart() async {
    try { return (await registry(['query', _run, '/v', _name])).exitCode == 0; } catch (_) { return false; }
  }
  static Future<bool> setOpensAtStart(bool on) async {
    try {
      return (await registry(on ? ['add', _run, '/v', _name, '/t', 'REG_SZ', '/d', '"${Platform.resolvedExecutable}"', '/f'] : ['delete', _run, '/v', _name, '/f'])).exitCode == 0;
    } catch (_) { return false; }
  }
}

/// Gives the title bar of Windows the colours of the theme.
void paintTitleBar(bool dark) {
  if (kIsWeb || !Platform.isWindows || Platform.environment.containsKey('FLUTTER_TEST')) return;
  try {
    final user = DynamicLibrary.open('user32.dll'), dwm = DynamicLibrary.open('dwmapi.dll');
    final find = user.lookupFunction<IntPtr Function(IntPtr, IntPtr, Pointer<Utf16>, Pointer<Utf16>), int Function(int, int, Pointer<Utf16>, Pointer<Utf16>)>('FindWindowExW');
    final title = user.lookupFunction<Int32 Function(IntPtr, Pointer<Utf16>), int Function(int, Pointer<Utf16>)>('SetWindowTextW');
    final owner = user.lookupFunction<Uint32 Function(IntPtr, Pointer<Uint32>), int Function(int, Pointer<Uint32>)>('GetWindowThreadProcessId');
    final set = dwm.lookupFunction<Int32 Function(IntPtr, Uint32, Pointer<Uint32>, Uint32), int Function(int, int, Pointer<Uint32>, int)>('DwmSetWindowAttribute');
    using((arena) {
      final kind = 'FLUTTER_RUNNER_WIN32_WINDOW'.toNativeUtf16(allocator: arena), value = arena<Uint32>();
      for (var window = find(0, 0, kind, nullptr); window != 0; window = find(0, window, kind, nullptr)) {
        owner(window, value);
        if (value.value != pid) continue;
        title(window, 'Copilot v5.0.0'.toNativeUtf16(allocator: arena));
        // Dark mode, then the colours of the bar, its text and the border.
        for (final (what, colour) in [(20, dark ? 1 : 0), (35, dark ? 0 : 0xffffff), (36, dark ? 0xffffff : 0), (34, dark ? 0x303030 : 0xdfd5c5)]) { value.value = colour; set(window, what, value, 4); }
      }
    });
  } catch (_) { /* An older Windows keeps its own colours. */ }
}

Future<void> showSettings(BuildContext context) => showDialog<void>(context: context, builder: (_) => const _SettingsDialog());

class _SettingsDialog extends StatefulWidget {
  const _SettingsDialog();
  @override
  State<_SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<_SettingsDialog> {
  // Null until Windows answered.
  bool? _start;
  String _problem = '';
  @override
  void initState() { super.initState(); unawaited(_read()); }
  Future<void> _read() async {
    final on = await AppSettings.opensAtStart();
    if (mounted) setState(() => _start = on);
  }
  Future<void> _change(bool on) async {
    setState(() { _start = on; _problem = ''; });
    final done = await AppSettings.setOpensAtStart(on);
    if (mounted && !done) setState(() { _start = !on; _problem = 'Windows did not accept the change.'; });
  }
  @override
  Widget build(BuildContext context) {
    final look = Look(context), name = TextStyle(color: look.ink, fontSize: 15, fontWeight: FontWeight.w600);
    return AlertDialog(title: const Text('Settings'), content: SizedBox(width: 380, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Theme', style: name),
      const SizedBox(height: 10),
      ValueListenableBuilder(valueListenable: AppSettings.theme, builder: (_, mode, _) => SegmentedButton<ThemeMode>(
        key: const ValueKey('settings-theme'), showSelectedIcon: false, selected: {mode}, onSelectionChanged: (all) => unawaited(AppSettings.setTheme(all.single)),
        segments: const [ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)), ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
          ButtonSegment(value: ThemeMode.system, label: Text('Auto'), icon: Icon(Icons.brightness_auto_outlined))])),
      const SizedBox(height: 18),
      Text('Study pace', style: name),
      const SizedBox(height: 8),
      const PaceControlBar(compact: false),
      const SizedBox(height: 18),
      Row(children: [Expanded(child: Text('Open when Windows starts', style: name)), Switch(key: const ValueKey('settings-start'), value: _start ?? false, onChanged: _start == null ? null : (on) => unawaited(_change(on)))]),
      if (_problem.isNotEmpty) Text(_problem, style: TextStyle(color: look.danger, fontSize: 13)),
    ])), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))]);
  }
}
