/// The general theory of each exercise: the terms, properties and methods that it needs, each under its own title.
const databasesTheory = <String, String>{
  '1.1': r'''
## Database
### Permanent collection of data
A database (Datenbank) is a collection of related, structured data. The data are stored permanently (dauerhaft): they are still there after a program ends or the computer is switched off.

@ stays

### Database management system
The database management system (DBMS, Datenbankmanagementsystem) is the software between the programs and the data. It stores data, answers queries, checks rules and protects the data. The database is the data, the DBMS is the program that manages them.

@ t0

### Access control
Users never open the stored data directly. The DBMS checks access rights (Zugriffsrechte) for every request, so each user sees and changes only what is allowed. A view (Sicht) shows a chosen part of the data, for example a staff list without salaries.

@ rights

## File system
In a file system (Dateisystem) every program manages its own files. The same fact is then often stored several times. The main problems are:

- Redundancy (Redundanz): the same fact is stored in several files.
- Inconsistency (Inkonsistenz): one copy is changed and another is not.
- Heterogeneity (Heterogenität): the files have different formats, so programs cannot easily read each other's data.

A database avoids these problems, because all programs use one common structure.

@ files

## Data model
### Possible structures
A data model (Datenmodell) says which structures are possible and how they are described. It is chosen before any table is designed.

@ first

### Relational model
The relational model (relationales Modell) organises all data as tables, called relations (Relationen). A row (Tupel) is one record. A column (Attribut) is one property.

@ parts

### Schema and instance
The schema (Schema) is the structure: tables, attributes and rules. The instance (Instanz, Ausprägung) is the content at one moment. The schema changes rarely, the instance changes with every inserted row.

@ t5

### Domain of an attribute
The domain (Wertebereich) is the set of values that an attribute may have, for example whole numbers or texts with at most 30 characters. It is part of the schema.

@ domain

## Database languages
A DBMS understands two kinds of commands. The question is always: does the command change the structure or the content?

| Language | Works on | Commands |
| DDL (Datendefinitionssprache) | Schema: tables, domains, rules | `CREATE`, `ALTER`, `DROP` |
| DML (Datenmanipulationssprache) | Instance: rows | `SELECT`, `INSERT`, `UPDATE`, `DELETE` |

## Database design
Database design (Datenbankentwurf) leads from the wishes of the users to stored tables. It has four phases, and each one uses the result of the phase before.

@ t9

| Phase | Result |
| Initial (Anforderungsanalyse) | Requirements in plain language |
| Conceptual (konzeptionell) | E-R diagram |
| Logical (logisch) | Tables with keys |
| Physical (physisch) | Storage and indexes |

The E-R model (Entity-Relationship-Modell) is the tool of the conceptual phase. It does not yet depend on tables.

## Transaction
### Operations that belong together
A transaction (Transaktion) is a group of operations that belong together, for example taking money from one account and adding it to another. It is part of running a database, not of designing it.

@ together

### ACID properties
The DBMS guarantees four properties for every transaction.

| Property | Meaning |
| Atomicity (Atomarität) | All operations happen, or none |
| Consistency (Konsistenz) | All rules hold before and after |
| Isolation (Isolation) | Parallel transactions do not disturb each other |
| Durability (Dauerhaftigkeit) | Confirmed changes are never lost |

@ atomic

## Judging a statement
A true-or-false task always mixes a term with a property. Separate the two.

#1. Name the term in the statement: data, software, language, model, design phase or transaction.
#2. Recall its definition and compare it with the claimed property.
#3. Check strong words such as "unrestricted", "always" or "only". One counterexample makes them false.
#4. Check the direction. A disadvantage of files is often stated as a disadvantage of databases.
#5. Write true or false and give the definition as the reason.
''',
  '1.2': r'''
## Database language
### Two parts of SQL
A database language (Datenbanksprache) is the language in which users and programs talk to the DBMS. SQL contains both parts, the DDL and the DML.

@ sqlparts

### Data definition language
The DDL (Datendefinitionssprache) describes the structure. Its functions are:

- create, change and remove tables
- give every attribute a domain
- define rules such as keys and references

```sql-text
CREATE TABLE Room (number INTEGER PRIMARY KEY);
```

@ box

### Data manipulation language
The DML (Datenmanipulationssprache) works with the content. Its functions are:

- read rows with `SELECT`
- insert rows with `INSERT`
- change rows with `UPDATE`
- delete rows with `DELETE`

```sql-text
INSERT INTO Room VALUES (101);
```

@ fourverbs

### Connection between DDL and DML
The DDL comes first, because a row needs a table. Afterwards every DML command must respect the structure and the rules that the DDL has defined. If a value has the wrong domain, the DBMS refuses it.

@ t1

| | DDL | DML |
| Works on | Schema | Instance |
| Used | Rarely | All the time |
| Example | `DROP TABLE` | `DELETE` |

## Query language
A query (Anfrage) reads data without changing them. The query language (Anfragesprache) is the reading part of the DML, in SQL the command `SELECT`. In everyday use the whole DML is often called a query language.

A query is declarative (deklarativ): it says which data are wanted, not how the DBMS finds them.

## Referential integrity
### Reference by a value
Tables refer to each other by values. This only works if the value really exists on the other side.

@ dangling

### Primary key
The primary key (Primärschlüssel) identifies each row of a table. No two rows have the same value, and it is never empty.

@ unique

### Foreign key
A foreign key (Fremdschlüssel) is an attribute whose values are primary key values of another table. It is the link between two tables.

@ link

### Rule of referential integrity
Referential integrity (referentielle Integrität) means: every value of a foreign key exists as a key in the table it refers to. The value `NULL` means "no reference" and is allowed, unless it is forbidden.

@ reference

The rule has one direction. A course needs an existing room, but a room may exist without a course.

### When the rule can break
Two kinds of changes are dangerous. The DBMS checks both.

| Change | Danger |
| Insert or change a referring row | The new value may not exist |
| Delete or change a referenced row | Existing references may lead nowhere |

@ broken

### Constructing an example
A good example needs two tables and one link.

#1. Choose two kinds of things that are connected in reality.
#2. Give the first table a primary key.
#3. Put this key into the second table as a foreign key.
#4. Write one row that is allowed and one that breaks the rule.
''',
  '1.3': r'''
## E-R diagram
### Symbols for the real world
An E-R diagram (Entity-Relationship-Diagramm) describes a part of the real world with a few symbols. It shows kinds of things, their properties and their connections. It contains no single data.

### Entity and entity set
An entity (Entität) is one thing that can be told apart from others, such as one certain student. An entity set (Entitätsmenge) contains all things of the same kind. It is drawn as a rectangle.

@ one

### Attribute
An attribute (Attribut) is a property that every entity of the set has. It is drawn as an ellipse and joined to its owner by a line.

@ ellipse

### Relationship and relationship set
A relationship (Beziehung) connects single entities, for example one student with one course. A relationship set (Beziehungsmenge) contains all relationships of the same kind. It is drawn as a diamond (Raute) between the rectangles.

A relationship set can have attributes too. The grade belongs to the connection of a student and a course, not to one of them alone.

```er
entity Student 0 1
relation attends 2 1
entity Course 4 1
key matrNr 0 0
attribute name 0 2
attribute grade 2 0
key courseID 4 0
attribute title 4 2
Student -- matrNr
Student -- name
attends -- grade
Course -- courseID
Course -- title
Student -- attends
attends -- Course
```

@ pairs

### Overview of the symbols
Every symbol answers one question.

| Symbol | Meaning |
| Rectangle | Entity set |
| Ellipse | Attribute |
| Diamond | Relationship set |
| Underlined name | Primary key |
| Line | Belongs to |

## Identifying entities
### Something that is always different
Two entities with the same values in all attributes look exactly the same in the database. So every entity set needs something that is always different.

### Key
A key (Schlüssel) is a set of attributes whose values never occur twice. It must also be minimal (minimal): without one of its attributes it would no longer be unique.

@ minimal

### Primary key in the diagram
The chosen key is the primary key (Primärschlüssel). Its attributes are underlined. If no attribute of an entity set is underlined, its entities cannot be identified.

@ twins

### Unsuitable keys
A name, a title or a price is usually no key, because two different things can share it. An artificial number, such as a matriculation number, is safe.

@ samename

## Reading a diagram
Describe first the parts and then the content.

#1. Name every rectangle and read its ellipses as "has a".
#2. Find the underlined attributes. They say how one entity is identified.
#3. Read every diamond as a verb between two nouns: "Students attend courses."
#4. Add the attributes of the diamond to this sentence.
#5. For each rectangle without an underlined name, say why its entities cannot be told apart.
''',
  '1.4': r'''
## Initial design phase
### Questions to the users
In the initial design phase (initiale Designphase, Anforderungsanalyse) the designers talk to the users. They find out which data are needed, which rules hold and which questions the database must answer.

The result is a description of the requirements (Anforderungen) in plain language. It contains no symbols and no tables.

@ questions

### Good requirements
Useful requirements name four things:

- the kinds of things that are stored
- the properties of each kind, and which one is unique
- the connections between them
- the rules, such as "every tour has exactly one guide"

A wish like "the database should be modern" says nothing about the data.

@ fourthings

## Conceptual design phase
In the conceptual design phase (konzeptuelle Designphase) the requirements are translated into a model. The usual tool is the E-R model. The result is an E-R diagram.

This diagram does not depend on a certain DBMS. It is easy to discuss with users and is later translated into tables.

@ phases

## From sentences to symbols
### Grammar and symbols
The grammar of a requirement already shows the symbol.

| Part of the sentence | Symbol |
| Noun with properties of its own | Entity set |
| Noun that only describes something | Attribute |
| "Unique", "is identified by" | Underlined key |
| Verb between two nouns | Relationship set |

### Entity set or attribute
Ask whether the thing has properties that you want to store. If a species is only a word, it is an attribute of the animal. If a species has its own number and habitat, it is an entity set.

@ decide

### Attribute of a relationship set
Some properties belong to neither side alone. When a keeper feeds an animal, the time describes this feeding. So it is drawn at the diamond.

```er
entity Keeper 0 1
relation feeds 2 1
entity Animal 4 1
key keeperID 0 0
attribute name 0 2
attribute time 2 0
key number 4 0
attribute species 4 2
Keeper -- keeperID
Keeper -- name
feeds -- time
Animal -- number
Animal -- species
Keeper -- feeds
feeds -- Animal
```

## Building an own diagram
Start with the text and draw only what the text says.

#1. Write three or four sentences about a small world that you know.
#2. Underline the nouns with own properties. They become rectangles.
#3. Collect the properties of each one. They become ellipses.
#4. Give every entity set a unique attribute and underline it.
#5. Turn each verb into a diamond and connect the partners.
#6. Read the diagram back as sentences and compare them with your text.
''',
  '2.1': r'''
## Cardinality
### Minimum and maximum
A cardinality (Kardinalität) limits how often one entity takes part in a relationship set. It is written as a range $[\min..\max]$ next to the entity set.

- The minimum (Untergrenze) says how many partners one entity has at least. 0 means that it may have none.
- The maximum (Obergrenze) says how many it has at most. A star means that there is no limit.
- No range at a line means `[0..*]`.

@ allowed

### Reading direction
The range next to an entity set belongs to one entity of this set. In the diagram a student attends 1 to 6 seminars, and a seminar has 5 to 30 students.

```er
entity Student 0 0
relation attends 2 0
entity Seminar 4 0
Student [1..6] -- attends
Seminar [5..30] -- attends
```

## Specialisation
### Special kinds of an entity set
A specialisation (Spezialisierung) divides an entity set into special kinds. It is drawn as a triangle with the word ISA: a cat is a pet.

@ kinds

### Inheritance
A special entity set inherits (erbt) all attributes and all relationships of the general one. If pets have an owner, cats have one too. The reverse is not true: a relationship of cats says nothing about other pets.

@ inherit

### Disjoint and overlapping
A d in the triangle means disjoint (disjunkt): no entity belongs to two special sets. Without the d the sets may overlap (überlappend), so one entity can belong to several.

@ overlap

### Total and partial
A double line means total (total): every general entity belongs to at least one special set. A single line means partial (partiell): some may belong to none.

@ isa

## Ranges for one entity
Many questions are answered by reading one range. The first noun of the sentence decides where to look.

#1. Find the entity from which the sentence starts.
#2. Follow the lines to the relationship set of the verb.
#3. If the relationship belongs to a special or general set, check who really takes part. An entity that may lie outside the special set can have 0 partners.
#4. Read the range next to the starting side.

## Ranges for a group
### Shared partners
A group of $n$ entities has more partners than one entity, but partners can be shared.

@ shared

### Maximum of a group
The group reaches the most partners when nobody shares one. Multiply:

$$! \text{maximum}=n\cdot(\text{maximum of one entity}) $$

If the single maximum is a star, the group maximum is a star too.

@ nobodyshares

### Minimum of a group
The group needs the fewest partners when they are shared as much as possible. The range on the other side says how many members one partner can serve.

$$! \text{minimum}\ge\frac{n\cdot(\text{minimum of one entity})}{\text{maximum of one partner}} $$

Round up, because half a partner does not exist. If one partner has no upper limit, one partner can be enough. If one entity needs several different partners, the group needs at least that many.

@ share

### Group inside special sets
"How many of these cats are dogs at the same time?" asks about the overlap. If the sets are disjoint, the answer is `[0..0]`. If they may overlap, it can be none or all, so $[0..n]$.

## Chains of relationships
Some sentences pass through two relationship sets, such as all persons who touch the animals of one zoo.

#1. Find the range of the first step, for example how many animals the zoo has.
#2. For the maximum, multiply it by the maximum of the second step.
#3. For the minimum, take the smallest first number and let the second partners be shared.
#4. A minimum of 0 or a maximum of star in one step usually decides the result.

@ steps
''',
  '2.2': r'''
## Special attributes
### Symbols for special attributes
Not every attribute is one simple value. The E-R model has a symbol for each case.

@ symbols

### Composite attribute
A composite attribute (zusammengesetztes Attribut) consists of named parts. An address consists of postcode, street and number. The parts are ellipses attached to the main ellipse.

@ parts

### Multivalued attribute
A multivalued attribute (mehrwertiges Attribut) can have several values for one entity, for example several phone numbers. It is drawn as a double ellipse. Words like "some", "several" or "various" in the text are a hint.

```er
entity Theatre 2 1
key address 1 0
attribute city 0 0
attribute street 0 1
multi phone 3 0
attribute seats 4 1
address -- city
address -- street
Theatre -- address
Theatre -- phone
Theatre -- seats
```

## Weak entity set
### Entity with an owner
A weak entity set (schwache Entitätsmenge) has no key of its own. Its entities can only be identified together with another entity, the owner (Besitzer). A seat number like 12 exists in every hall, so a seat needs its hall.

It is drawn as a double rectangle. The connection to the owner is a double diamond, the identifying relationship set (identifizierende Beziehungsmenge). Every weak entity has exactly one owner, so its range is `[1..1]`.

@ seats

### Discriminator
The discriminator (Diskriminator) is the attribute that tells apart the weak entities of the same owner. It is underlined with a dotted line.

@ rooms

### Key of a weak entity set
The full key consists of the complete key of the owner and the discriminator.

$$! \text{key}=\text{key of the owner}+\text{discriminator} $$

```er
key name 0 0
entity Hall 0 1
identifying has 2 1
weak Seat 4 1
partial number 4 0
Hall -- name
Hall [1..*] -- has
Seat [1..1] -- has
Seat -- number
```

### Chains of weak entity sets
The owner can be weak itself. Then its complete key is passed on. A seat in a hall of a theatre needs the key of the theatre, the discriminator of the hall and its own number.

@ keys

## Specialisation in the text
Two questions decide how the ISA triangle is drawn.

| Text | Drawing |
| At most one kind | d for disjoint |
| Several kinds possible, "and/or" | No d, overlapping |
| Every one has a kind | Double line, total |
| Some have none | Single line, partial |

The two questions are independent. "At most one" means disjoint and partial. "Exactly one" means disjoint and total. "And/or" with "every" means overlapping and total.

## Words and ranges
The range stands next to the entity set about which the sentence speaks.

| Text about one entity | Range |
| exactly one | `[1..1]` |
| at most $n$ | `[0..n]` |
| at least $n$ | `[n..*]` |
| between $m$ and $n$ | `[m..n]` |
| no information | `[0..*]` |

A passive sentence speaks about its subject too. "A hall is entered by at most 300 persons" gives the range next to Hall.

## Modelling a longer text
Work through the text sentence by sentence.

#1. Draw a rectangle for every noun with own properties.
#2. Add the attributes. Mark composite, multivalued and unique ones.
#3. Look for "only together with" or "within". There you need a weak entity set, a dotted discriminator and a double diamond.
#4. Draw the remaining verbs as diamonds and write both ranges.
#5. Add ISA triangles and answer the two questions about them.
#6. For each weak entity set, follow the owners to the top and write down the whole key.
''',
  '2.3': r'''
## From entity set to relation
The logical design translates an E-R diagram into the relational model. A strong entity set becomes one relation (Relation) with all simple attributes. Its key stays the primary key.

The relation is written as a relation schema (Relationenschema). Key attributes are underlined.

$$ ⟦Hall(‹name›, floor)⟧ $$

@ schema

## Weak entity set as a relation
### Key of the owner in the relation
The relation of a weak entity set also contains the primary key of its owner. Without it, two weak entities of different owners could look the same.

- The primary key is the key of the owner together with the discriminator.
- The key of the owner is at the same time a foreign key (Fremdschlüssel) to the owner.

$$! ⟦Seat(‹name›, ‹number›, row)⟧ $$

Here `Seat.name` refers to `Hall.name`.

@ weak

### Identifying relationship set
The double diamond needs no relation of its own. The foreign key in the weak relation already stores which owner belongs to it.

@ notable

## Guaranteeing the ranges
### Ranges in the tables
A translation is only complete if the tables also keep the ranges of the diagram.

### Exactly one owner
The range `[1..1]` at the weak side is guaranteed automatically. The owner's key is part of the primary key, so it cannot be empty, and one row can hold only one owner.

@ owner

### Lower bound 0
The range `[0..*]` at the owner allows an owner without weak entities. Two relations are enough: the owner simply does not appear in the second one.

@ noseats

### Lower bound 1
The range `[1..*]` demands at least one weak entity for every owner. The foreign key does not check this. It only looks from the weak row to the owner, never back.

@ bounds

## Total participation in tables
### Two ways for total participation
There are two ways to make sure that every owner takes part (totale Teilnahme).

### One common relation
Put the attributes of the owner and of the weak entity into one relation. A row exists only if both parts exist, so an owner without a weak entity cannot be stored.

$$ ⟦HallSeat(‹name›, ‹number›, floor, row)⟧ $$

The price is redundancy (Redundanz): the floor of a hall is repeated for each of its seats.

@ repeated

### Separate relations with a check
Keep two relations and add a rule: every key of the owner must occur in the weak relation. The DBMS must check this rule at the end of a transaction (Transaktion), because the owner and its first weak entity cannot be inserted at the same moment.

$$ ⟦π[name](Hall)⟧\subseteq⟦π[name](Seat)⟧ $$

## Translating step by step
Compare the finished tables with both lower bounds.

#1. Write the relation of the owner and underline its key.
#2. Write the weak relation with the owner's key, the discriminator and the other attributes.
#3. Underline the combined key and name the foreign key.
#4. Test an owner without weak entities. For lower bound 0 it must be possible to store it.
#5. For lower bound 1 it must be impossible. Choose one of the two ways and explain its price.
''',
  '3.1': r'''
## Relational algebra
### Calculating with tables
Relational algebra (relationale Algebra) is a calculation with tables. Every operation takes one or two relations and gives a new relation. So the result of one operation can be the input of the next one.

@ nestedops

### Relations as sets
A relation is a set of rows. Two equal rows count only once, and the rows have no order.

@ onlyonce

## Operations on one relation
### Changing a single table
These operations change the rows, the columns or the names of a single table.

### Selection
The selection (Selektion) $\sigma$ keeps the rows that fulfil a condition. All columns stay.

$$ ⟦σ[minutes ≥ 90](Film)⟧ $$

Conditions can be combined with $\land$ (and) and $\lor$ (or).

@ rows

### Projection
The projection (Projektion) $\pi$ keeps the named columns. Rows that become equal are merged into one.

$$ ⟦π[title](Film)⟧ $$

@ t8

### Renaming
The renaming (Umbenennung) $\rho$ gives a relation and its columns new names. The rows stay the same. It is needed when two columns must have the same name for a join, or different names for a product.

$$ ⟦ρ[D(personID, films)](π[director, filmID](Film))⟧ $$

@ names

## Operations on two relations
### Connecting two tables
Two tables can be connected through their columns or compared row by row.

@ joincompare

### Cartesian product
The Cartesian product (kartesisches Produkt) $\times$ puts every row of the first table next to every row of the second. With 4 and 6 rows it has 24 rows. Most of them do not belong together, so a selection usually follows.

@ product

### Natural join
The natural join (natürlicher Verbund) $\bowtie$ puts two rows together if they agree in all columns with the same name. Such a column appears once. A row without a partner disappears.

$$ ⟦Film ⋈ Rating⟧ $$

@ t10

### Product with selection
A join by columns with different names is written as a product and a selection. The condition says which rows belong together.

$$ ⟦σ[personID = director](Person × Film)⟧ $$

@ pairsfirst

### Set operations
Union (Vereinigung) $\cup$, intersection (Schnitt) $\cap$ and difference (Differenz) $-$ need two tables with the same columns.

| Operation | Keeps a row if it is |
| $R\cup S$ | in $R$ or in $S$ |
| $R\cap S$ | in both |
| $R-S$ | in $R$ but not in $S$ |

The difference answers questions with "not" or "none". First take all, then remove those that have what is forbidden.

@ t0

@ sets

### Division
The division (Division) $\div$ answers questions with "for all". $R\div S$ gives the values that occur in $R$ together with every single row of $S$.

$$ ⟦π[personID, filmID](Rating) ÷ π[filmID](Film)⟧ $$

This gives the persons who have rated all films.

@ divide

## Aggregation
### One value from many rows
An aggregation (Aggregation) $\mathcal{G}$ calculates one value from many rows. The functions are count, sum, min, max and avg.

@ onevalue

### Aggregation over the whole table
Without an index on the left there is one result row for the whole table.

$$ ⟦𝒢[max(minutes)](Film)⟧ $$

@ onerow

### Aggregation by groups
An attribute on the left of $\mathcal{G}$ forms groups. Each different value gives one row with its own result.

$$ ⟦[director]𝒢[count(filmID)](Film)⟧ $$

@ groups

### Comparing with an aggregate
The result of an aggregation is a table too. To compare it with single rows, put it next to them with a product and select the rows where both values agree. So you find the row to which a maximum belongs.

@ nextto

## Reading an expression
An expression is read from the inside to the outside.

#1. Start with the innermost brackets and write down their columns.
#2. Say in words what one row means, for example "one rating with the data of its author".
#3. Follow every operation outwards and change this sentence.
#4. Translate difference as "without", division as "all" and grouping as "for each".
#5. Name the remaining columns and give the result in one short sentence. Do not describe the single operations.

@ inside
''',
  '3.2': r'''
## Planning a query
### Named steps
An algebra expression is built from small steps. Each step gets a name with the arrow $\leftarrow$ and can be used later like a table.

$$ ⟦A ← σ[minutes ≥ 90](Film)⟧ $$

### Finding the tables
Collect the attributes that the question mentions. Write down their tables and the keys that connect them. If a foreign key has another name than the key, rename it or use a product with a selection.

@ path

### Keeping the key
Carry the key until the end. Two persons can have the same name, and a projection on the name would merge them too early.

@ names

## Extreme values
### Rows with an extreme value
Questions with "longest", "shortest" or "most" look for rows with an extreme value (Extremwert). Several rows can share it, and all of them belong to the result.

@ tie

### Maximum without aggregation
A row has the largest value if no other row is larger. So find all losers and take them away.

#1. Rename a copy of the table, because it is compared with itself.
#2. Build the product and select the rows in which the first value is smaller than the second. These are the losers.
#3. Project the losers on their key.
#4. Subtract them from all keys. The winners are left.
#5. Join the winners back to get their other attributes.

@ losers

$$ ⟦B ← ρ[B(otherID, longer)](π[filmID, minutes](Film))⟧ $$

$$ ⟦L ← π[filmID](σ[minutes < longer](Film × B))⟧ $$

$$ ⟦π[filmID](Film) − L⟧ $$

### Extremum with aggregation
An aggregation gives only the value, not the row to which it belongs. So the value is calculated first and compared afterwards.

#1. Calculate the minimum or maximum in a relation with one row.
#2. Rename its column to the name of the original column.
#3. Join it with the original table. Only rows with this value find a partner.

@ t3

### Largest number of rows
"The most films" needs two aggregations: count for each group, then take the maximum of these numbers. Join the maximum back to the numbers to find the group.

@ t0

## Rows without a partner
"Without a rating" is a difference: all keys minus the keys that occur in the other table. Join the remaining keys with the original table if you need more attributes.

$$ ⟦π[filmID](Film) − π[filmID](Rating)⟧ $$

@ minus

## Values for each group
### Group and function
"For each director" means a grouping. The group attribute stands on the left of $\mathcal{G}$, the function on the right.

@ pergroup

### Filter before the aggregation
If only some rows may count, remove the others first. A sum over films without ratings must not see the rated films.

@ order

### Set effect in sums and averages
A relation contains no equal rows. If you project on director and minutes before the sum, two films of the same length become one row. Keep the key of the film in the table until the aggregation is done.

@ lost

## Extremum inside a selection
"The best rating of the shortest film" contains two extreme values. They must be found one after the other.

#1. Find the rows with the first extreme value.
#2. Join them with the second table. Only partners of these rows are left.
#3. Find the second extreme value among the remaining rows only.
#4. Join back and project on the attributes in the question.

The order matters. The best rating of all may belong to a film that is not the shortest.

@ twoSteps
''',
  '3.3': r'''
## Rules for the translation
### Table for the translation
Every part of an E-R diagram has its place in the relational model. The ranges decide how many relations are needed.

| E-R diagram | Relational model |
| Strong entity set | Relation with its key |
| Weak entity set | Relation with the owner's key and discriminator |
| Composite attribute | One column for each part |
| Multivalued attribute | Relation of its own |
| Many-to-many | Relation of its own |
| One-to-many | Foreign key on the "many" side |

### Multivalued attribute as a relation
A cell holds only one value. So the values go into a separate relation with the key of the entity. Both columns together are the key.

$$ ⟦Phone(‹matrNr›, ‹phone›)⟧ $$

@ phones

## Relationship sets
### Looking at the two maxima
For a relationship set, look only at the two maxima. A maximum of 1 means that one side has a single partner.

@ kinds

### Many-to-many relationship
If both maxima are larger than 1 (viele-zu-viele), the relationship set becomes a relation. It contains the keys of both partners and its own attributes. Both keys together form the primary key.

$$ ⟦attends(‹matrNr›, ‹courseID›, grade)⟧ $$

@ many

### One-to-many relationship
If one entity has at most one partner (eins-zu-viele), its relation can store this partner as a foreign key. A relation of its own would only need the key of this side.

$$ ⟦Room(‹roomID›, buildingID)⟧ $$

With minimum 1 the foreign key must not be empty. With minimum 0 it may be `NULL`.

@ store

### One-to-one relationship
If both maxima are 1 (eins-zu-eins), one foreign key is enough. It must also be unique, or two rows could share the same partner. If both ranges are `[1..1]`, both entity sets can even become one common relation.

@ unique

### Relationship set with a weak entity set
A weak entity set takes part with its complete key. All columns of this key are copied together and form one common foreign key.

@ wholekey

## Specialisation as relations
Each special entity set becomes a relation with the key of the general one and its own attributes. This key is also a foreign key.

$$ ⟦Pet(‹petID›, name)⟧ $$

$$ ⟦Cat(‹petID›, lives)⟧ $$

The attributes of the general set are stored only once. A join brings them back.

@ isa

## Keys in the result
### Unique and minimal
A key must be unique and minimal.

### Candidate key
A candidate key (Schlüsselkandidat) is any set of attributes that is unique and minimal. One of them is chosen as the primary key. In a one-to-one relation both partner keys are candidates.

@ choose

### List of foreign keys
A foreign key is always named with its target, for example `Cat.petID` refers to `Pet.petID`. If the target key has several columns, all of them belong to the same foreign key.

## Translating a whole diagram
A fixed order makes sure that nothing is forgotten.

#1. Translate the strong entity sets. Resolve composite attributes.
#2. Translate the weak entity sets with the keys of their owners. Skip the double diamonds.
#3. Create a relation for every multivalued attribute.
#4. Translate the ISA triangles.
#5. Translate the other diamonds according to their maxima.
#6. Underline every primary key and list all foreign keys with their targets.
''',
  '3.4': r'''
## SQL query
### Order of the clauses
SQL describes the wanted result. A query (Abfrage) always has the same order of clauses.

```sql-text
SELECT   columns
FROM     tables
WHERE    condition for single rows
GROUP BY columns that form the groups
HAVING   condition for whole groups;
```

@ clauses

### Comparison with the algebra
The clauses do the work of the operations from 3.1.

| SQL | Algebra |
| `SELECT` | Projection $\pi$ |
| `FROM A, B` | Product $\times$ |
| `NATURAL JOIN` | Join $\bowtie$ |
| `WHERE` | Selection $\sigma$ |
| `GROUP BY` | Groups of $\mathcal{G}$ |

`SELECT` keeps equal rows. `SELECT DISTINCT` removes them.

### Joining tables
A `NATURAL JOIN` connects all columns with the same name. With different names, list both tables and write the condition in `WHERE`. If both tables have a column with the same name, write the table in front of it.

```sql
SELECT Person.name, Film.title
FROM Person, Film
WHERE Person.personID = Film.director;
```

@ joined

## Grouping
### One row for each group
`GROUP BY` collects all rows with the same value in one group (Gruppe). The result has one row for each group.

@ groups

### Aggregate functions
`COUNT`, `SUM`, `AVG`, `MIN` and `MAX` calculate one value for each group. `COUNT(*)` counts the rows. Without `GROUP BY` the whole table is one group.

@ fivefunctions

### Columns after SELECT
A group has many rows but gives only one. So `SELECT` may contain only group columns and aggregate functions. If you want the name, add it to `GROUP BY` next to the key.

@ whichname

### Condition for groups
`WHERE` tests single rows before the groups are formed. It cannot see a count. `HAVING` tests the finished groups.

```sql
SELECT filmID, COUNT(*)
FROM Rating
GROUP BY filmID
HAVING COUNT(*) = 2;
```

@ t2

## Rows without a counterpart
### Missing partner
"Persons who are no directors" asks for a missing partner. A normal join cannot find it, because it only shows existing pairs.

@ alone

### Subquery with NOT IN
A subquery (Unterabfrage) is a query in brackets. `NOT IN` keeps a row if its value does not occur in the list of the subquery.

```sql
SELECT name
FROM Person
WHERE personID NOT IN
  (SELECT director FROM Film);
```

@ notin

### Subquery with NOT EXISTS
`NOT EXISTS` is true if the subquery finds no row. The subquery may use values of the outer row.

```sql
SELECT name
FROM Person P
WHERE NOT EXISTS
  (SELECT * FROM Film
   WHERE director = P.personID);
```

If the list can contain `NULL`, prefer `NOT EXISTS`. `NOT IN` never gives true then.

@ nofilm

## From the question to the query
Translate the question from the back to the front.

#1. Underline the wanted output. It stands after `SELECT`.
#2. Find the tables with these attributes and connect them.
#3. Put conditions for one row into `WHERE`, for example "is no director".
#4. Look for "for each", "exactly two" or "at least three". Then you need `GROUP BY` and `HAVING`.
#5. A total over all remaining rows needs an aggregate function without `GROUP BY`.
''',
  '4.1': r'''
## Creating a table
### Command CREATE TABLE
`CREATE TABLE` defines the name of a table, its columns and its rules. The rules are called integrity constraints (Integritätsbedingungen). The DBMS refuses every row that breaks one of them.

```sql-text
CREATE TABLE Name (
  column TYPE rule,
  FOREIGN KEY (column) REFERENCES Other(key),
  CHECK (condition)
);
```

### Data types
The type (Datentyp) sets the domain of a column.

| Type | Values |
| `INTEGER` | Whole numbers |
| `CHAR(8)` | Texts of exactly 8 characters |
| `VARCHAR(30)` | Texts of at most 30 characters |
| `BOOLEAN` | `TRUE`, `FALSE` or `NULL` |

### Primary key of several columns
A key of one column can stand behind the column. A key of several columns gets its own line: `PRIMARY KEY (ship, minute)`. Only the combination must be unique then.

@ combined

## Rules for one column
### Rules for single values
Most rules concern the values of a single column.

### NULL and NOT NULL
`NULL` means unknown or missing (unbekannt). It is allowed by default. `NOT NULL` forbids it. The phrase "if known" in a text means that `NULL` stays allowed.

@ unknown

### UNIQUE
`UNIQUE` forbids equal values in different rows. A column can be `UNIQUE` without being the primary key. "Every ferry has a route, and no two have the same" needs both `NOT NULL` and `UNIQUE`.

@ twokinds

### CHECK
`CHECK` contains a condition that every row must fulfil.

```sql-text
CHECK (kiosks <= 20)
```

A condition has three possible results. Only `FALSE` is refused. With `NULL` the comparison is unknown (unbekannt), so the row is accepted.

@ check

## Rules for texts
### Two tools for texts
Two tools check the form of a text.

### Length of a text
`LENGTH(name)` gives the number of characters. It is compared like a number.

@ count

### Pattern with LIKE
`LIKE` compares a text with a pattern (Muster).

| Sign | Stands for |
| `_` | exactly one character |
| `%` | any number of characters, also none |
| other sign | itself |

The pattern `'T-___'` fits all texts with T, a hyphen and three characters. The pattern `'%A%'` fits all texts that contain an A.

@ pattern

### Forbidding a combination
"Not both at the same time" is the negation of an "and".

```sql-text
CHECK (NOT (code LIKE '%X%' AND code LIKE '%Y%'))
```

One of the two letters alone is still allowed. `NOT LIKE '%X%' AND NOT LIKE '%Y%'` would be too strict.

@ both

## Foreign keys
### Values from the other table
`FOREIGN KEY (hall) REFERENCES Hall(hall)` allows only values that exist in the other table. Two columns may refer to the same table, for example a start and a destination. Each one needs its own line.

@ twoways

### Order of creation
A table can only refer to a table that exists. Create the tables without foreign keys first.

@ first

### Referential actions
A referential action (referentielle Aktion) says what happens to the referring rows when the referenced row is deleted or its key is changed. It stands behind the foreign key, in the table that refers.

| Rule | Effect |
| `ON DELETE CASCADE` | The referring rows are deleted too |
| `ON DELETE SET NULL` | The reference becomes `NULL` |
| `ON UPDATE CASCADE` | The new key value is copied |
| No rule | The change is refused |

`SET NULL` only works if the column may be `NULL`.

@ t4

## From the text to the table
Translate each sentence into exactly one rule.

#1. Write the columns with their types and the primary key.
#2. Find all foreign keys. A column that contains the name of another thing usually refers to it.
#3. Translate "every" into `NOT NULL`, "unique" into `UNIQUE` and numbers or patterns into `CHECK`.
#4. Check for each action: Is it a deletion or a change? Which table refers?
#5. Order the tables so that every referenced table comes first.
#6. Test each rule with an allowed row, a forbidden row and `NULL`.
''',
  '4.2': r'''
## Joining several tables
### Way along the foreign keys
The answer often lies in one table and the condition in another. The way between them follows the foreign keys.

@ way

### JOIN with ON
`JOIN ... ON` names the columns that belong together. Several joins follow each other.

```sql
SELECT Timetable.harbour, Ship.line
FROM Timetable
  JOIN Ship ON Timetable.ship = Ship.ship;
```

@ t3

### Alias
An alias (Alias) is a short name for a table, for example `Timetable t`. It is necessary when the same table is used twice.

@ shortname

### Conditions with AND and OR
`AND` is evaluated before `OR`. Put brackets around alternatives when another condition follows. A harbour that fulfils both alternatives, or is visited several times, appears several times. `DISTINCT` removes the repetitions.

@ brackets

## Counting in groups
### Group for each value
`GROUP BY` forms one group for each value, as in 3.4.

@ groupcount

### COUNT with DISTINCT
`COUNT(harbour)` counts all visits. `COUNT(DISTINCT harbour)` counts every harbour once, even if two ships of the line call there.

```sql
SELECT line, COUNT(harbour), COUNT(DISTINCT harbour)
FROM Ship JOIN Timetable
  ON Ship.ship = Timetable.ship
GROUP BY line;
```

@ distinct

## Queries with "all"
### Double negation
SQL has no word for "for all". The sentence must be turned around with a double negation (doppelte Verneinung).

@ turnaround

### Double NOT EXISTS
"The line calls at all harbours" means: there is no harbour at which the line does not call.

$$! \forall h\,P(h)\iff\neg\exists h\,\neg P(h) $$

The outer query takes a candidate. The first subquery looks for a missing partner. The second one checks whether the pair exists.

```sql-text
SELECT candidate FROM Candidates c
WHERE NOT EXISTS (
  SELECT * FROM Required r
  WHERE NOT EXISTS (
    SELECT * FROM Pairs p
    WHERE p.candidate = c.candidate
      AND p.required = r.required));
```

@ missing

### Comparing two counts
The same question can be answered by counting. A candidate has all partners if its number of different partners equals the number of all partners. Here `DISTINCT` is essential.

@ all

## Comparing with an average
### Subquery with one number
A value can be compared with the result of a subquery (Unterabfrage) that gives one number.

@ above

### Average of counts
The average number of visits is an average of counts. Aggregate functions cannot stand inside each other, so there are two steps.

#1. Count the visits for each harbour in a subquery and give the number a name.
#2. Calculate the average of these numbers.
#3. Compare the count of each group with it in `HAVING`.

A harbour without any visit does not appear in the timetable. Decide whether it counts for the average and say so.

@ average

## Sorting
`ORDER BY` stands at the end and sorts the result. `ASC` means ascending (aufsteigend) and is the default. `DESC` means descending (absteigend).

@ sorted

## From the question to the SQL query
Look for the signal words first.

| Words | Tool |
| or, and | Brackets in `WHERE` |
| different | `DISTINCT` |
| for each | `GROUP BY` |
| all | Double `NOT EXISTS` |
| above average | Subquery with `AVG` |
| sorted | `ORDER BY` |
''',
  '4.3': r'''
## Changing the content
### Choosing the rows with WHERE
The DML changes the rows of a table. The table itself stays as it is. A condition after `WHERE` chooses the rows. Without `WHERE` all rows are changed.

@ where

### Deleting rows
`DELETE FROM` removes all rows for which the condition is true.

```sql-text
DELETE FROM Ship WHERE line = 3;
```

If other tables refer to these rows, the referential actions from 4.1 decide what happens there.

@ deleted

### Changing values
`UPDATE` names the table, `SET` the new value and `WHERE` the rows. The new value can be calculated from the old one.

```sql-text
UPDATE Harbour
SET kiosks = kiosks + 1
WHERE accessible = TRUE;
```

A calculation with `NULL` gives `NULL` again. An unknown number stays unknown.

@ update

### Condition over several tables
`DELETE` and `UPDATE` name only one table. If the condition depends on other tables, use a subquery. `IN` keeps the rows whose key occurs in its result.

```sql-text
DELETE FROM Ship
WHERE ship IN (SELECT ship FROM Timetable
               WHERE harbour = 'Wedel');
```

@ subquery

### Two conditions for one thing
"Calls at Altona and at Wedel" cannot be tested in one row. One row contains only one harbour, so `harbour = 'Altona' AND harbour = 'Wedel'` is never true. Each condition needs its own subquery, and both are joined with `AND`.

@ t3

## Changing the structure
### Changing the table itself
The DDL changes the table itself.

@ newcolumn

### Adding and removing a column
`ALTER TABLE` changes an existing table (Schemaänderung). A new column is empty at first: all old rows have `NULL` there.

```sql-text
ALTER TABLE Ship ADD captain VARCHAR(30);
ALTER TABLE Ship DROP COLUMN captain;
```

@ alter

### Adding a rule
A new `CHECK` is added in the same way. The rows that exist already must fulfil it, or the DBMS refuses the change.

```sql-text
ALTER TABLE Ferry ADD CHECK (line >= 1);
```

A sensible rule describes a limit from reality. A minute, for example, lies in a fixed range.

@ oldrows

### Removing a table
`DROP TABLE` removes the rows and the structure. Afterwards the table no longer exists. If a foreign key of another table refers to it, the DBMS refuses. First remove the references, or use `CASCADE` if the system knows it.

@ t0

## Choosing the command
Two questions lead to the right command.

| Goal | Content | Structure |
| Add | `INSERT` | `ALTER TABLE ... ADD` |
| Change | `UPDATE` | `ALTER TABLE` |
| Remove | `DELETE` | `DROP TABLE` |

#1. Decide whether rows or the table itself should change.
#2. Write the condition as a `SELECT` first and look at the rows.
#3. Replace `SELECT` by `DELETE` or `UPDATE` with the same condition.
#4. Check which foreign keys refer to the changed rows or columns.
''',
  '4.4': r'''
## Self-join
### Table joined with itself
A self-join (Selbstverbund) connects a table with itself. It is needed when two rows of the same table belong together, for example a departure and an arrival in one timetable.

@ twocopies

### Two roles
The table is listed twice, and each copy gets an alias. The alias names the role (Rolle): one copy for the start, one for the destination. Think of two identical printed timetables side by side.

```sql-text
FROM Timetable a, Timetable b
```

Without a condition every row meets every row, also itself.

@ roles

@ meetings

### Connecting the two roles
The condition must say which two rows belong to the same trip.

- `a.ship = b.ship`: the traveller stays on the same ship.
- `a.direction = b.direction`: the ship does not turn around between the two stops.

If one of these conditions is missing, the result contains connections that need a change or go the wrong way.

@ samerip

## Direct connection
### Pair of stops
A direct connection (Direktverbindung) is a pair of stops of the same vehicle, first the start and then the destination.

@ direct

### Order in time
The arrival must be later than the departure. The traveller must be ready before the departure.

$$! \text{ready}\le\text{departure}<\text{arrival} $$

At the start, equality is allowed: whoever is ready in minute 5 catches the ship of minute 5. Between departure and arrival equality is not allowed.

@ t1

@ times

### Places as conditions
The names of the start and the destination are fixed values. Each one belongs to its own copy: the start to `a.harbour`, the destination to `b.harbour`.

@ fixedplaces

## Shaping the result
### Names and order of the columns
The result table has given column names and a given order.

### Renaming output columns
`AS` gives an output column a new name. So `a.minute` and `b.minute` can become Departure and Arrival. Constant values can also be selected.

@ newnames

### Adding a third table
If the line is stored in another table, join it by its key. All conditions can stand in one `WHERE` clause, joined by `AND`.

@ tables

### Sorting by arrival
`ORDER BY` accepts the new column name. Ascending order puts the earliest arrival first.

@ earliest

## Building the query
Every part of the question gives one line.

#1. List the timetable twice with aliases, and the table with the line.
#2. Fix the start in the first copy and the destination in the second.
#3. Connect both copies by vehicle and direction, and the line by its key.
#4. Add the conditions for ready, departure and arrival.
#5. Select the columns with their new names and sort them.
#6. Test the query with one connection that is too early and one in the wrong direction.
''',
};
