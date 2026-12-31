"""Runs the Haskell code of a course: python3 tool/check_haskell.py (needs ghc).

The word after ``` decides what happens to a code block:
  hs     definitions; must compile together with the earlier ones of the lesson
  ghci   lines "ghci> input", each followed by the expected output
  eval   an expression and "= expression" lines that must all have the same value
  given  code of the original worksheet, not checked
  text   diagrams and sample runs, not checked
A later definition replaces an earlier one with the same name.
"""
import pathlib, re, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

folder = pathlib.Path(__file__).parent.parent / 'lib/src/functional_programming'
PRELUDE = ('filter foldr foldl map all any lines words last init length sum product concat zip not and or elem').split()

def declarations(code):
    """Splits code into top-level definitions: {name: text}."""
    found, name = {}, None
    for line in code.split('\n'):
        if line and not line[0].isspace():
            words = line.split()
            name = line if words[0] == 'import' else ' '.join(words[:3]) if words[0] == 'instance' \
                else 'type ' + words[1] if words[0] in ('data', 'type') else re.split(r'[\s,]', line)[0]
        if name: found[name] = found.get(name, '') + line + '\n'
    return found

def module(scope):
    hidden = [n for n in PRELUDE if n in scope]
    imports = [t for n, t in scope.items() if n.startswith('import')]
    rest = [t for n, t in scope.items() if not n.startswith('import')]
    return 'module Main where\nimport Prelude hiding (' + ', '.join(hidden) + ')\n' + ''.join(imports) + '\n'.join(rest) + '\nmain :: IO ()\nmain = return ()\n'

def ghc(source, *commands):
    with tempfile.TemporaryDirectory() as tmp:
        # Keep lambda backslashes in Haskell source on Windows. The GHC launcher
        # can rewrite them in -e arguments. Flush partial output before exceptions.
        if sys.platform == 'win32' and commands:
            source = source.replace('module Main where', 'module Main where\nimport qualified System.IO as CheckIO')
            for i, expression in enumerate(commands):
                body = expression if expression.startswith('print (') else 'print (' + expression + ')'
                source += f'\nprobe{i} = CheckIO.hSetBuffering CheckIO.stdout CheckIO.NoBuffering >> ({body})\n'
            commands = [f'probe{i}' for i in range(len(commands))]
        path = pathlib.Path(tmp) / 'Main.hs'; path.write_text(source)
        args = [a for c in commands for a in ('-e', c)] or ['-e', '()']
        run = subprocess.run(['ghc', '-v0', '-w', *args, str(path)], capture_output=True, text=True, timeout=60)
        return run.stdout.rstrip('\n'), run.stderr

def check(job):
    number, kind, code, scope = job
    source = module(scope)
    if kind == 'hs':
        _, err = ghc(source)
        return f'{number}: does not compile\n{err}' if 'error' in err else None
    if kind == 'eval':
        steps = [re.sub(r'\s+-- .*', '', l).lstrip('= ').strip() for l in code.split('\n')]
        out, err = ghc(source, *[f'print ({s})' for s in steps])
        values = out.split('\n')
        return None if len(values) == len(steps) and len(set(values)) == 1 and not err else f'{number}: steps differ {list(zip(steps, values))} {err}'
    for part in code.split('ghci> ')[1:]:
        command, _, expected = part.rstrip('\n').partition('\n')
        out, err = ghc(source, command)
        if '*** Exception' in expected:
            before, _, reason = expected.partition('*** Exception: ')
            if out != before or reason.lower() not in err.lower(): return f'{number}: {command}\n  expected {expected!r}\n  got {out!r} {err!r}'
        elif out != expected: return f'{number}: {command}\n  expected {expected!r}\n  got {out!r} {err[:400]!r}'

theory = dict(re.findall(r"'([\d.]+)': r'''\n(.*?)'''", (folder / 'theory.dart').read_text(encoding='utf8'), re.S))
jobs, counts, wide = [], {}, []
for path in sorted(folder.glob('blatt_*.dart')):
    source = re.sub(r"functionalTheory\['([\d.]+)'\]!,", lambda m: '\n' + theory[m[1]] + '\n', path.read_text(encoding='utf8'))
    for part in re.split(r"(?m)^(?=  lesson\(')", source)[1:]:
        number = re.match(r"  lesson\('([\d.]+)'", part)[1]
        scope = {}
        for kind, code in re.findall(r'(?m)^```(\w+)\n(.*?)\n```$', part, re.S):
            counts[kind] = counts.get(kind, 0) + 1
            wide += [f'{number} {len(l)}: {l}' for l in code.split('\n') if len(l) > 44]
            if kind == 'hs':
                new = declarations(code)
                scope = {**{n: t for n, t in scope.items() if n not in new}, **new}
            if kind in ('hs', 'ghci', 'eval'): jobs.append((number, kind, code, dict(scope)))
with ThreadPoolExecutor(2) as pool:
    problems = [p for p in pool.map(check, jobs) if p]
print(counts, f'{len(jobs)} checked')
print('Long lines:', *wide, sep='\n  ')
print(*problems, sep='\n')
sys.exit(bool(problems))
