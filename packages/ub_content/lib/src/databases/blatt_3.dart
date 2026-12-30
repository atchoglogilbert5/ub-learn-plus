import '../script.dart';

// The material of the sheet, the same in both languages.
const _material = r'''
| Person | Buch | Review |
| $⟦‹PersonID›⟧$ INTEGER | $⟦‹ISBN›⟧$ INTEGER | $⟦‹PersonID›⟧$ INTEGER |
| Name TEXT | Autor INTEGER | $⟦‹ISBN›⟧$ INTEGER |
| Alter INTEGER | Titel TEXT | Inhalt TEXT |
| E-Mail TEXT | Seiten INTEGER | Sterne INTEGER |
''';

const _films = r'''
$$ ⟦Person(‹personID›, name, age, city)⟧ $$

$$ ⟦Film(‹filmID›, director, title, minutes)⟧ $$

$$ ⟦Rating(‹personID›, ‹filmID›, text, stars)⟧ $$

`Film.director` is a foreign key that refers to `Person`.
''';

// tool/check_databases.py reads these tables and calculates every answer with them.
const _filmData = '''
| personID | name | age | city |
| 1 | Ada | 31 | Bonn |
| 2 | Ben | 24 | Kiel |
| 3 | Cem | 24 | Bonn |
| 4 | Dana | 45 | Ulm |

| filmID | director | title | minutes |
| 10 | 1 | Dust | 95 |
| 11 | 1 | Rain | 50 |
| 12 | 4 | Fog | 140 |
| 13 | 4 | Ice | 28 |
| 14 | 2 | Storm | 140 |
| 15 | 1 | Snow | 80 |

| personID | filmID | text | stars |
| 1 | 12 | Long | 6 |
| 1 | 13 | Fine | 7 |
| 2 | 10 | Great | 10 |
| 2 | 12 | Slow | 5 |
| 2 | 13 | Short | 9 |
| 3 | 10 | Weak | 2 |
| 3 | 13 | Cold | 4 |
| 4 | 12 | Dark | 4 |
| 4 | 13 | Mine | 8 |
''';

const _abstract = '''
```er
attribute D 1 0
key A 3 0
key C 0 1
entity E2 1 1
relation R1 2 1
entity E1 3 1
attribute B 4 1
identifying R2 1 2.1
attribute H 2 2.1
isa ISA 3 2.1
attribute I 4 2.1
multi G 0 3.2
weak E3 1 3.2
relation R3 2 3.2
entity E4 3 3.2
attribute K 4 3.2
attribute F 0 4.2
partial E 1 4.2
attribute M 2 4.2
attribute L 3 4.2
attribute J 4 4.2
E2 -- D
E2 -- C
E2 [1..1] -- R1
E1 [1..1] -- R1
E1 -- A
E1 -- B
E2 [1..*] -- R2
E3 [1..1] -- R2
E3 -- G
E3 -- F
E3 -- E
E3 [1..*] -- R3
E4 [1..*] -- R3
R3 -- H
E1 -- ISA
ISA -- E4
E4 -- K
K -- I
K -- J
E4 -- L
E4 -- M
```
''';

final databasesBlatt3 = ScriptSheet('Relational algebra', [
  lesson('3.1', 'Reading relational algebra', general: '''
## Relations are sets

Relational algebra calculates with whole relations. Each operation takes one or two relations and returns a new one. A relation is a set, so equal rows appear only once and have no order.

The examples in this section use these relations:

$_films

## Selection and projection

The selection ${r'$⟦σ⟧$'} keeps the rows that fulfil a condition. The projection ${r'$⟦π⟧$'} keeps only the named columns, and equal rows melt into one.

${r'$$ ⟦π[title](σ[minutes ≥ 90](Film))⟧ $$'}

These are the titles of all films with at least 90 minutes.

## Product and natural join

The product ${r'$⟦Person × Film⟧$'} combines every row of the first relation with every row of the second. Usually a selection follows that keeps the matching pairs.

The natural join ${r'$⟦Film ⋈ Rating⟧$'} combines only rows that agree in all columns with the same name, here in filmID. Rows without a partner disappear: a film without a rating is not in the result.

## Union, intersection and difference

These operations need two relations with the same columns. The difference ${r'$⟦A − B⟧$'} contains the rows of A that are not in B. It is the usual way to express "never" or "without":

${r'$$ ⟦π[filmID](Film) − π[filmID](Rating)⟧ $$'}

These are the films without any rating.

## Renaming

${r'$⟦ρ[T(a, b)](R)⟧$'} gives the relation R the new name T and its columns the new names a and b. This is needed when names collide or when two columns should have the same name for a natural join.

## Aggregation

The operator ${r'$⟦𝒢⟧$'} calculates count, sum, avg, min or max. On its left stand the columns by which the rows are grouped. Without them all rows form one group.

${r'$$ ⟦[director]𝒢[count(filmID)](Film)⟧ $$'}

This is the number of films of each director. The new column is called count(filmID).

## Division

${r'$⟦R ÷ S⟧$'} answers questions with "all". It contains the values of R that are combined with every row of S.

${r'$$ ⟦π[personID, filmID](Rating) ÷ π[filmID](Film)⟧ $$'}

These are the persons who have rated all films.
''', example: (r'''
Describe the result:

$$ ⟦π[city](Person ⋈ π[personID](Rating))⟧ $$
''', r'''
Read from the inside out. The inner projection gives the numbers of all persons who have written a rating. The join adds their data. The outer projection keeps the city.

So the result contains the cities of all persons who have written at least one rating, and each city only once.
'''), worked: ('''
Describe the results of the queries briefly and precisely.

$_films

a) ${r'$⟦π[title, minutes](Film ⋈ Rating)⟧$'}

b) ${r'$⟦π[name, city](σ[personID = director ∧ minutes < 60](Person × Film))⟧$'}

c) ${r'$⟦π[personID](Person) − π[personID](σ[stars ≤ 2 ∨ stars ≥ 9](Rating))⟧$'}

d) ${r'$⟦𝒢[count(filmID)](π[filmID, personID](Rating) ÷ π[personID](Person))⟧$'}

e) ${r'$⟦π[title](σ[minutes = total](Film ⋈ ρ[T(filmID, total)]([filmID]𝒢[sum(stars)](Rating))))⟧$'}

f) The last query has three steps:

${r'$$ ⟦A ← σ[age = min(age)](Person × 𝒢[min(age)](Person))⟧ $$'}

${r'$$ ⟦B ← 𝒢[min(age), max(stars)](Rating ⋈ A)⟧ $$'}

${r'$$ ⟦π[text](σ[age = min(age) ∧ stars = max(stars)](Person ⋈ Rating × B))⟧ $$'}

You can check your answers with these data:

$_filmData
''', r'''
a) The titles and lengths of all films with at least one rating. The join removes films without a rating, and a film with several ratings appears only once.

$$ ⟦π[title, minutes](Film ⋈ Rating)⟧ $$

| title | minutes |
| Dust | 95 |
| Fog | 140 |
| Ice | 28 |

b) The names and cities of all directors with at least one film shorter than 60 minutes. The condition `personID = director` turns the product into the pairs "person and own film".

$$ ⟦π[name, city](σ[personID = director ∧ minutes < 60](Person × Film))⟧ $$

| name | city |
| Ada | Bonn |
| Dana | Ulm |

c) The numbers of all persons who have never given a rating with at most 2 or at least 9 stars. Persons without any rating belong to them too.

$$ ⟦π[personID](Person) − π[personID](σ[stars ≤ 2 ∨ stars ≥ 9](Rating))⟧ $$

| personID |
| 1 |
| 4 |

d) The number of films that have been rated by all persons. The division gives these films, the aggregation counts them.

$$ ⟦𝒢[count(filmID)](π[filmID, personID](Rating) ÷ π[personID](Person))⟧ $$

| count(filmID) |
| 1 |

e) The titles of all films whose length in minutes is equal to the sum of all their stars. The aggregation adds the stars of each film, and the renaming calls this sum total.

$$ ⟦π[title](σ[minutes = total](Film ⋈ ρ[T(filmID, total)]([filmID]𝒢[sum(stars)](Rating))))⟧ $$

| title |
| Ice |

f) The texts of the best ratings that the youngest persons have written. A contains the youngest persons. B contains their age and the highest number of stars that any of them has given. The last step finds the ratings with both values.

$$ ⟦A ← σ[age = min(age)](Person × 𝒢[min(age)](Person))⟧ $$

$$ ⟦B ← 𝒢[min(age), max(stars)](Rating ⋈ A)⟧ $$

$$ ⟦π[text](σ[age = min(age) ∧ stars = max(stars)](Person ⋈ Rating × B))⟧ $$

| text |
| Great |

Conclusion: read from the inside out and say in one sentence what a single row means. Then describe the result without the names of the operators. Look twice at rows that can be missing: a join drops them, a difference keeps them.
'''), english: '''
Material: relational schema

$_material

The attribute `<Buch.Autor>` refers to the relation `<Person>` as a foreign key.

Describe the results of the following queries briefly and precisely.

a) ${r'$⟦π[PersonID, E-Mail](Person ⋈ Review)⟧$'}

b) ${r'$⟦π[Name, Alter](σ[PersonID = Autor ∧ Seiten ≥ 100](Person × Buch))⟧$'}

c) ${r'$⟦π[ISBN](Buch) − π[ISBN](σ[Sterne ≥ 3 ∧ Sterne ≤ 7](Review))⟧$'}

d) ${r'$⟦𝒢[count(PersonID)](π[PersonID, ISBN](Review) ÷ π[ISBN](Buch))⟧$'}

e) ${r'$⟦π[Name](σ[Alter = Total](Person ⋈ ρ[T(PersonID, Total)]([Autor]𝒢[sum(Seiten)](Buch))))⟧$'}

f) This query has three steps:

${r'$$ ⟦A := σ[Seiten = max(Seiten)](Buch × 𝒢[max(Seiten)](Buch))⟧ $$'}

${r'$$ ⟦B := 𝒢[max(Seiten), min(Sterne)](Review ⋈ A)⟧ $$'}

${r'$$ ⟦π[Inhalt](σ[Seiten = max(Seiten) ∧ Sterne = min(Sterne)](Buch ⋈ Review × B))⟧ $$'}
''', worksheet: ('Aufgabe 1', '''
Material: Relationales Schema

$_material

Das Attribut `<Buch.Autor>` referenziert die Relation `<Person>` als Fremdschlüssel.

Beschreiben Sie die Ergebnisse der folgenden Anfragen knapp und präzise.

a) ${r'$⟦π[PersonID, E-Mail](Person ⋈ Review)⟧$'}

b) ${r'$⟦π[Name, Alter](σ[PersonID = Autor ∧ Seiten ≥ 100](Person × Buch))⟧$'}

c) ${r'$⟦π[ISBN](Buch) − π[ISBN](σ[Sterne ≥ 3 ∧ Sterne ≤ 7](Review))⟧$'}

d) ${r'$⟦𝒢[count(PersonID)](π[PersonID, ISBN](Review) ÷ π[ISBN](Buch))⟧$'}

e) ${r'$⟦π[Name](σ[Alter = Total](Person ⋈ ρ[T(PersonID, Total)]([Autor]𝒢[sum(Seiten)](Buch))))⟧$'}

f) Diese Anfrage hat drei Schritte:

${r'$$ ⟦A := σ[Seiten = max(Seiten)](Buch × 𝒢[max(Seiten)](Buch))⟧ $$'}

${r'$$ ⟦B := 𝒢[max(Seiten), min(Sterne)](Review ⋈ A)⟧ $$'}

${r'$$ ⟦π[Inhalt](σ[Seiten = max(Seiten) ∧ Sterne = min(Sterne)](Buch ⋈ Review × B))⟧ $$'}
''')),

  lesson('3.2', 'Writing relational algebra', general: '''
## Building an expression step by step

Long expressions become clear when they are split into steps. The arrow ${r'$⟦←⟧$'} gives a result a name, and the next step uses this name.

First ask which relations contain the wanted columns and the columns of the conditions. Join these. Then select, group if necessary, and project at the end.

## The largest value with an aggregation

An aggregation returns only the number, not the row to which it belongs. So one combines the number with the relation again and keeps the rows with this value. The youngest persons are:

${r'$$ ⟦σ[age = min(age)](Person × 𝒢[min(age)](Person))⟧ $$'}

If several rows have the same value, all of them are in the result.

## The largest value without an aggregation

A row has the smallest value exactly when no other row has a smaller one. One finds first all rows for which a smaller one exists, and subtracts them.

${r'$$ ⟦A ← ρ[S(other)](π[age](Person))⟧ $$'}

${r'$$ ⟦π[age](Person) − π[age](σ[age > other](Person × A))⟧ $$'}

## Most and fewest

"The most films" needs two aggregations: first count per group, then take the maximum of the counts. Renaming gives the count a short name.

${r'$$ ⟦C ← ρ[C(director, n)]([director]𝒢[count(filmID)](Film))⟧ $$'}

${r'$$ ⟦π[director](σ[n = max(n)](C × 𝒢[max(n)](C)))⟧ $$'}

## Projections before an aggregation

A projection removes equal rows. If two films of a director have the same length, ${r'$⟦π[director, minutes](Film)⟧$'} contains this length only once, and a sum or an average becomes wrong. So aggregate over the whole relation.
''', example: (r'''
Find the titles of all films that Ada has rated.
''', r'''
The title is in Film, the name in Person, and Rating connects both. Ada is selected first, so that only her ratings are left.

$$ ⟦A ← π[personID](σ[name = 'Ada'](Person))⟧ $$

$$ ⟦π[title](Film ⋈ Rating ⋈ A)⟧ $$

Person and Film have no common column, so the order of the joins does not matter for the result, as long as Rating is there.
'''), worked: ('''
Write relational expressions for these queries.

$_films

a) Find the directors of the shortest films. Do not use an aggregate function.

b) Find the directors of the longest films. Use the maximum function.

c) Find the persons with the most ratings.

d) For each director with at least one film that has no rating below 5 stars, find the average length of these films.

e) Find the average number of stars of each rated film.

f) Find the texts of the worst ratings of the shortest films.

The results in the solution belong to the data in 3.1.
''', r'''
a) First collect the lengths under a new name. Then find all films for which a shorter one exists, and subtract them from all films.

$$ ⟦A ← ρ[S(other)](π[minutes](Film))⟧ $$

$$ ⟦B ← π[filmID](σ[minutes > other](Film × A))⟧ $$

$$ ⟦π[director](Film ⋈ (π[filmID](Film) − B))⟧ $$

| director |
| 4 |

b) Combine each film with the largest length and keep those that have it. Two films are 140 minutes long, so there are two directors.

$$ ⟦π[director](σ[minutes = max(minutes)](Film × 𝒢[max(minutes)](Film)))⟧ $$

| director |
| 2 |
| 4 |

c) Count the ratings of each person, then compare each count with the largest one.

$$ ⟦A ← ρ[C(personID, n)]([personID]𝒢[count(filmID)](Rating))⟧ $$

$$ ⟦π[personID](σ[n = max(n)](A × 𝒢[max(n)](A)))⟧ $$

| personID |
| 2 |

d) "No rating below 5" is a difference: all films minus the films that have such a rating. Then group the remaining films by director. A director without such a film does not appear, as the task demands.

$$ ⟦A ← π[filmID](Film) − π[filmID](σ[stars < 5](Rating))⟧ $$

$$ ⟦[director]𝒢[avg(minutes)](Film ⋈ A)⟧ $$

| director | avg(minutes) |
| 1 | 65 |
| 2 | 140 |

e) One group per film. No projection before it, because two equal numbers of stars must both count.

$$ ⟦[filmID]𝒢[avg(stars)](Rating)⟧ $$

| filmID | avg(stars) |
| 10 | 6 |
| 12 | 5 |
| 13 | 7 |

f) First the shortest films, then their ratings, then the ratings with the fewest stars among them.

$$ ⟦A ← σ[minutes = min(minutes)](Film × 𝒢[min(minutes)](Film))⟧ $$

$$ ⟦B ← Rating ⋈ A⟧ $$

$$ ⟦π[text](σ[stars = min(stars)](B × 𝒢[min(stars)](B)))⟧ $$

| text |
| Cold |

Conclusion: translate the key words. "Without" and "never" become a difference, "each" becomes a group, "the most" becomes a count followed by a maximum, and "of the shortest" is a step of its own before the rest.
'''), english: '''
Material: relational schema

$_material

The attribute `<Buch.Autor>` refers to the relation `<Person>` as a foreign key.

Formulate relational expressions for the following queries:

a) Determine the authors with the longest books. Do not use aggregate functions for this.

b) Determine the authors with the shortest books. Use the minimum function for this.

c) Determine the authors with the most books.

d) For each author who has written at least one book without a review, determine the sum of the pages of their books without reviews.

e) Determine the average number of pages per book for all authors.

f) Determine the contents of the best reviews of the shortest books.
''', worksheet: ('Aufgabe 2', '''
Material: Relationales Schema

$_material

Das Attribut `<Buch.Autor>` referenziert die Relation `<Person>` als Fremdschlüssel.

Formulieren Sie relationale Ausdrücke zu folgenden Anfragen:

a) Bestimmen Sie die Autoren mit den längsten Büchern. Verwenden Sie dafür keine Aggregationsfunktionen.

b) Bestimmen Sie die Autoren mit den kürzesten Büchern. Verwenden Sie dafür die Minimum-Funktion.

c) Bestimmen Sie die Autoren mit den meisten Büchern.

d) Bestimmen Sie für jeden Autor, der mindestens ein Buch ohne Review verfasst hat, die Summe der Seiten seiner Bücher ohne Reviews.

e) Bestimmen Sie die durchschnittliche Anzahl an Seiten pro Buch für alle Autoren.

f) Bestimmen Sie die Inhalte der besten Reviews zu den kürzesten Büchern.
''')),

  lesson('3.3', 'From an E-R diagram to relations', general: r'''
## Entity sets and attributes

| In the diagram | In the relational model |
| Strong entity set | A relation with its attributes and the same key |
| Composite attribute | Only its parts |
| Multivalued attribute | A relation of its own: key of the entity set and the value, both together are the key |
| Weak entity set | A relation with the key of the owner; key of the owner and discriminator are the key |
| Special set below ISA | A relation with the key of the general set and its own attributes |

## Relationship sets

The largest numbers of the two ranges decide:

| Largest numbers | Translation |
| Many on both sides | A relation of its own with both keys and the attributes of the relationship set. Both keys together are the key |
| One on one side | The set with the 1 next to it gets the key of the other set as a foreign key |
| One on both sides | One of the two sets gets the key of the other one, and this value must be unique |
| Identifying | Nothing: the weak entity set already contains the key |

If only one side of a one-to-one relationship has the lower limit 1, it is the better place for the foreign key, because the value is then never `NULL`.

## One to one with `[1..1]` on both sides

Here every entity has exactly one partner on both sides. Both sets can be merged into one relation. One of the two keys becomes the primary key, the other one stays unique.

$$ ⟦Country(‹countryID›, name, capitalID, capital)⟧ $$

With two separate relations each of them would need a foreign key to the other one to guarantee both lower limits.

## Foreign keys

Every key that was copied from another relation is a foreign key. If the copied key has several attributes, they refer together. A weak entity set with the key (A, E) is always referred to with both attributes, never with E alone.
''', example: (r'''
The entity set Student has the key matrNr and the multivalued attribute phone. Students `[0..*]` attend courses `[5..30]`, and the relationship set has the attribute grade. Course has the key courseID. Give all relations.
''', r'''
Both largest numbers are greater than 1, so attends becomes a relation of its own.

$$ ⟦Student(‹matrNr›)⟧ $$

$$ ⟦Phone(‹matrNr›, ‹phone›)⟧ $$

$$ ⟦Course(‹courseID›)⟧ $$

$$ ⟦attends(‹matrNr›, ‹courseID›, grade)⟧ $$

Foreign keys: matrNr in Phone and in attends refers to Student, courseID in attends refers to Course.
'''), worked: (r'''
Translate this E-R diagram into the relational model. Find all foreign keys and underline all key attributes.

```er
multi B 1 0
key C 3 0
attribute I 4 0
key A 0 1
entity E1 1 1
relation R1 2 1
entity E2 3 1
attribute K 4 1
attribute J 4 2.1
identifying R2 1 2.1
isa ISA 3 2.1
attribute F 0 3.2
weak E3 1 3.2
relation R3 2 3.2
entity E4 3 3.2
partial E 1 4.2
attribute H 2 4.2
attribute L 3 4.2
E1 -- A
E1 -- B
E1 [0..1] -- R1
E2 [1..1] -- R1
E2 -- C
E2 -- K
K -- I
K -- J
E1 [1..*] -- R2
E3 [1..1] -- R2
E3 -- F
E3 -- E
E3 [0..*] -- R3
E4 [1..*] -- R3
R3 -- H
E2 -- ISA
ISA -- E4
E4 -- L
```
''', r'''
Step 1 — The strong entity sets. E1 has the key A. B is multivalued, so it gets a relation of its own.

$$ ⟦E1(‹A›)⟧ $$

$$ ⟦E1B(‹A›, ‹B›)⟧ $$

Step 2 — E2 has the key C. The composite attribute K is replaced by I and J.

Step 3 — R1 is one to one. E2 has `[1..1]`, so every element of E2 has a partner. That is why the key A goes into E2 and not C into E1. It must be unique and not `NULL`.

$$ ⟦E2(‹C›, I, J, A)⟧ $$

Step 4 — E3 is weak and belongs to E1. Its key is A together with the discriminator E. R2 needs no relation.

$$ ⟦E3(‹A›, ‹E›, F)⟧ $$

Step 5 — E4 is a special E2. It gets the key C and its own attribute L.

$$ ⟦E4(‹C›, L)⟧ $$

Step 6 — R3 has the star on both sides, so it becomes a relation with the keys of E3 and E4 and the attribute H.

$$ ⟦R3(‹A›, ‹E›, ‹C›, H)⟧ $$

Step 7 — The foreign keys:

| Foreign key | Refers to |
| `E1B.A` | `E1.A` |
| `E2.A` | `E1.A` |
| `E3.A` | `E1.A` |
| `E4.C` | `E2.C` |
| `R3.(A, E)` | `E3.(A, E)` |
| `R3.C` | `E4.C` |

Conclusion: work in a fixed order: strong sets, multivalued attributes, weak sets, special sets, relationship sets. At the end go through all copied keys. The lower limits `[1..*]` of E1 and E4 are not guaranteed by these keys.
'''), english: '''
Translate the following E-R diagram into the relational model. Determine all resulting foreign key relationships and underline all key attributes.

$_abstract
''', worksheet: ('Aufgabe 3', '''
Überführen Sie das folgende E-R-Diagramm in das relationale Modell. Bestimmen Sie alle entstehenden Fremdschlüssel-Beziehungen und unterstreichen Sie alle Schlüsselattribute.

$_abstract
''')),

  lesson('3.4', 'First SQL queries', general: '''
## The parts of a query

An SQL query says in `FROM` which tables it uses, in `WHERE` which rows it keeps, and in `SELECT` which columns it shows. The examples use these tables:

$_films

```sql
SELECT title, minutes
FROM Film
WHERE minutes >= 100;
```

| title | minutes |
| Fog | 140 |
| Storm | 140 |

Both languages have the same operations:

| Relational algebra | SQL |
| ${r'$⟦π⟧$'} | `SELECT DISTINCT` |
| ${r'$⟦σ⟧$'} | `WHERE` |
| ${r'$⟦×⟧$'} | `FROM Person, Film` |
| ${r'$⟦⋈⟧$'} | `NATURAL JOIN` |
| ${r'$⟦𝒢⟧$'} | `GROUP BY` with `COUNT`, `SUM`, `AVG`, `MIN`, `MAX` |
| ${r'$⟦−⟧$'} | `EXCEPT` or `NOT IN` |

Unlike relational algebra, SQL keeps equal rows. Only `DISTINCT` removes them.

## Groups

`GROUP BY` puts all rows with the same value into one group, and the result has one row for each group. A column in `SELECT` must therefore stand in `GROUP BY` or inside an aggregate function.

`WHERE` selects rows before the groups are formed. `HAVING` selects whole groups afterwards, so only `HAVING` can use an aggregate function:

```sql
SELECT director, COUNT(*)
FROM Film
WHERE minutes >= 60
GROUP BY director
HAVING COUNT(*) >= 2;
```

| director | COUNT(*) |
| 1 | 2 |

These are the directors with at least two films of 60 minutes or more.

## Rows without a partner

"Persons without a film" are found with a subquery and `NOT IN`:

```sql
SELECT name
FROM Person
WHERE personID NOT IN (
  SELECT director FROM Film
);
```

| name |
| Cem |

One trap: if the subquery contains a `NULL`, `NOT IN` is never true and the result is empty. If the column can be `NULL`, add `WHERE director IS NOT NULL` to the subquery.
''', example: (r'''
Find the names of all persons who have written at least three ratings.
''', r'''
The name is in `Person`, the ratings are in `Rating`. The group is one person. Grouping also by personID keeps two persons with the same name apart.

```sql
SELECT name
FROM Person NATURAL JOIN Rating
GROUP BY personID, name
HAVING COUNT(*) >= 3;
```

| name |
| Ben |
'''), worked: ('''
Write suitable SQL expressions for these queries.

$_films

a) Find all films that have exactly three ratings.

b) Find the average length of all films that have no rating.

The results in the solution belong to the data in 3.1.
''', r'''
a) Join each film with its ratings, form one group per film and keep the groups with exactly three rows.

```sql
SELECT filmID, title
FROM Film NATURAL JOIN Rating
GROUP BY filmID, title
HAVING COUNT(*) = 3;
```

| filmID | title |
| 12 | Fog |

The condition must stand in `HAVING`. In `WHERE` the groups do not exist yet.

b) First the subquery: all films with a rating. The outer query keeps the films that are not in it and calculates one number for all of them, so it needs no `GROUP BY`.

```sql
SELECT AVG(minutes)
FROM Film
WHERE filmID NOT IN (
  SELECT filmID FROM Rating
);
```

| AVG(minutes) |
| 90 |

`Rating.filmID` is part of the primary key and never `NULL`, so `NOT IN` is safe here. For a column that can be `NULL` the subquery needs the condition `IS NOT NULL`.

Conclusion: "exactly three" is a condition on a group, "no rating" is a condition on a missing partner. A join alone can never find missing partners.
'''), english: '''
Material: relational schema

$_material

The attribute `<Buch.Autor>` refers to the relation `<Person>` as a foreign key.

Formulate suitable SQL expressions for the following queries.

a) Determine all persons who have written exactly two reviews.

b) Determine the sum of the stars of all reviews by persons who are not authors.
''', worksheet: ('Aufgabe 4', '''
Material: Relationales Schema

$_material

Das Attribut `<Buch.Autor>` referenziert die Relation `<Person>` als Fremdschlüssel.

Formulieren Sie passende SQL-Ausdrücke zu folgenden Anfragen.

a) Bestimmen Sie alle Personen, welche genau zwei Reviews verfasst haben.

b) Bestimmen Sie die Summe der Sterne aller Reviews von Personen, die keine Autoren sind.
''')),
]);
