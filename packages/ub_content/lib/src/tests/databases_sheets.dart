// Tasks like the ones on the exercise sheets, with other values and names.
const databasesSheetQuestions = r'''
# 1.1 a) > 1.1.1.1
? True or false, and why? "Data in a database are still there after the computer was switched off."
+ True, a database stores data permanently
- False, only files on the disk are permanent
- True, but only while the DBMS is running
- False, a database keeps its data in the main memory only
! Permanent storage is one of the basic tasks of a database. It does not depend on a running program.

# 1.1 b) > 1.1.1.3
? True or false, and why? "A receptionist can see the medical reports in the database of a hospital, because all data are in the same database."
+ False, access rights and views limit what each user sees
- True, a database gives every user access to all data
- False, medical reports cannot be stored in a database
- True, access can only be limited with separate files
! All data can be in one database, and still every user sees only the part that the rights allow.

# 1.1 c) > 1.1.3.3
? True or false, and why? "With `DELETE`, a command of the DML, the instance of a database is changed."
+ True, the DML works with the content, and the content is the instance
- False, `DELETE` belongs to the DDL
- False, the DML changes only the schema
- False, the instance never changes after the design
! The instance is the content at one moment. Inserting, changing and deleting rows is the task of the DML.

# 1.1 d) > 1.1.2
? True or false, and why? "An advantage of databases over file systems is that programs do not have to deal with many different file formats."
+ True, different formats are a problem of file systems, called heterogeneity
- False, heterogeneity is a problem of databases
- False, file systems have only one format
- True, but only if the database has a single table
! With files every program uses its own format. In a database all programs use the same schema.

# 1.1 e) > 1.1.6.2
? True or false, and why? "The ACID properties describe how a good E-R diagram looks."
+ False, they describe what the DBMS guarantees for transactions
- True, they are the four goals of the conceptual design phase
- False, they describe the four design phases
- True, every entity set must fulfil them
! Atomicity, consistency, isolation and durability are properties of transactions in the running system. They are not a goal of the design.

# 1.1 f) > 1.1.1.2
? True or false, and why? "A DBMS is the collection of all data that a firm has stored."
+ False, it is the software that manages the data
- True, DBMS is another word for database
- False, it is a method for storing data on a disk
- False, it is a model with rectangles and diamonds
! The collection of data is the database. The DBMS is the software that stores it, answers queries and protects it.

# 1.1 g) > 1.1.3.1
? True or false, and why? "A database can have any structure, no matter which data model it uses."
+ False, the data model determines which structures are possible
- True, the data model only determines the names of the tables
- True, the data model is only needed during the design
- False, all databases have the same structure
! In the relational model, for example, all data must have the form of tables.

# 1.1 h) > 1.1.5
? True or false, and why? "The E-R model is a tool for the conceptual design phase of a database."
+ True, its diagram is translated into tables in the logical phase afterwards
- False, it belongs to the physical phase
- False, it belongs to the initial phase, in which one talks to the users
- False, it is only drawn after the tables have been created
! The order is initial, conceptual, logical, physical. The E-R diagram is the result of the conceptual phase.

# 1.1 i) > 1.1.3.4
? True or false, and why? "With the DML one specifies that the attribute `age` may only contain whole numbers."
+ False, the domain of an attribute is specified with the DDL
- True, because numbers are inserted with the DML
- False, a DBMS finds the domain itself
- True, the DML specifies all rules of a table
! The domain belongs to the structure of a table. It is specified in `CREATE TABLE`, a command of the DDL.

# 1.1 j) > 1.1.3.2
? True or false, and why? "In the relational data model data are organized as a tree of nested files."
+ False, they are organized in tables
- True, each table is one file in the tree
- False, they are organized in rectangles and diamonds
- True, relational means that files are related
! A relation is a table: each row is one record, each column is one attribute.

# 1.2 a) > 1.2.1.2
? Which group contains only commands of the DDL?
+ `CREATE TABLE`, `ALTER TABLE`, `DROP TABLE`
- `CREATE TABLE`, `INSERT`, `DELETE`
- `SELECT`, `INSERT`, `UPDATE`
- `DROP TABLE`, `DELETE`, `UPDATE`
! The DDL defines the structure: it creates, changes and removes whole tables. `INSERT`, `DELETE` and `UPDATE` work with rows and belong to the DML.

# 1.2 a) > 1.2.1.3
? What are the essential functions of the DML?
+ Read, insert, change and delete data
- Create, change and remove tables
- Give access rights and create backups
- Specify domains, keys and conditions
! The DML works with the content. Tables, domains and keys belong to the structure and so to the DDL.

# 1.2 b) > 1.2.1.4
? How are DDL and DML connected?
+ The DDL defines the schema, and every statement of the DML must fit it
- The DML defines the schema, and the DDL fills it with rows
- Both do the same, but in different database systems
- The DDL is the part of the DML that only reads
! First the structure is created, then it is filled. The DBMS checks each inserted row against the rules of the schema.

# 1.2 b) > 1.2.1.2
? What does this statement change?
```
ALTER TABLE Pet ADD weight INTEGER;
```
+ The schema, so it belongs to the DDL
- Only the instance, so it belongs to the DML
- The schema, so it belongs to the DML
- Nothing, it is a query
! A new attribute changes the structure of the table. That is the difference between the languages: DDL for the structure, DML for the content.

# 1.2 c) > 1.2.2
? Which command belongs to the query language in the strict sense?
+ `SELECT`
- `INSERT`
- `CREATE TABLE`
- `UPDATE`
! The query language is the part of the DML that only reads. In everyday use the whole DML is often called a query language.

# 1.2 d) > 1.2.3.4
? `Order.customer` is a foreign key that refers to `Customer.customerID`. There are the customers 1, 2 and 5. Which value in `Order.customer` breaks referential integrity?
+ 4
- 5
- `NULL`
- 1
! Customer 4 does not exist, so the reference leads nowhere. `NULL` means "no reference" and is allowed, unless the attribute is `NOT NULL`.

# 1.2 d) > 1.2.3.6
? Which is a realistic example of referential integrity?
+ Every course number in `Exam` occurs in the key of `Course`
- Every course in `Course` has at least one exam
- Every exam has a different grade
- Every course has a title of at most 30 characters
! The value of a foreign key must exist in the table it refers to. The opposite direction, a course without an exam, is allowed.

# 1.3 a) > 1.3.1.5
? Which shapes does this diagram contain?
```er
key plate 0 0
entity Car 0 1
relation parks 1.3 1
entity Garage 2.6 1
attribute floors 2.6 0
Car -- plate
Car -- parks
parks -- Garage
Garage -- floors
```
+ Two entity sets, one relationship set, two attributes
- One entity set, two relationship sets, two attributes
- Two relationship sets, one entity set, two keys
- Three entity sets and two attributes
! Rectangles are entity sets: Car and Garage. The diamond parks is a relationship set, the ellipses plate and floors are attributes.

# 1.3 a) > 1.3.2.3
? What does an underlined name in an ellipse mean?
+ The attribute belongs to the primary key
- The attribute can have several values
- The attribute must be a number
- The attribute belongs to the relationship set
! Only the key is underlined. Several values are shown by a double ellipse.

# 1.3 b) > 1.3.3
? Which sentence describes the diagram best?
```er
key plate 0 0
entity Car 0 1
relation parks 1.3 1
entity Garage 2.6 1
attribute floors 2.6 0
Car -- plate
Car -- parks
parks -- Garage
Garage -- floors
```
+ Cars with a unique plate park in garages, of which the floors are stored
- Every car parks in exactly one garage
- The car with the plate "Garage" has several floors
- Garages with a unique plate contain parks
! One sentence for each diamond: cars park in garages. There are no numbers at the lines, so the diagram does not say in how many garages a car parks.

# 1.3 c) > 1.3.2.1
? Look at the diagram. Which entity set has elements that cannot be identified, and why?
```er
key plate 0 0
entity Car 0 1
relation parks 1.3 1
entity Garage 2.6 1
attribute floors 2.6 0
Car -- plate
Car -- parks
parks -- Garage
Garage -- floors
```
+ Garage, because it has no primary key
- Garage, because it has only one attribute
- Car, because two cars can have the same plate
- Both, because the diagram has no numbers at the lines
! No attribute of Garage is underlined, and two garages can have the same number of floors. One attribute would be enough if it were a key, as plate is for Car.

# 1.4 a) > 1.4.1.1
? What is the result of the initial design phase?
+ A description of the requirements in plain language
- An E-R diagram
- The commands `CREATE TABLE` for all tables
- A list of the fastest indexes
! The initial phase collects what the users need. The E-R diagram follows in the conceptual phase, the tables in the logical one.

# 1.4 a) > 1.4.2
? What happens in the conceptual design phase?
+ The requirements are translated into an E-R diagram
- The users are asked which data they need
- The E-R diagram is translated into tables
- The tables are filled with data
! It lies between the initial phase, in which one talks to the users, and the logical phase, in which the tables are created.

# 1.4 b) > 1.4.1.2
? Which text is a sensible result of an initial design phase for a zoo?
+ "Each animal has a unique number, a name and a species. Keepers feed animals. We want to know who fed which animal and when."
- "Animal(number, name, species), Keeper(keeperID, name)"
- "Animal is a rectangle, feeds is a diamond, name is an ellipse."
- "The database should be fast and modern."
! The result names the data, the connections and the questions of the users in plain language. Tables and symbols come later, and "fast and modern" says nothing about the data.

# 1.4 c) > 1.4.3.3
? "A keeper feeds an animal at a certain time." Where does the attribute time belong?
+ To the relationship set feeds
- To the entity set Keeper
- To the entity set Animal
- To a third entity set called Time with a key
! The time describes neither the keeper nor the animal but the single feeding, so it is an attribute of the relationship set.

# 1.4 c) > 1.4.3.1
? "Every tour has a unique tour number and a title. Guides lead tours. A guide has a name and a unique guideID." What does the E-R diagram contain?
+ Entity sets Tour and Guide, relationship set leads, keys tour number and guideID
- Entity sets Tour, Guide and leads, keys title and name
- Entity set Tour, relationship set Guide, key tour number
- Entity sets title and name, relationship set leads, no keys
! Nouns with their own data are entity sets, the verb is the relationship set, and the unique properties are the keys.

# 2.1 a) > 2.1.1.2
? Which range is right? "A publisher publishes in total `[min..max]` books."
```er
entity Publisher 0 0
relation publishes 1.4 0
entity Book 2.8 0
Publisher [10..25] -- publishes
Book [1..1] -- publishes
```
+ `[10..25]`
- `[1..1]`
- `[0..25]`
- `[10..*]`
! The sentence begins with one publisher, so the range next to Publisher counts. `[1..1]` says that a book has exactly one publisher.

# 2.1 a) > 2.1.1.2
? "A class is taught by `[min..max]` teachers." Type the range as [min..max].
```er
entity Teacher 0 0
relation teaches 1.4 0
entity Class 2.8 0
Teacher [2..6] -- teaches
Class [5..12] -- teaches
```
= [5..12] | 5..12 | [5-12] | 5-12 | 5 to 12
! The sentence begins with one class, and next to Class stands `[5..12]`.

# 2.1 b) > 2.1.2.2
? "An author writes `[min..max]` books." Which range is right?
```er
entity Author 0 0
relation writes 1.4 0
entity Novel 2.8 0
isa ISA 2.8 1.1
entity Comic 1.4 1.1
entity Book 2.8 2.1
Author [1..8] -- writes
Novel [1..3] -- writes
ISA -- Novel
ISA -- Comic
Book == ISA
```
+ `[1..8]`
- `[0..8]`
- `[1..3]`
- `[1..24]`
! Next to Author stands `[1..8]`. All these novels are books, and authors are not connected to comics.

# 2.1 c) > 2.1.3
? "A book is written by `[min..max]` authors." Which range is right?
```er
entity Author 0 0
relation writes 1.4 0
entity Novel 2.8 0
isa ISA 2.8 1.1
entity Comic 1.4 1.1
entity Book 2.8 2.1
Author [1..8] -- writes
Novel [1..3] -- writes
ISA -- Novel
ISA -- Comic
Book == ISA
```
+ `[0..3]`
- `[1..3]`
- `[1..8]`
- `[0..8]`
! A book can be a comic that is not a novel. Comics are not connected to writes, so the minimum is 0. A novel has at most 3 authors.

# 2.1 d) > 2.1.3
? "In a library work `[min..max]` persons." Which range is right?
```er
entity Employee 0 0
relation works 1.4 0
entity Library 2.8 0
Employee [1..2] -- works
works -- Library
```
+ `[0..*]`
- `[1..2]`
- `[1..*]`
- `[0..2]`
! There is no range next to Library, and that means `[0..*]`. The range `[1..2]` belongs to one employee, who works in 1 or 2 libraries.

# 2.1 e) > 2.1.4.4
? "6 novels are at the same time `[min..max]` comics." Which range is right?
```er
entity Novel 0 0
isa ISA 1.2 0
entity Comic 2.4 0
entity Book 1.2 1.1
ISA -- Novel
ISA -- Comic
Book == ISA
```
+ `[0..6]`
- `[0..0]`
- `[6..6]`
- `[0..*]`
! There is no d in the triangle, so the special sets may overlap. None of the 6 novels or all of them can also be comics.

# 2.1 e) > 2.1.2.3
? "3 cats are at the same time `[min..max]` dogs." Which range is right?
```er
entity Cat 0 0
disjoint ISA 1.2 0
entity Dog 2.4 0
entity Pet 1.2 1.1
ISA -- Cat
ISA -- Dog
Pet -- ISA
```
+ `[0..0]`
- `[0..3]`
- `[1..3]`
- `[3..3]`
! The d means disjoint: no pet belongs to both sets.

# 2.1 f) > 2.1.4.1
? "30 novels are written by `[min..max]` authors." Which range is right?
```er
entity Author 0 0
relation writes 1.4 0
entity Novel 2.8 0
Author [1..8] -- writes
Novel [1..3] -- writes
```
+ `[4..90]`
- `[1..90]`
- `[30..90]`
- `[3..240]`
! Maximum: $30\cdot 3=90$. Minimum: one author writes at most 8 novels, and 30 divided by 8 is 3.75, so at least 4 authors are needed.

# 2.1 f) > 2.1.4.1
? "24 classes are taught by `[min..max]` teachers." Which range is right?
```er
entity Teacher 0 0
relation teaches 1.4 0
entity Class 2.8 0
Teacher [2..6] -- teaches
Class [5..12] -- teaches
```
+ `[20..288]`
- `[4..288]`
- `[5..144]`
- `[120..288]`
! Maximum: $24\cdot 12=288$. Minimum: the classes need at least $24\cdot 5=120$ places, and one teacher fills at most 6 of them, $120:6=20$.

# 2.1 g) > 2.1.4.3
? "40 members visit in total `[min..max]` studios." Type the range as [min..max].
```er
entity Member 0 0
relation visits 1.4 0
entity Studio 2.8 0
Member [1..3] -- visits
Studio [5..100] -- visits
```
= [1..120] | 1..120 | [1-120] | 1-120 | 1 to 120
! Maximum: $40\cdot 3=120$ different studios. Minimum: one studio takes up to 100 members, so all 40 can go to the same one.

# 2.1 g) > 2.1.4.1
? "50 guests book in total `[min..max]` tours." Which range is right?
```er
entity Guest 0 0
relation books 1.4 0
entity Tour 2.8 0
Guest [2..4] -- books
Tour [6..20] -- books
```
+ `[5..200]`
- `[2..200]`
- `[3..200]`
- `[100..200]`
! Maximum: $50\cdot 4=200$. Minimum: 50 guests make at least $50\cdot 2=100$ bookings, and one tour has room for 20, so $100:20=5$ tours.

# 2.1 h) > 2.1.5
? "All books of one publisher are written by in total `[min..max]` authors." Which range is right?
```er
entity Author 0 0
relation writes 1.4 0
entity Novel 2.8 0
isa ISA 2.8 1.1
entity Comic 1.4 1.1
entity Publisher 0 2.1
relation publishes 1.4 2.1
entity Book 2.8 2.1
Author [1..8] -- writes
Novel [1..3] -- writes
ISA -- Novel
ISA -- Comic
Book == ISA
Publisher [10..25] -- publishes
Book [1..1] -- publishes
```
+ `[0..75]`
- `[1..75]`
- `[2..75]`
- `[0..200]`
! Minimum: all books of the publisher can be comics, and nobody writes them in this diagram. Maximum: 25 books, all novels, each with 3 different authors, $25\cdot 3=75$.

# 2.2 a) > 2.2.1.2
? "A theatre is identified by its address, which consists of city and street." How is the address drawn?
+ As an underlined composite attribute with the parts city and street
- As a multivalued attribute with a double ellipse
- As a weak entity set with the discriminator city
- As two relationship sets called city and street
! An attribute with parts is composite. It is underlined, because it is the primary key.

# 2.2 a) > 2.2.4
? "A theatre contains between 1 and 5 halls. A hall is only identified together with its theatre." Which ranges are right?
+ Theatre `[1..5]`, Hall `[1..1]`
- Theatre `[1..1]`, Hall `[1..5]`
- Theatre `[0..5]`, Hall `[0..1]`
- Theatre `[1..5]`, Hall `[0..*]`
! "Between 1 and 5" is said about one theatre, so it stands next to Theatre. Hall is weak, and a weak entity always has exactly one owner.

# 2.2 b) > 2.2.2.3
? A theatre has the key (city, street). Its halls are weak, with the discriminator (letter, floor). What is the key of Hall?
+ city, street, letter, floor
- letter, floor
- city, street
- city, letter
! The key of a weak entity set consists of the complete key of the owner and the complete discriminator.

# 2.2 b) > 2.2.4
? "A hall has at least 50 seats. A hall is entered by at most 300 persons." Which ranges stand next to Hall?
+ `[50..*]` for the seats and `[0..300]` for the persons
- `[0..50]` for the seats and `[300..*]` for the persons
- `[50..50]` for the seats and `[1..300]` for the persons
- `[1..1]` for the seats and `[0..*]` for the persons
! "At least" fixes only the minimum, "at most" only the maximum. The open sides are the star and 0.

# 2.2 b) > 2.2.1.3
? "A hall has several emergency exits, stored as names." How is this attribute drawn?
+ With a double ellipse
- With a dotted underline
- With a double rectangle
- With a solid underline
! It is multivalued. The dotted underline marks a discriminator, the solid one a key, and the double rectangle a weak entity set.

# 2.2 c) > 2.2.2.4
? City (key cityID) has streets, weak with the discriminator name. Streets have houses, weak with the discriminator number. What are the discriminator and the key of House?
+ Discriminator number; key cityID, name, number
- Discriminator number; key name, number
- Discriminator name, number; key cityID
- Discriminator cityID; key number
! The owner Street is weak itself, so its whole key (cityID, name) becomes part of the key of House.

# 2.2 c) > 2.2.3
? "A seat has at most one specialization: box seat or standing place." How is the ISA triangle drawn?
+ With a d and a single line
- With a d and a double line
- Without a d and with a single line
- Without a d and with a double line
! "At most one" means that both at once is impossible, so it is disjoint. It can also be none, so it is partial and has a single line.

# 2.2 d) > 2.2.3
? "Every member of the club is a player and/or a coach." How is the ISA triangle drawn?
+ Without a d and with a double line
- With a d and a double line
- With a d and a single line
- Without a d and with a single line
! "Every" means total, so the line is double. "And/or" means that both at once is possible, so there is no d.

# 2.2 d) > 2.2.4
? "Visitors pay theatres. Persons enter exactly one hall." Which ranges are right?
+ Visitor `[0..*]` at pays, Person `[1..1]` at enters
- Visitor `[1..1]` at pays, Person `[0..1]` at enters
- Visitor `[1..*]` at pays, Person `[0..*]` at enters
- Visitor `[0..1]` at pays, Person `[1..*]` at enters
! Nothing is said about the number of payments, so it is `[0..*]`. "Exactly one" is `[1..1]`.

# 2.3 a) > 2.3.3.4
? Course (weak, discriminator title) belongs to School (key schoolID). Every school must have at least one course. What is needed in addition to the foreign key from Course to School?
+ A foreign key from School to one of its own courses that is not `NULL`
- A second key for School
- A relation of its own for the identifying relationship set
- Nothing, the foreign key in Course already guarantees it
! `Course.schoolID` only guarantees that a course has a school. If every school must name one of its courses, a school without a course cannot be stored.

# 2.3 a) > 2.3.3.4
? `School(schoolID, name, title)` and `Course(schoolID, title, hours)`. Which foreign key guarantees that the named course belongs to the same school?
+ (schoolID, title) in School refers to Course
- title in School refers to `Course.title`
- schoolID in Course refers to School
- hours in Course refers to School
! The pair contains the number of the school itself. title alone could name a course of another school, and it is not a key of Course.

# 2.3 a); b) > 2.3.1
? The entity set Singer has the composite attribute contact with the parts phone and email. What happens to it in the relational model?
+ The relation gets the attributes phone and email, but no attribute contact
- The relation gets the attributes contact, phone and email
- contact becomes a relation of its own
- contact becomes the primary key
! Only the parts of a composite attribute are stored. A relation of its own is needed for multivalued attributes.

# 2.3 b) > 2.3.2.1
? Song is weak with the discriminators title and year and an attribute length. Its owner is Singer (key singerID, name). A singer may have no song. Which relations are right?
+ $⟦Singer(‹singerID›, name)⟧$ and $⟦Song(‹singerID›, ‹title›, ‹year›, length)⟧$
- $⟦Singer(‹singerID›, name, title, year)⟧$ and $⟦Song(‹title›, ‹year›, length)⟧$
- $⟦Singer(‹singerID›, name)⟧$ and $⟦Song(‹singerID›, title, year, length)⟧$
- $⟦Singer(‹singerID›, name)⟧$ and $⟦Song(‹title›, ‹year›, length)⟧$
! Song gets the key of its owner, and this key together with title and year is the new key. The simple translation is enough, because the lower limit is 0.

# 2.3 b) > 2.3.3.2
? `Song.singerID` is part of the key of Song and refers to Singer. What does this guarantee?
+ Every song has exactly one singer
- Every singer has at least one song
- Every singer has exactly one song
- Every song has several singers
! The value must exist in Singer, and a key is never `NULL`. A singer without a song breaks no rule, so the other direction is `[0..*]`.

# 3.1 a) > 3.1.3.3
? What is the result of $⟦π[title, minutes](Recipe ⋈ Vote)⟧$?
```
Cook(cookID, name, age, city)
Recipe(recipeID, author,
       title, minutes)
Vote(cookID, recipeID, text, points)
```
@ cooks
+ Titles and minutes of all recipes with at least one vote
- Titles and minutes of all recipes
- Titles and minutes of all recipes without a vote
- One row for each vote, also if rows are equal
! The join keeps only recipes that occur in Vote. The result is a set, so a recipe with several votes appears once.

# 3.1 a) > 3.1.3.3
? What is the result of $⟦π[name, city](Cook ⋈ Vote)⟧$?
```
Cook(cookID, name, age, city)
Recipe(recipeID, author,
       title, minutes)
Vote(cookID, recipeID, text, points)
```
+ Names and cities of all cooks who have written at least one vote
- Names and cities of all cooks
- Names and cities of all cooks who have written a recipe
- Names and cities of all cooks who have never voted
! Cook and Vote have cookID in common. The join drops all cooks who do not occur in Vote.

# 3.1 b) > 3.1.3.4
? What is the result of $⟦π[name](σ[cookID = author ∧ minutes > 90](Cook × Recipe))⟧$?
```
Cook(cookID, name, age, city)
Recipe(recipeID, author,
       title, minutes)
Vote(cookID, recipeID, text, points)
```
+ The names of all authors of at least one recipe with more than 90 minutes
- The names of all cooks who voted for a recipe with more than 90 minutes
- The names of all cooks whose recipes all take more than 90 minutes
- The names of all recipes with more than 90 minutes
! The condition cookID = author keeps the pairs of a cook and an own recipe. One such recipe is enough.

# 3.1 c) > 3.1.3.5
? What is the result of $⟦π[recipeID](Recipe) − π[recipeID](σ[points < 4](Vote))⟧$?
```
Cook(cookID, name, age, city)
Recipe(recipeID, author,
       title, minutes)
Vote(cookID, recipeID, text, points)
```
+ All recipes that never got fewer than 4 points, also those without a vote
- All recipes that got at least 4 points at least once
- All recipes with a vote whose average is at least 4 points
- All recipes that got fewer than 4 points
! The recipes with a bad vote are subtracted from all recipes. A recipe without any vote has no bad vote, so it stays.

# 3.1 c) > 3.1.3.5
? What is the result of $⟦π[cookID](Cook) − π[cookID](σ[points ≥ 8 ∧ points ≤ 10](Vote))⟧$?
```
Cook(cookID, name, age, city)
Recipe(recipeID, author,
       title, minutes)
Vote(cookID, recipeID, text, points)
```
+ All cooks who have never given 8 to 10 points, also those without a vote
- All cooks who have given fewer than 8 points at least once
- All cooks who have written a vote, but never one with 8 to 10 points
- All cooks who have only given 8 to 10 points
! The cooks with such a vote are subtracted from all cooks. Whoever has never voted stays in the result.

# 3.1 d) > 3.1.3.6
? What is the result of $⟦𝒢[count(cookID)](π[cookID, recipeID](Vote) ÷ π[recipeID](Recipe))⟧$?
```
Cook(cookID, name, age, city)
Recipe(recipeID, author,
       title, minutes)
Vote(cookID, recipeID, text, points)
```
@ cooks
+ The number of cooks who voted for all recipes
- The number of recipes that all cooks voted for
- The number of votes of each cook
- The average number of votes for each recipe
! The division gives the cookIDs that are combined with every recipeID. After that they are counted.

# 3.1 d) > 3.1.3.6
? What is the result of $⟦𝒢[count(recipeID)](π[recipeID, cookID](Vote) ÷ π[cookID](Cook))⟧$?
```
Cook(cookID, name, age, city)
Recipe(recipeID, author,
       title, minutes)
Vote(cookID, recipeID, text, points)
```
+ The number of recipes that all cooks voted for
- The number of cooks who voted for all recipes
- The number of recipes with at least one vote
- The number of votes for each recipe
! The columns that are left after the division are recipeIDs: those that are combined with every cookID.

# 3.1 e) > 3.1.4.3
? What is the result of $⟦π[name](σ[total > 300](Cook ⋈ ρ[T(cookID, total)]([author]𝒢[sum(minutes)](Recipe))))⟧$?
```
Cook(cookID, name, age, city)
Recipe(recipeID, author,
       title, minutes)
```
+ The names of all authors whose recipes take more than 300 minutes together
- The names of all authors with a recipe of more than 300 minutes
- The names of all authors with more than 300 recipes
- The names of all recipes with more than 300 minutes
! The recipes are grouped by author and their minutes are added. The column is renamed to cookID, so that the natural join finds the right cook.

# 3.1 e) > 3.1.4.3
? What is the result of $⟦π[name](σ[age = n](Cook ⋈ ρ[T(cookID, n)]([author]𝒢[count(recipeID)](Recipe))))⟧$?
```
Cook(cookID, name, age, city)
Recipe(recipeID, author,
       title, minutes)
```
+ The names of all authors who have written as many recipes as they are years old
- The names of all authors with the most recipes
- The names of all cooks who are as old as another author
- The ages of all authors and the number of their recipes
! The recipes of each author are counted. The selection keeps the cooks whose age is equal to this number.

# 3.1 f) > 3.1.4.4
? A is $⟦σ[minutes = min(minutes)](Recipe × 𝒢[min(minutes)](Recipe))⟧$ and B is $⟦𝒢[max(points)](Vote ⋈ A)⟧$. What is the result of $⟦π[text](σ[points = max(points)](Vote ⋈ A × B))⟧$?
```
Recipe(recipeID, author,
       title, minutes)
Vote(cookID, recipeID, text, points)
```
+ The texts of the best votes for the quickest recipes
- The texts of the best votes of all
- The texts of the worst votes for the longest recipes
- The titles of the quickest recipes
! A contains the recipes with the fewest minutes. B is the highest number of points among their votes. The last step finds the votes with this number.

# 3.1 f) > 3.1.4.4
? A is $⟦σ[age = max(age)](Cook × 𝒢[max(age)](Cook))⟧$ and B is $⟦𝒢[max(age), min(points)](Vote ⋈ A)⟧$. What is the result of $⟦π[text](σ[age = max(age) ∧ points = min(points)](Cook ⋈ Vote × B))⟧$?
```
Cook(cookID, name, age, city)
Vote(cookID, recipeID, text, points)
```
+ The texts of the worst votes that the oldest cooks have written
- The texts of the worst votes of all cooks
- The texts of the best votes that the youngest cooks have written
- The names of the oldest cooks with the fewest votes
! A contains the oldest cooks. B contains their age and the fewest points that any of them has given. The last step finds the votes with both values.

# 3.2 a) > 3.2.2.2
? Which expression finds the longest recipes without an aggregate function, if A is $⟦ρ[S(other)](π[minutes](Recipe))⟧$?
```
Recipe(recipeID, author,
       title, minutes)
```
+ $⟦π[recipeID](Recipe) − π[recipeID](σ[minutes < other](Recipe × A))⟧$
- $⟦π[recipeID](Recipe) − π[recipeID](σ[minutes > other](Recipe × A))⟧$
- $⟦π[recipeID](σ[minutes > other](Recipe × A))⟧$
- $⟦π[recipeID](σ[minutes < other](Recipe × A))⟧$
! A recipe is not the longest if another one takes more minutes: minutes < other. These recipes are subtracted from all.

# 3.2 a) > 3.2.2.2
? Which expression finds the shortest recipes without an aggregate function? A contains all minutes under the name other.
```
Recipe(recipeID, author,
       title, minutes)
A(other)
```
+ $⟦π[recipeID](Recipe) − π[recipeID](σ[minutes > other](Recipe × A))⟧$
- $⟦π[recipeID](Recipe) − π[recipeID](σ[minutes ≥ other](Recipe × A))⟧$
- $⟦π[recipeID](Recipe) − π[recipeID](σ[minutes < other](Recipe × A))⟧$
- $⟦π[recipeID](σ[minutes < other](Recipe × A))⟧$
! A recipe is not the shortest if another one takes fewer minutes: minutes > other. With ≥ every recipe would be subtracted, because it is equal to itself.

# 3.2 b) > 3.2.2.3
? Which expression finds the authors of the shortest recipes?
```
Recipe(recipeID, author,
       title, minutes)
```
+ $⟦π[author](σ[minutes = min(minutes)](Recipe × 𝒢[min(minutes)](Recipe)))⟧$
- $⟦[author]𝒢[min(minutes)](Recipe)⟧$
- $⟦π[author](𝒢[min(minutes)](Recipe))⟧$
- $⟦𝒢[min(minutes)](π[author](Recipe))⟧$
! The aggregation gives only the number. It is combined with every recipe, and the ones with this value are kept. Grouping by author would give the shortest recipe of each author.

# 3.2 c) > 3.2.2.4
? You want the authors with the most recipes. Which first step C(author, n) is right, so that the maximum of n is taken in the second one?
```
Recipe(recipeID, author,
       title, minutes)
```
+ $⟦[author]𝒢[count(recipeID)](Recipe)⟧$
- $⟦[recipeID]𝒢[count(author)](Recipe)⟧$
- $⟦𝒢[count(recipeID)](Recipe)⟧$
- $⟦[author]𝒢[max(recipeID)](Recipe)⟧$
! There is one group for each author, and the recipes in it are counted. After that $⟦σ[n = max(n)](C × 𝒢[max(n)](C))⟧$ finds the largest count.

# 3.2 c) > 3.2.2.4
? C is $⟦ρ[C(author, n)]([author]𝒢[count(recipeID)](Recipe))⟧$. Which expression gives the authors with the fewest recipes?
```
Recipe(recipeID, author,
       title, minutes)
```
+ $⟦π[author](σ[n = min(n)](C × 𝒢[min(n)](C)))⟧$
- $⟦π[author](𝒢[min(n)](C))⟧$
- $⟦[author]𝒢[min(n)](C)⟧$
- $⟦π[author](σ[n = 1](C))⟧$
! The smallest count is combined with all rows of C, and the rows with this count are kept. The fewest recipes do not have to be exactly one.

# 3.2 d) > 3.2.3
? For each author with at least one recipe without a vote you want the sum of the minutes of these recipes. A is $⟦π[recipeID](Recipe) − π[recipeID](Vote)⟧$. Which second step is right?
```
Recipe(recipeID, author,
       title, minutes)
Vote(cookID, recipeID, text, points)
```
+ $⟦[author]𝒢[sum(minutes)](Recipe ⋈ A)⟧$
- $⟦𝒢[sum(minutes)](Recipe ⋈ A)⟧$
- $⟦[author]𝒢[sum(minutes)](Recipe ⋈ Vote)⟧$
- $⟦[recipeID]𝒢[sum(minutes)](Recipe ⋈ A)⟧$
! A contains the recipes without a vote. The join adds author and minutes, and there is one group for each author.

# 3.2 d) > 3.2.3
? Which expression gives the recipes that have no vote with 10 points?
```
Recipe(recipeID, author,
       title, minutes)
Vote(cookID, recipeID, text, points)
```
+ $⟦π[recipeID](Recipe) − π[recipeID](σ[points = 10](Vote))⟧$
- $⟦π[recipeID](σ[points ≠ 10](Vote))⟧$
- $⟦π[recipeID](Vote) − π[recipeID](σ[points = 10](Vote))⟧$
- $⟦σ[points ≠ 10](Recipe ⋈ Vote)⟧$
! A recipe with 10 points from one cook and 5 from another also has a vote that is not 10. So the bad ones are subtracted, and from all recipes, not only from those with a vote.

# 3.2 e) > 3.2.4.1
? Which expression gives the average number of minutes of the recipes of each author?
```
Recipe(recipeID, author,
       title, minutes)
```
+ $⟦[author]𝒢[avg(minutes)](Recipe)⟧$
- $⟦𝒢[avg(minutes)](Recipe)⟧$
- $⟦[author]𝒢[avg(minutes)](π[author, minutes](Recipe))⟧$
- $⟦[minutes]𝒢[avg(author)](Recipe)⟧$
! One group for each author. With the projection before it, two recipes of an author with the same minutes would count only once.

# 3.2 e) > 3.2.4.1
? Which expression gives the average number of points that each cook has given?
```
Cook(cookID, name, age, city)
Recipe(recipeID, author,
       title, minutes)
Vote(cookID, recipeID, text, points)
```
@ cooks
+ $⟦[cookID]𝒢[avg(points)](Vote)⟧$
- $⟦[recipeID]𝒢[avg(points)](Vote)⟧$
- $⟦[cookID]𝒢[avg(points)](π[cookID, points](Vote))⟧$
- $⟦𝒢[avg(points)](Cook ⋈ Vote)⟧$
! One group for each cook. With the projection before it, two votes of a cook with the same points would count only once.

# 3.2 f) > 3.2.5
? You want the texts of the best votes for the longest recipes. A contains the longest recipes and B is $⟦Vote ⋈ A⟧$. Which last step is right?
```
Cook(cookID, name, age, city)
Recipe(recipeID, author,
       title, minutes)
Vote(cookID, recipeID, text, points)
```
+ $⟦π[text](σ[points = max(points)](B × 𝒢[max(points)](B)))⟧$
- $⟦π[text](σ[points = max(points)](B × 𝒢[max(points)](Vote)))⟧$
- $⟦π[text](σ[points = max(points)](Vote × 𝒢[max(points)](B)))⟧$
- $⟦π[text](𝒢[max(points)](B))⟧$
! Both parts must use B. The maximum over Vote could belong to another recipe, and a selection from Vote would also find votes for other recipes.

# 3.3 > 3.3.1.2
? Which relations result from this diagram?
```er
key A 0 0
attribute B 1 0
multi C 2 0
entity E1 1 1
E1 -- A
E1 -- B
E1 -- C
```
+ $⟦E1(‹A›, B)⟧$ and $⟦E1C(‹A›, ‹C›)⟧$
- $⟦E1(‹A›, B, C)⟧$
- $⟦E1(‹A›, B)⟧$ and $⟦E1C(‹C›)⟧$
- $⟦E1(‹A›, B)⟧$ and $⟦E1C(‹A›, C)⟧$
! C is multivalued and gets a relation of its own. One value of A can have several values of C, so both together are the key.

# 3.3 > 3.3.2.3
? R1 connects E1 (key A) and E2 (key B). Where does the foreign key go?
```er
entity E1 0 0
relation R1 1.4 0
entity E2 2.8 0
E1 [1..1] -- R1
E2 [0..*] -- R1
```
+ B into the relation E1
- A into the relation E2
- Both into a new relation R1 with the key (A, B)
- Nowhere, the relations stay separate
! Every element of E1 has exactly one partner, so one value of B is enough in E1. An element of E2 can have many partners.

# 3.3 > 3.3.2.2
? R has the attribute H and connects E1 (key A) `[0..*]` with E2 (key B) `[1..*]`. Which relation results for R?
```er
key A 0 0
attribute H 1.4 0
key B 2.8 0
entity E1 0 1
relation R 1.4 1
entity E2 2.8 1
E1 -- A
R -- H
E2 -- B
E1 [0..*] -- R
E2 [1..*] -- R
```
+ $⟦R(‹A›, ‹B›, H)⟧$
- $⟦R(‹A›, B, H)⟧$
- $⟦R(‹H›, A, B)⟧$
- None, H goes into E1
! Many on both sides: R becomes a relation of its own. Only the pair of A and B is unique.

# 3.3 > 3.3.2.5
? E3 is weak with the discriminator D and the attribute F. Its owner is E1 with the key A. E3 is connected by a many-to-many relationship set S with E4 (key C). Which relation results for S?
```er
key A 0 0
partial D 2.2 0
attribute F 3.2 0
entity E1 0 1
identifying R 1.4 1
weak E3 2.8 1
key C 0 2.1
entity E4 1.3 2.1
relation S 2.8 2.1
E1 -- A
E3 -- D
E3 -- F
E4 -- C
E1 [0..*] -- R
E3 [1..1] -- R
E3 [0..*] -- S
E4 [0..*] -- S
```
+ $⟦S(‹A›, ‹D›, ‹C›)⟧$
- $⟦S(‹D›, ‹C›)⟧$
- $⟦S(‹A›, ‹C›)⟧$
- $⟦S(‹A›, ‹D›, F, ‹C›)⟧$
! The key of E3 is (A, D), and it is always copied completely. F stays only in E3.

# 3.3 > 3.3.3
? E4 is a special E1 (ISA). E1 has the key A and the attribute B, E4 has its own attribute L. Which relation results for E4?
```er
key A 0 0
attribute B 0 1.1
entity E1 1.3 0
isa ISA 1.3 1.1
entity E4 2.6 1.1
attribute L 2.6 0
E1 -- A
E1 -- B
ISA -- E1
ISA -- E4
E4 -- L
```
+ $⟦E4(‹A›, L)⟧$
- $⟦E4(‹L›)⟧$
- $⟦E4(‹A›, B, L)⟧$
- $⟦E4(‹L›, A)⟧$
! The special set gets the key of the general one and its own attributes. B is already stored in E1 and is found with the key.

# 3.3 > 3.3.2.4
? Both sides of R1 have `[1..1]`. E1 has A (key) and B, E2 has C (key) and D. Which translation keeps both lower limits without a second foreign key?
```er
key A 0 0
attribute B 0.9 0
key C 2.3 0
attribute D 3.2 0
entity E1 0.3 1
relation R1 1.6 1
entity E2 2.9 1
E1 -- A
E1 -- B
E2 -- C
E2 -- D
E1 [1..1] -- R1
E2 [1..1] -- R1
```
+ One relation with A, B, C and D, in which A is the key and C is unique
- Two relations without a foreign key
- Three relations E1, E2 and R1 with the key (A, C)
- One relation with A, B, C and D without a key
! In a merged relation no element of E1 can exist without its partner, and the other way round. A or C can be the primary key.

# 3.3 > 3.3.4.3
? The relations are $⟦E1(‹A›, B)⟧$, $⟦E3(‹A›, ‹E›, F)⟧$, $⟦E4(‹C›, L)⟧$ and $⟦R3(‹A›, ‹E›, ‹C›, H)⟧$. E3 is weak with the owner E1, and R3 connects E3 and E4. How many foreign keys are there?
+ 3
- 2
- 4
- 1
! A in E3 refers to E1. In R3 the pair (A, E) refers together to E3, and C refers to E4.

# 3.4 a) > 3.4.2.4
? Which query finds all recipes with exactly four votes?
```
Recipe(recipeID, author,
       title, minutes)
Vote(cookID, recipeID, text, points)
```
+ `SELECT recipeID FROM Vote GROUP BY recipeID HAVING COUNT(*) = 4`
- `SELECT recipeID FROM Vote WHERE COUNT(*) = 4`
- `SELECT recipeID FROM Vote WHERE points = 4`
- `SELECT recipeID FROM Vote GROUP BY cookID HAVING COUNT(*) = 4`
! One group for each recipe. A condition on a group stands in `HAVING`, because `WHERE` looks at single rows before the groups are formed.

# 3.4 a) > 3.4.2.4
? The names of all cooks with exactly one vote are wanted. What belongs into the gap?
```
SELECT name
FROM Cook NATURAL JOIN Vote
GROUP BY cookID, name
...
```
+ `HAVING COUNT(*) = 1`
- `WHERE COUNT(*) = 1`
- `HAVING cookID = 1`
- `ORDER BY COUNT(*) = 1`
! After the join each cook has one row for each vote. `HAVING` keeps the groups with one row.

# 3.4 b) > 3.4.3.2
? Which query gives the average points of all votes by cooks who are not authors? `author` is never `NULL`.
```
Recipe(recipeID, author,
       title, minutes)
Vote(cookID, recipeID, text, points)
```
+ `SELECT AVG(points) FROM Vote WHERE cookID NOT IN (SELECT author FROM Recipe)`
- `SELECT AVG(points) FROM Vote, Recipe WHERE cookID <> author`
- `SELECT AVG(points) FROM Vote WHERE recipeID NOT IN (SELECT author FROM Recipe)`
- `SELECT points FROM Vote WHERE cookID NOT IN (SELECT author FROM Recipe)`
! The subquery lists all authors. With `cookID <> author` in a product, almost every vote would be kept, because some other author always exists.

# 3.4 b) > 3.4.3.2
? The sum of the minutes of all recipes that nobody has voted for is wanted. What belongs into the gap?
```
SELECT SUM(minutes)
FROM Recipe
WHERE ...
```
+ `recipeID NOT IN (SELECT recipeID FROM Vote)`
- `recipeID IN (SELECT recipeID FROM Vote)`
- `author NOT IN (SELECT cookID FROM Vote)`
- `points = 0`
! The subquery lists all recipes with a vote. The outer query keeps the others and adds their minutes.

# 4.1 a) > 4.1.2.4
? "A stop has (if known) at least 1 bench." Which rule implements exactly this?
+ `CHECK (benches >= 1)`
- `CHECK (benches >= 1) NOT NULL`
- `CHECK (benches > 1)`
- `benches INTEGER UNIQUE`
! "If known" allows `NULL`. `CHECK` lets `NULL` pass, because the comparison is unknown and not false.

# 4.1 a) > 4.1.3.2
? "The name of a stop has at least 4 characters." Which rule is right?
+ `CHECK (LENGTH(name) >= 4)`
- `CHECK (name >= 4)`
- `name VARCHAR(4)`
- `CHECK (name LIKE '____')`
! `LENGTH` counts the characters. `VARCHAR(4)` limits to at most 4, and the pattern with four underscores allows exactly 4.

# 4.1 a) > 4.1.2.2
? The attribute `lit` should have the domain {TRUE, FALSE, NULL}. What is needed?
+ `lit BOOLEAN`
- `lit BOOLEAN NOT NULL`
- `lit CHAR(5)`
- `lit BOOLEAN CHECK (lit = TRUE)`
! A `BOOLEAN` attribute has exactly these three values. `NOT NULL` would forbid one of them.

# 4.1 b) > 4.1.4.3
? "When a stop is deleted, all rows of `Plan` with this stop are deleted." Where does which rule stand?
+ In `Plan`, at the foreign key: `ON DELETE CASCADE`
- In `Stop`, at the primary key: `ON DELETE CASCADE`
- In `Plan`, at the foreign key: `ON DELETE SET NULL`
- In `Plan`, at the foreign key: `ON UPDATE CASCADE`
! The rule belongs to the table that refers. `CASCADE` passes the deletion on, `SET NULL` would keep the rows without a stop.

# 4.1 b) > 4.1.4.3
? `Plan.direction` refers to `Stop(name)` with `ON UPDATE CASCADE`. The stop "Mitte" is renamed "Zentrum". What happens?
@ bus_rename
+ All directions "Mitte" become "Zentrum"
- All rows with the direction "Mitte" are deleted
- The DBMS refuses the new name
- All directions "Mitte" become `NULL`
! The change of the key is passed on to all rows that refer to it. Without the rule the DBMS would refuse the change.

# 4.1 c) > 4.1.2.3
? "Every line has a colour. Every colour is unique." Which definition is right?
+ `colour VARCHAR(10) NOT NULL UNIQUE`
- `colour VARCHAR(10) UNIQUE`
- `colour VARCHAR(10) NOT NULL`
- `colour VARCHAR(10) CHECK (colour = UNIQUE)`
! `NOT NULL` forces a value, `UNIQUE` forbids equal ones. `UNIQUE` alone allows `NULL`.

# 4.1 c) > 4.1.2.2
? "The route of a line can also be NULL." What do you write?
+ `route VARCHAR`
- `route VARCHAR NOT NULL`
- `route VARCHAR UNIQUE`
- `route VARCHAR PRIMARY KEY`
! `NULL` is allowed unless a rule forbids it. "Exactly" also means that no additional rule is added.

# 4.1 d) > 4.1.3.3
? The attribute `vehicle` has the form BUS-XX, where X is any character. Which rule is right?
+ `CHECK (vehicle LIKE 'BUS-__')`
- `CHECK (vehicle LIKE 'BUS-%')`
- `CHECK (vehicle = 'BUS-XX')`
- `CHECK (vehicle LIKE 'BUS-XX')`
! An underscore stands for exactly one character. The percent sign would also allow BUS-1 and BUS-1234.

# 4.1 d) > 4.1.3.4
? "`vehicle` must not contain the letters K and L at the same time." Which condition is right?
+ `NOT (vehicle LIKE '%K%' AND vehicle LIKE '%L%')`
- `vehicle NOT LIKE '%K%' AND vehicle NOT LIKE '%L%'`
- `NOT (vehicle LIKE '%K%' OR vehicle LIKE '%L%')`
- `vehicle NOT LIKE '%KL%'`
! One of the two letters alone is allowed, so only the combination of both is negated. `'%KL%'` would only find L directly after K.

# 4.1 d) > 4.1.4.3
? "When a line is deleted, its vehicles stay, but without a line." Which rule stands at `Vehicle.line`?
+ `REFERENCES Line(line) ON DELETE SET NULL`
- `REFERENCES Line(line) ON DELETE CASCADE`
- `REFERENCES Line(line) NOT NULL`
- `REFERENCES Vehicle(vehicle) ON DELETE SET NULL`
! `SET NULL` removes only the reference. `CASCADE` would delete the vehicles too.

# 4.2 a) > 4.2.1.4
? Which query finds all covered stops with at least three benches?
```
Stop(name, lit, covered, benches)
```
+ `SELECT name FROM Stop WHERE covered = TRUE AND benches >= 3`
- `SELECT name FROM Stop WHERE covered = TRUE OR benches >= 3`
- `SELECT name FROM Stop WHERE covered = TRUE AND benches > 3`
- `SELECT covered FROM Stop WHERE name = TRUE AND benches >= 3`
! Both conditions must hold, and "at least three" includes 3.

# 4.2 a) > 4.2.1.4
? Which query finds all unlit stops with at most one bench?
```
Stop(name, lit, covered, benches)
```
+ `SELECT name FROM Stop WHERE lit = FALSE AND benches <= 1`
- `SELECT name FROM Stop WHERE lit = FALSE AND benches < 1`
- `SELECT name FROM Stop WHERE lit = NULL AND benches <= 1`
- `SELECT benches FROM Stop WHERE lit = FALSE AND name <= 1`
! "At most one" includes 1 and 0. Unlit means that `lit` is `FALSE`, not that it is unknown.

# 4.2 b) > 4.2.1.4
? Which query finds all stops served by line 7 or by a green line?
```
Line(line, colour, route)
Vehicle(vehicle, line)
Plan(vehicle, minute,
     direction, stop)
```
@ bus_plan
+ `SELECT DISTINCT stop FROM Plan NATURAL JOIN Vehicle NATURAL JOIN Line WHERE line = 7 OR colour = 'green'`
- `SELECT DISTINCT stop FROM Plan NATURAL JOIN Vehicle NATURAL JOIN Line WHERE line = 7 AND colour = 'green'`
- `SELECT DISTINCT stop FROM Plan WHERE line = 7 OR colour = 'green'`
- `SELECT DISTINCT route FROM Line WHERE line = 7 OR colour = 'green'`
! The stop is in `Plan`, the colour in `Line`, and `Vehicle` connects them. One of the two conditions is enough.

# 4.2 b) > 4.2.1.2
? All stops served by a blue line are wanted. What belongs behind `FROM`?
```
SELECT DISTINCT stop
FROM ...
WHERE colour = 'blue';
```
+ `Plan NATURAL JOIN Vehicle NATURAL JOIN Line`
- `Plan NATURAL JOIN Vehicle`
- `Vehicle NATURAL JOIN Line`
- `Plan`
! The stop is in `Plan(vehicle, minute, direction, stop)`, the colour in `Line(line, colour, route)`. Only `Vehicle(vehicle, line)` connects the two.

# 4.2 c) > 4.2.2.2
? Which query gives the number of different stops for each line?
```
Vehicle(vehicle, line)
Plan(vehicle, minute,
     direction, stop)
```
+ `SELECT line, COUNT(DISTINCT stop) FROM Plan NATURAL JOIN Vehicle GROUP BY line`
- `SELECT line, COUNT(stop) FROM Plan NATURAL JOIN Vehicle GROUP BY line`
- `SELECT line, COUNT(DISTINCT stop) FROM Plan NATURAL JOIN Vehicle`
- `SELECT stop, COUNT(DISTINCT line) FROM Plan NATURAL JOIN Vehicle GROUP BY stop`
! "For each line" is the group. Without `DISTINCT` a stop would count once for each call.

# 4.2 c) > 4.2.2.2
? Which query gives the number of different stops for each vehicle?
```
Line(line, colour, route)
Vehicle(vehicle, line)
Plan(vehicle, minute,
     direction, stop)
```
+ `SELECT vehicle, COUNT(DISTINCT stop) FROM Plan GROUP BY vehicle`
- `SELECT vehicle, COUNT(*) FROM Plan GROUP BY vehicle`
- `SELECT vehicle, COUNT(DISTINCT stop) FROM Plan GROUP BY stop`
- `SELECT COUNT(DISTINCT stop) FROM Plan`
! One group for each vehicle. `COUNT(*)` counts all calls, also several ones at the same stop.

# 4.2 d) > 4.2.3.2
? All stops that are served by all lines are wanted. What belongs into the gap?
```
SELECT s.name
FROM Stop s
WHERE ... (
  SELECT line FROM Line
  EXCEPT
  SELECT v.line
  FROM Plan p NATURAL JOIN Vehicle v
  WHERE p.stop = s.name
);
```
+ `NOT EXISTS`
- `EXISTS`
- `s.name IN`
- `s.name NOT IN`
! The subquery contains the lines that are missing at the stop. For the wanted stops there is no such line.

# 4.2 d) > 4.2.3.3
? Which condition keeps the stops that are served by all lines?
```
SELECT stop
FROM Plan NATURAL JOIN Vehicle
GROUP BY stop
...
```
+ `HAVING COUNT(DISTINCT line) = (SELECT COUNT(*) FROM Line)`
- `HAVING COUNT(*) = (SELECT COUNT(*) FROM Line)`
- `HAVING line = (SELECT line FROM Line)`
- `WHERE COUNT(DISTINCT line) = (SELECT COUNT(*) FROM Line)`
! The number of different lines at the stop is compared with the number of all lines. `COUNT(*)` counts calls, and a line can call several times.

# 4.2 e) > 4.2.4.2
? The stops that are served more often than the average are wanted. Which table `Calls(stop, n)` is needed first?
+ `SELECT stop, COUNT(*) FROM Plan GROUP BY stop`
- `SELECT stop, AVG(minute) FROM Plan GROUP BY stop`
- `SELECT stop, COUNT(DISTINCT minute) FROM Plan`
- `SELECT vehicle, COUNT(*) FROM Plan GROUP BY vehicle`
! Each row of `Plan` is one call per hour. The calls of each stop are counted, and after that they are compared with their average.

# 4.2 e) > 4.2.5
? Which end sorts the names of the stops from Z to A?
+ `ORDER BY stop DESC`
- `ORDER BY stop`
- `ORDER BY stop ASC`
- `GROUP BY stop DESC`
! `DESC` means descending. Without a word `ORDER BY` sorts in ascending order.

# 4.2 e) > 4.2.4.1
? The stops that are served less often than the average are wanted. Which condition is right?
```
WITH Calls(stop, n) AS (
  SELECT stop, COUNT(*)
  FROM Plan
  GROUP BY stop
)
SELECT stop FROM Calls
WHERE ...
```
+ `n < (SELECT AVG(n) FROM Calls)`
- `n < AVG(n)`
- `n < (SELECT MIN(n) FROM Calls)`
- `n < (SELECT AVG(minute) FROM Plan)`
! The average needs a subquery of its own, because an aggregate function is not allowed directly in `WHERE`.

# 4.3 a) > 4.3.1.5
? All lines that serve both the stop Mitte and the stop Hafen should be deleted. Which condition is right?
```
DELETE FROM Line
WHERE ...
```
+ `line IN (lines at Mitte) AND line IN (lines at Hafen)`
- `stop = 'Mitte' AND stop = 'Hafen'`
- `line IN (lines at Mitte) OR line IN (lines at Hafen)`
- `line IN (lines at a stop called 'Mitte and Hafen')`
! The brackets stand for subqueries. One row of the plan has only one stop, so each stop needs a subquery of its own, and both must contain the line.

# 4.3 a) > 4.3.1.4
? For deleting the lines that serve both Mitte and Hafen you need the lines at Mitte. Which subquery is right?
```
Vehicle(vehicle, line)
Plan(vehicle, minute,
     direction, stop)
```
@ bus_plan
+ `SELECT line FROM Plan NATURAL JOIN Vehicle WHERE stop = 'Mitte'`
- `SELECT line FROM Vehicle WHERE stop = 'Mitte'`
- `SELECT line FROM Plan NATURAL JOIN Vehicle WHERE stop = 'Mitte' AND stop = 'Hafen'`
- `SELECT stop FROM Plan NATURAL JOIN Vehicle WHERE line = 'Mitte'`
! The stop is in `Plan`, the line in `Vehicle`. Hafen needs a second subquery, because one row has only one stop.

# 4.3 b) > 4.3.1.3
? The number of benches of all lit stops is increased by 3. Which statement is right?
+ `UPDATE Stop SET benches = benches + 3 WHERE lit = TRUE`
- `UPDATE Stop SET benches = 3 WHERE lit = TRUE`
- `UPDATE Stop SET benches = benches + 3`
- `INSERT INTO Stop SET benches = benches + 3 WHERE lit = TRUE`
! The new value is calculated from the old one. Without `WHERE` all stops would be changed.

# 4.3 b) > 4.3.1.3
? The number of benches of all stops without a roof is halved. Which statement is right?
```
Stop(name, lit, covered, benches)
```
+ `UPDATE Stop SET benches = benches / 2 WHERE covered = FALSE`
- `UPDATE Stop SET benches = benches / 2 WHERE covered = TRUE`
- `UPDATE Stop SET covered = FALSE WHERE benches = benches / 2`
- `ALTER TABLE Stop SET benches = benches / 2 WHERE covered = FALSE`
! `SET` contains the new value, `WHERE` chooses the rows. `ALTER TABLE` changes the structure, not the values.

# 4.3 c) > 4.3.2.2
? The table `Vehicle` gets a new attribute `seats` for whole numbers. Which statement is right?
+ `ALTER TABLE Vehicle ADD seats INTEGER`
- `UPDATE Vehicle ADD seats INTEGER`
- `INSERT INTO Vehicle (seats) VALUES (INTEGER)`
- `ALTER TABLE Vehicle SET seats = INTEGER`
! A new column changes the structure, and that is done with `ALTER TABLE`. It needs a name and a domain.

# 4.3 c) > 4.3.2.2
? The table `Line` gets a new attribute `founder` for names of at most 30 characters. Which statement is right?
+ `ALTER TABLE Line ADD founder VARCHAR(30)`
- `ALTER TABLE Line ADD VARCHAR(30)`
- `CREATE TABLE Line ADD founder VARCHAR(30)`
- `UPDATE Line SET founder = VARCHAR(30)`
! The table exists already, so it is changed with `ALTER TABLE`. The new attribute needs a name and a domain.

# 4.3 d) > 4.3.2.2
? The attribute `seats` should disappear from the table `Vehicle`. Which statement is right?
+ `ALTER TABLE Vehicle DROP COLUMN seats`
- `DELETE seats FROM Vehicle`
- `UPDATE Vehicle SET seats = NULL`
- `DROP TABLE Vehicle.seats`
! `DELETE` removes rows, not columns. With `UPDATE` the column would still exist, only without values.

# 4.3 d) > 4.3.2.2
? The attribute `route` is no longer needed in the table `Line`. What happens with `ALTER TABLE Line DROP COLUMN route`?
+ The column disappears, all lines stay
- All lines with a route are deleted
- The column stays, but all routes become `NULL`
- The table `Line` disappears
! `DROP COLUMN` removes one attribute from the structure. The rows keep their other values.

# 4.3 e) > 4.3.2.3
? Which `CHECK` condition is sensible for the table `Plan(vehicle, minute, direction, stop)`, if the plan is the same every hour?
+ `CHECK (minute BETWEEN 0 AND 59)`
- `CHECK (minute > 59)`
- `CHECK (minute = 60)`
- `CHECK (stop = direction)`
! An hour has the minutes 0 to 59. At the last stop, stop and direction are equal, but not at all the others.

# 4.3 e) > 4.3.2.3
? How is a rule added to an existing table?
+ `ALTER TABLE Stop ADD CHECK (benches <= 30)`
- `CREATE CHECK (benches <= 30) ON Stop`
- `UPDATE Stop SET CHECK (benches <= 30)`
- `INSERT INTO Stop CHECK (benches <= 30)`
! The rule belongs to the structure of the table. All existing rows must fulfil it, or the DBMS refuses it.

# 4.3 f) > 4.3.2.4
? The table `Stop` with all its rows should disappear from the schema. Which statement is right?
+ `DROP TABLE Stop`
- `DELETE FROM Stop`
- `ALTER TABLE Stop DROP name`
- `UPDATE Stop SET name = NULL`
! `DELETE FROM Stop` empties the table, but the empty table stays.

# 4.3 f) > 4.3.2.4
? `Plan` has two foreign keys that refer to `Stop`. Most systems refuse `DROP TABLE Stop`. What helps?
+ `DROP TABLE Stop CASCADE`
- `DELETE FROM Stop`
- `ALTER TABLE Stop ADD CHECK (name IS NULL)`
- Running the statement twice
! `CASCADE` also removes the foreign keys that refer to the table. Another way is to remove `Plan` first.

# 4.4 > 4.4.1.2
? You want direct connections with departure, arrival and line. What belongs behind `FROM`?
```
Vehicle(vehicle, line)
Plan(vehicle, minute,
     direction, stop)
```
@ bus_plan
+ `Plan a, Plan b, Vehicle v`
- `Plan a, Vehicle v`
- `Plan a, Vehicle v, Vehicle w`
- `Plan a, Plan b`
! A connection consists of two rows of `Plan`: the departure and the arrival. The line is in `Vehicle`.

# 4.4 > 4.4.1.3
? Which condition makes sure that nobody has to change?
```
FROM Plan a, Plan b, Vehicle v
```
+ `a.vehicle = b.vehicle`
- `a.stop = b.stop`
- `a.minute = b.minute`
- `a.direction <> b.direction`
! Departure and arrival belong to the same vehicle. The stops and the minutes must be different.

# 4.4 > 4.4.2.2
? A passenger is ready at minute 12. `a` is the departure and `b` the arrival. Which conditions are right?
+ `a.minute >= 12 AND a.minute < b.minute`
- `a.minute >= 12 AND b.minute >= 12`
- `b.minute >= 12 AND b.minute < a.minute`
- `a.minute = 12 AND b.minute > 12`
! Ready ≤ departure, and departure < arrival. If only both minutes are at least 12, the arrival could lie before the departure.

# 4.4 > 4.4.3.2
? How do you get the column `a.stop` with the name `start` and the earliest arrival at the top?
+ `SELECT a.stop AS start, b.minute AS arrival … ORDER BY arrival`
- `SELECT start AS a.stop, arrival AS b.minute … ORDER BY arrival`
- `SELECT a.stop AS start, b.minute AS arrival … ORDER BY arrival DESC`
- `SELECT a.stop AS start, b.minute AS arrival … GROUP BY arrival`
! The new name stands behind `AS`. `ORDER BY` sorts in ascending order, so the earliest arrival comes first.

# 4.4 > 4.4.3.3
? The result should contain the line. Which condition is needed for the table `Vehicle v`?
```
SELECT a.stop, v.line, b.stop
FROM Plan a, Plan b, Vehicle v
WHERE a.vehicle = b.vehicle AND ...
```
+ `a.vehicle = v.vehicle`
- `a.stop = v.line`
- `v.vehicle = v.line`
- None, the DBMS connects the tables itself
! With a comma in `FROM` all rows are combined. Without this condition every connection would appear with every vehicle.
''';
