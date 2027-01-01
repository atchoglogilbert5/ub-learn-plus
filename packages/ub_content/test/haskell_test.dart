import 'package:flutter_test/flutter_test.dart';
import 'package:ub_content/haskell.dart';
import 'package:ub_content/ub_content.dart';

String error(String source) { try { HaskellProgram(source); return ''; } on HaskellError catch (e) { return '$e'; } }
String out(String source, String call, [String input = '']) { final r = HaskellProgram(source).run(call, input: input); return '${r.output.trimRight()}${r.error == null ? '' : ' !${r.error!.message}'}${r.waits ? ' …' : ''}'; }

void main() {
  // The programs of the sheets in the tests, and the ones like them to practise in the course.
  final programs = [for (final q in [...questions['functional_programming']!, ...practicePrograms['functional_programming']!]) if (q.program case final task?) (q, task)];
  test('the model solution of every program is right, and the empty start is not', () {
    expect(programs, hasLength(44 + 28));
    for (final (q, task) in programs) {
      final result = task.check(task.solution);
      expect(result.error, isNull, reason: '${q.lesson} ${q.text}');
      for (final run in result.runs) {
        expect((run.got, run.result.error?.message, run.result.waits), (run.check.wanted.split('\n').map((l) => l.trimRight()).join('\n').trimRight(), null, false), reason: '${q.lesson} ${run.check.call}');
      }
      expect(result.broken.map((r) => r.text), isEmpty, reason: q.text);
      expect(task.check(task.start).passed, isFalse, reason: q.text);
      expect((task.changed(task.start), task.changed(' '), task.changed(task.solution)), (false, false, true));
      expect(task.checks.length, greaterThanOrEqualTo(2));
    }
  });
  test('half-written programs give a message and never break the reader', () {
    for (final (_, task) in programs) {
      for (var i = 0; i < task.solution.length; i += 3) { error(task.solution.substring(0, i)); }
    }
  });
  test('mistakes have a line and a simple message', () {
    for (final (source, part) in [
      ('f :: Int -> Int\nf x = x ++ "a"', 'Line 2'), ('f x = y', '“y” is not defined'), ('f :: Int -> String\nf x = x', 'String'),
      ('f [] = 0\nf x y = 1', 'same number of parameters'), ('f x = if x then 1', 'else'), ('f x = (x + 1', ')'), ('f :: Int', 'no definition'),
      ('f :: a -> a -> Bool\nf x y = x == y', 'Eq a'), ('g = nub [1]', 'import Data.List'), ('data A = B | C\nf = show B', 'deriving (Show)'),
      ('f x = length x + 1.5', 'Double'), ('f (x, x) = 1', 'twice'), ('f x\n  | x > 0 = 1\n  | otherwise = "a"', ''), ('f = head 3', ''), ('main = do\n  x <- 3\n  print x', ''),
      ('f x = case x of\n  1 -> "a"\n  "b" -> "c"', ''), ('f :: Foo -> Int\nf _ = 1', 'Foo'), ('x = “a”', 'straight'), ('f (Just x y) = x', '1 value'),
      ('data T = T Int\ndata T = U', 'twice'), ('f 0 = 1\ng = 2\nf 1 = 2', 'twice'), ('f = \\x -> x x', ''), ('f x = x where y = z', 'z'), ('f = [1, \'a\']', ''), ('f = if 1 then 2 else 3', ''),
    ]) {
      final text = error(source);
      expect(text, isNotEmpty, reason: source);
      expect(text, contains(part), reason: source);
    }
  });
  test('programs that never end, or fail, are stopped with a message', () {
    expect(out('f x = f (x + 1)', 'f 1'), contains('too long'));
    expect(out('f x = 1 + f x', 'f 1'), contains('too deep'));
    expect(out('x = [1..]', 'length x'), contains('Stopped'));
    expect(out('x = [1..]', 'x'), contains('!'));
    expect(out('f = putStrLn "a" >> f', 'f'), contains('Stopped'));
    expect(out('f :: [a] -> a\nf (x:_) = x', 'f ""'), contains('f'));
    expect(out('x = 1 `div` 0', 'x'), contains('divide by zero'));
    expect(out('x = error "no"', 'x :: Int'), contains('no'));
    expect(out('x = x + 1', 'x'), contains('never ends'));
  });
  test('a program can ask for input line by line', () {
    const source = 'main = do\n  putStr "Name: "\n  n <- getLine\n  m <- getLine\n  putStrLn (n ++ m)';
    expect(out(source, 'main'), 'Name: …'.replaceFirst('…', ' …').replaceFirst('  ', ' '));
    final half = HaskellProgram(source).run('main', input: 'Al\n');
    expect(half.waits, isTrue);
    expect(half.parts, [(false, 'Name: '), (true, 'Al\n')]);
    expect(out(source, 'main', 'Al\nma\n'), 'Name: Alma');
  });
  test('results are the ones of the Haskell compiler', () {
    const source = '''
import Data.List
data Shape = Circle Double | Rect Double Double deriving (Show, Eq, Ord)
data T a = L | N (T a) a (T a) deriving Show
ins x L = N L x L
ins x (N l y r) | x < y = N (ins x l) y r
                | otherwise = N l y (ins x r)
f = do { x <- [1, 2]; y <- "ab"; return (x, y) }
''';
    for (final (call, wanted) in [
      ('foldr ins L "ba"', "N L 'a' (N L 'b' L)"), ('[Circle 1.5, Rect 2 (-3)]', '[Circle 1.5,Rect 2.0 (-3.0)]'), ('f', "[(1,'a'),(1,'b'),(2,'a'),(2,'b')]"),
      ('(-7) `div` 2', '-4'), ('(-7) `mod` 2', '1'), ('2 ^ 64', '18446744073709551616'), ('maxBound + 1 :: Int', '-9223372036854775808'), ('0.1 + 0.2', '0.30000000000000004'),
      ('1.0e-2', '1.0e-2'), ('1e7', '1.0e7'), ('round 2.5', '2'), ('show "q\\n"', '"\\"q\\\\n\\""'), ('sort "haskell"', '"aehklls"'), ('N L "" L', 'N L "" L'),
      ('take 3 [x | x <- [1..], x ^ 2 > 10]', '[4,5,6]'), ('mapM (\\x -> if x > 0 then Just x else Nothing) [1, 2]', 'Just [1,2]'), ('foldl (flip (:)) [] [1, 2]', '[2,1]'), ('putStr "a"', 'a'),
    ]) { expect(out(source, call), wanted, reason: call); }
  });
  test('the rules see what a function uses', () {
    final p = HaskellProgram('f [] = 0\nf (x:xs) = 1 + g xs\ng ys = f ys\nh x | x > 0 = [y | y <- [x]]\n    | otherwise = foldr (:) [] []');
    expect(p.usesOf('f'), containsAll(['#recursion', '#patterns']));
    expect(p.usesOf('h'), allOf(containsAll(['#guards', '#comprehension', 'foldr']), isNot(contains('#recursion'))));
  });
}
