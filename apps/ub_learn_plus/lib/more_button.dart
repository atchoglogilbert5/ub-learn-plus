import 'package:flutter/material.dart';
import 'look.dart';

/// One button at the top of the script. A tap opens its actions downwards, below the button. A tap on one of them, anywhere
/// else or Back closes them again. An action that is on has the accent colour.
class MoreButton extends StatelessWidget {
  final List<({String key, IconData icon, String name, bool on, VoidCallback open})> actions;
  const MoreButton({super.key, required this.actions});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return PopupMenuButton<void>(
      key: const ValueKey('more'),
      tooltip: 'More',
      position: PopupMenuPosition.under,
      offset: const Offset(-4, 2),
      color: look.dark ? const Color(0xff1b2127) : const Color(0xfff2f5f8),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: look.line)),
      popUpAnimationStyle: MediaQuery.disableAnimationsOf(context) ? AnimationStyle.noAnimation : null,
      borderRadius: BorderRadius.circular(24),
      itemBuilder: (_) => [
        for (final action in actions) PopupMenuItem(key: ValueKey(action.key), height: 50, onTap: action.open, child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(action.icon, size: 24, color: action.on ? look.accent : look.ink),
          const SizedBox(width: 14),
          Flexible(child: Text(action.name, style: TextStyle(color: action.on ? look.accent : look.ink, fontSize: 16, fontWeight: FontWeight.w500))),
        ])),
      ],
      child: SizedBox(width: 44, height: 44, child: Icon(Icons.more_vert_rounded, size: 28, color: look.ink)),
    );
  }
}
