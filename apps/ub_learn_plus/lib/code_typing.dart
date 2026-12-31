import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ub_ui/ub_ui.dart';

const _step = '  ';
const _pairs = {'(': ')', '[': ']', '{': '}', '"': '"', "'": "'", '`': '`'};
final _nameEnd = RegExp(r"[A-Za-z0-9_']$");

/// How far the line after [line] is indented. The line is given up to the cursor.
String indentAfter(String line) {
  final text = line.trimLeft(), own = line.substring(0, line.length - text.length), end = text.trimRight();
  // Enter on an empty line goes back to the start, for the next function.
  if (end.isEmpty) return '';
  if (RegExp(r'(^|[^A-Za-z0-9_])(where|do|of|let|then|else)$').hasMatch(end) || RegExp(r'(^|[^=<>/:])(=|->|\(|\[|,)$').hasMatch(end)) return '$own$_step';
  // The guards of a function, and the constructors of a type, stand under its name.
  final head = own.isEmpty && !RegExp(r'^(import|module|type|--)').hasMatch(end) && !end.contains('=') && !end.contains('::') && RegExp(r'^[a-z_]\S* +\S').hasMatch(end);
  return head || own.isEmpty && RegExp(r'^data [^=]*$').hasMatch(end) ? '$own$_step' : own;
}

/// Helps while code is typed: a new line is indented, brackets and quotes are closed,
/// and Backspace removes a step of the indentation or an empty pair.
class CodeTyping extends TextInputFormatter {
  const CodeTyping();
  @override
  TextEditingValue formatEditUpdate(TextEditingValue before, TextEditingValue after) {
    // Some keyboards put in curly quotes, long dashes and hard spaces.
    final plain = after.text.replaceAll(RegExp('[“”„]'), '"').replaceAll(RegExp('[‘’‚]'), "'").replaceAll('–', '-').replaceAll('—', '--').replaceAll('\u00a0', ' ').replaceAll('\t', _step);
    if (plain.length != after.text.length) {
      return TextEditingValue(text: plain, selection: TextSelection.collapsed(offset: math.min(plain.length, after.selection.end + plain.length - after.text.length)));
    }
    if (plain != after.text) after = after.copyWith(text: plain);
    final old = before.selection, at = after.selection.baseOffset;
    if (!old.isValid || !after.selection.isCollapsed || at < 0) return after;
    final typed = at - old.start;
    if (typed == 1 && after.text.length == before.text.length - (old.end - old.start) + 1) return _typed(before, after, after.text[at - 1], at);
    if (old.isCollapsed && typed == -1 && after.text.length == before.text.length - 1) return _deleted(before, after, at);
    return after;
  }

  TextEditingValue _put(TextEditingValue value, int at, String text) => TextEditingValue(
    text: value.text.replaceRange(at, at, text), selection: TextSelection.collapsed(offset: at));

  TextEditingValue _typed(TextEditingValue before, TextEditingValue after, String sign, int at) {
    final text = after.text, start = text.lastIndexOf('\n', at - 2 < 0 ? 0 : at - 2) + 1;
    final line = at < 2 ? '' : text.substring(math.min(start, at - 1), at - 1), next = at < text.length ? text[at] : '\n';
    if (sign == '\n') {
      final indent = indentAfter(line);
      if (line.isNotEmpty && line.trim().isEmpty) {
        return TextEditingValue(text: text.replaceRange(start, at, '\n'), selection: TextSelection.collapsed(offset: start + 1));
      }
      return TextEditingValue(text: text.replaceRange(at, at, indent), selection: TextSelection.collapsed(offset: at + indent.length));
    }
    final chosen = before.selection.textInside(before.text);
    // A bracket around the selected text.
    if (chosen.isNotEmpty && _pairs.containsKey(sign) && !chosen.contains('\n')) {
      return TextEditingValue(text: text.replaceRange(at, at, '$chosen${_pairs[sign]}'), selection: TextSelection(baseOffset: at, extentOffset: at + chosen.length));
    }
    if (chosen.isNotEmpty) return after;
    final quotes = RegExp(r'(?<!\\)"').allMatches(line).length;
    // The closing sign is already there.
    if (next == sign && _pairs.values.contains(sign) && (sign != '"' || !line.endsWith(r'\'))) {
      final open = _pairs.keys.firstWhere((key) => _pairs[key] == sign);
      final rest = text.substring(at, text.indexOf('\n', at) < 0 ? text.length : text.indexOf('\n', at));
      // Brackets in texts do not count.
      final code = '$line$rest'.replaceAll(RegExp(r'"(\\.|[^"\\])*"'), '');
      final balanced = open == sign ? sign.allMatches('$line$rest').length.isEven : open.allMatches(code).length <= sign.allMatches(code).length;
      if (balanced && (open != sign || line.contains(sign))) return TextEditingValue(text: before.text, selection: TextSelection.collapsed(offset: at));
    }
    if (quotes.isOdd) return after;
    final free = ' \n)]},'.contains(next);
    if (_pairs[sign] case final close? when free) {
      // A quote after a name belongs to the name, as in xs'.
      if (close != sign || !_nameEnd.hasMatch(line) && close.allMatches(line).length.isEven) return _put(after, at, close);
    }
    return after;
  }

  TextEditingValue _deleted(TextEditingValue before, TextEditingValue after, int at) {
    final gone = before.text[at], text = after.text;
    if (_pairs[gone] case final close? when at < text.length && text[at] == close) {
      return TextEditingValue(text: text.replaceRange(at, at + 1, ''), selection: TextSelection.collapsed(offset: at));
    }
    final start = at == 0 ? 0 : text.lastIndexOf('\n', at - 1) + 1;
    if (gone == ' ' && at > start && (at - start).isOdd && text.substring(start, at).trim().isEmpty) {
      return TextEditingValue(text: text.replaceRange(at - 1, at, ''), selection: TextSelection.collapsed(offset: at - 1));
    }
    return after;
  }
}

/// The text of the editor in colours, with the line of a mistake marked.
class CodeController extends TextEditingController {
  CodeController(String text) : super(text: text);
  int? _wrong;
  int? get wrongLine => _wrong;
  set wrongLine(int? line) { if (line != _wrong) { _wrong = line; notifyListeners(); } }

  /// Types text at the cursor, with the same help as from the keyboard.
  void type(String sign) {
    final at = selection.isValid ? selection : TextSelection.collapsed(offset: text.length);
    final next = TextEditingValue(text: text.replaceRange(at.start, at.end, sign), selection: TextSelection.collapsed(offset: at.start + sign.length));
    value = const CodeTyping().formatEditUpdate(value.copyWith(selection: at), next);
  }
  /// Moves the lines of the selection one step to the right, or to the left.
  void indent({required bool left}) {
    final at = selection.isValid ? selection : TextSelection.collapsed(offset: text.length);
    if (!left && at.isCollapsed) { type(_step); return; }
    final from = at.start == 0 ? 0 : text.lastIndexOf('\n', at.start - 1) + 1;
    final lines = text.substring(from, at.end).split('\n');
    final moved = [for (final line in lines) left ? line.replaceFirst(RegExp('^ {1,2}'), '') : '$_step$line'];
    // Spaces behind the cursor count too.
    final rest = text.substring(at.end);
    var lost = 0;
    if (left && lines.length == 1 && lines[0].trim().isEmpty && lines[0].length < 2) {
      while (lost < 2 - lines[0].length && lost < rest.length && rest[lost] == ' ') { lost++; }
    }
    final body = moved.join('\n');
    value = TextEditingValue(text: '${text.substring(0, from)}$body${rest.substring(lost)}', selection: at.isCollapsed
      ? TextSelection.collapsed(offset: from + body.length)
      : TextSelection(baseOffset: math.max(from, at.start + moved[0].length - lines[0].length), extentOffset: from + body.length));
  }
  /// The beginning of a name before the cursor.
  String get started {
    if (!selection.isValid || !selection.isCollapsed) return '';
    final after = selection.end < text.length ? text[selection.end] : ' ';
    if (RegExp(r'[A-Za-z0-9_]').hasMatch(after)) return '';
    return RegExp(r"[A-Za-z][A-Za-z0-9_']*$").stringMatch(text.substring(0, selection.end)) ?? '';
  }
  void complete(String name) {
    final from = selection.end - started.length;
    value = TextEditingValue(text: text.replaceRange(from, selection.end, name), selection: TextSelection.collapsed(offset: from + name.length));
  }

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) =>
    TextSpan(style: style, children: codeSpans(text, dark: Theme.of(context).brightness == Brightness.dark));
}
