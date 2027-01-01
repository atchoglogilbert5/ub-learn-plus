// The original Databases exercise sheets as tests: every part of every Aufgabe with its own statements, diagrams and relations,
// in the order of the sheet. See parseQuestions.
const databasesSheetQuestions = r'''
# 1.1 a) > 1.1.1.1
? True or false, and why? "Databases make it possible to store structured data permanently."
+ True, permanent storage of structured data is their basic task
- False, only files on the disk are permanent
- True, but only while the DBMS is running
- False, a database can only store unstructured data
! The data stay when a program ends or the computer is switched off. The schema gives them their structure.

# 1.1 b) > 1.1.1.3
? True or false, and why? "A database allows unrestricted access to all stored data."
+ False, access rights and views limit what each user sees
- True, all data are in the same database
- False, a database allows no access at all
- True, access can only be limited in file systems
! Access control is one of the tasks of the DBMS. Every user sees only the part that the rights allow.

# 1.1 c) > 1.1.3.3
? True or false, and why? "The database language DML makes it possible to change the instance of a database."
+ True, `INSERT`, `UPDATE` and `DELETE` change the content, and that is the instance
- False, the instance is changed with the DDL
- False, the DML can only read
- True, because the DML creates new tables
! The instance is the content at one moment. The schema is the structure, and it is changed with the DDL.

# 1.1 d) > 1.1.2
? True or false, and why? "A disadvantage of databases compared to file systems are problems of heterogeneity."
+ False, heterogeneity is a problem of file systems
- True, every table has a different file format
- True, a database cannot store different data types
- False, neither of the two has this problem
! With files every program can use its own format. In a database all programs use the same schema.

# 1.1 e) > 1.1.6.2
? True or false, and why? "One goal of database design is to comply with the ACID properties."
+ False, ACID describes what the DBMS guarantees for transactions
- True, ACID is the result of the conceptual phase
- False, ACID is a data model
- True, every E-R diagram must be atomic, consistent, isolated and durable
! Atomicity, consistency, isolation and durability are properties of transactions in the running system, not of a design.

# 1.1 f) > 1.1.1.2
? True or false, and why? "A DBMS is a special method for storing data permanently."
+ False, it is a software system that manages databases
- True, DBMS is the name of the storage method
- False, it is the collection of the data itself
- True, it is a special file format
! The DBMS is the software. It stores the data, but it also answers queries, protects the data and controls transactions.

# 1.1 g) > 1.1.3.1
? True or false, and why? "The data model determines the possible structures of a database."
+ True, in the relational model, for example, all data must be tables
- False, it only determines the names of the tables
- False, it only determines the content
- True, it determines which rows are stored
! The data model gives the tools for the structure. The schema then describes the structure of one database with these tools.

# 1.1 h) > 1.1.5
? True or false, and why? "The E-R model is a tool for the logical design phase of a database."
+ False, it is a tool for the conceptual phase
- True, its tables are created in the logical phase
- False, it is a tool for the physical phase
- False, it is a tool for the initial phase
! The order is initial, conceptual, logical, physical. In the logical phase the finished E-R diagram is translated into a schema.

# 1.1 i) > 1.1.3.4
? True or false, and why? "The database language DDL makes it possible to specify the domain of attributes."
+ True, for example with `Name VARCHAR(30)` in `CREATE TABLE`
- False, the domain is specified with the DML
- False, the DBMS finds the domain itself
- True, because the DDL inserts the values
! The domain belongs to the structure of a table, and the DDL defines the structure.

# 1.1 j) > 1.1.3.2
? True or false, and why? "The relational data model organizes data in the form of tables."
+ True, a relation is a table with rows and columns
- False, it organizes data as entities and relationships
- False, it organizes data as a tree
- True, but every table may have only one column
! Each row is one record, each column is one attribute. Entities and relationships belong to the E-R model.

# 1.2 a) > 1.2.1.2
? What are the essential functions of the DDL?
+ Create, change and remove tables, with domains, keys and conditions
- Read, insert, change and delete rows
- Answer queries and sort results
- Draw E-R diagrams
! DDL stands for data definition language: it defines the schema, for example with `CREATE TABLE`, `ALTER TABLE` and `DROP TABLE`.

# 1.2 a) > 1.2.1.3
? What are the essential functions of the DML?
+ Read, insert, change and delete data
- Create, change and remove tables
- Specify domains, keys and conditions
- Translate E-R diagrams into tables
! DML stands for data manipulation language: it works with the content, for example with `SELECT`, `INSERT`, `UPDATE` and `DELETE`.

# 1.2 b) > 1.2.1.4
? How are DDL and DML connected?
+ The DDL defines the schema, and every statement of the DML must fit it
- The DML defines the schema, and the DDL fills it with rows
- They belong to different database systems
- They have no connection, each works with its own data
! First the structure is created, then it is filled. In SQL both languages are parts of one language.

# 1.2 b) > 1.2.1.1
? What is the difference between DDL and DML?
+ The DDL changes the schema, the DML works with the instance
- The DDL changes the instance, the DML works with the schema
- The DDL is for users, the DML only for the designer
- The DDL only reads, the DML only writes
! Schema means structure, instance means content. The DML also contains the queries, which change nothing.

# 1.2 c) > 1.2.2
? What is also called a query language?
+ The DML, strictly speaking its part that only reads
- The DDL
- The E-R model
- The DBMS
! A query asks for data without changing them, in SQL with `SELECT`. In everyday use the whole DML is called a query language.

# 1.2 d) > 1.2.3.4
? What does referential integrity mean?
+ Every value of a foreign key exists as a key in the relation it refers to, or is `NULL`
- Every value of a primary key occurs in a foreign key
- Every attribute has a value
- Every relation has at least one foreign key
! A reference must not lead to something that does not exist. The opposite direction, a row that nobody refers to, is allowed.

# 1.2 d) > 1.2.3.6
? Which example shows referential integrity in the relational data model?
+ `Exam.student` contains only numbers that occur in `Student.studentID`
- `Student.name` is never empty
- `Student.studentID` contains no number twice
- Every student in `Student` has at least one exam
! The example needs two relations and a foreign key in one of them. The unique number is only the key, and a student without an exam breaks no reference.

# 1.3 a) > 1.3.1.5
? Which parts does this E-R diagram contain?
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
+ Two entity sets, one relationship set, two attributes
- One entity set, two relationship sets, two attributes
- Three entity sets, two attributes
- Two relationship sets, one entity set, two keys
! Rectangles are entity sets: Kunde (customer) and Artikel. The diamond kaufen (buy) is a relationship set. The ellipses Name and KundenID are attributes.

# 1.3 a) > 1.3.2.3
? In the diagram the name KundenID is underlined, and Name is not. What does the line mean?
+ KundenID is the primary key of Kunde
- KundenID can have several values
- KundenID may be empty
- KundenID belongs to kaufen
! No two customers have the same KundenID, but two customers can have the same name.

# 1.3 b) > 1.3.3
? Which situation does the diagram describe?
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
+ Customers, who have a name and a unique ID, buy articles
- Every customer buys exactly one article
- Articles, which have a name and a unique ID, are bought by customers
- Customers with the same name buy the same articles
! One sentence for each diamond is enough. There are no numbers at the lines, so nothing is said about how many articles a customer buys.

# 1.3 c) > 1.3.2.1
? Why can the elements of the entity set Artikel not be identified?
+ Artikel has no primary key, not even an attribute
- Artikel is bought by several customers
- Artikel has no number at its line
- KundenID is the key of Artikel
! Nothing distinguishes one article from another. An attribute such as an article number, as the primary key, would solve the problem.

# 1.4 a) > 1.4.1.1
? What happens in the initial design phase?
+ One finds out which data the users need, and describes it in plain language
- One draws an E-R diagram
- One creates the tables
- One chooses the fastest storage
! It is the first phase. The designer talks to the future users, and the result is a description of the requirements.

# 1.4 a) > 1.4.2
? What happens in the conceptual design phase?
+ The requirements are translated into a conceptual schema, for example an E-R diagram
- The users are asked for the first time what they need
- The E-R diagram is translated into relations
- The tables are filled with data
! The diagram shows entities, attributes and relationships. It does not depend on a certain data model yet.

# 1.4 b) > 1.4.1.2
? Which text is a sensible example of the result of an initial design phase?
+ "A library lends books. Each book has a number and a title, each reader a card number and a name. We want to know who has which book."
- "Book(number, title), Reader(cardNumber, name)"
- "A bank gives loans to customers."
- "`CREATE TABLE Book (number INTEGER)`"
! The result describes the data and the wishes of the users in plain language. Relations and SQL belong to later phases, and banks, loans and customers are excluded on the sheet.

# 1.4 c) > 1.4.3.2
? The diagram should contain at least two entity sets, four attributes and one relationship set. Is this one enough?
```er
key number -0.2 0
attribute title 0.8 0
entity Book 0.3 1
relation lends 1.5 1
key cardNr 2.3 0
attribute name 3.3 0
entity Reader 2.8 1
Book -- number
Book -- title
Book -- lends
lends -- Reader
Reader -- cardNr
Reader -- name
```
+ Yes, all three numbers are reached
- No, one entity set is missing
- No, two attributes are missing
- No, the relationship set is missing
! Two rectangles, four ellipses and one diamond. The two keys count as attributes too.

# 1.4 c) > 1.4.3.1
? "Readers lend books. Each reader has a unique card number and a name." How do you capture this with the E-R model?
+ Entity sets Reader and Book, relationship set lends, key card number
- Entity sets Reader and lends, relationship set Book, key name
- Entity set Reader, attributes Book and lends, no key
- Entity sets card number and name, relationship set Reader
! Nouns with their own data become entity sets, the verb becomes the relationship set, and the unique property becomes the key.

# 2.1 a) > 2.1.1.2
? "A zoo (Tierpark) has in total `[min..max]` animals." Which range is right?
```er
entity Tierpark 0 0
relation hat 1.4 0
entity Tier 2.8 0
Tierpark [9..19] -- hat
Tier [1..1] -- hat
```
+ `[9..19]`
- `[1..1]`
- `[0..19]`
- `[3..18]`
! The sentence begins with one zoo, so the range next to Tierpark counts. `[1..1]` says that an animal belongs to exactly one zoo.

# 2.1 b) > 2.1.2.2
? "A keeper (Pfleger) strokes `[min..max]` animals." Which range is right?
```er
entity Pfleger 0 0
relation streichelt 1.4 0
entity Igel 2.8 0
isa ISA 2.8 1.1
entity Ente 1.4 1.1
entity Tier 2.8 2.1
Pfleger [2..14] -- streichelt
Igel [2..4] -- streichelt
ISA -- Igel
ISA -- Ente
Tier == ISA
```
+ `[2..14]`
- `[0..14]`
- `[2..4]`
- `[0..*]`
! Next to Pfleger stands `[2..14]`. Keepers stroke only hedgehogs (Igel), and every hedgehog is an animal.

# 2.1 c) > 2.1.3
? "An animal is stroked by `[min..max]` persons." Which range is right?
```er
entity Pfleger 0 0
relation streichelt 1.4 0
entity Igel 2.8 0
isa ISA 2.8 1.1
entity Ente 1.4 1.1
entity Tier 2.8 2.1
Pfleger [2..14] -- streichelt
Igel [2..4] -- streichelt
ISA -- Igel
ISA -- Ente
Tier == ISA
```
+ `[0..4]`
- `[2..4]`
- `[2..14]`
- `[0..14]`
! An animal can be a duck (Ente) that is not a hedgehog. Nobody strokes it, so the minimum is 0. A hedgehog is stroked by at most 4 keepers.

# 2.1 d) > 2.1.3
? "In a zoo work `[min..max]` persons." Which range is right?
```er
entity Pfleger 0 0
relation arbeitet 1.4 0
entity Tierpark 2.8 0
Pfleger [0..2] -- arbeitet
arbeitet -- Tierpark
```
+ `[0..*]`
- `[0..2]`
- `[1..*]`
- `[1..2]`
! There is no range next to Tierpark, and that means `[0..*]`. The range `[0..2]` belongs to one keeper, who works in at most 2 zoos.

# 2.1 e) > 2.1.4.4
? "4 hedgehogs (Igel) are at the same time `[min..max]` ducks (Enten)." Which range is right?
```er
entity Igel 0 0
isa ISA 1.2 0
entity Ente 2.4 0
entity Tier 1.2 1.1
ISA -- Igel
ISA -- Ente
Tier == ISA
```
+ `[0..4]`
- `[0..0]`
- `[4..4]`
- `[0..*]`
! There is no d in this triangle, so the diagram allows that an animal is both. None of the 4 hedgehogs or all of them can be ducks too.

# 2.1 f) > 2.1.4.1
? "20 hedgehogs are stroked by `[min..max]` keepers." What is the maximum?
```er
entity Pfleger 0 0
relation streichelt 1.4 0
entity Igel 2.8 0
Pfleger [2..14] -- streichelt
Igel [2..4] -- streichelt
```
= 80
! Every hedgehog is stroked by 4 keepers, and all of them are different: $20\cdot4=80$.

# 2.1 f) > 2.1.4.2
? "20 hedgehogs are stroked by `[min..max]` keepers." What is the minimum?
```er
entity Pfleger 0 0
relation streichelt 1.4 0
entity Igel 2.8 0
Pfleger [2..14] -- streichelt
Igel [2..4] -- streichelt
```
= 3
! Every hedgehog needs at least 2 keepers, so there are at least $20\cdot2=40$ pairs. One keeper takes at most 14 of them, and $40:14\approx2.9$, so 3 keepers are needed.

# 2.1 g) > 2.1.4.3
? "20 visitors (Besucher) visit in total `[min..max]` zoos." Type the range as [min..max].
```er
entity Besucher 0 0
relation besucht 1.4 0
entity Tierpark 2.8 0
Besucher [1..9] -- besucht
Tierpark [3..18] -- besucht
```
= [2..180] | 2..180 | [2-180] | 2-180 | 2 to 180
! Maximum: $20\cdot9=180$ different zoos. Minimum: each visitor goes to only one zoo, but a zoo has at most 18 visitors, so 20 visitors need 2 zoos.

# 2.1 h) > 2.1.5
? "All animals of a zoo are stroked by in total `[min..max]` persons." Which range is right?
```er
entity Pfleger 0 0
relation streichelt 1.4 0
entity Igel 2.8 0
isa ISA 2.8 1.1
entity Ente 1.4 1.1
entity Tierpark 0 2.1
relation hat 1.4 2.1
entity Tier 2.8 2.1
Pfleger [2..14] -- streichelt
Igel [2..4] -- streichelt
ISA -- Igel
ISA -- Ente
Tier == ISA
Tierpark [9..19] -- hat
Tier [1..1] -- hat
```
+ `[0..76]`
- `[2..76]`
- `[18..76]`
- `[0..266]`
! Minimum: all animals of the zoo can be ducks, which nobody strokes. Maximum: 19 animals, all of them hedgehogs, each with 4 different keepers, $19\cdot4=76$.

# 2.2 a) > 2.2.1.2
? "A clinic is uniquely identified by its address (composed of postcode, street and number)." How is the address drawn?
+ As an underlined composite attribute with the three parts
- As a multivalued attribute with a double ellipse
- As a weak entity set with three discriminators
- As three relationship sets
! An attribute with parts is composite. It is underlined, because it is the primary key of the clinic.

# 2.2 a) > 2.2.4
? "A clinic contains between 1 and 3 departments." Departments are weak. Which ranges are right?
+ Clinic `[1..3]`, Department `[1..1]`
- Clinic `[1..1]`, Department `[1..3]`
- Clinic `[0..3]`, Department `[0..1]`
- Clinic `[1..3]`, Department `[0..*]`
! "Between 1 and 3" is said about one clinic, so it stands next to Clinic. A weak entity always has exactly one owner.

# 2.2 b) > 2.2.1.3
? "A department has a field, a code number and some tasks." How are the tasks drawn?
+ With a double ellipse
- With a dotted underline
- With a solid underline
- As a composite attribute
! "Some tasks" means that one department can have several values, so the attribute is multivalued.

# 2.2 b) > 2.2.2.3
? "Field and code number can uniquely identify a department (with the help of the address of its clinic)." What are the discriminator and the key of Department?
+ Discriminator field, code number; key postcode, street, number, field, code number
- Discriminator postcode, street, number; key field, code number
- Discriminator code number; key field, code number
- Discriminator field, code number; key field, code number
! The key of a weak entity set is the whole key of its owner together with the discriminator.

# 2.2 b) > 2.2.4
? "A department occupies at least 9 rooms. A department is entered by at most 20 persons." Which ranges stand next to Department?
+ `[9..*]` for the rooms and `[0..20]` for the persons
- `[0..9]` for the rooms and `[20..*]` for the persons
- `[9..9]` for the rooms and `[1..20]` for the persons
- `[1..1]` for the rooms and `[0..*]` for the persons
! "At least" fixes only the minimum, "at most" only the maximum.

# 2.2 c) > 2.2.2.4
? "The number can identify a room within its department." How many attributes does the key of Room have?
= 6
! Room is weak, and its owner Department is weak itself. So the key contains postcode, street and number of the clinic, field and code number of the department, and the number of the room.

# 2.2 c) > 2.2.3
? "A room has at most one specialization: office or laboratory." How is the ISA triangle drawn?
+ With a d and a single line
- With a d and a double line
- Without a d and with a single line
- Without a d and with a double line
! "At most one" means that both at once is impossible, so it is disjoint. A room can also be neither, so it is partial.

# 2.2 d) > 2.2.3
? "Every person is a specialist and/or a patient." How is the ISA triangle drawn?
+ Without a d and with a double line
- With a d and a double line
- With a d and a single line
- Without a d and with a single line
! "Every" means total, so the line is double. "And/or" means that both at once is possible, so there is no d.

# 2.2 d) > 2.2.1.3
? "A person gets a name, a unique PersonID, a telephone number and various e-mail addresses." Which attributes get a special symbol?
+ PersonID is underlined, the e-mail addresses get a double ellipse
- PersonID gets a dotted underline, the telephone number a double ellipse
- The name is underlined, the e-mail addresses get a double ellipse
- The e-mail addresses are underlined
! The unique attribute is the key. "Various" means several values. A dotted underline would mark a discriminator, but Person is not weak.

# 2.2 d) > 2.2.4
? "Patients pay clinics. Persons enter exactly one department." Which ranges are right?
+ Patient `[0..*]` at pay, Person `[1..1]` at enter
- Patient `[1..1]` at pay, Person `[0..1]` at enter
- Patient `[1..*]` at pay, Person `[0..*]` at enter
- Patient `[0..1]` at pay, Person `[1..*]` at enter
! Nothing is said about the number of clinics a patient pays, so it is `[0..*]`. "Exactly one" is `[1..1]`.

# 2.3 a) > 2.3.2.1
? Kunst (work of art) is weak and belongs to Künstler (artist). Which relation results for Kunst?
```er
partial Typ 0 0
partial Ausgabe 1 0
attribute Wert 2 0
weak Kunst 1 1
identifying produziert 1 2.1
entity Künstler 1 3.2
key PersonID 2.3 3.2
Kunst -- Typ
Kunst -- Ausgabe
Kunst -- Wert
Kunst [1..1] -- produziert
Künstler [1..*] -- produziert
Künstler -- PersonID
```
+ $⟦Kunst(‹PersonID›, ‹Typ›, ‹Ausgabe›, Wert)⟧$
- $⟦Kunst(‹Typ›, ‹Ausgabe›, Wert)⟧$
- $⟦Kunst(‹PersonID›, Typ, Ausgabe, Wert)⟧$
- $⟦Kunst(‹PersonID›, ‹Typ›, ‹Ausgabe›, ‹Wert›)⟧$
! The weak entity set gets the key of its owner. Together with the discriminators Typ and Ausgabe it is the key.

# 2.3 a) > 2.3.3.3
? For $x=1$ every artist must have at least one work of art of their own. What does the relation Künstler need in addition?
+ Typ and Ausgabe, not `NULL`, so that (PersonID, Typ, Ausgabe) refers to Kunst
- A second PersonID as another key
- The attribute Wert as a foreign key
- Nothing, the foreign key in Kunst already guarantees it
! Every artist names one of the works. The PersonID in the reference makes sure that it is a work of their own. The foreign key in Kunst only guarantees that every work has an artist.

# 2.3 a); b) > 2.3.1
? Künstler has the composite attribute Kontakt with the parts Telefon, E-Mail and Adresse. What becomes of it in both solutions?
+ Telefon, E-Mail and Adresse are attributes of Künstler, Kontakt disappears
- Kontakt, Telefon, E-Mail and Adresse are attributes of Künstler
- Kontakt becomes a relation with the key PersonID
- Kontakt becomes part of the key
! Only the parts of a composite attribute are stored. The translation of Kontakt does not depend on $x$.

# 2.3 b) > 2.3.3.1
? For $x=0$ artists produce `[0..*]` works of art. Which foreign keys are needed?
+ Only Kunst.PersonID, which refers to Künstler
- Only (PersonID, Typ, Ausgabe) in Künstler, which refers to Kunst
- Both of them
- None
! An artist without a work is allowed now, so the simple translation is enough. A work still needs an existing artist.

# 2.3 b) > 2.3.2.1
? Which relation for the artists is right for $x=0$?
+ Künstler with the key PersonID and Name, Telefon, E-Mail, Adresse
- Künstler with the key PersonID and Name, Typ, Ausgabe, Wert
- Künstler with the key PersonID, Typ, Ausgabe and Name
- Künstler with the key Name and Telefon, E-Mail, Adresse
! Nothing about the works is stored with the artist. So an artist can be stored before the first work exists.

# 3.1 a) > 3.1.3.2
? What is the result of $⟦π[PersonID, E-Mail](Person ⋈ Review)⟧$?
```
Person(PersonID, Name,
       Alter, E-Mail)
Buch(ISBN, Autor,
     Titel, Seiten)
Review(PersonID, ISBN,
       Inhalt, Sterne)
```
@ books
+ ID and e-mail of all persons who have written at least one review
- ID and e-mail of all persons
- ID and e-mail of all persons who have written a book
- One row for each review, also if rows are equal
! The join keeps only persons who occur in Review. The result is a set, so a person with several reviews appears once.

# 3.1 b) > 3.1.3.3
? What is the result of $⟦π[Name, Alter](σ[PersonID = Autor ∧ Seiten ≥ 100](Person × Buch))⟧$?
```
Person(PersonID, Name,
       Alter, E-Mail)
Buch(ISBN, Autor,
     Titel, Seiten)
Review(PersonID, ISBN,
       Inhalt, Sterne)
```
+ Name and age of all authors of at least one book with at least 100 pages
- Name and age of all authors whose books all have at least 100 pages
- Name and age of all persons who reviewed a book with at least 100 pages
- Name and age of all authors of at least 100 books
! The condition PersonID = Autor keeps the pairs of a person and an own book. One book with 100 pages or more is enough.

# 3.1 c) > 3.1.3.4
? What is the result of $⟦π[ISBN](Buch) − π[ISBN](σ[Sterne ≥ 3 ∧ Sterne ≤ 7](Review))⟧$?
```
Person(PersonID, Name,
       Alter, E-Mail)
Buch(ISBN, Autor,
     Titel, Seiten)
Review(PersonID, ISBN,
       Inhalt, Sterne)
```
+ All books that never got 3 to 7 stars, also those without a review
- All books that got 3 to 7 stars
- All books with a review, but none with 3 to 7 stars
- All books whose average is below 3 or above 7 stars
! The books with such a review are subtracted from all books. A book without any review stays in the result.

# 3.1 d) > 3.1.3.5
? What is the result of $⟦𝒢[count(PersonID)](π[PersonID, ISBN](Review) ÷ π[ISBN](Buch))⟧$?
```
Person(PersonID, Name,
       Alter, E-Mail)
Buch(ISBN, Autor,
     Titel, Seiten)
Review(PersonID, ISBN,
       Inhalt, Sterne)
```
@ books
+ The number of persons who have reviewed all books
- The number of books that all persons have reviewed
- The number of reviews of each person
- The number of persons who have reviewed at least one book
! The division gives the PersonIDs that are combined with every ISBN. After that they are counted.

# 3.1 e) > 3.1.4.3
? What is the result of $⟦π[Name](σ[Alter = Total](Person ⋈ ρ[T(PersonID, Total)]([Autor]𝒢[sum(Seiten)](Buch))))⟧$?
```
Person(PersonID, Name,
       Alter, E-Mail)
Buch(ISBN, Autor,
     Titel, Seiten)
Review(PersonID, ISBN,
       Inhalt, Sterne)
```
+ The names of all authors whose age is equal to the total pages of their books
- The names of all authors whose age is equal to the number of their books
- The names of the oldest authors
- The names of all authors with a book that has as many pages as they are years old
! The books are grouped by author and their pages are added. The selection keeps the persons whose age is equal to this sum.

# 3.1 f) > 3.1.4.4
? The first step is $⟦A := σ[Seiten = max(Seiten)](Buch × 𝒢[max(Seiten)](Buch))⟧$. What does A contain?
```
Person(PersonID, Name,
       Alter, E-Mail)
Buch(ISBN, Autor,
     Titel, Seiten)
Review(PersonID, ISBN,
       Inhalt, Sterne)
```
+ The books with the most pages
- The largest number of pages, without a book
- The longest book of each author
- All books, each with its own number of pages twice
! The aggregation gives one number. It is combined with every book, and the books with exactly this number of pages are kept.

# 3.1 f) > 3.1.4.4
? The second step is $⟦B := 𝒢[max(Seiten), min(Sterne)](Review ⋈ A)⟧$. What does B contain?
+ One row: the largest number of pages and the fewest stars among the reviews of the longest books
- One row for each review of the longest books
- One row: the largest number of pages and the fewest stars of all reviews
- The longest books with their worst reviews
! There is no attribute in front of 𝒢, so there is only one group. The join with A keeps only reviews of the longest books.

# 3.1 f) > 3.1.4.4
? The last step is $⟦π[Inhalt](σ[Seiten = max(Seiten) ∧ Sterne = min(Sterne)](Buch ⋈ Review × B))⟧$. What is the result of the whole query?
+ The contents of the worst reviews of the longest books
- The contents of the worst reviews of all books
- The contents of the best reviews of the longest books
- The titles of the longest books with the worst reviews
! Both values of B must fit: the number of pages of the longest books and the fewest stars among their reviews. Inhalt is the text of a review.

# 3.2 a) > 3.2.2.2
? The authors with the longest books are wanted, without an aggregate function. A is $⟦ρ[S(andere)](π[Seiten](Buch))⟧$. Which expression L gives the longest books?
```
Buch(ISBN, Autor,
     Titel, Seiten)
A(andere)
```
+ $⟦π[ISBN](Buch) − π[ISBN](σ[Seiten < andere](Buch × A))⟧$
- $⟦π[ISBN](Buch) − π[ISBN](σ[Seiten > andere](Buch × A))⟧$
- $⟦π[ISBN](σ[Seiten > andere](Buch × A))⟧$
- $⟦π[ISBN](Buch) − π[ISBN](σ[Seiten ≤ andere](Buch × A))⟧$
! A book is not the longest if another one has more pages: Seiten < andere. These books are subtracted from all. With ≤ nothing would be left, because every book is equal to itself.

# 3.2 a) > 3.2.2.2
? L contains the ISBN of the longest books. Which last step gives their authors?
+ $⟦π[Autor](Buch ⋈ L)⟧$
- $⟦π[Autor](Buch) − L⟧$
- $⟦π[Autor](L)⟧$
- $⟦[Autor]𝒢[max(Seiten)](Buch)⟧$
! L has only the attribute ISBN. The join with Buch brings the author back.

# 3.2 b) > 3.2.2.3
? Which expression finds the authors with the shortest books, using the minimum function?
```
Buch(ISBN, Autor,
     Titel, Seiten)
```
+ $⟦π[Autor](σ[Seiten = min(Seiten)](Buch × 𝒢[min(Seiten)](Buch)))⟧$
- $⟦[Autor]𝒢[min(Seiten)](Buch)⟧$
- $⟦π[Autor](𝒢[min(Seiten)](Buch))⟧$
- $⟦𝒢[min(Seiten)](π[Autor](Buch))⟧$
! The aggregation gives only the number. It is combined with every book, and the books with this value are kept. Grouping by author would give the shortest book of every author.

# 3.2 c) > 3.2.2.4
? The authors with the most books are wanted. Which first step C(Autor, n) is right?
```
Buch(ISBN, Autor,
     Titel, Seiten)
```
+ $⟦[Autor]𝒢[count(ISBN)](Buch)⟧$
- $⟦[ISBN]𝒢[count(Autor)](Buch)⟧$
- $⟦𝒢[count(ISBN)](Buch)⟧$
- $⟦[Autor]𝒢[max(ISBN)](Buch)⟧$
! There is one group for each author, and the books in it are counted.

# 3.2 c) > 3.2.2.4
? C(Autor, n) contains the number of books of each author. Which second step gives the authors with the most books?
+ $⟦π[Autor](σ[n = max(n)](C × 𝒢[max(n)](C)))⟧$
- $⟦π[Autor](𝒢[max(n)](C))⟧$
- $⟦[Autor]𝒢[max(n)](C)⟧$
- $⟦𝒢[max(n)](C)⟧$
! The largest number is combined with all rows of C, and the rows with this number are kept.

# 3.2 d) > 3.2.3
? For each author with at least one book without a review, the sum of the pages of these books is wanted. Which first step A gives the books without a review?
```
Buch(ISBN, Autor,
     Titel, Seiten)
Review(PersonID, ISBN,
       Inhalt, Sterne)
```
+ $⟦π[ISBN](Buch) − π[ISBN](Review)⟧$
- $⟦π[ISBN](Review) − π[ISBN](Buch)⟧$
- $⟦π[ISBN](Buch ⋈ Review)⟧$
- $⟦π[ISBN](σ[Sterne = 0](Review))⟧$
! All books minus the books with a review. A review with 0 stars is still a review.

# 3.2 d) > 3.2.3
? A contains the ISBN of the books without a review. Which second step gives the sum of their pages for each author?
+ $⟦[Autor]𝒢[sum(Seiten)](Buch ⋈ A)⟧$
- $⟦𝒢[sum(Seiten)](Buch ⋈ A)⟧$
- $⟦[ISBN]𝒢[sum(Seiten)](Buch ⋈ A)⟧$
- $⟦[Autor]𝒢[count(Seiten)](Buch ⋈ A)⟧$
! The join adds the author and the pages. There is one group for each author, and authors without such a book do not appear.

# 3.2 e) > 3.1.4.3
? Which expression gives the average number of pages per book for all authors?
```
Buch(ISBN, Autor,
     Titel, Seiten)
```
+ $⟦[Autor]𝒢[avg(Seiten)](Buch)⟧$
- $⟦𝒢[avg(Seiten)](Buch)⟧$
- $⟦[Autor]𝒢[avg(Seiten)](π[Autor, Seiten](Buch))⟧$
- $⟦[Seiten]𝒢[avg(Autor)](Buch)⟧$
! One group for each author. With the projection before it, two books of an author with the same number of pages would count only once.

# 3.2 f) > 3.2.5
? The contents of the best reviews of the shortest books are wanted. A contains the shortest books, and B is $⟦Review ⋈ A⟧$. Which last step is right?
```
Person(PersonID, Name,
       Alter, E-Mail)
Buch(ISBN, Autor,
     Titel, Seiten)
Review(PersonID, ISBN,
       Inhalt, Sterne)
```
+ $⟦π[Inhalt](σ[Sterne = max(Sterne)](B × 𝒢[max(Sterne)](B)))⟧$
- $⟦π[Inhalt](σ[Sterne = max(Sterne)](B × 𝒢[max(Sterne)](Review)))⟧$
- $⟦π[Inhalt](σ[Sterne = max(Sterne)](Review × 𝒢[max(Sterne)](B)))⟧$
- $⟦π[Inhalt](𝒢[max(Sterne)](B))⟧$
! Both parts must use B. The maximum over Review could belong to another book, and a selection from Review would also find reviews of other books.

# 3.3 > 3.3.1.2
? Step 1: the strong entity sets. Which relation results for E2 without its relationship sets?
```er
attribute D 1.3 0
key C 0 1
entity E2 1.3 1
E2 -- D
E2 -- C
```
+ $⟦E2(‹C›, D)⟧$
- $⟦E2(C, ‹D›)⟧$
- $⟦E2(‹C›, ‹D›)⟧$
- $⟦E2(‹C›)⟧$ and $⟦E2D(‹D›)⟧$
! C is underlined, so it is the key. D is a simple attribute and stays in the relation.

# 3.3 > 3.3.2.4
? Step 2: R1. Every E1 has exactly one E2, and the other way round. What does a foreign key C in E1 need?
```er
key C 0 0
entity E2 0 1
relation R1 1.4 1
entity E1 2.8 1
key A 2.3 0
attribute B 3.3 0
E2 -- C
E1 -- A
E1 -- B
E2 [1..1] -- R1
E1 [1..1] -- R1
```
+ It must be `UNIQUE` and `NOT NULL`: $⟦E1(‹A›, B, C)⟧$
- It must be part of the key: $⟦E1(‹A›, ‹C›, B)⟧$
- Nothing, a foreign key is always unique
- It is impossible, R1 always needs a relation of its own
! `NOT NULL` gives every E1 a partner, and `UNIQUE` prevents two E1 with the same partner. One relation with all attributes of E1 and E2 is possible too.

# 3.3 > 2.2.2.3
? Step 3: E3 is weak, its owner is E2. Which relation results for E3 with its simple attributes?
```er
key C 0 0
entity E2 1.3 0
identifying R2 1.3 1.1
weak E3 1.3 2.2
partial E 0 2.2
attribute F 2.6 2.2
E2 -- C
E2 [1..*] -- R2
E3 [1..1] -- R2
E3 -- E
E3 -- F
```
+ $⟦E3(‹C›, ‹E›, F)⟧$
- $⟦E3(‹E›, F)⟧$
- $⟦E3(‹C›, E, F)⟧$
- $⟦E3(‹C›, ‹E›, ‹F›)⟧$
! The key consists of the key C of the owner and the discriminator E. R2 needs no relation of its own.

# 3.3 > 3.3.1.2
? Step 4: E3 has the key (C, E) and the multivalued attribute G. Which relation results for G?
```er
multi G 0 0
weak E3 1.3 0
partial E 2.6 0
E3 -- G
E3 -- E
```
+ $⟦E3G(‹C›, ‹E›, ‹G›)⟧$
- $⟦E3G(‹C›, ‹E›, G)⟧$
- $⟦E3G(‹E›, ‹G›)⟧$
- None, G becomes a normal attribute of E3
! One element of E3 can have several values of G, so G must belong to the key. The key of E3 is copied completely.

# 3.3 > 3.3.3
? Step 5: E4 is a special E1 (key A). It has the attributes L and M and the composite attribute K with the parts I and J. Which relation results for E4?
```er
entity E1 1.3 0
isa ISA 1.3 1.1
entity E4 1.3 2.2
attribute L 0.2 3.2
attribute M 0 2.2
attribute K 2.6 2.2
attribute I 3.6 1.7
attribute J 3.6 2.7
E1 -- ISA
ISA -- E4
E4 -- L
E4 -- M
E4 -- K
K -- I
K -- J
```
+ $⟦E4(‹A›, L, M, I, J)⟧$
- $⟦E4(‹A›, L, M, K, I, J)⟧$
- $⟦E4(‹L›, M, I, J)⟧$
- $⟦E4(‹A›, B, L, M, I, J)⟧$
! E4 gets the key of the general set. K is replaced by its parts. B is already stored in E1.

# 3.3 > 3.3.2.2
? Step 6: R3 connects E3, key (C, E), with E4, key A, and has the attribute H. Which relation results?
```er
weak E3 0 1
relation R3 1.4 1
entity E4 2.8 1
attribute H 1.4 0
E3 [1..*] -- R3
E4 [1..*] -- R3
R3 -- H
```
+ $⟦R3(‹C›, ‹E›, ‹A›, H)⟧$
- $⟦R3(‹C›, ‹E›, ‹A›, ‹H›)⟧$
- $⟦R3(‹E›, ‹A›, H)⟧$
- $⟦R3(‹C›, ‹E›, A, H)⟧$
! Many on both sides: the relation gets both complete keys. H belongs to the pair and is not part of the key.

# 3.3 > 3.3.4.2
? The relations are $⟦E2(‹C›, D)⟧$, $⟦E1(‹A›, B, C)⟧$, $⟦E3(‹C›, ‹E›, F)⟧$, $⟦E3G(‹C›, ‹E›, ‹G›)⟧$, $⟦E4(‹A›, L, M, I, J)⟧$ and $⟦R3(‹C›, ‹E›, ‹A›, H)⟧$. How many foreign keys are there?
= 6
! E1.C and E3.C refer to E2, E3G.(C, E) refers to E3, E4.A refers to E1, R3.(C, E) refers to E3 and R3.A refers to E4.

# 3.3 > 3.3.4.2
? To which relation does A in $⟦R3(‹C›, ‹E›, ‹A›, H)⟧$ refer?
+ To E4, because R3 connects E3 with E4
- To E1, because A is the key of E1
- To E3, because A is a part of its key
- To no relation, A is only a key
! Only the special elements of E4 take part in R3. A reference to E1 would also allow elements that are not in E4.

# 3.4 a) > 3.4.2.4
? Which query determines all persons who have written exactly two reviews?
```
Review(PersonID, ISBN,
       Inhalt, Sterne)
```
+ `SELECT PersonID FROM Review GROUP BY PersonID HAVING COUNT(*) = 2`
- `SELECT PersonID FROM Review WHERE COUNT(*) = 2`
- `SELECT PersonID FROM Review GROUP BY ISBN HAVING COUNT(*) = 2`
- `SELECT PersonID FROM Review GROUP BY PersonID HAVING COUNT(*) >= 2`
! One group for each person. A condition on a group stands in `HAVING`, because `WHERE` looks at single rows before the groups are formed.

# 3.4 a) > 3.4.2.4
? The names of these persons are wanted too. What belongs behind `FROM`?
```
SELECT PersonID, Name
FROM ...
GROUP BY PersonID, Name
HAVING COUNT(*) = 2;
```
+ `Person NATURAL JOIN Review`
- `Person`
- `Review`
- `Person NATURAL JOIN Buch`
! The name is in Person, the reviews are in Review. After the join each person has one row for each review.

# 3.4 b) > 3.4.3.2
? Which query determines the sum of the stars of all reviews by persons who are not authors? `Autor` is never `NULL`.
```
Buch(ISBN, Autor,
     Titel, Seiten)
Review(PersonID, ISBN,
       Inhalt, Sterne)
```
+ `SELECT SUM(Sterne) FROM Review WHERE PersonID NOT IN (SELECT Autor FROM Buch)`
- `SELECT SUM(Sterne) FROM Review, Buch WHERE PersonID <> Autor`
- `SELECT SUM(Sterne) FROM Review WHERE ISBN NOT IN (SELECT ISBN FROM Buch)`
- `SELECT COUNT(Sterne) FROM Review WHERE PersonID NOT IN (SELECT Autor FROM Buch)`
! The subquery lists all authors. With `PersonID <> Autor` in a product almost every review would be kept, and counted several times.

# 3.4 b) > 3.4.3.2
? Why is `NOT IN` with a subquery needed for "persons who are not authors"?
+ A person is not an author only if none of the books has them as the author
- `WHERE` does not allow the sign `<>`
- `SUM` works only together with a subquery
- Authors have no PersonID
! One book with another author says nothing. The person must be missing in the whole column `Autor`.

# 4.1 a) > 4.1.2.3
? "A station has (if known) at least 0 toilets." Which rule implements exactly this?
+ `CHECK (Toiletten >= 0)`
- `Toiletten INTEGER NOT NULL`
- `CHECK (Toiletten > 0)`
- `Toiletten INTEGER UNIQUE`
! "If known" allows `NULL`. `CHECK` lets `NULL` pass, because the comparison is unknown and not false.

# 4.1 a) > 4.1.3.1
? "The name of a station has a length of at least 3 characters." Which rule is right?
+ `CHECK (LENGTH(Name) >= 3)`
- `CHECK (Name >= 3)`
- `Name VARCHAR(3)`
- `CHECK (Name LIKE '___')`
! `LENGTH` counts the characters. `VARCHAR(3)` limits to at most 3, and the pattern with three underscores allows exactly 3.

# 4.1 a) > 4.1.2.1
? "The domain of the attributes Barrierefrei and Unterirdisch is {TRUE, FALSE, NULL}." What do you write?
+ `Barrierefrei BOOLEAN`
- `Barrierefrei BOOLEAN NOT NULL`
- `Barrierefrei CHAR(5)`
- `Barrierefrei BOOLEAN UNIQUE`
! A `BOOLEAN` attribute has exactly these three values, so no additional rule is needed.

# 4.1 b) > 4.1.4.3
? "For the attribute Richtung, changes of the referenced station shall cascade." Which foreign key in `Fahrplan` is right?
@ tram_rename
+ `FOREIGN KEY (Richtung) REFERENCES Bahnstation(Name) ON UPDATE CASCADE`
- `FOREIGN KEY (Richtung) REFERENCES Bahnstation(Name) ON DELETE CASCADE`
- `FOREIGN KEY (Station) REFERENCES Bahnstation(Name) ON UPDATE CASCADE`
- `FOREIGN KEY (Name) REFERENCES Fahrplan(Richtung) ON UPDATE CASCADE`
! A change is `UPDATE`. If a station gets a new name, all timetables with this direction get it too.

# 4.1 b) > 4.1.4.3
? "Timetables whose 'Station' attributes refer to removed stations are deleted." Which rule does the foreign key Station get?
+ `ON DELETE CASCADE`
- `ON DELETE SET NULL`
- `ON UPDATE CASCADE`
- No rule, this happens by itself
! `CASCADE` passes the deletion on to the rows that refer to the station. Without a rule the DBMS would refuse to delete the station.

# 4.1 c) > 4.1.2.2
? "Every tram gets a colour. Every colour is unique." Which definition is right?
+ `Farbe VARCHAR(10) NOT NULL UNIQUE`
- `Farbe VARCHAR(10) UNIQUE`
- `Farbe VARCHAR(10) NOT NULL`
- `Farbe VARCHAR(10) PRIMARY KEY`
! `NOT NULL` forces a value, `UNIQUE` forbids equal ones. The primary key of the table is already Linie.

# 4.1 c) > 4.1.2.3
? "The attribute Linie of a tram is at least 1. The route of a tram can also be NULL." What do you write?
+ `CHECK (Linie >= 1)` and `Strecke VARCHAR`
- `CHECK (Linie > 1)` and `Strecke VARCHAR`
- `CHECK (Linie >= 1)` and `Strecke VARCHAR NOT NULL`
- `Linie INTEGER UNIQUE` and `Strecke VARCHAR UNIQUE`
! "At least 1" includes 1. The route gets no rule, because `NULL` is allowed unless a rule forbids it.

# 4.1 d) > 4.1.3.2
? "The attribute Fahrzeug has the form FN-XX-XX, where X stands for arbitrary characters." Which rule is right?
+ `CHECK (Fahrzeug LIKE 'FN-__-__')`
- `CHECK (Fahrzeug LIKE 'FN-%-%')`
- `CHECK (Fahrzeug = 'FN-XX-XX')`
- `CHECK (Fahrzeug LIKE 'FN-XX-XX')`
! An underscore stands for exactly one character. The percent sign would also allow FN-1-2345.

# 4.1 d) > 4.1.3.3
? "The attribute Fahrzeug must not contain the letters Q and R at the same time." Which condition is right?
+ `NOT (Fahrzeug LIKE '%Q%' AND Fahrzeug LIKE '%R%')`
- `Fahrzeug NOT LIKE '%Q%' AND Fahrzeug NOT LIKE '%R%'`
- `NOT (Fahrzeug LIKE '%Q%' OR Fahrzeug LIKE '%R%')`
- `Fahrzeug NOT LIKE '%QR%'`
! One of the two letters alone is allowed, so only both together are forbidden. `'%QR%'` would only find R directly after Q.

# 4.1 d) > 4.1.4.3
? "When referenced trams are deleted, these are marked with NULL." Which foreign key in `Fahrzeug` is right?
+ `FOREIGN KEY (Linie) REFERENCES Straßenbahn(Linie) ON DELETE SET NULL`
- `FOREIGN KEY (Linie) REFERENCES Straßenbahn(Linie) ON DELETE CASCADE`
- `FOREIGN KEY (Linie) REFERENCES Straßenbahn(Linie) ON UPDATE SET NULL`
- `FOREIGN KEY (Fahrzeug) REFERENCES Straßenbahn(Linie) ON DELETE SET NULL`
! The vehicles stay, but without a line. `CASCADE` would delete the vehicles too.

# 4.1 a); b); c); d) > 4.1.4.1
? "Mark all four foreign key relationships." Which attributes are the four foreign keys?
```
Bahnstation(Name, Barrierefrei,
  Unterirdisch, Toiletten)
Straßenbahn(Linie, Farbe, Strecke)
Fahrzeug(Fahrzeug, Linie)
Fahrplan(Fahrzeug, Minute,
  Richtung, Station)
```
+ Fahrplan.Fahrzeug, Fahrplan.Richtung, Fahrplan.Station, Fahrzeug.Linie
- Fahrplan.Fahrzeug, Fahrplan.Minute, Fahrplan.Richtung, Fahrplan.Station
- Bahnstation.Name, Straßenbahn.Linie, Fahrzeug.Fahrzeug, Fahrzeug.Linie
- Fahrplan.Richtung, Fahrplan.Station, Fahrzeug.Linie, Straßenbahn.Farbe
! Richtung and Station both refer to Bahnstation, Fahrplan.Fahrzeug to Fahrzeug, and Fahrzeug.Linie to Straßenbahn.

# 4.1 a); b); c); d) > 4.1.4.1
? In which order can the four tables be created?
@ tram_plan
+ Bahnstation, Straßenbahn, Fahrzeug, Fahrplan
- Fahrplan, Fahrzeug, Straßenbahn, Bahnstation
- Fahrzeug, Straßenbahn, Bahnstation, Fahrplan
- Bahnstation, Fahrplan, Straßenbahn, Fahrzeug
! A table must exist before another one refers to it. So Straßenbahn comes before Fahrzeug, and Fahrplan comes last.

# 4.2 a) > 4.2.1.4
? Which query determines all underground stations with at least two toilets?
```
Bahnstation(Name, Barrierefrei,
  Unterirdisch, Toiletten)
```
+ `SELECT Name FROM Bahnstation WHERE Unterirdisch = TRUE AND Toiletten >= 2`
- `SELECT Name FROM Bahnstation WHERE Unterirdisch = TRUE AND Toiletten > 2`
- `SELECT Name FROM Bahnstation WHERE Unterirdisch = TRUE OR Toiletten >= 2`
- `SELECT Unterirdisch FROM Bahnstation WHERE Toiletten >= 2`
! Both conditions must hold, and "at least two" includes 2.

# 4.2 b) > 4.2.1.2
? All stations that are served by Linie 4 or by a yellow tram are wanted. What belongs behind `FROM`?
```
SELECT DISTINCT Station
FROM ...
WHERE Linie = 4 OR Farbe = 'gelb';
```
@ tram_plan
+ `Fahrplan NATURAL JOIN Fahrzeug NATURAL JOIN Straßenbahn`
- `Fahrplan NATURAL JOIN Fahrzeug`
- `Fahrzeug NATURAL JOIN Straßenbahn`
- `Fahrplan`
! The station is in Fahrplan and the colour in Straßenbahn. Only Fahrzeug connects the two.

# 4.2 b) > 4.2.1.4
? "Served by Linie 4 or by a yellow tram": why is `DISTINCT` needed?
```
SELECT DISTINCT Station
FROM Fahrplan NATURAL JOIN Fahrzeug
  NATURAL JOIN Straßenbahn
WHERE Linie = 4 OR Farbe = 'gelb';
```
+ A station is served several times per hour and would appear several times
- Without it, only one of the two conditions would be used
- Without it, the stations would not be sorted
- `NATURAL JOIN` is only allowed together with `DISTINCT`
! Every row of the timetable is one stop of one vehicle. SQL keeps equal rows, unlike relational algebra.

# 4.2 c) > 4.2.2
? Which query determines for each tram the number of different stations served?
```
Fahrzeug(Fahrzeug, Linie)
Fahrplan(Fahrzeug, Minute,
  Richtung, Station)
```
+ `SELECT Linie, COUNT(DISTINCT Station) FROM Fahrplan NATURAL JOIN Fahrzeug GROUP BY Linie`
- `SELECT Linie, COUNT(Station) FROM Fahrplan NATURAL JOIN Fahrzeug GROUP BY Linie`
- `SELECT Linie, COUNT(DISTINCT Station) FROM Fahrplan NATURAL JOIN Fahrzeug`
- `SELECT Station, COUNT(DISTINCT Linie) FROM Fahrplan NATURAL JOIN Fahrzeug GROUP BY Station`
! Trams are marked by their line, so there is one group for each line. Without `DISTINCT` a station would count once for every stop.

# 4.2 d) > 4.2.3.2
? All stations that are served by all lines are wanted. What belongs into the gap?
```
SELECT b.Name
FROM Bahnstation b
WHERE ... (
  SELECT Linie FROM Straßenbahn
  EXCEPT
  SELECT f.Linie
  FROM Fahrplan p
    NATURAL JOIN Fahrzeug f
  WHERE p.Station = b.Name
);
```
+ `NOT EXISTS`
- `EXISTS`
- `b.Name IN`
- `b.Name NOT IN`
! The subquery contains the lines that do not serve the station. For the wanted stations there is no such line.

# 4.2 d) > 4.2.3.3
? Another way: count the lines. Which condition keeps the stations that are served by all lines?
```
SELECT Station
FROM Fahrplan NATURAL JOIN Fahrzeug
GROUP BY Station
...
```
+ `HAVING COUNT(DISTINCT Linie) = (SELECT COUNT(*) FROM Straßenbahn)`
- `HAVING COUNT(*) = (SELECT COUNT(*) FROM Straßenbahn)`
- `HAVING COUNT(DISTINCT Linie) = (SELECT COUNT(*) FROM Fahrzeug)`
- `WHERE COUNT(DISTINCT Linie) = (SELECT COUNT(*) FROM Straßenbahn)`
! The number of different lines at the station is compared with the number of all lines. One line can have several vehicles and stop several times.

# 4.2 e) > 4.2.4.2
? The stations that are served more often than average (per hour) are wanted. Which table `Halte(Station, n)` is needed first?
+ `SELECT Station, COUNT(*) FROM Fahrplan GROUP BY Station`
- `SELECT Station, AVG(Minute) FROM Fahrplan GROUP BY Station`
- `SELECT Station, COUNT(*) FROM Fahrplan`
- `SELECT Fahrzeug, COUNT(*) FROM Fahrplan GROUP BY Fahrzeug`
! The timetable is the same every hour, so each of its rows is one stop per hour. They are counted for each station.

# 4.2 e) > 4.2.4.1
? `Halte(Station, n)` contains the number of stops of each station. Which condition keeps the stations that are served more often than average?
```
SELECT Station
FROM Halte
WHERE ...
```
+ `n > (SELECT AVG(n) FROM Halte)`
- `n > AVG(n)`
- `n >= (SELECT MAX(n) FROM Halte)`
- `n > (SELECT AVG(Minute) FROM Fahrplan)`
! The average needs a subquery of its own, because an aggregate function is not allowed directly in `WHERE`.

# 4.2 e) > 4.2.5
? "Sort the results by station name in descending order." What stands at the end of the query?
+ `ORDER BY Station DESC`
- `ORDER BY Station`
- `ORDER BY Station ASC`
- `GROUP BY Station DESC`
! Descending means from Z to A. Without `DESC` the names would be sorted from A to Z.

# 4.3 a) > 4.3.1.4
? "Delete all trams that serve both the station Jahnplatz and the station Nordpark." Which subquery gives the lines at Jahnplatz?
```
Fahrzeug(Fahrzeug, Linie)
Fahrplan(Fahrzeug, Minute,
  Richtung, Station)
```
@ tram_plan
+ `SELECT Linie FROM Fahrplan NATURAL JOIN Fahrzeug WHERE Station = 'Jahnplatz'`
- `SELECT Linie FROM Fahrzeug WHERE Station = 'Jahnplatz'`
- `SELECT Linie FROM Fahrplan NATURAL JOIN Fahrzeug WHERE Station = 'Jahnplatz' AND Station = 'Nordpark'`
- `SELECT Station FROM Fahrplan NATURAL JOIN Fahrzeug WHERE Linie = 'Jahnplatz'`
! The station is in Fahrplan, the line in Fahrzeug. One row has only one station, so Nordpark needs a second subquery.

# 4.3 a) > 4.3.1.5
? J contains the lines at Jahnplatz and N the lines at Nordpark. Which statement deletes the trams that serve both stations?
+ `DELETE FROM Straßenbahn WHERE Linie IN (J) AND Linie IN (N)`
- `DELETE FROM Straßenbahn WHERE Linie IN (J) OR Linie IN (N)`
- `DELETE FROM Fahrplan WHERE Station = 'Jahnplatz' AND Station = 'Nordpark'`
- `DROP TABLE Straßenbahn WHERE Linie IN (J) AND Linie IN (N)`
! "Both" means that the line must be in the two lists. The trams are rows of Straßenbahn, and rows are removed with `DELETE`.

# 4.3 b) > 4.3.1.3
? "Increase the number of toilets of all underground stations by 2." Which statement is right?
+ `UPDATE Bahnstation SET Toiletten = Toiletten + 2 WHERE Unterirdisch = TRUE`
- `UPDATE Bahnstation SET Toiletten = 2 WHERE Unterirdisch = TRUE`
- `UPDATE Bahnstation SET Toiletten = Toiletten + 2`
- `ALTER TABLE Bahnstation SET Toiletten = Toiletten + 2 WHERE Unterirdisch = TRUE`
! The new value is calculated from the old one. Without `WHERE` all stations would be changed.

# 4.3 b) > 4.3.1.3
? The number of toilets of an underground station is not known (`NULL`). What is it after this change?
```
UPDATE Bahnstation
SET Toiletten = Toiletten + 2
WHERE Unterirdisch = TRUE;
```
+ Still `NULL`
- 2
- 0
- The DBMS refuses the whole change
! Every calculation with an unknown value has an unknown result.

# 4.3 c) > 4.3.2.1
? "Extend the table Fahrzeug by an attribute 'Baujahr' (year of construction)." Which statement is right?
+ `ALTER TABLE Fahrzeug ADD Baujahr INTEGER`
- `UPDATE Fahrzeug ADD Baujahr INTEGER`
- `INSERT INTO Fahrzeug (Baujahr) VALUES (INTEGER)`
- `CREATE TABLE Fahrzeug ADD Baujahr INTEGER`
! A new column changes the structure of a table that already exists. It needs a name and a domain.

# 4.3 d) > 4.3.2.1
? "Remove the attribute 'Baujahr' from the table Fahrzeug." Which statement is right?
+ `ALTER TABLE Fahrzeug DROP COLUMN Baujahr`
- `DELETE Baujahr FROM Fahrzeug`
- `UPDATE Fahrzeug SET Baujahr = NULL`
- `DROP TABLE Fahrzeug.Baujahr`
! `DELETE` removes rows, not columns. With `UPDATE` the column would still exist, only without values.

# 4.3 e) > 4.3.2.2
? "Extend the table Fahrplan by a sensible CHECK condition." Which statement is right?
```
Fahrplan(Fahrzeug, Minute,
  Richtung, Station)
```
+ `ALTER TABLE Fahrplan ADD CHECK (Minute >= 0 AND Minute <= 59)`
- `ALTER TABLE Fahrplan ADD CHECK (Minute >= 0 OR Minute <= 59)`
- `ALTER TABLE Fahrplan ADD CHECK (Station = Richtung)`
- `UPDATE Fahrplan ADD CHECK (Minute >= 0 AND Minute <= 59)`
! An hour has the minutes 0 to 59. With `OR` every number would be allowed. Station and Richtung are equal only at the last stop.

# 4.3 f) > 4.3.2.3
? "Delete the table Bahnstation." Which statement is right?
+ `DROP TABLE Bahnstation`
- `DELETE FROM Bahnstation`
- `ALTER TABLE Bahnstation DROP COLUMN Name`
- `UPDATE Bahnstation SET Name = NULL`
! `DELETE FROM Bahnstation` empties the table, but the empty table stays.

# 4.3 f) > 4.3.2.3
? Fahrplan refers to Bahnstation with two foreign keys, so many systems refuse `DROP TABLE Bahnstation`. What helps?
+ `DROP TABLE Bahnstation CASCADE`
- `DELETE FROM Bahnstation`
- `DROP TABLE Bahnstation SET NULL`
- Running the statement twice
! `CASCADE` also removes the foreign keys that refer to the table. Another way is to remove Fahrplan first.

# 4.4 > 4.4.1.2
? A direct connection has the attributes Start, Abfahrt, Linie, Richtung, Ziel and Ankunft. What belongs behind `FROM`?
```
Fahrzeug(Fahrzeug, Linie)
Fahrplan(Fahrzeug, Minute,
  Richtung, Station)
```
@ tram_plan
+ `Fahrplan a, Fahrplan b, Fahrzeug f`
- `Fahrplan a, Fahrzeug f`
- `Fahrplan a, Fahrzeug f, Straßenbahn s`
- `Fahrplan a, Fahrplan b`
! A connection consists of two rows of Fahrplan: the departure and the arrival. The line is in Fahrzeug.

# 4.4 > 4.4.1.3
? `a` is the departure and `b` the arrival. Which conditions make the connection direct?
+ `a.Fahrzeug = b.Fahrzeug AND a.Richtung = b.Richtung`
- `a.Station = b.Station AND a.Minute = b.Minute`
- `a.Richtung = b.Station`
- `a.Fahrzeug <> b.Fahrzeug`
! Departure and arrival belong to the same vehicle on the same trip, so nobody has to change.

# 4.4 > 4.4.3.2
? The result contains the attribute Linie. Which condition connects `Fahrzeug f` with the departure?
+ `f.Fahrzeug = a.Fahrzeug`
- `f.Linie = a.Station`
- `f.Fahrzeug = f.Linie`
- None, the DBMS connects the tables itself
! With a comma in `FROM` all rows are combined. Without this condition every connection would appear with every vehicle.

# 4.4 > 4.4.2.2
? The assumption is `XX:00 ≤ Bereit ≤ Abfahrt < Ankunft ≤ XX:59`, and Bereit is minute 5. Which conditions are right?
+ `a.Minute >= 5 AND a.Minute < b.Minute`
- `a.Minute > 5 AND a.Minute <= b.Minute`
- `a.Minute >= 5 AND b.Minute >= 5`
- `b.Minute >= 5 AND b.Minute < a.Minute`
! Bereit ≤ Abfahrt, and Abfahrt < Ankunft. The limits 0 and 59 already hold for every row of the timetable.

# 4.4 > 4.4.2.1
? The connections from Rathaus to Universität are wanted. Which conditions belong to the one `WHERE`?
+ `a.Station = 'Rathaus' AND b.Station = 'Universität'`
- `a.Station = 'Rathaus' OR b.Station = 'Universität'`
- `a.Station = 'Rathaus' AND a.Station = 'Universität'`
- `a.Station = 'Rathaus' AND a.Richtung = 'Universität'`
! Start is the station of the departure, Ziel the station of the arrival. In the example the direction is Lohmannshof, so the tram goes on after Universität.

# 4.4 > 4.4.3.1
? "Sort the results found (ascending) by [Ankunft]." Which parts of the query are right?
+ `SELECT a.Station AS Start, b.Minute AS Ankunft … ORDER BY Ankunft`
- `SELECT Start AS a.Station, Ankunft AS b.Minute … ORDER BY Ankunft`
- `SELECT a.Station AS Start, b.Minute AS Ankunft … ORDER BY Ankunft DESC`
- `SELECT a.Station AS Start, b.Minute AS Ankunft … GROUP BY Ankunft`
! The new name stands behind `AS`. `ORDER BY` sorts in ascending order, so the earliest arrival comes first.
''';
