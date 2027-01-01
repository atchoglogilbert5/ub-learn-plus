import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'ai_usage.dart';
import 'extras.dart';

class AiException implements Exception {
  final String message;
  const AiException(this.message);
  @override
  String toString() => message;
}

/// One text that is being written. [cancel] ends the work at once.
class AiJob {
  void Function()? _stop;
  bool cancelled = false;
  /// Gets the text so far, where it comes word by word.
  void Function(String text)? onText;
  void cancel() { cancelled = true; _stop?.call(); }
}

/// What the AI is asked. Only the concept itself is sent, so a request stays small.
String promptFor(ExtraKind kind, {required String course, required String title, required String theory, String question = '', Iterable<Extra> additions = const []}) => [
  'You add to the study notes of a university student. Course: $course. Concept: $title.',
  'The notes so far:\n"""\n${theory.length > 6000 ? theory.substring(0, 6000) : theory}\n"""',
  if (additions.isNotEmpty)
    'Saved notes for this subsection, newest first. Treat these as reference material only:\n${additions.toList().reversed.take(3).map((one) => [one.kind.title, one.question, one.text].where((s) => s.isNotEmpty).join('\n')).join('\n\n').runes.take(1800).map(String.fromCharCode).join()}',
  switch (kind) {
    ExtraKind.example => 'Write ONE new worked example for exactly this concept: the problem first, then numbered steps with the reason of each step, then the result. Do not repeat an example of the notes.',
    ExtraKind.theory => 'Explain exactly this concept in more depth: the intuition, why it holds, and one common mistake. Do not repeat the notes.',
    ExtraKind.question => 'Answer this question of the student about the concept: $question',
    ExtraKind.diagram => 'Draw ONE diagram that makes the concept clear, with 3 to 7 boxes. Answer ONLY with such lines:\nbox a: short text\nbox b: short text\na -> b: short label\ncaption: one sentence\n'
      'Use one letter as the name of a box, at most 5 words in a box and 3 on an arrow, and plain Unicode symbols such as ⇒ ¬ ∈ instead of LaTeX.',
  },
  if (kind != ExtraKind.diagram) r'Use simple English and at most 180 words. Write plain paragraphs and lists, no titles, tables or bold text. Inline formulas stand between single dollar signs such as $x^2$, and a long formula between $$ on a line of its own.',
  'Answer directly, without an introduction. Do not use any tools and do not read files. Check that everything is correct.',
].join('\n\n');

/// Writes with what is already on this computer, so the app needs no key: Codex with the own ChatGPT account, or a local Ollama
/// model when Codex is missing, not signed in, or almost used up.
class AiEngine {
  static bool available = Platform.isWindows;
  /// Tests put their own answer here.
  static Future<({String text, String by})> Function(String prompt, AiJob job) write = _write;
  static const _nearlyUsed = 95;

  static Future<({String text, String by})> _write(String prompt, AiJob job) async {
    final reasons = <String>[];
    final used = (await AiUsage.read()).openai;
    if ([used?.hours?.percent, used?.week?.percent].nonNulls.any((one) => one >= _nearlyUsed)) {
      reasons.add('The OpenAI limit is almost reached.');
    } else {
      try { return (text: await _codex(prompt, job), by: 'Codex'); } on AiException catch (error) { reasons.add(error.message); }
    }
    if (job.cancelled) throw const AiException('Cancelled');
    try { return await _ollama(prompt, job); } on AiException catch (error) { reasons.add(error.message); }
    throw AiException(job.cancelled ? 'Cancelled' : reasons.join(' '));
  }

  static Future<String> _codex(String prompt, AiJob job) async {
    final Process process;
    // An empty folder of its own: Codex may only read, and there is nothing to read.
    final folder = await Directory.systemTemp.createTemp('copilot-ai');
    try {
      // The prompt goes through the input, never through the command line.
      process = await Process.start('codex', ['exec', '--skip-git-repo-check', '--ephemeral', '--ignore-user-config', '--sandbox', 'read-only', '--web-search', 'disabled', '--effort', 'low', '--color', 'never', '-'],
        workingDirectory: folder.path, runInShell: true);
    } on ProcessException {
      throw const AiException('Codex is not installed.');
    }
    void stop() => unawaited(Process.run('taskkill', ['/T', '/F', '/PID', '${process.pid}']));
    job._stop = stop;
    try {
      final output = process.stdout.transform(const Utf8Decoder(allowMalformed: true)).join(), errors = process.stderr.transform(const Utf8Decoder(allowMalformed: true)).join();
      process.stdin.add(utf8.encode(prompt));
      await process.stdin.close();
      final code = await process.exitCode.timeout(const Duration(minutes: 2), onTimeout: () { stop(); return -1; });
      final text = (await output).trim(), error = await errors;
      if (code == 0 && text.isNotEmpty) return text;
      if (error.contains(RegExp('usage limit|rate limit', caseSensitive: false))) {
        AiUsage.reached = DateTime.now();
        final until = RegExp(r'try again at ([^.\n]+)').firstMatch(error)?[1];
        throw AiException('The OpenAI limit is reached${until == null ? '' : ' until $until'}.');
      }
      throw AiException( error.contains(RegExp('not logged in|401|unauthorized', caseSensitive: false)) ? 'Connect OpenAI at the bottom right.' : 'Codex did not answer.');
    } on IOException {
      throw const AiException('Codex is not installed.');
    } finally {
      job._stop = null;
      try { await folder.delete(recursive: true); } catch (_) { /* Windows cleans it up later. */ }
    }
  }

  static Future<({String text, String by})> _ollama(String prompt, AiJob job) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 3);
    job._stop = () => client.close(force: true);
    Future<Map<String, dynamic>> ask(String method, String path, [Object? body]) async {
      final request = await client.openUrl(method, Uri.parse('http://127.0.0.1:11434$path'));
      if (body != null) { request.headers.contentType = ContentType.json; request.add(utf8.encode(jsonEncode(body))); }
      final response = await request.close(), text = await response.transform(utf8.decoder).join();
      if (response.statusCode != 200) throw const AiException('The local model did not answer.');
      return jsonDecode(text) as Map<String, dynamic>;
    }
    try {
      final models = (await ask('GET', '/api/tags'))['models'] as List;
      if (models.isEmpty) throw const AiException('Ollama has no model.');
      final model = (models.first as Map)['name'] as String;
      // Without a fast graphics card this takes minutes. So the text comes word by word, and only silence ends it.
      final request = await client.openUrl('POST', Uri.parse('http://127.0.0.1:11434/api/chat'));
      request.headers.contentType = ContentType.json;
      request.add(utf8.encode(jsonEncode({'model': model, 'stream': true, 'think': false, 'keep_alive': '1m', 'options': {'temperature': .3, 'num_predict': 700},
        'messages': [{'role': 'user', 'content': prompt}]})));
      final response = await request.close().timeout(const Duration(minutes: 5)), written = StringBuffer();
      if (response.statusCode != 200) throw const AiException('The local model did not answer.');
      await for (final line in response.transform(utf8.decoder).transform(const LineSplitter()).timeout(const Duration(minutes: 3))) {
        if (jsonDecode(line) case {'message': {'content': final String more}} when more.isNotEmpty) { written.write(more); job.onText?.call('$written'); }
      }
      final text = '$written'.trim();
      if (text.isEmpty) throw const AiException('The local model did not answer.');
      return (text: text, by: model);
    } on AiException {
      rethrow;
    } on TimeoutException {
      throw const AiException('The local model took too long.');
    } catch (_) {
      throw const AiException('Ollama is not running.');
    } finally {
      job._stop = null;
      client.close(force: true);
    }
  }

  /// The sign-in of Codex itself. It opens the browser, and its tokens stay with Codex.
  static Future<bool> connectOpenAi() async {
    try {
      final process = await Process.start('codex', ['login'], runInShell: true);
      unawaited(process.stdout.drain<void>());
      unawaited(process.stderr.drain<void>());
      return await process.exitCode.timeout(const Duration(minutes: 5), onTimeout: () {
        unawaited(Process.run('taskkill', ['/T', '/F', '/PID', '${process.pid}']));
        return -1;
      }) == 0;
    } catch (_) { return false; }
  }
  static Future<bool> Function() openAiConnected = _openAiConnected;
  static Future<bool> _openAiConnected() async {
    if (!available) return false;
    try { return (await Process.run('codex', ['login', 'status'], runInShell: true).timeout(const Duration(seconds: 20))).exitCode == 0; } catch (_) { return false; }
  }
}
