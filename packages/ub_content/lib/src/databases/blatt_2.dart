import '../script.dart';

// The diagram of Aufgabe 1, which is the same in both languages.
const _zoo = '''
```er
entity Person 1 0
disjoint ISA#1 1 1
entity Besucher 0 1.7
entity Pfleger 2 1.7
relation besucht 0 2.8
relation arbeitet 1 2.8
relation streichelt 2 2.8
entity Tierpark 0 3.9
entity Igel 2 3.9
relation hat 0 5
isa ISA#2 1 5.6
entity Tier 0 6.1
entity Ente 2 6.1
Person -- ISA#1
ISA#1 -- Besucher
ISA#1 -- Pfleger
Besucher [1..9] -- besucht
Tierpark [3..18] -- besucht
Pfleger [0..2] -- arbeitet
arbeitet -- Tierpark
Pfleger [2..14] -- streichelt
Igel [2..4] -- streichelt
Tierpark [9..19] -- hat
Tier [1..1] -- hat
Tier == ISA#2
ISA#2 -- Igel
ISA#2 -- Ente
```
''';

// The diagram of Aufgabe 3.
const _art = '''
```er
partial Typ 0 0
partial Ausgabe 1 0
attribute Wert 2 0
weak Kunst 1 1
identifying produziert 1 2.1
entity Künstler 1 3.2
attribute Name 0 3.2
key PersonID 2 3.2
attribute Kontakt 1 4.2
attribute Telefon 0 5.1
attribute E-Mail 1 5.1
attribute Adresse 2 5.1
Kunst -- Typ
Kunst -- Ausgabe
Kunst -- Wert
Kunst [1..1] -- produziert
Künstler [x..*] -- produziert
Künstler -- Name
Künstler -- PersonID
Künstler -- Kontakt
Kontakt -- Telefon
Kontakt -- E-Mail
Kontakt -- Adresse
```
''';

final databasesBlatt2 = ScriptSheet('Cardinalities and weak entity sets', [
  lesson('2.1', 'Cardinalities', general: r'''
## Cardinality
A range (Kardinalität) beside an entity set gives the minimum and maximum participation of one member. A star means no stated upper bound.

## Specialisation
An ISA link (Spezialisierung) makes every subtype member a member of its parent. Inherited restrictions still apply.

## Group bounds
Bounds for distinct partners (Anzahl verschiedener Partner) depend on whether several objects may share a partner.

#1. Trace only the relationship asked about. Read the range beside the starting object.
#2. For a maximum allow separate partners where permitted. Multiply a finite per-object limit by the group size.
#3. For a minimum share partners as much as the reverse upper bound permits. Round required partner counts upwards.
#4. Check subtype membership and whether the question counts links or distinct objects.
''', example: (r'''
In the diagram above 90 students attend together `[min..max]` different seminars. Find the range.
''', r'''
Maximum: each student attends 6 seminars and all are different, so $90\cdot 6=540$.

Minimum: each student attends 1 seminar. A seminar has at most 30 students, so 90 students fill $90:30=3$ seminars.

The range is `[3..540]`.
'''), worked: (r'''
Look at this diagram:

```er
entity Person 1 0
isa ISA#1 1 1
entity Member 0 1.7
entity Trainer 2 1.7
relation visits 0 2.8
relation works 1 2.8
relation leads 2 2.8
entity Studio 0 3.9
entity Yoga 2 3.9
relation offers 0 5
disjoint ISA#2 1 5.6
entity Course 0 6.1
entity Strength 2 6.1
Person -- ISA#1
ISA#1 -- Member
ISA#1 -- Trainer
Member [1..4] -- visits
Studio [20..300] -- visits
Trainer [1..3] -- works
works -- Studio
Trainer [1..5] -- leads
Yoga [1..2] -- leads
Studio [6..15] -- offers
Course [1..1] -- offers
Course == ISA#2
ISA#2 -- Yoga
ISA#2 -- Strength
```

Find the range `[min..max]` and explain your answer.

a) A studio offers in total `[min..max]` courses.

b) A trainer leads `[min..max]` courses.

c) A course is led by `[min..max]` persons.

d) In a studio work `[min..max]` persons.

e) 4 yoga courses are at the same time `[min..max]` strength courses.

f) 20 yoga courses are led by `[min..max]` trainers.

g) 50 members visit in total `[min..max]` studios.

h) All courses of one studio are led by in total `[min..max]` persons.
''', r'''
a) `[6..15]`. The range stands directly next to Studio.

b) `[1..5]`. Trainers are only connected to yoga courses, and every yoga course is a course.

c) `[0..2]`. A strength course is not connected to leads, so nobody leads it: 0. A yoga course is led by 1 or 2 trainers.

d) `[0..*]`. Next to Studio there is no range at the line to works. The range `[1..3]` belongs to the trainer: one trainer works in 1 to 3 studios.

e) `[0..0]`. The d in the lower triangle means disjoint: no yoga course is a strength course.

f) `[4..40]`. Maximum: each course has 2 trainers and all are different, $20\cdot 2=40$. Minimum: each course has 1 trainer, and one trainer leads at most 5 courses, $20:5=4$.

g) `[1..200]`. Maximum: $50\cdot 4=200$ different studios. Minimum: a studio takes up to 300 members, so all 50 can visit the same one.

h) `[0..30]`. Minimum: all courses of the studio are strength courses, which nobody leads. Maximum: 15 courses, all of them yoga, each with 2 different trainers, $15\cdot 2=30$.

Conclusion: find the entity set with which the sentence begins and take the range next to it. For a group, multiply for the maximum and share for the minimum. For a general set such as Course, check each special set separately.
'''), english: '''
$_zoo

Find the range `[min..max]` for the following tasks. Explain your answer.

a) A zoo (Tierpark) has in total `[min..max]` animals.

b) A keeper (Pfleger) strokes `[min..max]` animals.

c) An animal is stroked by `[min..max]` persons.

d) In a zoo work `[min..max]` persons.

e) 4 hedgehogs (Igel) are at the same time `[min..max]` ducks (Enten).

f) 20 hedgehogs are stroked by `[min..max]` keepers.

g) 20 visitors (Besucher) visit in total `[min..max]` zoos.

h) All animals of a zoo are stroked by in total `[min..max]` persons.
''', worksheet: ('Aufgabe 1', '''
$_zoo

Bestimmen Sie bei folgenden Aufgaben den Wertebereich `[min..max]`. Erläutern Sie Ihre Antwort.

a) Ein Tierpark hat insgesamt `[min..max]` Tiere.

b) Ein Pfleger streichelt `[min..max]` Tiere.

c) Ein Tier wird von `[min..max]` Personen gestreichelt.

d) In einem Tierpark arbeiten `[min..max]` Personen.

e) 4 Igel sind gleichzeitig `[min..max]` Enten.

f) 20 Igel werden von `[min..max]` Pflegern gestreichelt.

g) 20 Besucher besuchen insgesamt `[min..max]` Tierparks.

h) Alle Tiere eines Tierparks werden von insgesamt `[min..max]` Personen gestreichelt.
''')),

  lesson('2.2', 'Modelling with weak entity sets', general: r'''
## Composite attribute
A composite attribute (zusammengesetztes Attribut) has named parts, such as street and town in an address.

## Multivalued attribute
A multivalued attribute (mehrwertiges Attribut) allows several values for one entity. A double oval marks it.

## Weak entity set
A weak entity set (schwache Entitätsmenge) needs an owner for identification. Draw a double rectangle and an identifying relationship.

## Discriminator
A discriminator (Diskriminator) distinguishes objects only within one owner. Combine it with the owner key for a complete identifier.

## Overlapping subtypes
Overlapping specialisation (überlappende Spezialisierung) allows membership in several subtypes. Total coverage means every parent belongs to at least one.

#1. Underline independent keys first. Ask which names or numbers may repeat in different owners.
#2. For each dependent object follow the owner chain and collect all inherited key parts.
#3. Represent several values and composite values separately. Add subtype coverage and overlap rules.
#4. Translate exactly one, optional and many into ranges and check both ends of each relationship.
''', example: (r'''
A street has a unique name. It has houses, and each house has a number that is unique only within its street. What are the discriminator and the key of House?
''', r'''
House is weak, its owner is Street. The discriminator is the number. The key consists of the name of the street and the number, because number 5 exists in many streets.
'''), worked: (r'''
Model the following situation, including the cardinalities, with the E-R model. Also find the discriminators and keys of all weak entity sets.

a) A campsite has a location, an area and a category. It is identified by its location, which consists of country and place. A campsite contains between 2 and 8 zones.

b) A zone has a colour, a letter and several facilities. Colour and letter identify a zone together with the location of its campsite. A zone has at least 5 pitches. A zone is entered by at most 40 persons.

c) A pitch has a number, a size and a price. The number identifies a pitch within its zone. A pitch has at most one specialization: tent pitch or caravan pitch.

d) A person has a name, a unique personID, a date of birth and several phone numbers. Every person is an employee and/or a guest. Guests rate campsites. Persons enter exactly one zone.
''', r'''
a) The location is composite and is the key. The words "between 2 and 8" belong to the campsite. Zone is weak, as b) says, so contains is identifying and Zone gets `[1..1]`.

```er
attribute country 0 0
attribute place 1 0
key location 0.5 1
attribute area 1.6 1
attribute category 2.6 1
entity Campsite 1.3 2.1
identifying contains 1.3 3.2
weak Zone 1.3 4.3
location -- country
location -- place
Campsite -- location
Campsite -- area
Campsite -- category
Campsite [2..8] -- contains
Zone [1..1] -- contains
```

b) Colour and letter are the discriminator. The facilities are multivalued. "At least 5" gives `[5..*]` and "at most 40" gives `[0..40]`, both next to Zone.

```er
partial colour 0 0
partial letter 1 0
multi facilities 2 0
weak Zone 1 1.1
identifying has 1 2.2
weak Pitch 1 3.3
relation enters 2.1 1.1
entity Person 2.1 2.2
Zone -- colour
Zone -- letter
Zone -- facilities
Zone [5..*] -- has
Pitch [1..1] -- has
Zone [0..40] -- enters
Person [1..1] -- enters
```

c) Pitch is weak too, and its owner Zone is itself weak. "At most one" means disjoint, and because a pitch can also have no specialization, the line is single.

```er
partial number 0 0
attribute size 1 0
attribute price 2 0
weak Pitch 1 1.1
disjoint ISA 1 2.1
entity TentPitch 0.2 3
entity CaravanPitch 1.8 3
Pitch -- number
Pitch -- size
Pitch -- price
Pitch -- ISA
ISA -- TentPitch
ISA -- CaravanPitch
```

d) "Every" gives the double line, "and/or" means overlapping, so there is no d. Nothing is said about the number of ratings, so both sides are `[0..*]`.

```er
key personID 0 0
attribute name 1 0
attribute born 2 0
multi phones 0 1.1
entity Person 1 1.1
isa ISA 1 2.1
entity Employee 0.2 3
entity Guest 1.8 3
relation rates 1.8 4.1
entity Campsite 1.8 5.2
Person -- personID
Person -- name
Person -- born
Person -- phones
Person == ISA
ISA -- Employee
ISA -- Guest
Guest [0..*] -- rates
Campsite [0..*] -- rates
```

The weak entity sets:

| Set | Discriminator | Key |
| Zone | colour, letter | country, place, colour, letter |
| Pitch | number | country, place, colour, letter, number |

The complete diagram without the attributes:

```er
entity Campsite 0 0
relation rates 1.1 0
entity Guest 2.1 0
entity Employee 3.1 0
isa ISA#1 2.6 1.1
identifying contains 0 1.1
weak Zone 0 2.2
relation enters 1.3 2.2
entity Person 2.6 2.2
identifying has 0 3.3
weak Pitch 0 4.4
disjoint ISA#2 1.2 4.4
entity TentPitch 2.6 3.9
entity CaravanPitch 2.6 4.9
Campsite [0..*] -- rates
Guest [0..*] -- rates
ISA#1 -- Guest
ISA#1 -- Employee
Person == ISA#1
Campsite [2..8] -- contains
Zone [1..1] -- contains
Zone [0..40] -- enters
Person [1..1] -- enters
Zone [5..*] -- has
Pitch [1..1] -- has
Pitch -- ISA#2
ISA#2 -- TentPitch
ISA#2 -- CaravanPitch
```

Conclusion: work sentence by sentence. "Identifies … within" or "together with" is the sign for a weak entity set. Its key always begins with the complete key of the owner.
'''), english: r'''
Model the following situation (including cardinalities) with the E-R model. Also determine the discriminators and keys of all weak entity sets.

a) A clinic has an address, an area and a discipline. A clinic is uniquely identified by its address (composed of postcode, street and number). A clinic contains between 1 and 3 departments.

b) A department has a field, a code number and some tasks. Field and code number can uniquely identify a department (with the help of the address of its clinic). A department occupies at least 9 rooms. A department is entered by at most 20 persons.

c) A room has a certain number of windows, an area and a number. The number can identify a room within its department. A room has at most one specialization: office or laboratory.

d) A person gets a name, a unique PersonID, a telephone number and various e-mail addresses. Every person is a specialist and/or a patient. Patients pay clinics. Persons enter exactly one department.
''', worksheet: ('Aufgabe 2', r'''
Modellieren Sie den folgenden Sachverhalt (einschließlich Kardinalitäten) mit dem E-R-Modell. Bestimmen Sie außerdem die Diskriminatoren und Schlüssel aller schwachen Entitätsmengen.

a) Eine Klinik hat eine Adresse, eine Fläche sowie eine Disziplin. Eine Klinik wird mit Hilfe der Adresse (zusammengesetzt aus PLZ, Straße und Nummer) eindeutig identifiziert. Eine Klinik enthält zwischen 1 und 3 Abteilungen.

b) Eine Abteilung hat einen Fachbereich, eine Kennziffer und einige Aufgaben. Fachbereich und Kennziffer können (mit Hilfe der Adresse der zugehörigen Klinik) eine Abteilung eindeutig kennzeichnen. Eine Abteilung belegt mindestens 9 Räume. Eine Abteilung wird von maximal 20 Personen betreten.

c) Ein Raum hat eine bestimmte Anzahl an Fenstern, eine Fläche und eine Nummer. Die Nummer kann einen Raum innerhalb ihrer entsprechenden Abteilung kennzeichnen. Ein Raum hat maximal eine Spezialisierung: Büro oder Labor.

d) Eine Person bekommt einen Namen, eine einzigartige PersonID, eine Telefonnummer sowie verschiedene E-Mail-Adressen. Jede Person ist Fachkraft und/oder Patient. Patienten bezahlen Kliniken. Personen betreten genau eine Abteilung.
''')),

  lesson('2.3', 'Weak entity sets as relations', general: r'''
## Owner reference
A weak object's relation (Relationenschema) includes the owner's key as a foreign key and combines it with the discriminator as its primary key.

## Minimum participation
A lower bound (Mindestbeteiligung) of one requires at least one related row. A foreign key on the child alone only checks that the owner exists.

#1. Build the owner table and then the dependent table with its combined key.
#2. For a minimum of zero allow an owner with no children.
#3. For a minimum of one require a matching child for every owner, for example with a deferred constraint checked at commit. Test an owner without children.
''', example: (r'''
A blog has a unique blogID and a name. It has posts, weak with the discriminator date and an attribute text. A blog may be empty. Give the relations and the foreign key.
''', r'''
The blog may be empty, so the simple translation is enough.

$$ ⟦Blog(‹blogID›, name)⟧ $$

$$ ⟦Post(‹blogID›, ‹date›, text)⟧ $$

`Post.blogID` refers to `Blog.blogID`.
'''), worked: (r'''
Transform this E-R diagram into the relational model.

```er
partial title 0 0
partial year 1 0
attribute price 2 0
weak Album 1 1
identifying releases 1 2.1
entity Band 1 3.2
attribute name 0 3.2
key bandID 2 3.2
attribute contact 1 4.2
attribute phone 0 5.1
attribute email 1 5.1
attribute city 2 5.1
Album -- title
Album -- year
Album -- price
Album [1..1] -- releases
Band [x..*] -- releases
Band -- name
Band -- bandID
Band -- contact
contact -- phone
contact -- email
contact -- city
```

Guarantee the lower limit of the range `[x..*]` and explain your solution:

a) For $x=1$. Bands release `[1..*]` albums. (No bands without an album of their own)

b) For $x=0$. Bands release `[0..*]` albums.
''', r'''
a) Album is weak, so it gets the key of Band. The composite attribute contact is replaced by phone, email and city. In addition, every band must name one of its albums, so Band also contains title and year.

$$ ⟦Band(‹bandID›, name, phone, email, city, title, year)⟧ $$

$$ ⟦Album(‹bandID›, ‹title›, ‹year›, price)⟧ $$

There are two foreign keys. `Album.bandID` refers to `Band`: every album has exactly one band. `(bandID, title, year)` in `Band` refers to the key of `Album`, and title and year must not be `NULL`: every band has at least one album, and it is one of its own, because bandID is part of the reference.

A second way is one single relation that contains everything:

$$ ⟦Album(‹bandID›, ‹title›, ‹year›, price, name, phone, email, city)⟧ $$

Here a band exists only together with an album. But its name and contact are repeated in every album, so the first solution has less redundancy.

b) A band without an album is allowed. The simple translation is enough:

$$ ⟦Band(‹bandID›, name, phone, email, city)⟧ $$

$$ ⟦Album(‹bandID›, ‹title›, ‹year›, price)⟧ $$

`Album.bandID` refers to `Band.bandID`. A band can be stored before it has an album, so the lower limit is 0. An album still needs an existing band.

Conclusion: the `[1..1]` of the weak side comes for free with the foreign key in the key. A lower limit of 1 for the owner needs an additional rule.
'''), english: '''
Transform the following E-R diagram into the relational model.

$_art

Guarantee the respective lower limit of the interval `[x..*]`. Explain your solution:

a) For `x = 1`. Artists produce `[1..*]` works of art. (No artists without art of their own)

b) For `x = 0`. Artists produce `[0..*]` works of art.
''', worksheet: ('Aufgabe 3', '''
Transformieren Sie das folgende E-R-Diagramm in das relationale Modell.

$_art

Garantieren Sie dabei die jeweilige Untergrenze des Intervalls `[x..*]`. Erläutern Sie Ihre Lösung:

a) Für `x = 1`. Künstler produzieren `[1..*]` Kunstwerke. (Keine Künstler ohne eigene Kunst)

b) Für `x = 0`. Künstler produzieren `[0..*]` Kunstwerke.
''')),
]);
