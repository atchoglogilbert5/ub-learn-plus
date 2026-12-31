"""Calculates the answers of the course on databases: python3 tool/check_databases.py

Relational algebra stands between ⟦ and ⟧. Every formula on its own line is calculated with the
example data of lesson 3.1, and a table right below it must be its result. Other formulas must
at least be possible to calculate, unless they use the relations of the original sheet.
The word after ``` decides what happens to a code block:
  sql         runs in SQLite, in one database per lesson; a table right below must be its result
  sql-later   uses something that SQLite does not know or that is created later; only read
  sql-text    not checked
"""
import itertools, pathlib, re, sqlite3, sys

folder = pathlib.Path(__file__).parent.parent / 'lib/src/databases'
ORIGINAL = {'Buch', 'Review'}
SIGNS = {'=': lambda a, b: a == b, '≠': lambda a, b: a != b, '<': lambda a, b: a < b, '>': lambda a, b: a > b,
         '≤': lambda a, b: a <= b, '≥': lambda a, b: a >= b}
TOTALS = {'count': len, 'sum': sum, 'min': min, 'max': max, 'avg': lambda all: sum(all) / len(all)}

class Relation:
    """Columns in a certain order and a set of rows."""
    def __init__(self, columns, rows):
        self.columns, self.rows = list(columns), {tuple(row) for row in rows}
        assert len(set(self.columns)) == len(self.columns), f'two columns with the same name: {self.columns}'
    def dicts(self): return [dict(zip(self.columns, row)) for row in self.rows]
    def pick(self, columns):
        assert set(columns) <= set(self.columns), f'{columns} not in {self.columns}'
        return Relation(columns, [[row[c] for c in columns] for row in self.dicts()])

def number(text):
    try: return int(text)
    except ValueError:
        try: return float(text)
        except ValueError: return {'TRUE': 1, 'FALSE': 0, 'NULL': None}.get(text, text)

def split(text): return [part.strip() for part in re.split(r',(?![^()]*\))', text)]

def condition(text, row):
    for word, every in (('∨', any), ('∧', all)):
        if word in text: return every([condition(part, row) for part in text.split(word)])
    left, sign, right = re.fullmatch(r'\s*(.+?)\s*([=≠<>≤≥])\s*(.+?)\s*', text).groups()
    def value(word):
        if word in row: return row[word]
        if word[0] == "'": return word[1:-1]
        return float(word)
    return SIGNS[sign](value(left), value(right))

class Algebra:
    """Reads and calculates an expression. ⋈, × and ÷ bind more tightly than −, ∪ and ∩."""
    def __init__(self, text, scope): self.text, self.at, self.scope = text, 0, scope
    def skip(self):
        while self.text[self.at:self.at + 1] == ' ': self.at += 1
    def take(self, *signs):
        self.skip()
        for sign in signs:
            if self.text.startswith(sign, self.at): self.at += len(sign); return sign
    def index(self):
        end = self.text.index(']', self.at); inside = self.text[self.at:end]; self.at = end + 1
        return inside
    def bracket(self):
        assert self.take('('), f'( expected at {self.text[self.at:]}'
        inside = self.sums(); assert self.take(')'), f') expected at {self.text[self.at:]}'
        return inside
    def sums(self):
        left = self.products()
        while sign := self.take('−', '∪', '∩'):
            right = self.products(); assert left.columns == right.columns, (left.columns, right.columns)
            left = Relation(left.columns, {'−': left.rows - right.rows, '∪': left.rows | right.rows, '∩': left.rows & right.rows}[sign])
        return left
    def products(self):
        left = self.single()
        while sign := self.take('⋈', '×', '÷'):
            right = self.single(); common = [c for c in left.columns if c in right.columns]
            if sign == '÷':
                assert common == right.columns, 'the divisor has other columns'
                rest = [c for c in left.columns if c not in common]
                left = Relation(rest, [row for row in left.pick(rest).rows if all(
                    any(dict(zip(rest, row)) | dict(zip(common, need)) == full for full in left.dicts()) for need in right.rows)])
                continue
            assert sign == '⋈' or not common, f'the product has {common} twice'
            columns = left.columns + [c for c in right.columns if c not in common]
            left = Relation(columns, [[(a | b)[c] for c in columns] for a, b in itertools.product(left.dicts(), right.dicts())
                                      if all(a[c] == b[c] for c in common)])
        return left
    def single(self):
        if self.take('π['): columns = split(self.index()); return self.bracket().pick(columns)
        if self.take('σ['):
            rule = self.index(); inside = self.bracket()
            return Relation(inside.columns, [list(row.values()) for row in inside.dicts() if condition(rule, row)])
        if self.take('ρ['):
            columns = split(re.fullmatch(r'\w+\((.+)\)', self.index())[1]); inside = self.bracket()
            assert len(columns) == len(inside.columns); return Relation(columns, inside.rows)
        groups = []
        if self.take('['): groups = split(self.index()); assert self.text.startswith('𝒢[', self.at)
        if self.take('𝒢['):
            totals = split(self.index()); inside = self.bracket(); inside.pick(groups)
            sorted_rows = {}
            for row in inside.dicts(): sorted_rows.setdefault(tuple(row[c] for c in groups), []).append(row)
            return Relation(groups + totals, [[*key, *(TOTALS[name]([row[column] for row in rows]) for name, column in
                (re.fullmatch(r'(\w+)\((\w+)\)', total).groups() for total in totals))] for key, rows in sorted_rows.items()])
        self.skip()
        if self.text[self.at] == '(': return self.bracket()
        name = re.compile(r'\w+').match(self.text, self.at)[0]; self.at += len(name)
        return self.scope[name]

def calculate(text, scope):
    """The value of an expression, stored in the scope if it has a name."""
    name, arrow, rest = text.partition('←')
    reader = Algebra(rest if arrow else text, scope); value = reader.sums(); reader.skip()
    assert reader.at == len(reader.text), f'not understood: {reader.text[reader.at:]}'
    if arrow: scope[name.strip()] = value
    return value

def table(lines):
    """The header and the rows of a table in the text."""
    rows = [[cell.strip() for cell in line.strip()[1:-1].split('|')] for line in lines]
    return rows[0], [[number(cell) for cell in row] for row in rows[1:]]

def ordered(rows):
    """Rows in a fixed order in which 65 and 65.0 are the same."""
    return sorted(rows, key=lambda row: [(value is not None, isinstance(value, str), value if value is not None else 0) for value in row])

def tables(source, *headers):
    """The example tables with these headers, by the name given for them."""
    found = {}
    for block in re.findall(r'(?:^\|.*\|\n)+', source, re.M):
        head = block.split('\n')[0]
        for name, header in headers:
            if head == header and name not in found and block.count('\n') > 2: found[name] = Relation(*table(block.strip().split('\n')))
    assert len(found) == len(headers), found.keys()
    return found

FILMS = [('Person', '| personID | name | age | city |'), ('Film', '| filmID | director | title | minutes |'), ('Rating', '| personID | filmID | text | stars |')]
FERRIES = [('Harbour', '| name | accessible | roofed | kiosks |'), ('Ferry', '| line | colour | route |'), ('Ship', '| ship | line |'),
           ('Timetable', '| ship | minute | direction | harbour |')]

def expand(source):
    """The text of a lesson as the app sees it: without Dart around the formulas, with its shared parts."""
    source = re.sub(r"\$\{r'(.*?)'\}", r'\1', source)
    parts = {name: text for name, text in re.findall(r"^const (_\w+) = r?'''\n(.*?)'''", source, re.M | re.S)}
    theory = dict(re.findall(r"'([\d.]+)': r'''\n(.*?)'''", (folder / 'theory.dart').read_text(encoding='utf8'), re.S))
    source = re.sub(r"databasesTheory\['([\d.]+)'\]!", lambda m: '\n' + theory[m[1]], source)
    for _ in range(2): source = re.sub(r'^\$(_\w+)$', lambda m: parts[m[1]].strip() if m[1] in parts else m[0], source, flags=re.M)
    return source

def blocks(part):
    """Code from ``` to ```, whole tables and all other lines."""
    return [block.rstrip() for block in re.findall(r'^```\S*\n(?:(?!```).*\n)*```|(?:^\|.*\|\n)+|^.*\S.*$', part, re.M)]

def open_database(names, data, schema):
    db = sqlite3.connect(':memory:'); db.execute('PRAGMA foreign_keys = ON')
    if schema: db.executescript(schema)
    for name, _ in names:
        relation = data[name]
        if not schema: db.execute(f'CREATE TABLE {name} ({", ".join(relation.columns)})')
        db.executemany(f'INSERT INTO {name} VALUES ({", ".join("?" * len(relation.columns))})', sorted(relation.rows, key=str))
    return db

def main():
    texts = {n: expand((folder / f'blatt_{n}.dart').read_text(encoding='utf8')) for n in (1, 2, 3, 4)}
    films, ferries = tables(texts[3], *FILMS), tables(texts[4], *FERRIES)
    # The tables of lesson 4.1, in the order in which they can be created, are used in the rest of the sheet.
    creates = {name: code for code, name in re.findall(r'(CREATE TABLE (\w+) \(\n.*?\n\);)', texts[4], re.S)}
    schema = '\n'.join(creates[name] for name, _ in FERRIES)
    formulas = statements = compared = 0
    problems = []
    for sheet, source in texts.items():
        for part in re.split(r"(?=^  lesson\()", source, flags=re.M)[1:]:
            lesson = re.match(r"  lesson\('([\d.]+)'", part)[1]
            db = open_database(FILMS, films, None) if sheet == 3 else open_database(FERRIES, ferries, schema) if lesson in ('4.2', '4.3', '4.4') \
                else open_database([], {}, None)
            # The result of the formula or query right above, and whether its rows have an order.
            scope, result, in_order = dict(films), None, False
            for block in blocks(part):
                try:
                    if block.startswith('```'):
                        word, _, code = block[3:-4].partition('\n')
                        if word == 'sql':
                            statements += 1
                            for one in code.split(';'):
                                if one.strip(): cursor = db.execute(one)
                            result, in_order = cursor.fetchall() if cursor.description else None, 'ORDER BY' in code
                    elif block.startswith('|'):
                        if result is None: continue
                        head, rows = table(block.split('\n')); compared += 1
                        if isinstance(result, Relation):
                            assert head == result.columns, f'columns {head}, expected {result.columns}'
                            result = result.rows
                        got = [list(row) for row in result]
                        assert got == rows if in_order else ordered(got) == ordered(rows), f'the table has {rows}, calculated is {got}'
                        result = None
                    else:
                        result, in_order = None, False
                        for text in re.findall('⟦(.+?)⟧', block) if sheet == 3 else []:
                            # Not calculated: schemas, the original task and single signs.
                            if '‹' in text or set(re.findall(r'\w+', text)) & ORIGINAL or ':=' in text or not re.search(r'[πσρ𝒢]\[|←.', text) \
                                or re.search(r'\([RS]\)', text): continue
                            formulas += 1; value = calculate(text, scope)
                            if block.startswith('$$') and '←' not in text: result = value
                except Exception as error: problems.append(f'{lesson}: {block}\n    {type(error).__name__}: {error}')
    print(f'{formulas} formulas and {statements} SQL blocks calculated, {compared} results compared')
    for problem in problems: print('WRONG', problem)
    sys.exit(bool(problems))

if __name__ == '__main__': main()
