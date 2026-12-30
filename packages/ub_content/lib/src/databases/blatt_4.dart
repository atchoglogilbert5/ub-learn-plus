import '../script.dart';

// The material of the sheet, once with the names of the sheet and a text in each language.
const _tables = r'''
| Bahnstation | Fahrplan |
| $⟦‹Name›⟧$ VARCHAR(30) | $⟦‹Fahrzeug›⟧$ CHAR(8) |
| Barrierefrei BOOLEAN | $⟦‹Minute›⟧$ INTEGER |
| Unterirdisch BOOLEAN | Richtung VARCHAR(30) |
| Toiletten INTEGER | Station VARCHAR(30) |

| Straßenbahn | Fahrzeug |
| $⟦‹Linie›⟧$ INTEGER | $⟦‹Fahrzeug›⟧$ CHAR(8) |
| Farbe VARCHAR(10) | Linie INTEGER |
| Strecke VARCHAR | |
''';

const _material = '''
Material: Relationales Schema

$_tables

Anmerkung: Es gibt insgesamt vier Fremdschlüsselbeziehungen.

Sachverhalt: Die Relationen beschreiben Eigenschaften eines vereinfachten Straßenbahnnetzes.

• Bahnstationen erhalten eindeutige Namen (z.B. Hauptbahnhof), haben eine bestimmte Anzahl an Toiletten, und können die Eigenschaften 'barrierefrei' und 'unterirdisch' erfüllen.

• Straßenbahnen werden mit eindeutigen Liniennummern (z.B. Linie 4) gekennzeichnet, haben eine Farbe und befahren eine Strecke (z.B. 'Altenhagen – Milse – Jahnplatz – Sieker').

• Die Relationen Fahrplan und Fahrzeug beschreiben zusammen folgendes: Ein Fahrzeug F der Linie L mit Fahrtrichtung R bedient zur Minute M eine Station S. Die Fahrtrichtung R beschreibt eine existierende Bahnstation. Der Fahrplan bleibt zu jeder Stunde gleich.
''';

const _materialEnglish = '''
Material: relational schema

$_tables

Note: there are four foreign key relationships in total.

Situation: the relations describe properties of a simplified tram network.

• Stations (Bahnstation) get unique names (e.g. Hauptbahnhof), have a certain number of toilets (Toiletten), and can have the properties 'accessible' (Barrierefrei) and 'underground' (Unterirdisch).

• Trams (Straßenbahn) are marked with unique line numbers (e.g. Linie 4), have a colour (Farbe) and run on a route (Strecke, e.g. 'Altenhagen – Milse – Jahnplatz – Sieker').

• The relations Fahrplan (timetable) and Fahrzeug (vehicle) together describe the following: a vehicle F of line L with direction (Richtung) R serves a station S at minute M. The direction R describes an existing station. The timetable stays the same every hour.
''';

const _ferries = r'''
$$ ⟦Harbour(‹name›, accessible, roofed, kiosks)⟧ $$

$$ ⟦Ferry(‹line›, colour, route)⟧ $$

$$ ⟦Ship(‹ship›, line)⟧ $$

$$ ⟦Timetable(‹ship›, ‹minute›, direction, harbour)⟧ $$

A ship of a line calls at a harbour at a certain minute of every hour. The direction is the harbour at which the ship ends its trip.
''';

final databasesBlatt4 = ScriptSheet('SQL', [
  lesson('4.1', 'Creating tables with rules', general: r'''
## Creating a table

`CREATE TABLE` lists the attributes with their domains, followed by the rules. A primary key of one attribute can stand directly behind it, a key of several attributes needs a line of its own.

```sql
CREATE TABLE Hall (
  hall VARCHAR(20) PRIMARY KEY,
  heated BOOLEAN
);
CREATE TABLE Seat (
  hall VARCHAR(20),
  number INTEGER,
  price INTEGER,
  PRIMARY KEY (hall, number),
  FOREIGN KEY (hall) REFERENCES Hall(hall)
);
```

Common domains are `INTEGER`, `BOOLEAN`, `CHAR(8)` for texts of exactly 8 characters and `VARCHAR(30)` for texts of at most 30 characters. A table must exist before another one can refer to it.

## Rules for values

| Rule | Meaning |
| `NOT NULL` | There must be a value |
| `UNIQUE` | No value appears twice |
| `CHECK (P)` | The condition P must not be false |

`NULL` means "unknown". Without `NOT NULL` every attribute may be `NULL`, except in the primary key. A comparison with `NULL` is neither true nor false but unknown, and `CHECK` lets it pass. So `CHECK (price >= 0)` allows prices from 0 on and also an unknown price.

## Conditions for texts

`LENGTH(hall)` gives the number of characters. In some systems it is called `CHAR_LENGTH`. `LIKE` compares a text with a pattern: `_` stands for exactly one character, `%` for any number of characters.

| Condition | Fits |
| `hall LIKE 'H-__'` | H-01, H-XY |
| `hall LIKE '%A%'` | Every text with an A |

Conditions are combined with `AND`, `OR` and `NOT`.

## What happens to references

A foreign key can say what the DBMS does when the row it refers to is deleted or its key changes. Without such a rule the DBMS refuses the change.

| Rule | Effect on the referring rows |
| `ON DELETE CASCADE` | They are deleted too |
| `ON DELETE SET NULL` | Their foreign key becomes `NULL` |
| `ON UPDATE CASCADE` | Their foreign key gets the new value |
''', example: (r'''
Create a table for tickets. The code is the key and has the form T-XXX. Each ticket has a holder. The hall refers to `Hall`; when a hall is deleted, its tickets are deleted.
''', r'''
```sql
CREATE TABLE Ticket (
  code CHAR(5) PRIMARY KEY,
  holder VARCHAR(40) NOT NULL,
  hall VARCHAR(20),
  FOREIGN KEY (hall) REFERENCES Hall(hall)
    ON DELETE CASCADE,
  CHECK (code LIKE 'T-___')
);
```

The rule for deleting stands in the table that refers, not in `Hall`.
'''), worked: ('''
A ferry company uses these relations:

$_ferries

The domains: names, directions and harbours have at most 40 characters, ships exactly 6, colours at most 20, routes any length. `accessible` and `roofed` are truth values, all others are whole numbers.

Create the relations in SQL. Mark all four foreign keys and implement exactly these rules:

a) A harbour has (if known) at most 20 kiosks. The name of a harbour has at least 2 characters. The domain of the attributes `accessible` and `roofed` is {TRUE, FALSE, NULL}.

b) When a harbour is renamed, the attribute `harbour` of the timetable changes too. Timetables whose attribute `direction` refers to a deleted harbour are deleted.

c) Every ferry has a route. Every route is unique. The attribute `line` of a ferry is at most 99. The colour of a ferry can also be NULL.

d) The attribute `ship` has the form MS-XXX, where X stands for any character. It must not contain the letters A and B at the same time. When a ferry is deleted, its ships are marked with NULL.
''', r'''
a) "If known" means that `NULL` is allowed, and `CHECK` lets it pass. A `BOOLEAN` attribute already has exactly the three values TRUE, FALSE and NULL, so it needs no rule.

```sql
CREATE TABLE Harbour (
  name VARCHAR(40) PRIMARY KEY,
  accessible BOOLEAN,
  roofed BOOLEAN,
  kiosks INTEGER,
  CHECK (kiosks <= 20),
  CHECK (LENGTH(name) >= 2)
);
```

b) `Timetable` refers to `Harbour` twice, with a different rule each time. It also refers to `Ship`, so `Ferry` and `Ship` from c) and d) must be created first.

```sql-later
CREATE TABLE Timetable (
  ship CHAR(6),
  minute INTEGER,
  direction VARCHAR(40),
  harbour VARCHAR(40),
  PRIMARY KEY (ship, minute),
  FOREIGN KEY (ship) REFERENCES Ship(ship),
  FOREIGN KEY (direction)
    REFERENCES Harbour(name)
    ON DELETE CASCADE,
  FOREIGN KEY (harbour)
    REFERENCES Harbour(name)
    ON UPDATE CASCADE
);
```

c) "Every ferry has a route" is `NOT NULL`, "every route is unique" is `UNIQUE`. The colour gets no rule.

```sql
CREATE TABLE Ferry (
  line INTEGER PRIMARY KEY,
  colour VARCHAR(20),
  route VARCHAR NOT NULL UNIQUE,
  CHECK (line <= 99)
);
```

d) Three underscores stand for three arbitrary characters. "Not A and B at the same time" is `NOT` in front of the whole pair.

```sql
CREATE TABLE Ship (
  ship CHAR(6) PRIMARY KEY,
  line INTEGER,
  FOREIGN KEY (line) REFERENCES Ferry(line)
    ON DELETE SET NULL,
  CHECK (ship LIKE 'MS-___'),
  CHECK (NOT (ship LIKE '%A%'
    AND ship LIKE '%B%'))
);
```

The four foreign keys are `Timetable.ship`, `Timetable.direction`, `Timetable.harbour` and `Ship.line`. The tables are created in the order Harbour, Ferry, Ship, Timetable.

Conclusion: "exactly" means that no rule is missing and none is added. Translate each sentence into one rule, and decide for each attribute whether `NULL` is allowed.
'''), english: '''
$_materialEnglish

Create the relations above in SQL. Mark all four foreign key relationships and implement exactly the following integrity constraints:

a) A station has (if known) at least 0 toilets. The name of a station has a length of at least 3 characters. The domain of the attributes Barrierefrei and Unterirdisch is {TRUE, FALSE, NULL}.

b) For the attribute Richtung, changes of the referenced station shall cascade. Timetables whose 'Station' attributes refer to removed stations are deleted.

c) Every tram gets a colour. Every colour is unique. The attribute Linie of a tram is at least 1. The route of a tram can also be NULL.

d) The attribute Fahrzeug has the form FN-XX-XX, where X stands for arbitrary characters. The attribute Fahrzeug must not contain the letters Q and R at the same time. When referenced trams are deleted, these are marked with NULL.

Hint: `https://sqlize.online`
''', worksheet: ('Aufgabe 1', '''
$_material

Erzeugen Sie die obigen Relationen in SQL. Kennzeichnen Sie alle vier Fremdschlüsselbeziehungen und implementieren Sie exakt die folgenden Integritätsbedingungen:

a) Eine Bahnstation hat (sofern bekannt) mindestens 0 Toiletten. Der Name einer Bahnstation hat eine Länge von mindestens 3 Zeichen. Der Wertebereich der Attribute Barrierefrei und Unterirdisch ist {TRUE, FALSE, NULL}.

b) Für das Attribut Richtung sollen Änderungen auf der referenzierten Bahnstation kaskadieren. Fahrpläne, deren 'Station'-Attribute auf entfernte Bahnstationen verweisen, werden gelöscht.

c) Jede Straßenbahn erhält eine Farbe. Jede Farbe ist einzigartig. Das Attribut Linie einer Straßenbahn ist mindestens 1. Die Strecke einer Straßenbahn kann auch NULL sein.

d) Das Attribut Fahrzeug hat die Form FN-XX-XX, wobei X beliebige Zeichen darstellen. Das Attribut Fahrzeug darf nicht gleichzeitig die Buchstaben Q und R enthalten. Beim Löschen von referenzierten Bahnen werden diese mit NULL gekennzeichnet.

Hinweis: `https://sqlize.online`
''')),

  lesson('4.2', 'Queries with groups and subqueries', general: '''
## Joining the right tables

The examples use the ferry company:

$_ferries

`NATURAL JOIN` connects tables by all columns with the same name. The line of a trip is not in `Timetable`, but the ship is, so `Ship` lies between the two:

```sql
SELECT DISTINCT line
FROM Timetable NATURAL JOIN Ship
WHERE harbour = 'Wedel';
```

| line |
| 2 |

`DISTINCT` is needed, because several ships of a line can call at the same harbour.

## Counting different values

`COUNT(*)` counts rows, `COUNT(DISTINCT harbour)` counts different harbours. A ship that calls at Altona twice an hour gives two rows but only one harbour.

## Questions with "all"

SQL has no division. Instead one says the same with a double negation: "a line calls at all harbours" means "there is no harbour at which it does not call". `NOT EXISTS` is true when the subquery has no rows.

```sql
SELECT f.line
FROM Ferry f
WHERE NOT EXISTS (
  SELECT name FROM Harbour
  EXCEPT
  SELECT t.harbour
  FROM Timetable t NATURAL JOIN Ship s
  WHERE s.line = f.line
);
```

| line |
| 2 |

The subquery contains the harbours that are missing for the line. The inner query uses `f.line` of the outer one, so it is calculated for every ferry again.

## Comparing with an average

An average of counts needs two steps. `WITH` gives the first result a name, so that the main query can use it twice.

```sql
WITH Calls(ship, n) AS (
  SELECT ship, COUNT(*)
  FROM Timetable
  GROUP BY ship
)
SELECT ship
FROM Calls
WHERE n > (SELECT AVG(n) FROM Calls)
ORDER BY ship;
```

| ship |
| MS-ADA |
| MS-IDA |

`ORDER BY` sorts the result, ascending unless `DESC` follows.
''', example: (r'''
How many ships does each line have? Lines without a ship should appear with 0.
''', r'''
A normal join would drop the lines without a ship. `LEFT JOIN` keeps every row of the left table and fills the missing columns with `NULL`. `COUNT(ship)` does not count `NULL`.

```sql
SELECT Ferry.line, COUNT(Ship.ship)
FROM Ferry LEFT JOIN Ship
  ON Ferry.line = Ship.line
GROUP BY Ferry.line;
```

| line | COUNT(ship) |
| 1 | 1 |
| 2 | 2 |
| 3 | 1 |
'''), worked: ('''
Write these queries in SQL.

$_ferries

a) Find all roofed harbours with at most one kiosk.

b) Find all harbours that are served by line 3 or by a red ferry.

c) Find for each harbour the number of different lines that call at it.

d) Find all lines that call at all harbours.

e) Find all harbours that are served less often than the average (per hour). Sort the results by name in ascending order.

You can check your answers with these data:

| name | accessible | roofed | kiosks |
| Altona | TRUE | TRUE | 3 |
| Blankenese | FALSE | FALSE | 1 |
| Finkenwerder | TRUE | TRUE | 1 |
| Wedel | FALSE | TRUE | NULL |

| line | colour | route |
| 1 | red | Altona – Finkenwerder |
| 2 | green | Altona – Wedel |
| 3 | blue | Altona – Blankenese |

| ship | line |
| MS-ADA | 1 |
| MS-IDA | 2 |
| MS-KIM | 2 |
| MS-LEO | 3 |

| ship | minute | direction | harbour |
| MS-ADA | 5 | Finkenwerder | Altona |
| MS-ADA | 20 | Finkenwerder | Finkenwerder |
| MS-ADA | 45 | Altona | Altona |
| MS-IDA | 10 | Wedel | Altona |
| MS-IDA | 22 | Wedel | Finkenwerder |
| MS-IDA | 34 | Wedel | Blankenese |
| MS-IDA | 50 | Wedel | Wedel |
| MS-KIM | 30 | Wedel | Altona |
| MS-KIM | 42 | Wedel | Finkenwerder |
| MS-LEO | 15 | Blankenese | Altona |
| MS-LEO | 35 | Blankenese | Blankenese |
''', r'''
a) Both conditions concern one table. Wedel is roofed, but its number of kiosks is unknown, so the condition is not true.

```sql
SELECT name
FROM Harbour
WHERE roofed = TRUE AND kiosks <= 1;
```

| name |
| Finkenwerder |

b) The colour is in `Ferry`, the harbour in `Timetable`, and `Ship` connects them. The line is in `Ferry` too.

```sql
SELECT DISTINCT harbour
FROM Timetable NATURAL JOIN Ship
  NATURAL JOIN Ferry
WHERE line = 3 OR colour = 'red';
```

| harbour |
| Altona |
| Blankenese |
| Finkenwerder |

c) One group per harbour. `DISTINCT` is necessary, because line 2 calls at Altona with two ships.

```sql
SELECT harbour, COUNT(DISTINCT line)
FROM Timetable NATURAL JOIN Ship
GROUP BY harbour;
```

| harbour | COUNT(DISTINCT line) |
| Altona | 3 |
| Blankenese | 2 |
| Finkenwerder | 2 |
| Wedel | 1 |

Harbours without any trip do not appear. If they should be shown with 0, start with `Harbour` and use `LEFT JOIN`.

d) Say it with a double negation: there is no harbour at which the line does not call.

```sql
SELECT f.line
FROM Ferry f
WHERE NOT EXISTS (
  SELECT name FROM Harbour
  EXCEPT
  SELECT t.harbour
  FROM Timetable t NATURAL JOIN Ship s
  WHERE s.line = f.line
);
```

| line |
| 2 |

A shorter way compares two numbers: the harbours of the line and all harbours.

```sql
SELECT line
FROM Timetable NATURAL JOIN Ship
GROUP BY line
HAVING COUNT(DISTINCT harbour) =
  (SELECT COUNT(*) FROM Harbour);
```

| line |
| 2 |

e) Each row of `Timetable` is one call per hour. First count the calls of each harbour, then compare them with their average. Here the counts are 5, 2, 3 and 1, and the average is 2.75.

```sql
WITH Calls(harbour, n) AS (
  SELECT harbour, COUNT(*)
  FROM Timetable
  GROUP BY harbour
)
SELECT harbour
FROM Calls
WHERE n < (SELECT AVG(n) FROM Calls)
ORDER BY harbour ASC;
```

| harbour |
| Blankenese |
| Wedel |

Conclusion: first mark the needed columns and find the tables that connect them. Then look for the key words: "different" needs `DISTINCT`, "for each" needs `GROUP BY`, "all" needs a double negation, and "than the average" needs a count before the average.
'''), english: '''
$_materialEnglish

Write the following queries in SQL. Use only the keywords from the lecture.

a) Determine all underground stations with at least two toilets.

b) Determine all stations that are served by Linie 4 or by a yellow tram.

c) Determine for each tram the number of different stations served.

d) Determine all stations that are served by all lines.

e) Determine all stations that are served more often than average (per hour). Sort the results by station name in descending order.
''', worksheet: ('Aufgabe 2', '''
$_material

Schreiben Sie die folgenden Anfragen in SQL. Nutzen Sie nur die Schlüsselwörter aus der Vorlesung.

a) Bestimmen Sie alle unterirdischen Stationen mit mindestens zwei Toiletten.

b) Bestimmen Sie alle Stationen, die von der Linie 4 oder einer gelben Bahn bedient werden.

c) Bestimmen Sie pro Straßenbahn die Anzahl der verschiedenen, bedienten Stationen.

d) Bestimmen Sie alle Stationen, welche von allen Linien bedient werden.

e) Bestimmen Sie alle Stationen, die überdurchschnittlich häufig bedient werden (pro Stunde). Sortieren Sie die Ergebnisse absteigend nach Stationsnamen.
''')),

  lesson('4.3', 'Changing data and tables', general: '''
## Changing the content

The examples use the ferry company again:

$_ferries

`DELETE` removes rows and `UPDATE` changes values. Both have the same `WHERE` as a query. Without `WHERE` they change every row of the table.

```sql
UPDATE Harbour
SET accessible = TRUE
WHERE name = 'Wedel';

DELETE FROM Timetable
WHERE minute >= 50;
```

The new value may depend on the old one, as in `SET kiosks = kiosks + 1`. If the old value is `NULL`, the new one is `NULL` too.

## Conditions on several rows

A condition in `WHERE` looks at one row at a time. No single row of the timetable has two harbours, so `harbour = 'Altona' AND harbour = 'Wedel'` is never true. "Both" needs one subquery for each harbour:

```sql
SELECT ship FROM Ship
WHERE ship IN (
  SELECT ship FROM Timetable
  WHERE harbour = 'Altona')
AND ship IN (
  SELECT ship FROM Timetable
  WHERE harbour = 'Blankenese');
```

| ship |
| MS-IDA |
| MS-LEO |

## Changing the structure

`ALTER TABLE` changes an existing table and keeps its rows. A new column contains `NULL` in all of them.

| Command | Effect |
| `ALTER TABLE Ship ADD built INTEGER` | New column |
| `ALTER TABLE Ship DROP COLUMN built` | Removes the column |
| `ALTER TABLE Ship ADD CHECK (P)` | New rule; all existing rows must fulfil it |
| `DROP TABLE Ship` | Removes the table with all rows |

`DELETE FROM Ship` is different from `DROP TABLE Ship`: the first one empties the table, the second one removes it from the schema.

## Removing a table that others refer to

If foreign keys refer to a table, most systems refuse `DROP TABLE`. One can first remove the tables that refer to it, or write `DROP TABLE Ship CASCADE`, which removes the foreign keys but keeps the other tables.
''', example: (r'''
All ships whose name begins with MS-K now belong to line 3. Write the statement.
''', r'''
```sql
UPDATE Ship
SET line = 3
WHERE ship LIKE 'MS-K%';
```

`SET` contains the new value, `WHERE` chooses the rows.
'''), worked: ('''
Carry out these changes in the database of the ferry company:

$_ferries

a) Delete all ferries that call at both the harbour Altona and the harbour Finkenwerder.

b) Double the number of kiosks of all roofed harbours.

c) Add an attribute `seats` to the table `Ship`.

d) Remove the attribute `seats` from the table `Ship`.

e) Add a sensible `CHECK` condition to the table `Ferry`.

f) Delete the table `Ship`.
''', r'''
a) "Ferry" means a line here, so the rows are deleted from `Ferry`. The two harbours stand in different rows of the timetable, so each needs its own subquery.

```sql
DELETE FROM Ferry
WHERE line IN (
  SELECT line
  FROM Ship NATURAL JOIN Timetable
  WHERE harbour = 'Altona')
AND line IN (
  SELECT line
  FROM Ship NATURAL JOIN Timetable
  WHERE harbour = 'Finkenwerder');
```

Lines 1 and 2 are deleted. With `ON DELETE SET NULL` from 4.1 their ships stay, without a line.

b) Unknown numbers stay unknown.

```sql
UPDATE Harbour
SET kiosks = kiosks * 2
WHERE roofed = TRUE;
```

c) A new attribute needs a name and a domain.

```sql
ALTER TABLE Ship ADD seats INTEGER;
```

d) Now only the name is needed.

```sql
ALTER TABLE Ship DROP COLUMN seats;
```

e) Line numbers begin with 1. The rule is about one row, so `CHECK` can test it.

```sql-later
ALTER TABLE Ferry ADD CHECK (line >= 1);
```

f) `Timetable` refers to `Ship`, so the foreign key has to go first. `CASCADE` removes it together with the table.

```sql-later
DROP TABLE Ship CASCADE;
```

Conclusion: a), b) change the instance and belong to the DML, c) to f) change the schema and belong to the DDL.
'''), english: '''
$_materialEnglish

Now carry out the following changes:

a) Delete all trams that serve both the station Jahnplatz and the station Nordpark.

b) Increase the number of toilets of all underground stations by 2.

c) Extend the table Fahrzeug by an attribute 'Baujahr' (year of construction).

d) Remove the attribute 'Baujahr' from the table Fahrzeug.

e) Extend the table Fahrplan by a sensible CHECK condition.

f) Delete the table Bahnstation.

Hint: `ALTER TABLE r ADD CHECK (P);`
''', worksheet: ('Aufgabe 3', '''
$_material

Führen Sie nun die folgenden Änderungen durch:

a) Löschen Sie alle Straßenbahnen, die sowohl die Station Jahnplatz als auch die Station Nordpark bedienen.

b) Erhöhen Sie die Anzahl der Toiletten aller unterirdischen Stationen um 2.

c) Erweitern Sie die Tabelle Fahrzeug um ein Attribut 'Baujahr'.

d) Entfernen Sie das Attribut 'Baujahr' aus der Tabelle Fahrzeug.

e) Erweitern Sie die Tabelle Fahrplan um eine sinnvolle CHECK-Bedingung.

f) Löschen Sie die Tabelle Bahnstation.

Hinweis: `ALTER TABLE r ADD CHECK (P);`
''')),

  lesson('4.4', 'Joining a table with itself', general: '''
## Two rows of the same table

A trip from one harbour to another consists of two rows of the timetable: the departure at the first harbour and the arrival at the second one. To compare two rows, the same table is listed twice in `FROM`, with two different names.

$_ferries

```sql
SELECT a.ship, a.minute, b.minute
FROM Timetable a, Timetable b
WHERE a.ship = b.ship
  AND a.harbour = 'Altona'
  AND b.harbour = 'Blankenese'
  AND a.minute < b.minute;
```

| ship | minute | minute |
| MS-IDA | 10 | 34 |
| MS-LEO | 15 | 35 |

Read `a` as "the departure" and `b` as "the arrival". Every column needs its prefix, because both tables have the same columns.

## Which conditions are needed

Without conditions every departure is combined with every arrival. Ask what makes a pair a real trip:

| Condition | Why |
| Same ship | Nobody has to change |
| Same direction | The ship has not turned round in between |
| Departure before arrival | The trip goes in the right direction |
| Start and destination | The wanted harbours |

## Naming and sorting the columns

`AS` gives a column of the result a new name, and `ORDER BY` can use it.

```sql
SELECT name AS stop, kiosks AS shops
FROM Harbour
WHERE kiosks IS NOT NULL
ORDER BY shops DESC, stop;
```

| stop | shops |
| Altona | 3 |
| Blankenese | 1 |
| Finkenwerder | 1 |
''', example: (r'''
Find all pairs of different ships that belong to the same line. Each pair should appear once.
''', r'''
The table `Ship` is needed twice. The condition `a.ship < b.ship` prevents a pair of a ship with itself and the same pair in reversed order.

```sql
SELECT a.ship, b.ship, a.line
FROM Ship a, Ship b
WHERE a.line = b.line
  AND a.ship < b.ship;
```

| ship | ship | line |
| MS-IDA | MS-KIM | 2 |
'''), worked: ('''
Write an SQL query that finds all direct connections between [start] and [destination] that arrive at the moment [latest] or earlier. Sort the results by [departure] in descending order.

$_ferries

The result is a table with these attributes, here for `[Altona → Finkenwerder, latest = 45]`:

| start | departure | line | direction | destination | arrival |
| Altona | 30 | 2 | Wedel | Finkenwerder | 42 |
| Altona | 10 | 2 | Wedel | Finkenwerder | 22 |
| Altona | 5 | 1 | Finkenwerder | Finkenwerder | 20 |

Assume that all times lie in the same hour: `XX:00 ≤ departure < arrival ≤ latest ≤ XX:59`
''', r'''
Step 1 — The rows. Each result needs a departure and an arrival, so `Timetable` appears twice, as `a` and `b`. The line is in `Ship`.

Step 2 — The connections between the tables: `a.ship = b.ship` for a direct trip, `a.direction = b.direction` for one and the same trip, and `a.ship = s.ship` for the line.

Step 3 — The wishes of the passenger: start, destination, and an arrival at minute 45 or earlier. The departure lies before the arrival.

Step 4 — The columns get the names of the table, and the latest departure comes first.

```sql
SELECT a.harbour AS start,
  a.minute AS departure,
  s.line,
  a.direction,
  b.harbour AS destination,
  b.minute AS arrival
FROM Timetable a, Timetable b, Ship s
WHERE a.ship = b.ship
  AND a.ship = s.ship
  AND a.direction = b.direction
  AND a.harbour = 'Altona'
  AND b.harbour = 'Finkenwerder'
  AND a.minute < b.minute
  AND b.minute <= 45
ORDER BY departure DESC;
```

| start | departure | line | direction | destination | arrival |
| Altona | 30 | 2 | Wedel | Finkenwerder | 42 |
| Altona | 10 | 2 | Wedel | Finkenwerder | 22 |
| Altona | 5 | 1 | Finkenwerder | Finkenwerder | 20 |

Conclusion: one `WHERE` is enough. It contains three kinds of conditions: those that connect the tables, those that fix the two places, and those for the times.
'''), english: '''
$_materialEnglish

Write an SQL query to find all direct connections between [Start] and [Ziel] from a moment [Bereit] on. Sort the results found (ascending) by [Ankunft]. Create a table with the following attributes:

| Start | Abfahrt | Linie | Richtung | Ziel | Ankunft |
| Rathaus | 10 | 4 | Lohmannshof | Universität | 17 |
| Rathaus | 30 | 4 | Lohmannshof | Universität | 37 |
| Rathaus | 50 | 4 | Lohmannshof | Universität | 57 |

Example for `[Rathaus → Universität, Bereit_Minute = 5]`

Make the following assumption (ready, departure, arrival): `XX:00 ≤ Bereit ≤ Abfahrt < Ankunft ≤ XX:59`

Hint: you only need one WHERE clause.
''', worksheet: ('Aufgabe 4', '''
$_material

Schreiben Sie eine SQL-Anfrage zur Ermittlung aller Direktverbindungen zwischen [Start] und [Ziel] ab einem Moment [Bereit]. Sortieren Sie die ermittelten Ergebnisse (aufsteigend) nach [Ankunft]. Erzeugen Sie eine Tabelle mit folgenden Attributen:

| Start | Abfahrt | Linie | Richtung | Ziel | Ankunft |
| Rathaus | 10 | 4 | Lohmannshof | Universität | 17 |
| Rathaus | 30 | 4 | Lohmannshof | Universität | 37 |
| Rathaus | 50 | 4 | Lohmannshof | Universität | 57 |

Beispiel für `[Rathaus → Universität, Bereit_Minute = 5]`

Machen Sie folgende Annahme: `XX:00 ≤ Bereit ≤ Abfahrt < Ankunft ≤ XX:59`

Hinweis: Sie benötigen nur eine WHERE-Klausel.
''')),
]);
