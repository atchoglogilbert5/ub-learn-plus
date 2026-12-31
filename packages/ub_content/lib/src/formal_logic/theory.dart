/// The general theory of each exercise: the terms, properties and methods that it needs, each under its own title.
const logicTheory = <String, String>{
  '1.1': r'''
## Formula
### Form of a statement
A formula (Formel) describes how statements are combined. Only the form counts, not the topic.

### Atomic formula
An atomic formula (atomare Formel) is a letter such as $A$ or $B$. It stands for a statement that is true (1) or false (0).

@ letters

### Connectives
Connectives (Junktoren) make larger formulas from smaller ones.

| Connective | True exactly if |
| $\neg F$ | $F$ is false |
| $F\land G$ | both are true |
| $F\lor G$ | at least one is true |
| $F\Rightarrow G$ | not: $F$ true and $G$ false |
| $F\Leftrightarrow G$ | both have the same value |

### Partial formula
A partial formula (Teilformel) is a part that is itself a formula. The whole formula and all atoms belong to them. A formula is built like a tree, and every node is a partial formula.

@ parts

So $\neg A\lor(A\land B)$ has the five partial formulas $A$, $B$, $\neg A$, $A\land B$ and the formula itself.

## Truth value of a formula
### Only the atoms decide
The truth value depends only on the atoms.

### Valuation
A valuation (Belegung) gives every atom the value 0 or 1. All copies of the same letter get the same value.

@ sameletter

### Truth table
A truth table (Wahrheitstafel) contains one row for each valuation. With $n$ atoms there are $2^{n}$ rows.

## Kinds of formulas
The final column decides to which kind a formula belongs.

| Kind | Final column |
| Tautology (Tautologie) | only 1 |
| Satisfiable (erfüllbar) | at least one 1 |
| Unsatisfiable (unerfüllbar) | only 0 |

Every tautology is satisfiable too. A valuation with the value 1 satisfies the formula and is called a model (Modell).

@ kinds

## Equivalent formulas
Two formulas are equivalent (äquivalent) if they have the same value for every valuation.

$$! F\equiv G\iff(F\Leftrightarrow G)\text{ is a tautology} $$

@ samecolumn

## Examining a formula
One table answers all questions.

#1. Find the outermost connective and split the formula there. Continue until only atoms are left. This gives all partial formulas.
#2. Write one row for each valuation of the atoms.
#3. Fill in one column for each partial formula, the small ones first.
#4. Read the final column: only 1, at least one 1, or only 0.
#5. For a satisfiable formula, name the rows with a 1.
#6. For equivalence, compare the final columns of both formulas in every row.
''',
  '1.2': r'''
## From a sentence to a formula
### Letters for simple statements
To translate a sentence (formalisieren), replace its simple statements by letters and the words between them by connectives. The result is a formula of propositional logic (aussagenlogische Formel).

#1. Find the simple statements. Each one must be true or false by itself.
#2. Give each statement a letter without “not”. Write down what the letter means.
#3. Look at the words between the statements. They decide the connective.
#4. Put brackets around parts that belong together.
#5. Read the formula aloud and compare it with the sentence.

@ sentence

### Words and connectives
Different words can mean the same connective. “But” has the same truth value as “and”.

| Words in the sentence | Formula |
| not $A$, it is false that $A$ | $\neg A$ |
| $A$ and $B$, $A$ but $B$ | $A\land B$ |
| $A$ or $B$ | $A\lor B$ |
| if $A$, then $B$ | $A\Rightarrow B$ |
| $B$ if $A$ | $A\Rightarrow B$ |
| $A$ only if $B$ | $A\Rightarrow B$ |
| $A$ exactly if $B$ | $A\Leftrightarrow B$ |
| neither $A$ nor $B$ | $\neg A\land\neg B$ |

### Direction of the arrow
“If” marks the condition. “Only if” marks something necessary, and that stands on the right of the arrow. “I wear a coat only if it is cold” is $W\Rightarrow C$. “I wear a coat if it is cold” is $C\Rightarrow W$.

@ coat

## Truth-tellers and liars
### Two types of persons
In these puzzles everybody belongs to one of two types. One type always tells the truth (Wahrheitssager), the other one always lies (Lügner).

@ types

### Statement and speaker
Let $A$ mean "person $A$ tells the truth". If $A$ says the sentence $S$, there are only two cases: $A$ is honest and $S$ is true, or $A$ lies and $S$ is false. In both cases $A$ and $S$ have the same value.

$$! A\text{ says }S:\quad A\Leftrightarrow S $$

@ agree

### Statements about persons
Translate each sentence with the letters of the persons.

| Sentence | Formula |
| $B$ is honest | $B$ |
| $B$ lies | $\neg B$ |
| $B$ and I are the same type | $A\Leftrightarrow B$ |
| $B$ and I are different | $A\oplus B$ |
| At least one of us lies | $\neg A\lor\neg B$ |

## Useful facts
### Never or always possible
Some statements can never or always be made.

### Sentence that nobody can say
Nobody can say "I lie". This would mean $A\Leftrightarrow\neg A$, and that is unsatisfiable.

@ ilie

### Sentence about oneself
If a sentence contains the speaker, put the letter into the formula too. Suppose $A$ says: "$B$ and I are the same type." Then $A\Leftrightarrow(A\Leftrightarrow B)$ holds. This is equivalent to $B$. So $B$ is honest, but nothing is known about $A$.

### Several speakers
All conditions must hold at the same time. Join them with $\land$.

@ joined

### Question instead of a sentence
A question has the answer "yes" if the speaker would say the sentence. An honest person answers according to the truth, a liar the opposite. If all possible cases give the same answer, it is certain.

## Solving a puzzle
Do not guess who is honest. Check all cases.

#1. Give each person a letter with the meaning "tells the truth".
#2. Translate each sentence into a formula.
#3. Join speaker and sentence with $\Leftrightarrow$.
#4. Write the truth table for all persons.
#5. Keep only the rows in which all conditions are true.
#6. Read the types from these rows. With several rows, only what is the same in all of them is certain.
''',
  '1.3': r'''
## Exclusive or
### Exactly one of two
The exclusive or (exklusives Oder, XOR) $F\oplus G$ is true if exactly one of the two formulas is true.

@ t0

### Connection with the biconditional
$\oplus$ and $\Leftrightarrow$ always have opposite values.

$$! F\oplus G\equiv\neg(F\Leftrightarrow G) $$

@ opposite

### Combining a formula with itself
The values of $F$ and $F$ are always equal, those of $F$ and $\neg F$ are always different. This gives simple tautologies and unsatisfiable formulas.

| Formula | Always |
| $F\oplus F$ | 0 |
| $F\oplus\neg F$ | 1 |

So formulas with only one atom are often enough if an example is wanted.

## Size of a formula
### Counting signs
The size is measured by counting signs. An occurrence (Vorkommen) is one written place of a sign. In $(A\land B)\lor\neg A$ the atom $A$ occurs twice.

@ countsigns

### Formula as a tree
Atoms are the leaves of the tree. A connective with two parts has two children, $\neg$ has only one. So the number of leaves changes only at connectives with two parts.

@ count

## Structural induction
### Following the structure of a formula
Structural induction (strukturelle Induktion) proves a property for all formulas. It follows the way in which formulas are built.

@ building

### Base case
The base case (Induktionsanfang) proves the property for a single atom.

### Induction step
In the induction step (Induktionsschritt) the formula is made from smaller ones. For these, the property may be assumed.

$$! \text{atom},\qquad F\to\neg F,\qquad F,G\to F\circ G $$

Here $\circ$ stands for any connective with two parts.

@ fromsmall

## Proof about the number of signs
Give the numbers names, so that you can calculate.

#1. Write $k(F)$ for the number of counted connectives and $a(F)$ for the number of atoms in $F$.
#2. Base case: count both numbers for a single atom.
#3. Case $\neg F$: say how the numbers change when $\neg$ is added.
#4. Case $F\circ G$: add the numbers of both parts. Add 1 for the new connective.
#5. Insert the assumptions for $F$ and $G$ and simplify.
#6. Conclude that the property holds for all formulas.
''',
  '1.4': r'''
## Enough connectives
### Complete set of connectives
Some connectives can be replaced by others. A set of connectives is complete (vollständige Junktorenmenge) if every formula has an equivalent one that uses only these connectives.

@ t0

### Useful replacements
Remove $\Leftrightarrow$ first, then $\Rightarrow$. After that only $\neg,\land,\lor$ remain.

$$! F\Leftrightarrow G\equiv(F\Rightarrow G)\land(G\Rightarrow F) $$

$$! F\Rightarrow G\equiv\neg F\lor G $$

$$! F\land G\equiv\neg(\neg F\lor\neg G),\qquad F\lor G\equiv\neg(\neg F\land\neg G) $$

The last line is De Morgan with a double negation.

## Proving completeness
### Replacing from the inside
The proof uses structural induction. Atoms need no replacement. For a larger formula, first replace its parts and then the outer connective.

### Reducing to a known set
It is enough to express the connectives of a complete set. If a new connective can express $\neg$ and $\land$, it is complete on its own.

@ reduce

### NAND and NOR
NAND is "not both" and NOR is "neither". Each one is complete. For NOR, written $F\downarrow G=\neg(F\lor G)$:

$$ \neg F\equiv F\downarrow F,\qquad F\lor G\equiv(F\downarrow G)\downarrow(F\downarrow G) $$

@ nor

## Proving that connectives are not enough
### Property of all formulas
To show that a set is not complete, find a property that all its formulas have, but not every formula.

### Preserved property
Look at the valuation in which all atoms are 1. If every permitted connective gives 1 for the inputs 1 and 1, every such formula has the value 1 there. A formula with the value 0 in this row cannot be expressed.

| Connective | Value for 1 and 1 |
| $\land,\ \lor,\ \Rightarrow,\ \Leftrightarrow$ | 1 |
| $\oplus$, NAND, NOR | 0 |

In the same way you can look at the row with only zeros: $\land,\lor,\oplus$ give 0 there.

@ allOnes

## Working on such a task
First decide what has to be shown.

#1. For "enough", write one replacement for each connective that is missing.
#2. Check each replacement with a small truth table.
#3. Write the induction: atoms, $\neg F$, and formulas with two parts.
#4. For "not enough", choose a special valuation, usually all 1 or all 0.
#5. Prove by induction that every permitted formula has the same value there.
#6. Name one formula with another value.
''',
  '2.1': r'''
## Calculation rules
### Table of the rules
Equivalent formulas may replace each other, also inside a larger formula. So you can transform formulas like terms (Äquivalenzumformung).

| Rule | Formula |
| Commutative (Kommutativität) | $F\land G\equiv G\land F$ |
| Associative (Assoziativität) | $(F\land G)\land H\equiv F\land(G\land H)$ |
| Idempotent (Idempotenz) | $F\land F\equiv F$ |
| Distributive (Distributivität) | $F\land(G\lor H)\equiv(F\land G)\lor(F\land H)$ |
| Double negation (Doppelnegation) | $\neg\neg F\equiv F$ |

All these rules also hold if $\land$ and $\lor$ are exchanged.

### De Morgan's rules
A negation moves into a bracket. There it exchanges $\land$ and $\lor$ and stands in front of each part (De Morgansche Regeln).

$$! \neg(F\land G)\equiv\neg F\lor\neg G,\qquad\neg(F\lor G)\equiv\neg F\land\neg G $$

@ t1

### Rules with fixed values
Some parts always have the same value and can be left out.

| Formula | Result |
| $F\land\neg F$ | 0 |
| $F\lor\neg F$ | 1 |
| $F\land1$ and $F\lor0$ | $F$ |
| $F\land0$ | 0 |
| $F\lor1$ | 1 |

### Absorption
In the absorption law (Absorptionsgesetz) the part in brackets has no influence. $F$ alone already decides.

$$! F\lor(F\land G)\equiv F,\qquad F\land(F\lor G)\equiv F $$

@ absorb

## Replacing definitions
Before you calculate, replace all connectives that have no rules here.

$$! F\Rightarrow G\equiv\neg F\lor G $$

A negated implication then becomes $\neg(F\Rightarrow G)\equiv F\land\neg G$.

@ negated

## Proof with a truth table
Use this way only for few atoms.

#1. Write one column for each part of both sides.
#2. Compare the two final columns in all rows.

## Proof with rules
Each line changes only one thing and names its rule.

#1. Start with the more complicated side.
#2. Replace $\Rightarrow$, $\Leftrightarrow$ and $\oplus$ by their definitions.
#3. Move negations inwards with De Morgan and cancel double negations.
#4. Use the distributive law. Leave out parts that are always 0 or 1.
#5. Compare with the target. If you get stuck, transform the other side too until both meet.
''',
  '2.2': r'''
## Properties of a connective
### Connective as an operation
A connective with two parts can have the same properties as $+$ or $\cdot$. Here $\circ$ stands for any connective.

### Commutative
A connective is commutative (kommutativ) if the parts may be exchanged.

$$! F\circ G\equiv G\circ F $$

In the table, the rows 01 and 10 must have the same result. The rows 00 and 11 do not change when the parts are exchanged.

@ swap

### Associative
A connective is associative (assoziativ) if brackets may be moved. The order of the letters stays the same.

$$! (F\circ G)\circ H\equiv F\circ(G\circ H) $$

@ move

### Two independent properties
One property does not follow from the other. NAND is commutative but not associative. The connective that always takes the first part, $F\circ G\equiv F$, is associative but not commutative.

@ fourfields

## Example with the implication
The implication has neither property.

- $0\Rightarrow1$ is 1, but $1\Rightarrow0$ is 0. So it is not commutative.
- For $A=B=C=0$ we get $(0\Rightarrow0)\Rightarrow0=0$, but $0\Rightarrow(0\Rightarrow0)=1$. So it is not associative.

@ brackets

## Counting ones
For the biconditional $\Leftrightarrow$ and for $\oplus$ it helps to count the inputs with the value 1. If the result only depends on whether this number is even or odd, the position of the brackets cannot matter.

@ count

## Proof or counterexample
A proof needs all rows, a counterexample needs only one.

#1. Write both sides of the law with the definition of the connective.
#2. For commutativity, compare the rows 01 and 10.
#3. For associativity, make a table with eight rows for $F,G,H$.
#4. Calculate the inner brackets first.
#5. If a row differs, write down this valuation and both values.
#6. If all rows agree, the table is the proof. Calculation rules are possible too.
''',
  '2.3': r'''
## Properties of whole formulas
### All valuations together
Statements such as "$F$ is a tautology" speak about all valuations together. A letter $F$ here stands for any formula, not for a single truth value.

| Statement | Meaning |
| $F$ is a tautology | all valuations give 1 |
| $F$ is satisfiable | at least one valuation gives 1 |
| $F$ is unsatisfiable | no valuation gives 1 |

@ t0

### Connection by negation
The negation exchanges all values. So tautologies and unsatisfiable formulas change places.

$$! F\text{ is a tautology}\iff\neg F\text{ is unsatisfiable} $$

"$F$ is no tautology" does not mean that $F$ is unsatisfiable. It only says that at least one row is 0.

@ swap

## Different valuations
### Ones in different rows
Two satisfiable formulas can have their ones in different rows. Then no single row satisfies both. In the same way two formulas can cover all rows together, although neither of them does it alone.

@ rows

### Example
$A$ and $\neg A$ are both satisfiable. Each one needs another value for $A$. This small pair refutes many wrong rules.

### Properties for one valuation
In one fixed row, a disjunction with the value 1 has a part with the value 1. But in another row it can be the other part. So this property cannot be carried over to "all rows".

## Implication as a tautology
If $F\Rightarrow G$ is a tautology, then $G$ is true in every row in which $F$ is true. You then say that $G$ follows from $F$ (logische Folgerung).

$$! F\Rightarrow G\text{ is a tautology}\iff\text{no row has }F=1\text{ and }G=0 $$

@ noRow

## Proof or counterexample
Always go back to the valuations.

#1. Translate each property into "all rows", "some row" or "no row".
#2. Test the statement with $A$, $\neg A$, $A\lor\neg A$ and $A\land\neg A$.
#3. If one test fails, write the formulas down as a counterexample and check all conditions.
#4. Otherwise start the proof with one arbitrary valuation.
#5. Use the given properties for this valuation.
#6. Because it was arbitrary, the conclusion holds for all rows.
''',
  '2.4': r'''
## Jointly satisfiable
### One valuation for all formulas
Several formulas are jointly satisfiable (gemeinsam erfüllbar) if one single valuation makes all of them true.

$$! F_1,\ldots,F_n\text{ jointly satisfiable}\iff F_1\land\ldots\land F_n\text{ satisfiable} $$

@ onerow

### Pairs and the whole set
Even if every pair has a common valuation, it can be a different one for each pair. So the whole set can still be unsatisfiable. The other direction is safe: a valuation for all formulas also satisfies every pair.

@ circle

### Example with three formulas
Take $A$, $B$ and $\neg(A\land B)$.

- $A$ and $B$: both 1.
- $A$ and the third: $A=1$, $B=0$.
- $B$ and the third: $A=0$, $B=1$.
- All three: impossible, because the third one forbids $A=B=1$.

@ triangle

## Pattern for larger sets
Take several atoms and one formula that forbids all of them being true together. If one formula is left out, the contradiction disappears.

- Without an atom $A_i$, set this one to 0 and all others to 1.
- Without the forbidding formula, set all atoms to 1.

@ pattern

## Conditions with exclusive or
### Changing the value at every step
$F\oplus G$ demands different values. In a chain of such conditions the value changes at every step.

@ flipping

### Even and odd circles
In a circle of conditions "neighbours are different" the changes must fit together. With an even number of steps you come back to the first value. With an odd number of steps you do not, so the conditions contradict each other.

@ rings

## Finding such formulas
Think of each formula as one condition.

#1. Choose conditions that together lead to a contradiction.
#2. Make sure that every single condition is necessary for the contradiction.
#3. For each group that should be satisfiable, name a valuation and check it.
#4. For the whole set, show that no valuation is possible. Follow the forced values or use a table.
#5. Check whether only the permitted connectives appear.
''',
  '3.1': r'''
## Building blocks of normal forms
### Definition of a normal form
A normal form (Normalform) is an equivalent formula with a fixed structure.

### Literal
A literal (Literal) is an atom or a negated atom: $A$ or $\neg A$.

@ signs

### Clause
A clause (Klausel) joins literals with $\lor$, for example $A\lor\neg B\lor C$.

@ oneenough

## Two normal forms
### Connective outside
The two forms differ in which connective stands outside.

| Form | Inside the brackets | Between the brackets |
| CNF (konjunktive Normalform, KNF) | $\lor$ | $\land$ |
| DNF (disjunktive Normalform) | $\land$ | $\lor$ |

@ forms

A formula can have both forms at once. $A\lor\neg B$ is one clause, so it is a CNF. It is also a DNF with two brackets that contain one literal each.

### What each form shows
A DNF is satisfiable if one bracket contains no opposite literals such as $A$ and $\neg A$. A CNF is a tautology if every clause contains such a pair.

@ readoff

## Transformation
### Three steps
Three steps lead to both forms. Only the last one differs.

@ threesteps

### Distributive law for the last step
For a CNF, $\lor$ is moved inwards. For a DNF, $\land$ is moved inwards.

$$! F\lor(G\land H)\equiv(F\lor G)\land(F\lor H)\quad\text{(CNF)} $$

$$! F\land(G\lor H)\equiv(F\land G)\lor(F\land H)\quad\text{(DNF)} $$

### Steps for both forms
Finish one step completely before the next one begins.

#1. Replace $F\Rightarrow G$ by $\neg F\lor G$ and remove $\Leftrightarrow$.
#2. Move all negations to the atoms with De Morgan. Cancel double negations.
#3. Use the distributive law for the wanted form until its structure is reached.
#4. Leave out repeated literals, clauses that are always true, and parts swallowed by absorption.
#5. Test one valuation in the first and in the last formula.

For $\neg(A\Rightarrow B)\lor C$ this gives $(A\land\neg B)\lor C$, a DNF. The distributive law then gives the CNF $(A\lor C)\land(\neg B\lor C)$.

@ way

## Size of a truth table
With $n$ different atoms the table has $2^{n}$ rows. A normal form can be found without it. But the distributive law copies parts, so the result can become very long.

@ doubling
''',
  '3.2': r'''
## Horn formula
### At most one positive literal
A Horn formula (Hornformel) is a CNF in which every clause has at most one positive literal (positives Literal). It is a formula made only of simple rules.

@ count

### Three kinds of clauses
Each Horn clause (Hornklausel) can be written as an implication.

| Clause | Implication | Meaning |
| $A$ | $1\Rightarrow A$ | Fact (Fakt) |
| $\neg A\lor\neg B\lor C$ | $A\land B\Rightarrow C$ | Rule (Regel) |
| $\neg A\lor\neg B$ | $A\land B\Rightarrow0$ | Prohibition (Verbot) |

The negated literals stand on the left without $\neg$. The positive literal stands on the right.

## Marking algorithm
### Marked atoms
The marking algorithm (Markierungsalgorithmus) decides quickly whether a Horn formula is satisfiable. A marked atom must be true.

@ marking

### Carrying out the marking
Go through the implications again after each new mark.

#1. Write all clauses as implications.
#2. Mark every atom $A$ with $1\Rightarrow A$. Mark it everywhere it occurs.
#3. If all atoms on the left of a rule are marked, mark the atom on the right.
#4. If all atoms on the left of a prohibition are marked, stop: the formula is unsatisfiable.
#5. If nothing new can be marked, stop: the formula is satisfiable.

### Example
Take $(1\Rightarrow A)\land(A\Rightarrow B)\land(B\land C\Rightarrow0)$. Mark $A$, then $B$. $C$ is never marked, so the prohibition is not reached. The formula is satisfiable.

## Satisfying valuations
### Atoms that must be 1
Marked atoms have the value 1 in every satisfying valuation.

@ forced

### Smallest model
If all other atoms get the value 0, the result satisfies the formula. It is the smallest model (kleinstes Modell).

@ model

### Further models
Atoms without a mark are not forced to be 0. Set them to 1 one after the other and check all rules again. In the example above $C=1$ breaks the prohibition, so there is only one valuation: $A=B=1$, $C=0$.
''',
  '3.3': r'''
## Statements as rules
### Facts, rules and prohibitions
Conditions from a text can be written as a Horn formula if each sentence is a fact, a rule or a prohibition. One atom stands for each person: $A$ means "Anna comes".

| Sentence | Formula |
| I will come anyway | $1\Rightarrow A$ |
| If B and C come, I will come | $B\land C\Rightarrow A$ |
| If B comes, I will not come | $A\land B\Rightarrow0$ |
| B and I will both come | $(1\Rightarrow A)\land(1\Rightarrow B)$ |

### Negative conclusion
"If $B$ comes, I will not come" is $B\Rightarrow\neg A$. As a clause it is $\neg B\lor\neg A$. This is a prohibition, because both cannot come together.

$$! (B\Rightarrow\neg A)\equiv\neg(A\land B)\equiv(A\land B\Rightarrow0) $$

@ rules

### Sentences that are not Horn
"$A$ or $B$ will come" is $A\lor B$. This clause has two positive literals, so it is no Horn clause.

## Direction of a rule
"If $B$ comes, I will come" says nothing about the case that $B$ stays away. The speaker may come anyway. Only the words "only if" turn the direction round.

| Words | Formula |
| $A$ if $B$ | $B\Rightarrow A$ |
| $A$ only if $B$ | $A\Rightarrow B$ |

@ direction

## Solving with the marking algorithm
### Steps of the solution
The algorithm from 3.2 finds who must come.

#1. Give each person an atom.
#2. Translate every sentence and join all parts with $\land$.
#3. Check that each clause has at most one positive literal.
#4. Mark the facts and follow the rules.
#5. If a prohibition is completely marked, nobody can fulfil all wishes.
#6. Otherwise the marked persons come. Check for every other person whether coming is possible too.
#7. Translate each valuation back into a sentence about the persons.

### Finding all valuations
If $k$ atoms are not marked, at most $2^{k}$ valuations are possible. Test each one in the rules and prohibitions that contain these atoms.

@ options
''',
  '3.4': r'''
## Satisfiability of a CNF
### One true literal in each clause
A CNF is satisfied if each clause contains at least one true literal. Sometimes this can be reached at once.

### One value for all atoms
With all atoms 0, every negated literal is true. With all atoms 1, every positive literal is true. So a condition that holds for each clause can already prove satisfiability.

For example, $(\neg A\lor B)\land(\neg B\lor\neg C)$ is satisfied by $A=B=C=0$.

@ allzero

## Property of Horn formulas
### Limits of Horn formulas
Horn formulas can express only some conditions. This can be shown with their models.

### Intersection of two models
Take two models of a Horn formula. Set an atom to 1 only if it is 1 in both. This intersection (Durchschnitt) is a model again.

@ intersect

Reason: if all atoms on the left of a rule are 1 in the intersection, they are 1 in both models. So the right side is 1 in both, and also in the intersection.

$$! \alpha,\beta\text{ models of a Horn formula}\Rightarrow\alpha\land\beta\text{ is a model} $$

### Proving "no Horn formula"
If a formula has two models whose intersection is no model, it has no equivalent Horn formula. $A\lor B$ is such a formula: 10 and 01 are models, but 00 is not.

## Tautology test for a CNF
### Every clause is a tautology
A CNF is a tautology if each single clause is a tautology.

@ eachclause

### Clause that is always true
A clause is a tautology exactly if it contains an atom and its negation. Otherwise all its literals can be made false at the same time.

$$! A\lor\neg A\lor\ldots $$

@ opposite

## Run time
### Polynomial run time
The run time (Laufzeit) is measured by the length $n$ of the formula. It is polynomial (polynomiell) if it is at most a power such as $n^{2}$. A truth table needs $2^{k}$ rows for $k$ atoms, so it is not polynomial.

@ growth

### Describing an algorithm
Say what is done, why it is correct, and how long it takes.

#1. Name the property that must be checked for each clause.
#2. Describe how one clause is searched, for example by comparing pairs of literals.
#3. Say when the algorithm answers "yes" and when "no".
#4. Give the reason for both answers.
#5. Count the comparisons: with $m$ literals there are fewer than $m^{2}$ pairs. Add this over all clauses.
''',
  '4.1': r'''
## Logical consequence
### Definition of follows
A formula $G$ follows (folgt) from formulas $F_1,\ldots,F_n$ if $G$ is true in every valuation that makes all of them true.

$$! F_1,\ldots,F_n\models G $$

The given formulas are called premises (Prämissen), $G$ is the conclusion (Konklusion).

@ inside

### Three equivalent descriptions
You can choose the one that is easiest to prove.

- $G$ follows from $F_1,\ldots,F_n$.
- $(F_1\land\ldots\land F_n)\Rightarrow G$ is a tautology.
- $F_1\land\ldots\land F_n\land\neg G$ is unsatisfiable.

@ triangle

### Well-known rules
Some conclusions are used so often that they have names.

| Rule | Premises | Conclusion |
| Modus ponens | $F$, $F\Rightarrow G$ | $G$ |
| Modus tollens | $F\Rightarrow G$, $\neg G$ | $\neg F$ |
| Chain (Kettenschluss) | $F\Rightarrow G$, $G\Rightarrow H$ | $F\Rightarrow H$ |

@ ponens

## Proof by cases
A literal is either true or false in each valuation. If the conclusion is reached in both cases, it always holds (Fallunterscheidung).

@ cases

For example, let $L\Rightarrow F$ and $\neg L\Rightarrow F$ be true. If $L$ is true, the first premise gives $F$. If $L$ is false, the second one gives $F$. So $F$ follows.

## Proving a consequence
### One arbitrary valuation
Look at one arbitrary valuation in which all premises are true.

#1. Write: let all premises have the value 1.
#2. Read off what a premise forces. From $\neg F=1$ follows $F=0$.
#3. Insert this into the other premises.
#4. If a value is not fixed, split into the cases 1 and 0.
#5. Show in each case that the conclusion has the value 1.
#6. Write the result: the conclusion follows from the premises.

### Refuting a consequence
One valuation is enough in which all premises are 1 and the conclusion is 0. For example, $F$ does not follow from $F\Rightarrow G$ and $G$. Take $F=0$ and $G=1$.

@ refute
''',
  '4.2': r'''
## Tree with a root
### Root and children
A rooted tree (Wurzelbaum) has a starting vertex, the root (Wurzel). Each vertex can have children (Kinder). From the root there is exactly one path to each vertex. The length of a path is its number of edges.

@ levels

### Descendants
The descendants (Nachfahren) of a vertex are all vertices below it. Together with the vertex they form a subtree (Teilbaum).

@ subtree

## Infinite tree and infinite path
### Infinitely many vertices
A tree is infinite if it has infinitely many vertices. An infinite path (unendlicher Pfad) goes down from the root and never ends. These two facts are not the same.

@ longer

### Finite branching
A tree has finite branching (endliche Verzweigung) if every vertex has only finitely many children.

@ children

### König's lemma
König's lemma (Lemma von König) joins both facts.

$$! \text{infinite tree}+\text{finite branching}\Rightarrow\text{infinite path} $$

@ t0

### Why arbitrarily long paths are enough
If there is a path of length $n$ for every $n$, the tree has infinitely many vertices. But these can be different paths for each $n$. The lemma says that also one single path without an end exists.

## Idea of the proof
### Staying in the infinite part
Go down from the root and never leave the infinite part.

@ keepinfinite

### Finite sums stay finite
If a vertex has infinitely many descendants but only finitely many children, at least one child also has infinitely many descendants. Otherwise finitely many finite numbers would have an infinite sum.

@ choose

### Building the path
The path is made step by step.

#1. Show that the root has infinitely many descendants.
#2. Choose a child that also has infinitely many descendants. Say why it exists.
#3. Repeat the same argument at this child.
#4. Because a next vertex always exists, the path never ends.

@ follow

## Importance of finite branching
### Infinitely many children
If a vertex may have infinitely many children, the argument fails. All children can then have finite subtrees, and the tree is still infinite.

### Constructing a counterexample
Put the infinity into the width, not into the depth.

#1. Take one vertex with infinitely many neighbours.
#2. Keep the branches below them as short as necessary.
#3. Determine the longest path, also the one from one leaf through the middle to another leaf.
#4. Check that the graph is connected and has no circle.

@ wide
''',
  '4.3': r'''
## Infinite set of formulas
### Making every formula true
A valuation satisfies an infinite set of formulas (unendliche Formelmenge) if it makes every formula in it true. It gives a value to each of the infinitely many atoms $A_1,A_2,A_3,\ldots$

@ onefails

### Valuation as a sequence
Write the values one after the other: $0,0,1,1,1,\ldots$ This sequence shows patterns better than a table.

@ row

## Chain of conditions
### Forbidden neighbours
In a chain (Kette) each formula connects two neighbours. So the value of one atom restricts the next one.

| Formula for all $i$ | Forbidden neighbours |
| $A_i\Rightarrow A_{i+1}$ | 1, 0 |
| $A_{i+1}\Rightarrow A_i$ | 0, 1 |
| $A_i\Leftrightarrow A_{i+1}$ | 1, 0 and 0, 1 |
| $A_i\oplus A_{i+1}$ | 0, 0 and 1, 1 |

@ chain

### Passing on a value
For $A_{i+1}\Rightarrow A_i$ a 1 is passed on to the left: if $A_5=1$, then $A_4,A_3,A_2,A_1$ are 1 too. A 0 is passed on to the right.

@ leftwards

### Place of the change
If only one direction of change is allowed, the sequence can change at most once. So a valuation is described completely by the place where this happens. Do not forget the two sequences that never change.

@ sequences

## Compactness theorem
An infinite set is satisfiable exactly if each finite part of it is satisfiable (Endlichkeitssatz, Kompaktheitssatz). So a contradiction always appears within finitely many formulas.

$$! M\text{ satisfiable}\iff\text{every finite }E\subseteq M\text{ is satisfiable} $$

@ part

## Finding all valuations
Two parts are necessary: the list, and the reason that nothing is missing.

#1. Write down which pair of neighbours each formula forbids.
#2. Look at the case that no atom has the value 1.
#3. Otherwise take the smallest index $k$ with $A_k=1$. All values before it are 0.
#4. Follow the rule to find all values after $k$.
#5. Check that each sequence found satisfies all formulas.
#6. Explain that the cases are complete: either there is a first 1 or there is none.
''',
  '4.4': r'''
## Tree as a graph
### Connected without a circle
A graph consists of vertices (Knoten) and edges (Kanten). A tree (Baum) is a connected graph without a circle. Between two vertices there is exactly one path.

@ nocircle

### Degree
The degree (Grad) of a vertex is its number of edges. A leaf (Blatt) has degree 1.

@ degrees

## Subtree
### Copy inside another tree
A tree $S$ is a subtree (Teilbaum) of $T$ if you can find a copy of $S$ inside $T$. For this, each vertex of $S$ gets its own vertex of $T$, and every edge of $S$ becomes an edge of $T$.

$$! x,y\text{ neighbours in }S\Rightarrow\varphi(x),\varphi(y)\text{ neighbours in }T $$

The function $\varphi$ must be injective (injektiv). $T$ may have further vertices and edges.

@ copy

### Subtree does not mean smaller
An infinite tree can be a subtree of itself in many ways. If you cut off the first vertex of a one-sided path, the rest looks the same as before.

@ shift

## Reasons against a subtree
### Something that is missing
Look for something that $S$ has and $T$ does not have.

### Degree as an obstacle
A vertex keeps all its edges in the copy. So its degree in $T$ is at least as large. If $S$ has a vertex of degree 4 and all degrees in $T$ are at most 3, then $S$ is no subtree.

@ degree

### Number and distance of branching points
Between two vertices of a tree there is only one path. So distances stay the same in the copy. If $S$ has more branching points (Verzweigungen) than $T$, there is no copy either.

@ distance

### Directions without an end
A path that is infinite in both directions needs two infinite directions in $T$. A tree with only one infinite direction does not contain it.

@ onetwo

## Comparing several trees
Go through all ordered pairs, because "subtree of" has a direction.

#1. Draw the trees. Write down the degrees, the branching points and the infinite directions.
#2. For each pair, first look for an obstacle.
#3. If there is none, say to which vertex each vertex of $S$ is sent.
#4. Check that neighbours stay neighbours and no vertex is used twice.
#5. Also try a shifted start. It often solves problems at the first vertex.
''',
  '5.1': r'''
## Clauses as sets
### Set of sets
For resolution a CNF is written as a set of sets. Order and repetition of literals no longer matter.

$$! (A\lor\neg B)\land C\quad\text{becomes}\quad\{\{A,\neg B\},\{C\}\} $$

@ asset

### Empty clause
The empty clause (leere Klausel) $\{\}$ contains no literal, so nothing in it can be true. It is always false.

@ conflict

## Resolution step
### Definition of a resolvent
Two clauses can be combined if one contains an atom and the other its negation. Both are removed, the rest is united. The result is the resolvent (Resolvente).

$$! \{A\}\cup K_1,\ \{\neg A\}\cup K_2\ \to\ K_1\cup K_2 $$

@ step

### Why the step is correct
Each valuation that satisfies both clauses also satisfies the resolvent. If $A$ is 1, the rest of the second clause must be true. If $A$ is 0, the rest of the first one must be true.

@ twocases

### Only one atom per step
From $\{A,B\}$ and $\{\neg A,\neg B\}$ you get $\{B,\neg B\}$ or $\{A,\neg A\}$, but never the empty clause.

@ notboth

## Resolution levels
### All new resolvents
$\operatorname{Res}^{0}(F)$ is the set of the clauses of $F$. The next level adds all resolvents of the level before.

$$! \operatorname{Res}^{n+1}(F)=\operatorname{Res}^{n}(F)\cup\{\text{all resolvents of clauses in }\operatorname{Res}^{n}(F)\} $$

@ rings

### End of the levels
With finitely many atoms there are only finitely many clauses. So at some point nothing new appears.

@ fullstop

## Resolution theorem
Resolution finds every contradiction (Resolutionssatz).

$$! F\text{ is unsatisfiable}\iff\{\}\text{ can be derived} $$

@ derive

## Applying the resolution calculus
Keep a clean list, so that you miss no pair.

#1. Transform the formula into CNF and write the clauses as sets.
#2. Leave out clauses that contain $A$ and $\neg A$. They are always true.
#3. Compare each pair of clauses and look for an opposite literal.
#4. Write down each new resolvent with its two parents.
#5. If the empty clause appears, the formula is unsatisfiable.
#6. If no new clause can be found, it is satisfiable. Then give a valuation and check it.

For $\{A,B\},\{\neg A\}$ level 1 adds only $\{B\}$. After that nothing new appears. So the formula is satisfiable with $A=0$, $B=1$.
''',
  '5.2': r'''
## Resolution finds contradictions
### Changing the question
The resolution calculus shows only that a formula is unsatisfiable. Other questions must first be changed into this one.

@ questions

### Testing a tautology
A formula is a tautology exactly if its negation is unsatisfiable. So begin with $\neg F$ (Widerlegungsverfahren).

$$! F\text{ is a tautology}\iff\neg F\text{ leads to }\{\} $$

@ t0

### Testing a consequence
$G$ follows from $M$ exactly if $M$ together with $\neg G$ is unsatisfiable. The premises are not negated, only the conclusion is.

$$! M\models G\iff M\cup\{\neg G\}\text{ leads to }\{\} $$

## Preparing the clauses
### Clever start
A clever start saves many steps.

### Negating a DNF
The negation of a DNF is immediately a CNF. Each bracket becomes one clause with all literals reversed.

$$! \neg\big((A\land\neg B)\lor C\big)\equiv(\neg A\lor B)\land\neg C $$

@ brackettoclause

### Negating an implication
The negation of $F\Rightarrow G$ gives $F$ and $\neg G$ as two separate conditions. If both are literals, you get two clauses with only one literal.

### Premises as clauses
Each implication becomes one clause: $\neg A\Rightarrow B$ becomes $\{A,B\}$.

## Proof tree
A resolution proof (Resolutionsbeweis) is drawn as a tree. The clauses stand at the top, the empty clause at the bottom. You do not need all resolvents, only those that lead to the goal.

@ proof

@ example

## Carrying out the proof
Use short clauses first, because their resolvents are short too.

#1. Write down what must be unsatisfiable: $\neg F$, or the premises with $\neg G$.
#2. Bring it into CNF and list the clauses.
#3. Begin with clauses that contain only one literal.
#4. Remove one atom in each step and note the parents.
#5. Stop at the empty clause.
#6. Write the conclusion about the original question.

For the consequence $B$ from $A$ and $A\Rightarrow B$, the clauses are $\{A\}$, $\{\neg A,B\}$ and $\{\neg B\}$. The first two give $\{B\}$, and with $\{\neg B\}$ this gives the empty clause.
''',
  '5.3': r'''
## Satisfying clauses by a choice
### One literal from each clause
A clause is satisfied as soon as one of its literals is true. So a valuation is found if you can choose one literal from each clause without a contradiction.

@ pick

### Consistent choice
Choosing $C$ and $\neg D$ is possible, because they are different atoms: $C=1$, $D=0$. Choosing $C$ in one clause and $\neg C$ in another one is impossible. One atom has only one value.

@ choice

### Smallest contradiction
The two clauses $\{C\}$ and $\{\neg C\}$ form the smallest unsatisfiable CNF. Use it as a test for general claims.

@ twolines

## Size of resolvents
A resolvent loses one literal from each parent. The rest is united.

$$! |R|\le(|K_1|-1)+(|K_2|-1) $$

Two clauses of length 3 can give a resolvent of length 4. So in general clauses can grow. For short clauses the formula shows that this does not happen.

@ grow

## Number of possible clauses
### Counting sets of literals
With $n$ atoms there are $2n$ literals. A clause is a set of literals. So the number of clauses with exactly $k$ literals is a binomial coefficient.

$$! \binom{2n}{k} $$

With 3 atoms there are 6 literals. This gives $1$ empty clause, $6$ clauses with one literal and $\binom{6}{2}=15$ with two, together 22.

@ sizes

### Why the algorithm stops
The levels $\operatorname{Res}^{0}\subseteq\operatorname{Res}^{1}\subseteq\ldots$ only grow. If there are only finitely many clauses, no new clause can appear after some step. Then the algorithm stops (terminiert).

### Polynomial and exponential
If all clauses have length at most $k$ for a fixed $k$, their number grows like $n^{k}$, so polynomially. Without a limit there are $2^{2n}=4^{n}$ sets of literals, so exponentially many.

@ explode

## Proving a claim about clauses
Decide whether the claim speaks about valuations or about sizes.

#1. For satisfiability, name one valuation and show that it makes the chosen literal in each clause true.
#2. Check whether two chosen literals contradict each other. Then look for a counterexample.
#3. For sizes, take two arbitrary clauses and count what is removed.
#4. For the end of the algorithm, count all possible clauses.
''',
  '5.4': r'''
## Correct calculus
### Correct and complete
A calculus (Kalkül) is a set of rules for making new clauses. Two properties make it useful.

| Property | Meaning |
| Correct (korrekt) | If $\{\}$ is derived, the formula is really unsatisfiable |
| Complete (vollständig) | If the formula is unsatisfiable, $\{\}$ can be derived |

### Condition for a correct rule
A new clause must follow from the old ones. Then it does not exclude any satisfying valuation.

$$! K_1\land K_2\models K $$

@ lost

### Weaker clauses
A clause with more literals is easier to satisfy. So a longer clause follows from a shorter one: $\{A\}\models\{A,B,C\}$. The other direction is wrong, because a removed literal could have been the true one.

@ longer

## Testing a new rule
Look for a valuation that satisfies the old clauses but not the new one.

#1. Set all literals of the new clause to 0.
#2. Insert these values into the old clauses.
#3. Try to satisfy all old clauses with the remaining atoms.
#4. If this works, the rule is wrong. The valuation is the counterexample.
#5. If it is impossible, the new clause follows and the rule is correct.
#6. Also show the damage: find a satisfiable set from which the wrong rule derives $\{\}$.

## Leaving out clauses
### Same satisfiability
Leaving out is another kind of change. Here the question is whether satisfiability stays the same.

$$! F\text{ satisfiable}\iff F'\text{ satisfiable} $$

One direction is always clear: with fewer clauses, a valuation remains valid. The other direction must be proved.

@ fewer

### Clause that is contained in another
If $K\subseteq L$, every valuation for $K$ also satisfies $L$. This relation is called subsumption (Subsumtion).

@ subset

### Literal with only one sign
A literal is pure (reines Literal) if its opposite occurs nowhere. Then it can be set to 1 without harming any other clause.

@ pure

### Clause that is always true
A clause with $A$ and $\neg A$ is satisfied by every valuation. It gives no information.

@ both

## Judging a statement
Say first whether something is added or left out.

#1. For an added clause, check whether it follows from the old ones.
#2. For a clause that is left out, start with a valuation of the smaller set.
#3. Change it, if necessary, so that it satisfies the missing clauses too.
#4. Check that the change does not harm the other clauses.
''',
  '6.1': r'''
## Tableau calculus
### Splitting a formula into a tree
The tableau calculus (Tableaukalkül) searches for a satisfying valuation. It splits a formula into smaller and smaller parts and draws them as a tree.

### Path
All formulas on a path (Pfad) from the root to a leaf must be true together. Different paths are different possibilities.

@ onepath

## Rules
### Two kinds of rules
There are two kinds of rules.

@ kinds

### Rule without branching
A conjunction demands both parts. Both are written below each other on the same path ($\alpha$-Regel).

@ below

### Rule with branching
A disjunction demands only one part. The path splits, and each part gets its own branch ($\beta$-Regel).

@ rules

### Other formulas
Bring them into one of the two forms first.

| Formula | Treated like | Kind |
| $F\Rightarrow G$ | $\neg F\lor G$ | branches |
| $\neg(F\land G)$ | $\neg F\lor\neg G$ | branches |
| $\neg(F\lor G)$ | $\neg F\land\neg G$ | one path |
| $\neg(F\Rightarrow G)$ | $F\land\neg G$ | one path |
| $\neg\neg F$ | $F$ | one path |

## Closed and open paths
### Contradiction on a path
A path is closed (geschlossen) if it contains an atom and its negation. Mark it with $\times$. A path is open (offen) if it is finished and has no such contradiction.

$$! F\text{ satisfiable}\iff\text{the finished tableau has an open path} $$

@ openclosed

### Reading a valuation
On an open path, an atom $A$ gets the value 1 and a negated atom $\neg A$ gives $A$ the value 0. An atom that does not occur can have any value.

@ example

## Working on a task from daily life
Translate first, then draw.

#1. Name the atoms and translate each condition.
#2. Write all conditions below each other at the root.
#3. Use the rules without branching first. This keeps the tree small.
#4. Use a branching rule on every open path below the formula.
#5. Close a path as soon as it contains a contradiction.
#6. Mark each formula that has been used.
#7. Read the valuations from the open paths. An atom that is 1 on all of them is certain.
''',
  '6.2': r'''
## Tableau as a proof
### All paths are closed
A tableau searches for a valuation that makes the root true. If all paths are closed, there is none. So the tableau proves that the root is unsatisfiable.

@ negate

### Proving a tautology
Begin with the negation (Widerlegung). If no valuation makes $\neg F$ true, then $F$ is always true.

$$! F\text{ is a tautology}\iff\text{the tableau for }\neg F\text{ is closed} $$

### Proving a consequence
Put all premises and the negated conclusion at the root.

$$! F_1,\ldots,F_n\models G\iff\text{the tableau for }F_1,\ldots,F_n,\neg G\text{ is closed} $$

@ root

## Reading the result
### Formula at the root
Look exactly at which formula stands at the root.

@ reading

| Root | Result | Conclusion |
| $F$ | all paths closed | $F$ is unsatisfiable |
| $F$ | an open path | $F$ is satisfiable |
| $\neg F$ | all paths closed | $F$ is a tautology |
| $\neg F$ | an open path | $F$ is no tautology |

### Common mistake
An open path for $F$ does not show that $F$ is a tautology. It shows only one valuation with the value 1. The finished open paths for $\neg F$ show where $F$ is false.

## Negating an implication
Most claims are implications. Their negation needs no branching.

$$! \neg(F\Rightarrow G)\equiv F\land\neg G $$

So $F$ and $\neg G$ stand below each other. Then split $F$ further.

@ proof

## Carrying out the proof
The example is the tautology $A\Rightarrow(A\lor B)$.

#1. Write the negation at the root: $\neg(A\Rightarrow(A\lor B))$.
#2. Use the rule for the negated implication: $A$ and $\neg(A\lor B)$.
#3. Split the rest: $\neg A$ and $\neg B$.
#4. Look for contradictions on every path. Here $A$ and $\neg A$ close the only path.
#5. If all paths are closed, write: the formula is a tautology.
#6. If a path stays open, read a counterexample from it and check it in the original formula.
''',
  '6.3': r'''
## Relation
### Pairs as arrows
A relation (Relation) $R$ on a set $M$ is a set of pairs $(x,y)$ with $x,y\in M$. Draw a pair as an arrow from $x$ to $y$.

@ arrows

### Three basic properties
Each property demands certain arrows.

| Property | Condition |
| Reflexive (reflexiv) | $(x,x)\in R$ for all $x\in M$ |
| Symmetric (symmetrisch) | $(x,y)\in R\Rightarrow(y,x)\in R$ |
| Transitive (transitiv) | $(x,y),(y,z)\in R\Rightarrow(x,z)\in R$ |

@ three

### Equivalence relation
A relation with all three properties is an equivalence relation (Äquivalenzrelation).

## Closing a path of two arrows
### Demanding a third arrow
After two arrows $x\to y\to z$, a property can demand a third arrow. Its direction matters.

@ closing

### Transitive and circular
Transitivity demands the arrow from the start to the end. Circularity (zirkulär) demands the arrow from the end back to the start.

@ third

### Points may be equal
In both conditions $x$, $y$ and $z$ do not have to be different. You may insert the same element twice. With reflexivity, a loop can serve as one of the two arrows. This is a very useful trick.

@ loop

## Correct use of a property
### Property as an implication
A property is an implication. You may use it only if all arrows on its left side are given.

@ leftside

### Checking a proof
Write down for each step which elements stand for $x$, $y$ and $z$. The two given arrows must meet in the middle: the end of the first is the beginning of the second.

@ fit

For example, $(a,b)$ and $(c,b)$ do not fit: the first one ends at $b$, but the second one begins at $c$.

### Counterexample for a wrong claim
$R=\{(1,1),(2,2),(1,2)\}$ on $\{1,2\}$ is reflexive and transitive, but not symmetric. If somebody "proves" something else, one step must be wrong.

@ small

## Proving "if and only if"
Prove both directions separately.

#1. First direction: assume that $R$ is an equivalence relation. Take the two arrows from the left side of the claim.
#2. Build the wanted arrow with transitivity and symmetry.
#3. Second direction: assume the other properties. Prove reflexivity, symmetry and transitivity one after the other.
#4. For symmetry, start with one arrow and add a loop as the second one.
#5. For transitivity, use the property to get an arrow, and turn it round with symmetry if necessary.
#6. Name the property and the inserted elements in each step.
''',
  '6.4': r'''
## Checking an equivalence relation
### Three properties to check
An equivalence relation (Äquivalenzrelation) is reflexive, symmetric and transitive. On an infinite set you cannot check all pairs. Use the condition that describes the relation.

### Reflexive on the whole set
Every element of the set needs a loop. If even one element has none, the relation fails. So always look at the given set, here for example all of $\mathbb{Z}$.

### Transitive with special numbers
Transitivity fails if a middle element connects two elements that do not belong together. Test numbers such as 0, 1 and $-1$ in the middle.

@ bridge

For "the distance is at most 1" on $\mathbb{Z}$: 1 is near 2, and 2 is near 3, but 1 is not near 3.

### Rule with equal values
If a relation says "$f(a)=f(b)$" for some function $f$, it is always an equivalence relation. The three properties come from the equality.

$$! a\,R\,b\iff f(a)=f(b) $$

For example, "the same last digit" is an equivalence relation on $\mathbb{N}$.

@ digit

## Equivalence classes
### Everything related to a
The class (Äquivalenzklasse) of $a$ contains everything that is related to $a$.

$$! [a]=\{b\mid a\,R\,b\} $$

@ islands

### Partition
The classes divide the whole set (Zerlegung). Every element lies in exactly one class. Two classes are equal or have no common element.

@ partition

### Size of the classes
Classes can be small or infinite. With equality each class has only one element. If all elements are related, there is only one class.

@ extremes

## Listing the classes
Start with one element and collect all its partners.

#1. Take a simple element, for example 0, and solve the condition for $b$.
#2. Write down its class as a set.
#3. Take an element that is not in a class so far and repeat this.
#4. Look for a pattern, so that you can describe all classes with a letter.
#5. Check that every element is included and no class appears twice.

## Judging a relation
Give a short reason for each answer.

#1. Write the condition in simple words.
#2. Check the three properties in general.
#3. If one fails, name concrete numbers and the missing pair.
#4. If all hold, list the classes.
''',
  '7.1': r'''
## Language of predicate logic
### Two kinds of expressions
Predicate logic (Prädikatenlogik) speaks about objects and their properties. Its formulas contain two different kinds of expressions.

### Term
A term (Term) names an object. There are three ways to build one:

- a variable (Variable) such as $x$,
- a constant (Konstante) such as $a$,
- a function symbol (Funktionssymbol) applied to terms, such as $f(x)$ or $f(f(a))$.

A term is neither true nor false.

@ chainterm

### Atomic formula
A predicate symbol (Prädikatsymbol) applied to terms gives a statement, for example $P(x)$ or $R(x,f(a))$. It is true or false.

@ levels

### Formula
Formulas are built from atomic formulas with connectives and the quantifiers $\forall$ and $\exists$.

## Parts of a formula
### From the outside to the inside
Look at the structure from the outside to the inside.

@ layers

### Partial formulas
All parts that are formulas themselves are partial formulas (Teilformeln). For $\exists x\,(P(x)\land Q(a))$ these are the whole formula, $P(x)\land Q(a)$, $P(x)$ and $Q(a)$. The terms $x$ and $a$ do not belong to them.

@ parts

### All terms
Also list the terms inside other terms. In $R(x,f(g(a)))$ the terms are $x$, $a$, $g(a)$ and $f(g(a))$.

@ terms

### Matrix
The matrix (Matrix) is what remains if all quantifiers with their variables are crossed out.

$$! \forall x\,(P(x)\lor\exists y\,Q(y))\quad\text{has the matrix}\quad P(x)\lor Q(y) $$

@ crossout

## Structure
A formula gets a truth value only in a structure (Struktur). A structure contains:

| Part | Example |
| Universe (Universum), not empty | $\{1,2,3\}$ |
| Object for each constant | $a$ is 2 |
| Function for each function symbol | $f(x)=4-x$ |
| Relation for each predicate symbol | $P(x)$: $x$ is odd |

A structure that makes the formula true is a model (Modell).

@ structure

## Finding a model and a countermodel
Choose the structure as small and simple as possible.

#1. List all symbols that need a meaning.
#2. Begin with a universe of one or two elements.
#3. For a formula with $\lor$, making one part true is enough.
#4. For a formula with $\land$, all parts must be true. To refute it, make one part false.
#5. Predicates that are always true or always false are allowed.
#6. Check the formula once more in the structure and write down the reason.
''',
  '7.2': r'''
## Quantifiers in a structure
### Running through the universe
A quantifier runs through all elements of the universe (Universum). Whether a formula is true depends on the universe and on the meaning of the predicates.

@ universe

### Universal quantifier
$\forall x\,F(x)$ (Allquantor) is true if $F$ holds for every element. One element without the property makes it false.

@ everydot

### Existential quantifier
$\exists x\,F(x)$ (Existenzquantor) is true if there is at least one suitable element. It is false only if all elements fail.

| Formula | To prove it | To refute it |
| $\forall x\,F(x)$ | every element | one element |
| $\exists x\,F(x)$ | one element | every element |

@ quantifiers

### “All” and “some” in a sentence
Two patterns appear in almost every sentence about a group. Let $C(x)$ mean “$x$ is a cat” and $M(x)$ “$x$ likes milk”.

| Sentence | Formula |
| All cats like milk. | $\forall x\,(C(x)\Rightarrow M(x))$ |
| Some cats like milk. | $\exists x\,(C(x)\land M(x))$ |
| No cat likes milk. | $\forall x\,(C(x)\Rightarrow\neg M(x))$ |
| Not all cats like milk. | $\exists x\,(C(x)\land\neg M(x))$ |

“All” goes with $\Rightarrow$, because only the cats are asked. $\forall x\,(C(x)\land M(x))$ would say that everything is a cat. “Some” goes with $\land$, because one element must have both properties.

@ allSome

## Two quantifiers
### Reading from left to right
Read from the left to the right.

@ readtable

### For all there is
$\forall x\,\exists y\,P(x,y)$: for each $x$ you may choose another $y$. Give a rule for the choice, for example $y=x+2$.

@ rule

### There is one for all
$\exists x\,\forall y\,P(x,y)$: one fixed $x$ must fit all $y$. Special elements are good candidates: the smallest or the largest number, 0, the empty set, the whole set.

@ arrows

### Order of the arguments
$P(x,y)$ and $P(y,x)$ are different. In a drawing, $P(x,y)$ is an arrow from $x$ to $y$. So $\exists x\,\forall y\,\neg P(y,x)$ says: there is an $x$ at which no arrow ends, not even its own.

@ direction

## Limits of a universe
The same rule can be true in one universe and false in another. In $\{0,1,2,\ldots\}$ there is always a larger number, in $\{0,1,2\}$ there is not. Always test the smallest and the largest element.

@ limits

## Checking a structure
Check each part of the formula separately.

#1. Say each part in words with the given meaning of $P$.
#2. For $\forall x\,\exists y$, take an arbitrary $x$ and name a suitable $y$ in the universe.
#3. If this fails for one $x$, name it. The formula is then false.
#4. For $\exists x\,\forall y$, try special elements and give the reason for all $y$.
#5. If no element fits, say for each $x$ which $y$ is the obstacle.
#6. With $\land$, both parts must be true in the same structure.
''',
  '7.3': r'''
## Order of quantifiers
### Equal quantifiers may be exchanged
Two equal quantifiers may be exchanged, two different ones may not.

$$! \forall x\,\forall y\,F\equiv\forall y\,\forall x\,F,\qquad\exists x\,\exists y\,F\equiv\exists y\,\exists x\,F $$

### Dependent choice
In $\forall x\,\exists y$ the choice of $y$ may depend on $x$. In $\exists y\,\forall x$ the same $y$ must fit all $x$. So the second statement is stronger.

$$! \exists y\,\forall x\,P(x,y)\models\forall x\,\exists y\,P(x,y) $$

@ t0

### Exchanged roles
$\forall x\,\exists y\,P(x,y)$ says: every $x$ has an outgoing arrow. If the quantified variables change their roles, the statement can speak about incoming arrows instead. These are different conditions.

@ incoming

## Quantifiers and connectives
### Allowed distributions
Some quantifiers can be distributed over a connective.

$$! \forall x\,(F\land G)\equiv\forall x\,F\land\forall x\,G $$

$$! \exists x\,(F\lor G)\equiv\exists x\,F\lor\exists x\,G $$

@ pairs

### Only one direction
For $\exists$ with $\land$, only one direction holds. From $\exists x\,(F\land G)$ follows $\exists x\,F\land\exists x\,G$. The way back fails, because there can be two different elements: one with $F$ and another one with $G$.

For $\forall$ with $\lor$ something similar happens. Each element may fulfil another part.

@ split

## Showing that formulas are not equivalent
One structure in which the values differ is enough (Gegenbeispiel).

#1. Take a universe with two elements, for example $\{1,2\}$.
#2. Decide which formula should be true and which false.
#3. Choose the predicates as sets of elements or of pairs. For two variables, draw arrows.
#4. Calculate the value of the first formula: go through all elements.
#5. Calculate the value of the second formula in the same structure.
#6. Write down the structure and both values.

For $\exists x\,F(x)\land\exists x\,G(x)$ and $\exists x\,(F(x)\land G(x))$ let $F$ hold only for 1 and $G$ only for 2. The first formula is true, the second one is false.
''',
  '7.4': r'''
## Size of the universe
### Number of elements in a model
A formula can restrict how many elements a model has. Whether this is possible depends on the permitted signs.

@ signs

### Closed formula
A formula without free variables is called closed (geschlossen). It is simply true or false in a structure.

## With equality
### Meaning of the equality sign
In logic with identity (Identität) the sign $=$ always means "the same object".

### At least n elements
Ask for $n$ elements and say that they are different in pairs (paarweise verschieden).

$$! \exists x\,\exists y\,\neg(x=y)\qquad\text{at least 2 elements} $$

For $n$ elements there are $\binom{n}{2}$ inequalities.

@ differ

### At most n elements
Say that all elements are among $n$ chosen ones. The chosen ones may be equal.

$$! \exists x\,\forall z\,(z=x)\qquad\text{at most 1 element} $$

@ chosen

### Exactly n elements
Join both formulas with $\land$.

@ between

## Without equality
### Telling objects apart by properties
Without $=$ you cannot say directly that two objects are different. But you can use properties: if $P(x)$ is true and $P(y)$ is false, $x$ and $y$ cannot be the same object.

@ property

### Patterns of properties
With $k$ predicates there are $2^{k}$ different patterns of "yes" and "no". Each pattern demands its own element.

@ patterns

For two elements one predicate is enough: $\exists x\,P(x)\land\exists y\,\neg P(y)$.

### No upper limit
Without equality, "at most $n$" cannot be expressed. You can always add a copy of an element with exactly the same properties. No formula without $=$ notices the difference.

@ copies

## Finding a formula
Decide first whether a lower or an upper limit is wanted.

#1. Check whether $=$ is allowed.
#2. For a lower limit with $=$, demand $n$ elements and write all inequalities.
#3. For a lower limit without $=$, use enough predicates and one $\exists$-formula for each pattern.
#4. For an upper limit, use $\forall z$ with a disjunction of equations.
#5. Show that a smaller or larger universe makes the formula false.
#6. Give one model, so that the formula is satisfiable.
''',
  '8.1': r'''
## Transformation rules
### Old and new rules
In predicate logic all rules of propositional logic still hold. New rules move quantifiers.

### Negation and quantifier
A negation that passes a quantifier exchanges it.

$$! \neg\forall x\,F\equiv\exists x\,\neg F,\qquad\neg\exists x\,F\equiv\forall x\,\neg F $$

@ pass

### Quantifiers of the same kind
Neighbouring quantifiers of the same kind may be exchanged. $\forall$ and $\exists$ may not.

$$! \forall x\,\forall y\,F\equiv\forall y\,\forall x\,F $$

@ cells

### Joining quantifiers
Two equal quantifiers can be joined only with the suitable connective.

$$! \forall x\,F\land\forall x\,G\equiv\forall x\,(F\land G) $$

$$! \exists x\,F\lor\exists x\,G\equiv\exists x\,(F\lor G) $$

@ join

### Moving a quantifier outwards
If $x$ does not occur freely in $G$, the bracket can be extended. This holds for $\forall$ and $\exists$, and for $\land$ and $\lor$.

$$! (\forall x\,F)\land G\equiv\forall x\,(F\land G) $$

$$! (\exists x\,F)\lor G\equiv\exists x\,(F\lor G) $$

## Renaming
The name of a bound variable has no meaning (gebundene Umbenennung). A new name must not occur in the formula yet.

$$! \forall x\,F(x)\equiv\forall y\,F(y) $$

@ rename

## Proof with rules
The target shows where you have to go.

#1. Compare both formulas: which quantifiers stand in front, in which order, and what is the matrix?
#2. Move negations inwards. Exchange the quantifiers and use De Morgan.
#3. Join two quantifiers of the same kind if the connective allows it.
#4. Move the other quantifiers outwards. Check the condition about free variables.
#5. Bring the quantifiers into the wanted order. Exchange only equal ones.
#6. Transform the matrix with the distributive law.
#7. Name the rule in every line.

For example, $\neg\exists x\,(P(x)\land Q(x))\equiv\forall x\,\neg(P(x)\land Q(x))\equiv\forall x\,(\neg P(x)\lor\neg Q(x))$.
''',
  '8.2': r'''
## Goal of the normal form
### Three intermediate forms
For the resolution calculus a formula should have only $\forall$ at the front and a matrix in CNF (Skolemform, Klauselform). Three intermediate forms lead there.

@ way

### Cleaned formula
A formula is cleaned (bereinigt) if every quantifier has its own variable, and no variable is both free and bound. Rename variables to reach this.

@ ownname

### Prenex form
In the prenex form (Pränexform) all quantifiers stand at the front.

$$ \forall x\,P(x)\lor\exists y\,Q(y)\equiv\forall x\,\exists y\,(P(x)\lor Q(y)) $$

@ front

### Free variables
A free variable is first bound by an $\exists$ at the very front. This keeps satisfiability.

## Skolem form
### Name for the chosen object
The Skolem form (Skolemform) removes every $\exists$. The chosen object gets a name.

@ dependent

### Skolem constant
If no $\forall$ stands before $\exists y$, replace $y$ by a new constant.

$$! \exists y\,P(y)\ \to\ P(a) $$

@ name

### Skolem function
If $\forall x$ stands before $\exists y$, the choice of $y$ may depend on $x$. Replace $y$ by $f(x)$ with a new function symbol. With several $\forall$ before it, all their variables become arguments.

$$! \forall x\,\exists y\,R(x,y)\ \to\ \forall x\,R(x,f(x)) $$

@ skolem

### What is kept
The Skolem form is usually not equivalent to the original formula. But it is satisfiable exactly if the original one is (erfüllbarkeitsäquivalent). This is enough for resolution.

## Carrying out the transformation
### Order of the steps
Keep this order. Otherwise you get unnecessary functions or mistakes.

#1. Remove $\Rightarrow$ and $\Leftrightarrow$.
#2. Move negations inwards. Exchange the quantifiers.
#3. Rename bound variables that occur twice.
#4. Bind free variables with $\exists$ at the front.
#5. Move the quantifiers to the front. If you can choose, take $\exists$ first.
#6. Replace the variables of $\exists$ from the left to the right by new constants or functions.
#7. Bring the matrix into CNF.

@ steps

### Implication with a quantifier on the left
In $\forall x\,F\Rightarrow G$ the quantifier belongs only to the left side. Because $\forall x\,F$ is negated, it becomes $\exists x\,\neg F$ at the front.
''',
  '8.3': r'''
## Valid and satisfiable
A formula is valid (allgemeingültig) if it is true in every structure. It is satisfiable (erfüllbar) if it is true in at least one structure.

To refute "valid", one structure is enough. To prove "satisfiable", one structure is enough too.

@ groups

## Formula without negation
### Always satisfiable
Some formulas contain only $\land,\lor,\forall,\exists$ and atomic formulas. They have no $\neg$ and no $\Rightarrow$. Such a formula is called positive (positive Formel).

### Structure with only false atoms
Interpret every predicate symbol as always false. Then nothing in a positive formula can produce a "true".

| Part | Value if the parts are false |
| $F\land G$ | false |
| $F\lor G$ | false |
| $\forall x\,F$ | false, because the universe is not empty |
| $\exists x\,F$ | false |

@ constant

### Structure with only true atoms
Interpret every predicate symbol as always true. In the same way every part becomes true.

@ allone

### Role of the negation
With $\neg$ or $\Rightarrow$ this argument fails. $P(x)\Rightarrow P(x)$ is true even if $P$ is always false.

## Structural induction over formulas
The two tables are the steps of an induction (strukturelle Induktion).

@ steps

#1. Choose one structure: the universe and the meaning of all symbols.
#2. State the claim: every formula of this kind has the value 0, or 1, in this structure, for every assignment of the variables.
#3. Base case: atomic formulas.
#4. Step for $\land$ and $\lor$: use the claim for both parts.
#5. Step for $\forall$ and $\exists$: use the claim for all elements of the universe.
#6. Write the conclusion about "valid" or "satisfiable".

## Additional symbols
If other signs are allowed, look at the place where they appear. Function symbols and constants appear only inside terms. They change which object is meant, but not the kind of statement. So ask whether the base case still works. Equality is different: $x=x$ is true in every structure.
''',
  '8.4': r'''
## Free and bound variables
A variable is bound (gebunden) if it belongs to a quantifier. Otherwise it is free (frei). The scope (Wirkungsbereich) of a quantifier is the formula directly behind it.

@ scope

In $\forall x\,P(x)\land Q(x)$ the last $x$ is free. The quantifier belongs only to $P(x)$.

## Moving a quantifier
### Variable that is not free
If $x$ is not free in $H$, the quantifier has no effect on $H$. So $H$ may be taken into the bracket or out of it.

$$! (\forall x\,F)\lor H\equiv\forall x\,(F\lor H) $$

$$! (\exists x\,F)\land H\equiv\exists x\,(F\land H) $$

The same holds with $\land$ and $\lor$ exchanged.

@ reach

### Why the condition is necessary
If $x$ were free in $H$, the quantifier would catch it. Then the formula would have another meaning. In this case rename the bound variable first.

@ caught

## Quantifier on the left of an implication
### Change of the quantifier
The left side of an implication is negated in the form $\neg F\lor G$. So a quantifier on the left changes when it moves to the front.

$$! \neg(\forall x\,F)\equiv\exists x\,\neg F,\qquad\neg(\exists x\,F)\equiv\forall x\,\neg F $$

On the right side of an implication nothing changes:

$$! H\Rightarrow\forall x\,F\equiv\forall x\,(H\Rightarrow F) $$

@ sides

### Meaning in words
"If somebody calls, the dog barks" and "for each person: if this person calls, the dog barks" say the same. The first sentence has "somebody" on the left. The second one has "each" at the front.

## Proof with the rules
Only $\neg$, $\lor$ and the movement of quantifiers are needed.

#1. Replace $\Rightarrow$ by $\neg$ and $\lor$.
#2. Check that $x$ is not free in the part without a quantifier.
#3. Move the quantifier to the part that really contains $x$.
#4. If a negation stands inside, move it to the outside. The quantifier changes.
#5. Write the result as an implication again.
#6. Name the rule in every line, also the condition about free variables.
''',
  '9.1': r'''
## Clauses in predicate logic
### Leaving out the quantifiers
Bring the formula into the normal form from 8.2. The quantifiers $\forall$ are then left out, because every variable in a clause means "for all" (Klauselform).

### Separate variables
Each clause has its own variables. Rename them so that two clauses have no common variable.

@ rename

## Unification
### Making terms equal
Two literals fit together if their terms can be made equal.

@ match

### Substitution
A substitution (Substitution) replaces variables by terms, for example $[x/a]$. It must be applied to the whole clause.

$$! P(x,b)[x/f(y)]=P(f(y),b) $$

@ replace

### Unifier
A unifier (Unifikator) is a substitution that makes two expressions equal. The most general one (allgemeinster Unifikator) replaces only as much as necessary.

@ unify

### When it fails
- Two different constants or function symbols cannot become equal: $a$ and $b$, or $f(x)$ and $g(y)$.
- A variable cannot be replaced by a term that contains it: $x$ and $f(x)$ (Vorkommenstest).

@ fit

## Resolution step in predicate logic
### Steps of the resolution
Take a literal in one clause and its negation in the other one. Unify the atoms, apply the substitution everywhere, and unite the rest.

$$! \{\neg P(x),Q(x)\},\ \{P(a)\}\ \to\ \{Q(a)\} $$

@ step

### Using a clause several times
A clause with variables stands for infinitely many cases. So you can use it again with another substitution. Give its variables new names each time.

@ copies

## Result
If the empty clause appears, the formula is unsatisfiable. If no new clause can be made, it is satisfiable. In predicate logic it can also happen that the calculus never stops.

@ threeends

## Carrying out the calculus
Write the substitution next to every step.

#1. Bring the formula into the normal form. Bind free variables with $\exists$ first.
#2. List the clauses with different variables.
#3. Look for an atom and its negation with the same predicate symbol.
#4. Compare the arguments from the left to the right and build the unifier.
#5. Apply it to both complete clauses and form the resolvent.
#6. Continue until the empty clause appears or nothing new is possible.
''',
  '9.2': r'''
## Proving a valid formula
A formula is valid (allgemeingültig) if it is true in every structure. You cannot check infinitely many structures. So show with resolution that the negation has no model.

$$! F\text{ is valid}\iff\neg F\text{ is unsatisfiable} $$

@ way

## Quantifiers inside a bracket
### Which part a quantifier belongs to
Pay attention to which part a quantifier belongs to. In $\exists x\,(\exists y\,Q(y)\Rightarrow Q(x))$ the inner quantifier belongs only to the left side of the implication.

### Negating from the outside to the inside
The negation exchanges the outer quantifier, then it meets the implication.

$$! \neg\exists x\,(G\Rightarrow H)\equiv\forall x\,(G\land\neg H) $$

$G$ is not negated here. So an $\exists$ inside $G$ remains an $\exists$.

@ layerbylayer

### Position of the quantifiers
If $\exists y$ does not depend on $x$, move it to the front of $\forall x$. Then a constant is enough. Otherwise you get a function $f(x)$. Both ways are correct, but the constant is simpler.

@ choice

## Meaning of a surprising formula
### Valid although it sounds wrong
Some valid formulas sound wrong in daily life. Look at the cases.

### Two cases
Take a formula "there is an $x$ such that, if $G$, then $H(x)$". If $G$ is false, every $x$ fits, because an implication with a false left side is true. If $G$ is true, it often gives the suitable element itself. So the element depends on the structure, and nobody causes anything.

@ bothfine

### Nonempty universe
The universe always contains at least one element. Without this rule even $\exists x\,(P(x)\lor\neg P(x))$ would not be valid.

## Carrying out the proof
The example is the valid formula $\forall x\,P(x)\Rightarrow P(a)$.

#1. Write the negation: $\forall x\,P(x)\land\neg P(a)$.
#2. Bring it into the normal form and list the clauses: $\{P(x)\}$ and $\{\neg P(a)\}$.
#3. Unify: $[x/a]$.
#4. Form the resolvent. Here it is the empty clause.
#5. Conclude: $\neg F$ is unsatisfiable, so $F$ is valid.

@ proof
''',
  '9.3': r'''
## Rules about oneself
### Rule about the person itself
Some contradictions appear when a rule is applied to the person or thing that it speaks about (Selbstbezug). A well-known example is a village barber who shaves exactly those who do not shave themselves. Does this barber shave themselves?

@ self

### Same object in both places
In $\forall y\,R(x,y)$ the variable $y$ runs through all objects, also through $x$ itself. So $R(x,x)$ is included. In daily life this case is often forgotten.

@ itself

## Translating sentences
### Order of the arguments
Choose predicates with a clear order of the arguments.

### Predicates
For the barber let $B(x)$ mean "$x$ is a barber" and $S(x,y)$ "$x$ shaves $y$".

| Sentence | Formula |
| $y$ shaves themselves | $S(y,y)$ |
| $y$ does not shave themselves | $\neg S(y,y)$ |
| There is a barber | $\exists x\,B(x)$ |

### Statements about a whole group
"Each barber shaves all who …" needs two universal quantifiers: one for the barber, one for the others.

$$! \forall x\,\big(B(x)\Rightarrow\forall y\,(\text{condition on }y\Rightarrow S(x,y))\big) $$

"No barber shaves a person who …" is also a universal statement:

$$! \forall x\,\forall y\,\big(B(x)\land\text{condition on }y\Rightarrow\neg S(x,y)\big) $$

## Clauses from the sentences
Each implication becomes one clause. The conditions on the left are negated. A condition that is already negated becomes positive.

$$! (F\land\neg G\Rightarrow H)\equiv\neg F\lor G\lor H $$

"There is" gives a Skolem constant, for example $B(a)$.

@ turned

## Finding the contradiction
Insert the constant into both places.

@ both

#1. Translate the rules and the claim that such an object exists.
#2. Bring everything into clauses and rename the variables.
#3. Think about which statement about $a$ and $a$ should appear.
#4. Unify both variables of a clause with $a$. Two literals of the same clause can become equal and are then written only once.
#5. Derive $S(a,a)$ from one rule and $\neg S(a,a)$ from the other.
#6. Form the empty clause and write the conclusion: such an object does not exist.
''',
  '9.4': r'''
## Identity
### Two names for one object
In logic with identity (Identität) $s=t$ means that both terms name the same object. Two different constants may name the same object.

@ names

### Rules for equality
Equality is reflexive, symmetric and transitive. Equal objects can also be exchanged in every formula.

$$! s=t\ \text{and}\ P(s)\quad\text{give}\quad P(t) $$

@ exchange

## Resolution with identity
### Two additional rules
Two additional rules are used.

### Replacing equal terms
If a clause contains $s=t$, then in another clause $s$ may be replaced by $t$ (Paramodulation). The rest of both clauses is united.

@ replace

### Removing an impossible literal
A literal $\neg(t=t)$ is always false. It can be removed from a clause. The clause $\{\neg(a=a)\}$ becomes the empty clause.

## Translating sentences with names
### Table of the sentences
Names of persons become constants.

| Sentence | Formula |
| Everybody likes Mia | $\forall x\,L(x,m)$ |
| Mia likes nobody but Noah | $\forall x\,(L(m,x)\Rightarrow x=n)$ |
| Mia is not Noah | $\neg(m=n)$ |

### Nobody but
"Nobody but $n$" says: whoever is meant is $n$. It is an implication with an equation on the right. It does not say that $n$ is really meant.

@ onlyone

### Everybody includes the person
"Everybody" runs through the whole universe. So also the person with the name $m$ is included. This special case often connects two sentences.

@ everybody

## Herbrand universe
### All terms without variables
The Herbrand universe (Herbrand-Universum) contains all terms without variables that can be built from the constants and function symbols of the formula.

@ herbrand

### Without a constant
If the formula contains no constant, take a new one, for example $a$. The set must not be empty.

### With and without functions
Without function symbols the Herbrand universe contains only the constants. With one function symbol it is infinite: $a,f(a),f(f(a)),\ldots$

@ grows

## Solving the task
Prove the conclusion by a contradiction.

#1. Name the universe, the constants and the predicates.
#2. Translate the premises and negate the conclusion.
#3. Write the clauses: an implication $L(m,x)\Rightarrow x=n$ becomes $\{\neg L(m,x),x=n\}$.
#4. Choose a substitution that uses the special case "everybody, also this person".
#5. Resolve until only an equation is left. Compare it with the negated conclusion.
#6. For the Herbrand universe, list the constants and look for function symbols.
''',
  '10.1': r'''
## Formula with rules for functions
### Infinitely many terms
A formula with a function symbol can speak about infinitely many terms: $a,f(a),f(f(a)),\ldots$ So the resolution calculus may produce new clauses again and again.

### Normal form
If the formula contains only $\forall$, join the quantifiers and read off the clauses. Rename the variables of each clause.

$$ \forall x\,F(x)\land\forall x\,G(x)\equiv\forall x\,\forall y\,(F(x)\land G(y)) $$

## Resolution without an end
### New clauses again and again
From the rule $\{\neg P(x),P(f(x))\}$ and a copy of itself you get $\{\neg P(x),P(f(f(x)))\}$, then a clause with three $f$, and so on. Each resolvent is new, but none is empty.

@ endless

### Pattern of the clauses
Do not list infinitely many clauses. Describe their form and prove that every step gives a clause of the same form. If the empty clause does not have this form, it can never appear.

### What the calculus tells you
| Observation | Conclusion |
| Empty clause found | unsatisfiable |
| No new clause possible | satisfiable |
| It goes on and on | not known at first |

An algorithm that always stops does not exist for predicate logic (Unentscheidbarkeit). But a proof about all resolvents, or a model, can still give the answer.

## Finding a model directly
### One structure is enough
To prove that a formula is satisfiable, one structure is enough.

@ onemodel

### Simple candidates
Often a universe with one element works. Then $f(x)=x$ is the only possible function. Test the two choices: all predicates true, or all predicates false.

@ one

### Clauses without a positive literal
If each clause contains a positive literal, the structure with all predicates true is a model. If each clause contains a negative literal, the structure with all predicates false is one.

@ trueorfalse

## Deciding on satisfiability
Use the calculus and the search for a model side by side.

#1. Bring the formula into the normal form and list the clauses.
#2. Form the first resolvents. Look for the empty clause.
#3. If the clauses only grow, describe their pattern.
#4. Give a structure with a small universe.
#5. Check every clause in this structure.
#6. Conclude: the formula is satisfiable, so the empty clause will never appear.
''',
  '10.2': r'''
## Modal logic
### Worlds and arrows
Modal logic (Modallogik) speaks about several situations, called worlds (Welten). From a world you can reach certain other worlds.

@ worlds

### Frame and structure
A frame (Rahmen) $(W,R)$ consists of the set of worlds $W$ and the accessibility relation (Erreichbarkeitsrelation) $R$. A structure additionally says which atoms are true in which world.

@ addatoms

### Two new operators
Both speak about the worlds that can be reached from the present world.

| Operator | True in $s$ if $F$ holds in |
| $\Box F$ (Box, notwendig) | all worlds reachable from $s$ |
| $\diamond F$ (Diamond, möglich) | at least one world reachable from $s$ |

@ operators

$$! \neg\Box F\equiv\Diamond\neg F,\qquad\neg\Diamond F\equiv\Box\neg F $$

## Time as a frame
### Always and at some time
Let the worlds be points in time, and let every later point be reachable. Then $\Box$ means "always in the future" and $\diamond$ means "at some time in the future". The present does not belong to the future.

@ time

### Translating sentences
The words "always", "never" and "at some time" show the operator.

| Sentence | Formula |
| It will always rain | $\Box R$ |
| It will rain at some time | $\diamond R$ |
| It will never rain | $\Box\neg R$ |
| It will not always rain | $\neg\Box R$ |

### Position of the negation
"Not always" and "always not" are different. $\neg\Box R$ allows some days with rain. $\Box\neg R$ allows none.

@ negation

### Rules about all times
"Whenever $F$, then $G$" is a rule for every point in time: $\Box(F\Rightarrow G)$. If the present should be included, add $F\Rightarrow G$ with $\land$.

@ alltimes

## Satisfiable and valid in a frame
A formula is satisfiable in a frame if some structure on this frame has a world in which it is true. It is valid in the frame if it is true in all worlds of all structures on it.

## Working on such a task
Translate first and calculate afterwards.

#1. Name the worlds, the relation and the atoms.
#2. Find the operator for each sentence. Check the position of $\neg$.
#3. Join all formulas with $\land$.
#4. To show satisfiability, choose truth values for the present and for the later worlds. One small change is often enough.
#5. Check every part in this structure.
#6. To show "not valid", give one structure in which one part is false.
''',
  '10.3': r'''
## Truth in a world
### One value for each world
In modal logic a formula has a truth value in each world (Welt) separately. So one formula has a whole row of values.

@ perworld

### Reachable worlds
First write down which worlds can be reached. For the relation $<$ on $\{1,2,3,4\}$ these are:

| World | Reachable |
| 1 | 2, 3, 4 |
| 2 | 3, 4 |
| 3 | 4 |
| 4 | none |

The world itself is reachable only if it has a loop.

### Last world
A world without successors (Endwelt) is special. There is no counterexample for $\Box F$ and no example for $\diamond F$.

$$! \text{no successor:}\quad\Box F\text{ is true},\quad\Diamond F\text{ is false} $$

@ last

## Nested operators
### Working from the inside
In $\diamond\Box F$ the inner operator is evaluated in the worlds that the outer one reaches. Work from the inside to the outside.

@ insideout

### Possible and necessary
$\diamond\Box F$ says: I can reach a world from which $F$ always holds. $\Box\diamond F$ says: from each world that I reach, $F$ can be reached again.

@ inner

### Table of truth values
Write one column for each world and one row for each partial formula. The inner formulas come first. For $A$ true only in the worlds 1 and 3:

| Formula | 1 | 2 | 3 | 4 |
| $A$ | 1 | 0 | 1 | 0 |
| $\diamond A$ | 1 | 1 | 0 | 0 |
| $\Box\diamond A$ | 0 | 0 | 0 | 1 |

In world 1, $\diamond A$ is true because of world 3. $\Box\diamond A$ is false there, because $\diamond A$ fails in world 4.

@ table

## Connectives inside an operator
Evaluate $\Box(F\Rightarrow G)$ in two steps. First calculate $F\Rightarrow G$ in every world. Then check whether it is 1 in all reachable worlds.

## Evaluating a formula
The table makes even long formulas simple.

#1. List the reachable worlds for each world.
#2. Fill in the rows of the atoms.
#3. Fill in the inner partial formulas world by world.
#4. For $\diamond$, look for a 1 among the reachable worlds. For $\Box$, look for a 0.
#5. Be careful with the last world.
#6. Read the value in the wanted world and name the world that decides.
''',
  '10.4': r'''
## Tautology in modal logic
### True in every world
A formula of modal logic is a tautology (allgemeingültig) if it is true in every world of every structure. No condition is made about the arrows.

$$! \text{all frames, all truth values, all worlds} $$

### Refuting a formula
One structure and one world with the value 0 are enough (Gegenbeispiel). It should be as small as possible: one, two or three worlds.

### Proving a formula
Take an arbitrary world in an arbitrary structure. Assume the left side of the implication and show the right side.

## What an arrow allows
### Nothing known about the arrows
Without a special condition, nothing is known about the arrows.

@ kinds

### World without a loop
A world does not have to reach itself. So $\Box F$ says nothing about the present world. $\Box F$ and $\diamond F$ look only at the successors.

@ noloop

### World without successors
If there is no successor, $\Box F$ is true and $\diamond F$ is false. This is the smallest counterexample for many formulas, for example for $\Box F\Rightarrow\diamond F$.

@ alone

### Two steps
After two steps you may be in a world that cannot be reached in one step. Only in a transitive frame is there always a direct arrow.

@ shortcut

## Conditions for frames
Some formulas become valid if only certain frames are allowed.

| Property | Demands |
| Reflexive (reflexiv) | each world reaches itself |
| Symmetric (symmetrisch) | every arrow has an arrow back |
| Transitive (transitiv) | two steps have a direct arrow |

## Rules that always hold
An operator looks at the same successors on both sides. So pure logic inside the box is allowed. If $F\land G$ holds in all successors, then each part holds in all of them. And from $\Box F$ and $\diamond G$ follows $\diamond(F\land G)$: the successor for $G$ also fulfils $F$.

@ both

## Deciding on a formula
First look for a small counterexample.

#1. Write the formula as $F\Rightarrow G$. A counterexample makes $F$ true and $G$ false.
#2. Try one world without an arrow, then two worlds, then a path with three worlds.
#3. Write down which atoms are true in each world, and check both sides.
#4. If every attempt fails, start a proof: let $s$ be an arbitrary world with $F$.
#5. Translate $\Box$ and $\diamond$ into "all successors" and "some successor".
#6. Take an arbitrary successor $t$ and show what is needed there.
''',
  '11.1': r'''
## Modal rank
### Largest number of nested operators
The modal rank (Modalrang, Modaltiefe) says how deeply $\Box$ and $\diamond$ are nested. It is the largest number of modal operators inside each other. It is not the total number of operators.

@ nested

### Definition
The rank is calculated along the structure of the formula (rekursive Definition).

| Formula | Modal rank |
| Atom | 0 |
| $\neg F$ | rank of $F$ |
| $F\land G$, $F\lor G$, $F\Rightarrow G$ | larger rank of $F$ and $G$ |
| $\Box F$, $\diamond F$ | rank of $F$ plus 1 |

$$! \operatorname{r}(\Box F)=\operatorname{r}(F)+1,\qquad\operatorname{r}(F\land G)=\max(\operatorname{r}(F),\operatorname{r}(G)) $$

### Meaning
The rank says how many steps from the present world can be important. A formula of rank 2 never looks further than two arrows. So atoms in worlds that are further away have no influence.

@ steps

## Nested or beside each other
### Same level or inside
Operators beside each other are not added. In $\Box A\land\diamond B$ both operators stand on the same level, so the rank is 1. In $\Box\diamond B$ they are nested, so the rank is 2.

@ rank

### Scope of an operator
An operator belongs only to the formula directly behind it. In $\Box A\lor B$ the atom $B$ is not inside the box. With brackets, $\Box(A\lor B)$, it is.

@ boxreach

### Negation in between
A negation between two operators does not interrupt the nesting. $\Box\neg\diamond A$ has rank 2.

## Calculating the rank
Work like in a tree from the leaves to the root.

#1. Mark which part belongs to each $\Box$ and each $\diamond$.
#2. Write a 0 below every atom.
#3. At $\neg$, keep the number.
#4. At a connective with two parts, take the larger number.
#5. At $\Box$ and $\diamond$, add 1.
#6. The number at the outermost sign is the modal rank.

For $\diamond(A\land\Box\neg\diamond B)$: $\diamond B$ has 1, $\neg\diamond B$ has 1, $\Box\neg\diamond B$ has 2, the conjunction has 2, and the whole formula has 3.

@ tree
''',
  '11.2': r'''
## Tableau for modal logic
### Formula and world
The tableau calculus (Tableaukalkül) also works for modal logic. In addition, each formula must say in which world it holds.

### Entries with a world
Write $s:F$ for "$F$ holds in world $s$". Write $sRt$ for "from $s$ you reach $t$". The first entry is the given formula in the world $s$.

@ twoentries

### Old rules
The rules for $\land,\lor,\neg$ and $\Rightarrow$ stay the same. They keep the world.

## New rules
### Two different treatments
The two operators are treated differently.

@ rules

### Diamond rule
$s:\diamond F$ demands a successor. Create a new world $t$ with $sRt$ and $t:F$. Each $\diamond$ gets its own new world.

@ diamond

### Box rule
$s:\Box F$ speaks about all successors. For every $sRt$ on the path write $t:F$. The box creates no world. Keep it and use it again for each new successor.

@ box

### Negated operators
Move the negation inwards first.

$$! \neg\Box F\equiv\Diamond\neg F,\qquad\neg\Diamond F\equiv\Box\neg F $$

@ swap

## Closing a path
### Contradiction in the same world
A path is closed if it contains an atom and its negation in the same world. $s:A$ and $t:\neg A$ are no contradiction, because the worlds are different.

@ close

$$! F\text{ satisfiable}\iff\text{the finished tableau has an open path} $$

### Reading a structure
An open path gives a structure directly: all worlds, all arrows, and the atoms that are true in each world.

### Box without a successor
If a world has no successor, $\Box F$ demands nothing there. So no new entry is written.

@ nothingtodo

## Carrying out the calculus
A good order avoids double work.

#1. Write $s:F$ at the root.
#2. Use the rules without branching in the present world.
#3. For each $\diamond$, create a new world.
#4. Apply all boxes of $s$ to every new world.
#5. Work on the formulas in the new worlds in the same way. New diamonds create further worlds.
#6. Branch at $\lor$ and close paths with a contradiction in one world.
#7. If a path stays open, give the structure and check the formula in it.

For $\diamond A\land\Box\neg A$ we get $sRt$, $t:A$ and $t:\neg A$. The only path is closed, so the formula is unsatisfiable.

@ contradiction
''',
  '11.3': r'''
## Tautology with the modal tableau
### Starting with the negation
To show that a formula is a tautology, begin with its negation in an arbitrary world $s$. If all paths are closed, no structure can refute the formula (Widerlegung).

$$! F\text{ is a tautology}\iff\text{the tableau for }s:\neg F\text{ is closed} $$

@ plan

### Negated implication
The negation of an implication gives two entries without branching: $s:F$ and $s:\neg G$. For nested implications repeat this.

$$! \neg(F\Rightarrow(G\Rightarrow H))\equiv F\land G\land\neg H $$

### Negated box as the start
A conclusion $\Box H$ becomes $\neg\Box H\equiv\diamond\neg H$. This creates the world $t$ in which the contradiction is searched. The boxes of the premises are then applied to $t$.

@ flow

## Replacing the biconditional
### Formula without the biconditional
$\Leftrightarrow$ has no simple rule. Replace it before you begin.

$$! F\Leftrightarrow G\equiv(F\land G)\lor(\neg F\land\neg G) $$

$$! \neg(F\Leftrightarrow G)\equiv(F\land\neg G)\lor(\neg F\land G) $$

The negation branches into two cases. Each one belongs to one direction of the equivalence. Both must be closed.

@ cases

### Letters for formulas
$F$ and $G$ can stand for whole formulas. A path is also closed if it contains $t:F$ and $t:\neg F$ for the same formula $F$.

## Example of a proof
Show that $\Box F\Rightarrow\Box(F\lor G)$ is a tautology.

#1. Negate: $s:\Box F$ and $s:\neg\Box(F\lor G)$.
#2. Change the second entry: $s:\diamond\neg(F\lor G)$.
#3. Diamond rule: new world $t$ with $sRt$ and $t:\neg(F\lor G)$.
#4. Split this entry: $t:\neg F$ and $t:\neg G$.
#5. Box rule: $t:F$.
#6. $t:F$ and $t:\neg F$ close the path. All paths are closed, so the formula is a tautology.

## Order of the work
The order decides how long the tableau becomes.

#1. Remove $\Leftrightarrow$ and move negations inwards.
#2. Write all entries for the world $s$.
#3. Use the diamonds first, then the boxes.
#4. Branch only when nothing else is possible.
#5. If a $\diamond$ appears on each branch, create a new world on each branch.

@ order
''',
  '11.4': r'''
## Transitive frame
A frame is transitive (transitiv) if two arrows in a row always have a direct arrow (transitiver Rahmen).

$$! rRs\land sRt\Rightarrow rRt $$

@ t0

Later points in time form a transitive frame: later than later is still later.

## Two steps with diamonds
### Two steps and one step
$\diamond\diamond F$ says that $F$ can be reached in two steps. $\diamond F$ says that it can be reached in one step. In a frame without conditions, neither one follows from the other.

@ twosteps

### What transitivity adds
In a transitive frame a world that is reachable in two steps is also reachable in one step. So statements about more distant worlds become statements about direct successors.

$$! \text{transitive:}\quad\Diamond\Diamond F\Rightarrow\Diamond F,\qquad\Box F\Rightarrow\Box\Box F $$

@ added

## No tautology in general
### Open path for the negation
A formula is no tautology if the tableau for its negation has an open path.

### Counterexample from an open path
The open path contains worlds and arrows. If no arrow is added, you can read a structure that is not transitive. In it the formula is false.

@ gap

### Box and distant worlds
$s:\Box\neg F$ is applied only to direct successors of $s$. Without the arrow $sRt$, nothing is known about $\neg F$ in $t$. So the path stays open.

@ unknown

## Proof for transitive frames
### Adding the missing arrows
If only transitive frames are allowed, you may add the missing arrows. This is an additional rule in the tableau.

@ closed

### Proof with worlds
You can also prove the formula directly in words.

#1. Let $s$ be an arbitrary world of a transitive structure. Assume the left side of the implication.
#2. Translate the outer $\diamond$: there is a $t$ with $sRt$ and the inner formula in $t$.
#3. Translate an inner $\diamond$: there is a $u$ with $tRu$.
#4. Use transitivity: from $sRt$ and $tRu$ follows $sRu$.
#5. Conclude what holds in $s$.

## Answering both parts
Do not mix up the two questions.

#1. For "no tautology", write the negation at the root and use only the usual rules.
#2. Find a finished open path and give its structure.
#3. Check with this structure that the left side is true and the right side false.
#4. Name the missing arrow. It shows that the frame is not transitive.
#5. For "transitive frames only", add this arrow and close the path, or write the direct proof.
''',
};
