import '../script.dart';

final databasesBlatt1 = ScriptSheet('Databases and the E-R model', [
  lesson('1.1', 'Basic terms of databases', general: r'''
## Database and DBMS

A database is a collection of structured data that belong together and are stored permanently. The database management system, short DBMS, is the software that stores these data, answers questions about them and protects them. Examples are PostgreSQL, MySQL and SQLite.

## Problems of simple files

Before databases, every program kept its data in its own files. This leads to typical problems:

| Problem | What happens |
| Redundancy | The same data are stored several times |
| Inconsistency | The copies contradict each other |
| Heterogeneity | Every program uses its own file format |
| Difficult access | Every new question needs a new program |
| Unclear rules | Conditions such as "a price is never negative" are hidden in programs |
| Several users | Changes at the same time overwrite each other |

A DBMS solves these problems in one place for all programs.

## Access and views

Not every user may see everything. Access rights decide who can read or change which data, and a view shows only a part of the database. A lecturer sees the grades of one course, but not the addresses of the students.

## Schema and instance

The schema is the structure of a database: its tables, attributes and rules. The instance is its content at one moment. The instance changes all the time, the schema changes rarely.

## Data models

A data model provides the concepts for describing data, their relationships and their rules. It determines which structures a database can have. The relational model organizes data in tables: a row is one record, a column is one attribute. The E-R model describes a part of the real world with entities and relationships.

## Two languages

The data definition language (DDL) creates and changes the schema, including the domain of each attribute. The data manipulation language (DML) reads and changes the instance.

## The design phases

A database is designed step by step. Each phase uses the result of the one before.

| Phase | Result |
| Initial | Requirements of the users in plain language |
| Conceptual | E-R diagram |
| Logical | Schema of the chosen data model, for example tables |
| Physical | Storage and indexes |

## Transactions and ACID

A transaction is a group of operations that belong together, such as taking money from one account and adding it to another. The DBMS guarantees four properties while transactions run: atomicity, consistency, isolation and durability, short ACID. They are a task of the running system, not a goal of the design.
''', example: (r'''
True or false? "The instance of a database is changed with the DDL."
''', r'''
False. The instance is the content, and the content is changed with the DML, for example with `INSERT`. The DDL changes the schema, for example with `CREATE TABLE`.
'''), worked: (r'''
Are these statements true or false? Give a reason for each.

a) The data of a database are gone as soon as the program that stored them ends.

b) Two users can see different parts of the same database.

c) New rows are added to a table with the DDL.

d) Copies of the same data that contradict each other are a typical problem of file systems.

e) Atomicity means that a transaction is carried out completely or not at all.

f) A database and a DBMS are the same thing.

g) The schema of a database changes with every new row.

h) The logical design phase turns the E-R diagram into a schema of the chosen data model.

i) The DML specifies that a name has at most 30 characters.

j) In the relational model one row of a table stands for one record.
''', r'''
a) False. A database stores data permanently, independent of the programs that use it.

b) True. Access rights and views decide what each user sees.

c) False. A new row changes the instance, and that is the task of the DML. The DDL changes the schema.

d) True. Without a DBMS every program keeps its own copy, and nobody keeps the copies equal.

e) True. If one step fails, the DBMS undoes the steps before it.

f) False. The database is the stored data, the DBMS is the software that manages them.

g) False. A new row changes only the instance. The schema stays the same until a table itself is changed.

h) True. The E-R diagram is the result of the conceptual phase, which comes before. In the logical phase it becomes a schema, for example tables.

i) False. The domain of an attribute belongs to the schema, so it is specified with the DDL.

j) True. The columns are the attributes, and each row contains one value for each of them.

Conclusion: for each statement ask first what it is about: the structure or the content, the data or the software, the design or the running system. Most false statements mix up two of these.
'''), english: r'''
Are the following statements 'true' or 'false'? Give reasons with reference to the lecture slides and name the slide numbers.

a) Databases make it possible to store structured data permanently.

b) A database allows unrestricted access to all stored data.

c) The database language DML makes it possible to change the instance of a database.

d) A disadvantage of databases compared to file systems are problems of heterogeneity.

e) One goal of database design is to comply with the ACID properties.

f) A DBMS is a special method for storing data permanently.

g) The data model determines the possible structures of a database.

h) The E-R model is a tool for the logical design phase of a database.

i) The database language DDL makes it possible to specify the domain of attributes.

j) The relational data model organizes data in the form of tables.
''', worksheet: ('Aufgabe 1', r'''
Sind die nachstehenden Behauptungen 'richtig' oder 'falsch'? Begründen Sie mit Bezugnahme auf die Folien der Vorlesung und geben Sie die dazugehörigen Foliennummern an.

a) Datenbanken ermöglichen eine dauerhafte Speicherung von strukturierten Daten.

b) Eine Datenbank ermöglicht uneingeschränkten Zugriff auf alle gespeicherten Daten.

c) Die Datenbanksprache DML ermöglicht eine Veränderung der Instanz einer Datenbank.

d) Ein Nachteil von Datenbanken gegenüber Dateisystemen sind Probleme der Heterogenität.

e) Ein Ziel des Datenbankentwurfs ist die Einhaltung der ACID-Eigenschaften.

f) Ein DBMS ist ein spezielles Verfahren zur dauerhaften Speicherung von Daten.

g) Das Datenmodell bestimmt die möglichen Strukturen einer Datenbank.

h) Das E-R-Modell ist ein Werkzeug für die logische Designphase einer Datenbank.

i) Die Datenbanksprache DDL ermöglicht die Spezifikation des Wertebereiches von Attributen.

j) Das relationale Datenmodell organisiert Daten in Form von Tabellen.
''')),

  lesson('1.2', 'DDL, DML and referential integrity', general: r'''
## What the DDL does

The DDL defines the schema. With it one creates, changes and removes tables, and specifies for each attribute its name, its domain and its rules. The most important rules are the primary key, foreign keys and conditions for values.

```sql
CREATE TABLE Room (
  number INTEGER PRIMARY KEY,
  seats INTEGER CHECK (seats > 0)
);
```

The DBMS stores this description in the data dictionary. Such data about data are called metadata.

## What the DML does

The DML works with the content. It has four basic operations: read, insert, change and delete.

```sql
INSERT INTO Room VALUES (101, 30);
INSERT INTO Room VALUES (102, 80);
UPDATE Room SET seats = 35 WHERE number = 101;
SELECT number, seats FROM Room;
DELETE FROM Room WHERE number = 102;
```

## How the two work together

The DDL creates the schema, the DML fills it with data and works on them. So the DDL comes first: without a table there is nothing to insert into. After that the DBMS checks every DML statement against the rules of the schema. In SQL both are parts of one language.

## Query language

The part of the DML that only reads data is called the query language. A query describes which data are wanted, and the DBMS finds a way to calculate them. Many people call the whole DML a query language, because reading is its most frequent use.

## Referential integrity

A foreign key is an attribute whose values refer to the primary key of a table. Referential integrity means that every value of a foreign key really occurs in the table it refers to, unless it is `NULL`. The DBMS refuses changes that would break this, so that no reference leads nowhere.
''', example: (r'''
Table `Course` has the foreign key `room`, which refers to `Room`. Which of these two statements does the DBMS refuse, if only the rooms 101 and 102 exist?

```sql-text
INSERT INTO Course VALUES ('Algebra', 101);
INSERT INTO Course VALUES ('Biology', 205);
```
''', r'''
The one for Biology. Room 205 does not occur in `Room`, so this course would refer to a room that does not exist. Algebra refers to the existing room 101.
'''), worked: (r'''
a) Sort these commands into DDL and DML and say what each group is for: `CREATE TABLE`, `SELECT`, `DELETE`, `ALTER TABLE`, `INSERT`, `DROP TABLE`, `UPDATE`.

b) A sports club starts with an empty DBMS. Which of the two languages does it need first, and what do they change: the schema or the instance?

c) Which of the commands in a) belong to the query language?

d) What does referential integrity mean for a library with the tables below? Give a row that breaks it.

| Book: `bookID` | `title` |
| 1 | Dune |
| 2 | Emma |

| Loan: `loanID` | `book` | `reader` |
| 10 | 2 | Mia |
| 11 | 1 | Ali |
''', r'''
a) DDL: `CREATE TABLE`, `ALTER TABLE` and `DROP TABLE`. They define the structure: create, change and remove whole tables with their attributes and rules. DML: `SELECT`, `INSERT`, `UPDATE` and `DELETE`. They work with the content: read, insert, change and delete rows.

b) First the DDL. It creates the schema, for example a table for the members. Then the DML changes the instance: it inserts members, changes them and reads them. The two are connected, because each DML statement must fit the schema that the DDL has created. The difference is what they change: structure or content.

c) Only `SELECT`. The query language is the part of the DML that reads data without changing them.

d) `Loan.book` is a foreign key that refers to `Book.bookID`. Referential integrity means that each value in `Loan.book` must be the number of an existing book. The table is correct: 2 and 1 both occur in `Book`.

This row breaks it, because there is no book 7:

| `loanID` | `book` | `reader` |
| 12 | 7 | Noah |

Deleting the book Dune would break it too, because loan 11 would then refer to a book that is missing. The DBMS refuses both.

Conclusion: a realistic example needs two tables, a foreign key in one of them, and the primary key of the other to which it refers.
'''), english: r'''
a) What are the essential functions of the database languages DDL and DML?

b) How are the database languages DDL and DML connected? What are the differences?

c) What is also called a query language?

d) What does referential integrity mean? Give a sensible (realistic) example in the relational data model.
''', worksheet: ('Aufgabe 2', r'''
a) Was sind die wesentlichen Funktionen der Datenbanksprachen DDL und DML?

b) In welchem Zusammenhang stehen die Datenbanksprachen DDL und DML? Wo liegen die Unterschiede?

c) Was bezeichnet man auch als Query Language?

d) Was bedeutet Referentielle Integrität? Geben Sie ein sinnvolles (realistisches) Beispiel im relationalen Datenmodell an.
''')),

  lesson('1.3', 'Reading an E-R diagram', general: r'''
## Entities and entity sets

An entity is one thing of the real world that can be told apart from others, such as the student Mia. An entity set contains all entities of the same kind, such as all students. An E-R diagram shows only sets, never single entities.

## Relationships

A relationship connects entities, for example "Mia attends Algebra". All relationships of the same kind form a relationship set.

## The symbols

| Symbol | Meaning |
| Rectangle | Entity set |
| Diamond | Relationship set |
| Ellipse | Attribute |
| Underlined attribute | Part of the primary key |
| Line | Connects attributes with their set, and entity sets with their relationship sets |

```er
key matrNr -0.35 0
attribute name 0.65 0
entity Student 0.15 1
relation attends 1.35 1
entity Course 2.5 1
key courseID 2.05 0
attribute title 3.05 0
Student -- matrNr
Student -- name
Student -- attends
attends -- Course
Course -- courseID
Course -- title
```

The diagram says: students attend courses. A student has a matriculation number and a name, a course has a number and a title.

## Keys

A primary key is an attribute, or a group of attributes, whose value is different for every entity of the set. Only with a key can one say which entity is meant. Two students can have the same name, but never the same matriculation number.
''', example: (r'''
What would change in the diagram above if `name` were underlined instead of `matrNr`?
''', r'''
Then the name would be the primary key of the students. Two students with the same name could no longer be told apart, so the diagram would describe the real world badly.
'''), worked: (r'''
Look at this E-R diagram:

```er
key patientNr -0.35 0
attribute name 0.65 0
entity Patient 0.15 1
relation visits 1.35 1
entity Doctor 2.5 1
attribute specialty 2.5 0
Patient -- patientNr
Patient -- name
Patient -- visits
visits -- Doctor
Doctor -- specialty
```

a) Explain the graphical notation of its parts.

b) Explain the situation that it describes.

c) The elements of the entity set Doctor cannot be identified. Why?
''', r'''
a) The rectangles Patient and Doctor are entity sets. The diamond visits is a relationship set between them. The ellipses are attributes: patientNr and name belong to Patient, specialty belongs to Doctor. patientNr is underlined, so it is the primary key of Patient. The lines show what belongs together.

b) Patients visit doctors. Each patient has a unique patient number and a name. Of each doctor the specialty is stored. The diagram has no numbers at the lines, so it does not say how many doctors a patient visits.

c) Doctor has no primary key: none of its attributes is underlined. The specialty alone does not help, because two doctors can both be dentists. An attribute such as doctorID would solve this.

Conclusion: read a diagram in this order: rectangles, diamonds, ellipses, underlines. Then form one sentence for each diamond.
'''), english: r'''
Look at the following E-R diagram:

```er
attribute Name 0 0
entity Kunde 0 1
key KundenID 0 2
relation kaufen 1.2 1
entity Artikel 2.4 1
Kunde -- Name
Kunde -- KundenID
Kunde -- kaufen
kaufen -- Artikel
```

a) Explain the graphical notation of the parts of the E-R diagram.

b) Explain the situation that the E-R diagram describes.

c) The elements of the entity set Artikel cannot be identified. Why?
''', worksheet: ('Aufgabe 3', r'''
Betrachten Sie das folgende E-R-Diagramm:

```er
attribute Name 0 0
entity Kunde 0 1
key KundenID 0 2
relation kaufen 1.2 1
entity Artikel 2.4 1
Kunde -- Name
Kunde -- KundenID
Kunde -- kaufen
kaufen -- Artikel
```

a) Erklären Sie die graphische Notation der Bestandteile des E-R-Diagramms.

b) Erklären Sie den Sachverhalt, welchen das E-R-Diagramm beschreibt.

c) Die Elemente der Entitätsmenge Artikel sind nicht identifizierbar. Warum?
''')),

  lesson('1.4', 'From requirements to an E-R diagram', general: r'''
## The initial design phase

In the initial design phase one talks to the future users and writes down which data they need and what they want to do with them. The result is a specification of the requirements in plain language. It contains no diagrams and no tables yet.

A good specification names the things that are stored, their properties, how they are connected, the rules, and the typical questions of the users.

## The conceptual design phase

In the conceptual design phase the requirements are translated into a conceptual data model, usually an E-R diagram. It is still independent of any DBMS. With it one can check together with the users whether something is missing or contradictory.

## From text to diagram

The words of the specification show what to draw:

| In the text | In the diagram |
| Noun for a thing with its own data | Entity set |
| Property of a thing | Attribute |
| Property that is unique | Primary key |
| Verb between two things | Relationship set |
| Property of the connection itself | Attribute of the relationship set |
''', example: (r'''
"Every driver has a licence number and a name. Drivers drive buses. Every bus has a number plate." Which parts become entity sets, attributes and relationship sets?
''', r'''
Entity sets are Driver and Bus. Attributes are licenceNr and name for Driver and plate for Bus. licenceNr and plate are unique, so they are primary keys. The verb "drive" becomes the relationship set drives.
'''), worked: (r'''
A music school wants a database.

a) Explain in your own words what happens in the initial and in the conceptual design phase of this database.

b) Give a sensible result of the initial design phase.

c) Draw the entities, attributes and relationships from b) as an E-R diagram, with at least two entity sets, four attributes and one relationship set.
''', r'''
a) Initial design phase: the designer asks the teachers and the office which data they need, and writes the answers down in plain language. Conceptual design phase: these requirements are translated into an E-R diagram. It shows entity sets, attributes and relationships, but does not depend on a certain DBMS.

b) The result is a text such as this one:

"The school stores its pupils with a unique pupil number, a name and a date of birth. It stores its instruments with a unique inventory number and a type, for example violin. Pupils borrow instruments. For each loan the school stores the day on which it began. The office wants to know who has borrowed which instrument and which instruments of a type are free."

c) Nouns with their own data are Pupil and Instrument. Their properties become attributes, and the unique ones become keys. The verb "borrow" becomes the relationship set. The first day belongs to neither the pupil nor the instrument but to the loan, so it is an attribute of borrows.

```er
key pupilNr -0.45 0
attribute name 0.45 0
attribute born 0 2
entity Pupil 0 1
relation borrows 1.2 1
attribute since 1.2 0
entity Instrument 2.45 1
key inventoryNr 2.45 0
attribute type 2.45 2
Pupil -- pupilNr
Pupil -- name
Pupil -- born
Pupil -- borrows
borrows -- since
borrows -- Instrument
Instrument -- inventoryNr
Instrument -- type
```

Conclusion: the diagram has two entity sets, six attributes and one relationship set. Check at the end that every sentence of the text appears in it. The questions of the office are not drawn, but the diagram must contain the data to answer them.
'''), english: r'''
a) Explain briefly in your own words the terms initial and conceptual design phase.

b) Give a sensible example of the result of an initial design phase. Your example should not be about banks, loans or customers.

c) Capture the important entities, attributes and relationships of your requirements from part b) with the E-R model. Your E-R diagram should contain at least two entity sets, four attributes and one relationship set.

Hint: `https://app.diagrams.net/`
''', worksheet: ('Aufgabe 4', r'''
a) Erklären Sie kurz in eigenen Worten die Begriffe der Initialen und Konzeptuellen Designphase.

b) Geben Sie ein sinnvolles Beispiel für das Ergebnis einer Initialen Designphase an. Ihr Beispiel sollte jedoch nicht von Banken, Krediten oder Kunden handeln.

c) Erfassen Sie die wichtigen Entitäten, Attribute und Beziehungen Ihrer Anforderungen aus Teilaufgabe b) mit dem E-R-Modell. Ihr E-R-Diagramm sollte mindestens zwei Entitätsmengen, vier Attribute und eine Beziehungsmenge enthalten.

Hinweis: `https://app.diagrams.net/`
''')),
]);
