import 'package:flutter/material.dart';
import 'look.dart';

/// One button at the top of the script. A tap lets the actions slide out to the left inside the bar, so that they never cover
/// the text. A tap on one of them, on the cross or anywhere else closes it again.
class MoreButton extends StatefulWidget {
  final List<({String key, IconData icon, String name, VoidCallback open})> actions;
  const MoreButton({super.key, required this.actions});
  @override
  State<MoreButton> createState() => _MoreButtonState();
}

class _MoreButtonState extends State<MoreButton> {
  bool _open = false;
  void _show(bool open) {
    if (open != _open) setState(() => _open = open);
  }

  @override
  Widget build(BuildContext context) {
    final look = Look(context), time = Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 220);
    Widget button(String key, IconData icon, double size, String name, Color color, VoidCallback tap) => IconButton(key: ValueKey(key), icon: Icon(icon, size: size), tooltip: name, color: color,
      padding: EdgeInsets.zero, constraints: const BoxConstraints.tightFor(width: 40, height: 44), style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap), onPressed: tap);
    return TapRegion(
      onTapOutside: (_) => _show(false),
      child: AnimatedContainer(
        duration: time,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: _open ? (look.dark ? const Color(0xff1b2127) : const Color(0xfff2f5f8)) : look.background.withValues(alpha: 0),
          border: Border.all(color: _open ? look.line : look.line.withValues(alpha: 0)), borderRadius: BorderRadius.circular(24)),
        child: AnimatedSize(duration: time, curve: Curves.easeOutCubic, alignment: Alignment.centerRight, child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (_open) for (final action in widget.actions) button(action.key, action.icon, 26, action.name, look.ink, () { _show(false); action.open(); }),
          button('more', _open ? Icons.close_rounded : Icons.more_horiz_rounded, 28, _open ? 'Close' : 'Search and contents', look.ink, () => _show(!_open)),
        ])),
      ),
    );
  }
}
