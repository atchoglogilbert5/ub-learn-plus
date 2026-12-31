/// The general theory of each exercise: the terms, properties and methods that it needs, each under its own title.
const mathsTheory = <String, String>{
  '1.1': r'''
## Statement
### Definition of a statement
A statement (Aussage) is a sentence that is either true or false. “Seven is odd” is a statement. “Is seven odd?” asks a question and has no truth value.

@ question

### Truth value
A truth value (Wahrheitswert) is written as 1 for true and 0 for false. The letters $A,B,C$ stand for whole statements. In one row, every copy of $A$ has the same value.

## Negation
### Effect of a negation
Negation (Verneinung) changes 1 to 0 and 0 to 1. In $\neg(A\land B)$ it reverses the result of the entire bracket.

@ flip

### Double negation
A second negation (doppelte Verneinung) reverses the first. Starting at 0 gives 1 and then 0 again. Starting at 1 gives 0 and then 1 again.

$$! \neg(\neg A)\equiv A $$

@ double

## Conjunction
The conjunction (Konjunktion) $A\land B$ says both statements hold. One false input is enough to make it false.

@ both

## Disjunction
The disjunction (Disjunktion) $A\lor B$ says at least one statement holds. This includes the case where both hold. Compare the bottom right cells below.

@ andOr

## Implication
The implication (Implikation) $A\Rightarrow B$ promises $B$ whenever $A$ holds. If $A$ is false the rule makes no promise, so both values of $B$ are allowed.

@ promise

## Biconditional
A biconditional (Äquivalenz) $A\Leftrightarrow B$ requires both directions. It is true when the two values match, including when both are 0.

@ directions

## Truth table
### Rows of a truth table
A truth table (Wahrheitstafel) records every possible choice of inputs. Each additional letter doubles the number of rows because it can be 0 or 1.

@ doubling

### Construction of the rows
#1. Count distinct letters. For $n$ letters draw $2^n$ rows. Three letters need eight rows.
#2. Fill $A$ with four zeros and four ones. For $B$ alternate pairs of zeros and ones. For $C$ alternate single zeros and ones.
#3. Give each inner expression a column. For $A\Rightarrow(B\land C)$ calculate $B\land C$ first.
#4. Use the result as the right input of the arrow. For $(1,1,0)$ the bracket gives 0, so the arrow gives 0.

@ rows

### Logical equivalence
Two expressions are logically equivalent (logisch äquivalent) if their final columns agree on every row. They can both be false. A single row with different results disproves equivalence.

@ same

### De Morgan’s law
“Not both” means at least one of the two statements fails. For example, when $A$ alone holds, the conjunction fails and $\neg B$ is true. Both sides below give 1.

$$! \neg(A\land B)\equiv\neg A\lor\neg B $$

@ deMorgan
''',
  '1.2': r'''
## Implication
### Condition and conclusion
An implication (Implikation) $A\Rightarrow B$ is a rule: whenever $A$ holds, $B$ holds too. $A$ is the condition (Voraussetzung) and $B$ the conclusion (Folgerung).

Example: "If an animal is a dog, it has four legs." Here $D$ means "it is a dog" and $L$ means "it has four legs". The rule is $D\Rightarrow L$.

@ dogs

### The only broken case
The rule is broken only if the condition is true and the conclusion is false. If the condition is false, the rule says nothing and counts as true.

@ regions

### From a sentence to a formula
A sentence written with letters and signs is called a formula (aussagenlogische Formel). The letters stand for simple statements. The signs $\neg,\land,\lor,\Rightarrow,\Leftrightarrow$ replace the words between them.

#1. Find the simple statements. Each one must be true or false by itself.
#2. Give each statement a letter without “not”. Write down what the letter means.
#3. Look at the words between the statements. They decide the sign.
#4. For a rule, ask first: what is the condition? It stands on the left of the arrow.
#5. Put brackets around parts that belong together.
#6. Read the formula aloud and compare it with the sentence.

@ sentence

| Words in the sentence | Formula |
| not $A$, it is false that $A$ | $\neg A$ |
| $A$ and $B$, $A$ but $B$ | $A\land B$ |
| $A$ or $B$ | $A\lor B$ |
| if $A$, then $B$ | $A\Rightarrow B$ |
| $B$ if $A$ | $A\Rightarrow B$ |
| $A$ only if $B$ | $A\Rightarrow B$ |
| $A$ exactly if $B$ | $A\Leftrightarrow B$ |
| neither $A$ nor $B$ | $\neg A\land\neg B$ |

The words “if” and “only if” point in different directions. “I go swimming if the sun shines” is $S\Rightarrow G$. “I go swimming only if the sun shines” is $G\Rightarrow S$.

## Converse
### Exchanging the two parts
The converse (Umkehrung) exchanges the two parts: $L\Rightarrow D$. It is a new statement with its own truth value.

A cat has four legs, but it is no dog. In this case the rule holds and the converse is false. So a rule and its converse are not equivalent.

@ converse

### How the sentence is written
The word "if" marks the condition, also when it stands in the second half of the sentence. "It has four legs if it is a dog" is $D\Rightarrow L$.

## Contraposition
The contraposition (Kontraposition) exchanges the two parts and negates both. It excludes the same case as the rule, so both are equivalent.

$$! (A\Rightarrow B)\equiv(\neg B\Rightarrow\neg A) $$

In the example: "If it does not have four legs, it is no dog."

@ outside

## Drawing conclusions
### Allowed and forbidden conclusions
Two conclusions from a true rule $A\Rightarrow B$ are allowed, and two are not.

| Known | Conclusion |
| $A$ | $B$ (modus ponens) |
| $\neg B$ | $\neg A$ (modus tollens) |
| $B$ | nothing about $A$ |
| $\neg A$ | nothing about $B$ |

@ conclusions

### Proof by contradiction
The proof by contradiction (Widerspruchsbeweis) shows why the second row is right. It assumes the opposite and finds something impossible.

#1. Write down what is known: the rule $A\Rightarrow B$ and the fact $\neg B$.
#2. Assume the opposite of the claim, here $A$.
#3. Use the rule. It gives $B$.
#4. Name the contradiction: $B$ and $\neg B$ cannot both be true.
#5. Reject the assumption. So $\neg A$ holds.

@ contradiction

## Comparing two statements
A truth table decides whether two statements are equivalent.

#1. Name the two simple statements with letters.
#2. Write the four rows with all truth values.
#3. Fill in one column for each of the two statements.
#4. Compare the columns. One different row is enough to say "not equivalent".
#5. Describe this row in words as an example from life.
''',
  '1.3': r'''
## Universal statement
### Claim for every input
A universal statement (Allaussage) makes a claim for every allowed input. Here the inputs are natural numbers (natürliche Zahlen). Checking several values can suggest a pattern. A proof must cover them all.

@ notenough

### Counterexample
A counterexample (Gegenbeispiel) is one allowed input for which the claim fails. Write down the input, substitute it and explain precisely which property fails.

@ one

## Parity
### Even and odd numbers
Parity (Parität) tells whether a whole number is even or odd. An even number (gerade Zahl) has the form $2k$. An odd number (ungerade Zahl) has the form $2k+1$. In each case $k$ is an integer.

@ pairs

### Parity of a product
One even factor makes the product even because its factor of 2 remains in the product. Adding an odd number to an even product leaves one unpaired unit.

#1. Take out a common factor. For example, $n^2+3n=n(n+3)$.
#2. Examine the gap between the factors. An odd gap changes parity, so exactly one factor is even for every $n$.
#3. Write the product as $2k$ and combine it with the constant. For example, $2k+5=2(k+2)+1$.

@ product

## Prime number
### Definition of a prime number
A prime number (Primzahl) is a whole number greater than 1 with exactly two positive divisors, 1 and itself. Being odd alone is insufficient.

@ factors

### Refutation of a prime number claim
To refute a claim (widerlegen) means to show that it is false. A claim such as “for every $n$ the number $6n+5$ is prime” promises something for every single $n$. So one $n$ with a result that is not prime is enough. This $n$ is the counterexample.

A result is not prime if it can be written as a product of two whole numbers that are both greater than 1. For example, $35=5\cdot 7$.

#1. Insert $n=1,2,3,\ldots$ into the expression, one after the other.
#2. Test each result: can it be divided by 2, 3, 5 or 7 without a remainder? If not, go on with the next $n$.
#3. Stop at the first result that can be divided.
#4. Write the answer in three parts: the $n$, the calculation and the product.

@ search

The finished answer: “The claim is false. For $n=5$ the result is $6\cdot 5+5=35=5\cdot 7$, and this is no prime number.”

The four prime numbers at the beginning prove nothing. They only show that the claim is true for these four $n$.

### Short way to a counterexample
Often you can choose $n$ so that both terms have a common factor. In $6n+5$ the number 5 stands alone. If you choose $n=5$, both terms contain the factor 5, and it can be taken out.

$$ 6\cdot 5+5=(6+1)\cdot 5=7\cdot 5 $$
''',
  '1.4': r'''
## Testing a rule
### Rule as an implication
A rule "if $A$, then $B$" is an implication (Implikation). To test it, you look for cases that break it.

### Violation
The rule is violated (verletzt) only if $A$ is true and $B$ is false. All other cases agree with the rule.

$$! \neg(A\Rightarrow B)\equiv A\land\neg B $$

@ violation

## Hidden information
### Hidden part of a case
Often you see only one of the two facts. The question is then: could the hidden part still break the rule?

@ hidden

### Example with drinks
In a bar the rule is: "Whoever drinks beer is at least 18." Of each guest you know either the drink or the age.

| You see | Can the hidden part break the rule? |
| Beer | yes, the guest could be younger than 18 |
| Juice | no, every age is allowed |
| Age 16 | yes, the drink could be beer |
| Age 25 | no, every drink is allowed |

@ cards

### What must be checked
Check the cases with a true condition $A$, and the cases with a false conclusion $\neg B$. The second group is easily forgotten. It belongs to the contraposition (Kontraposition) $\neg B\Rightarrow\neg A$.

### What does not have to be checked
If the conclusion $B$ is already true, the rule cannot be broken any more. Checking this case would test the converse $B\Rightarrow A$, which nobody claims. If the condition is false, the rule says nothing.

## Choosing the cards
Think about every visible side separately.

#1. Write the rule as $A\Rightarrow B$ and say what $A$ and $B$ mean.
#2. Describe the forbidden pair $A\land\neg B$ in words.
#3. For each card, decide whether the visible side shows $A$, $\neg A$, $B$ or $\neg B$.
#4. Turn over the cards that show $A$ or $\neg B$.
#5. For every other card, give the reason why no hidden side can break the rule.
''',
  '1.5': r'''
## Predicate
A predicate (Prädikat) describes a property or relation with open places. In $p(a,b)$ the first place is a lid and the second is a pot. Once you choose both objects, “this lid fits this pot” has a truth value.

@ lids

## Universal quantifier
The universal quantifier (Allquantor) $\forall b$ means “for every pot $b$”. For a fixed lid $a$, check every pot. One poor fit is enough to reject $\forall b\,p(a,b)$.

@ forAll

## Existential quantifier
### There is at least one
The existential quantifier (Existenzquantor) $\exists a$ means “there is at least one lid $a$”. For a fixed pot $b$, a single fitting lid proves $\exists a\,p(a,b)$. Other lids may fit too.

@ exists

### Order of the quantifiers
Read from left to right. In $\forall b\,\exists a$ you see the pot before choosing a lid. In $\exists a\,\forall b$ you commit to one lid before seeing any pot.

@ order

### Translation into symbols
#1. Give each object a letter and fix the argument order of the predicate.
#2. Identify what must stay the same. Put a single shared lid first. Put a lid chosen separately for each pot after the pot.
#3. Place the predicate after both choices. Read the result aloud to check who may choose what.

## Negation of quantifiers
### Not all and none
Negating a quantifier (Quantorennegation) changes the kind of choice. “Not all” means at least one failure. “None” means every choice fails.

|Claim|Negation|
|$\forall x\,P(x)$|$\exists x\,\neg P(x)$|
|$\exists x\,P(x)$|$\forall x\,\neg P(x)$|

@ kinds

### Negation of a nested statement
#1. Put one negation in front of the whole statement.
#2. Move it inward. Change each quantifier it crosses to the other kind, keeping the variables in order.
#3. Negate the predicate once. Cancel a double negation using 1.1.

For example, “no lid fits every pot” allows each lid to fail on a different pot.

$$! \neg\exists a\,\forall b\,p(a,b)\equiv\forall a\,\exists b\,\neg p(a,b) $$

@ noLid
''',
  '1.6': r'''
## Tautology
### True in every row
A tautology (Tautologie) has value 1 for every assignment (Belegung) of truth values to its letters. Only the final column must contain all ones. The intermediate columns may contain zeros.

@ results

### Search for a false row
For a nested implication, you can often avoid writing all eight rows. Work from the outermost arrow inward and ask what a false row would require.

#1. Split the formula at its outer arrow. Give the left side value 1 and the right side value 0.
#2. Split each arrow required to be false in the same way. A false disjunction forces both inputs to be 0.
#3. Copy each forced value to every occurrence of its letter. Where several choices remain, check each possibility.
#4. If one choice works, verify it in the original formula as a counterexample. If every choice forces a letter to be both 0 and 1, the formula is a tautology.

For instance, to make $A\Rightarrow(B\Rightarrow A)$ false, the outer arrow needs $A=1$. The inner arrow must be false, which needs $A=0$. No row can meet both requirements.

@ force
''',
  '2.1': r'''
## Set
### Elements and universe
A set (Menge) is a collection of different elements. $x\in A$ means that $x$ belongs to $A$. All sets here lie in a larger set $M$, called the universe (Grundmenge).

@ member

### Subset
$A$ is a subset (Teilmenge) of $B$ if every element of $A$ also belongs to $B$.

$$! A\subseteq B\iff\forall x:\ (x\in A\Rightarrow x\in B) $$

@ subset

### Equality of sets
Two sets are equal (gleich) if they have the same elements. This means that each one is a subset of the other.

$$! A=B\iff A\subseteq B\text{ and }B\subseteq A $$

@ order

## Set operations
Each operation is defined by a logical statement about membership. So every law of logic gives a law of sets.

| Operation | $x$ belongs to it if |
| Union (Vereinigung) $A\cup B$ | $x\in A\lor x\in B$ |
| Intersection (Schnitt) $A\cap B$ | $x\in A\land x\in B$ |
| Complement (Komplement) $A^{c}$ | $x\in M\land x\notin A$ |

@ sets

## Laws for sets
### For all sets
The following laws hold for all sets $A,B,C\subseteq M$.

### De Morgan's laws
The complement (De Morgansche Gesetze) exchanges union and intersection. An element that is not in $A\cup B$ lies neither in $A$ nor in $B$.

$$! (A\cup B)^{c}=A^{c}\cap B^{c},\qquad(A\cap B)^{c}=A^{c}\cup B^{c} $$

@ morgan

### Distributive laws
Union and intersection can be distributed (Distributivgesetze) over each other, like a factor over a sum.

$$! (A\cap B)\cup C=(A\cup C)\cap(B\cup C) $$

$$! (A\cup B)\cap C=(A\cap C)\cup(B\cap C) $$

The same laws hold for $\lor$ and $\land$. This is the reason why they hold for sets.

@ three

## Proof by elements
A proof by elements (Elementbeweis) compares the membership conditions of both sides.

#1. Take an arbitrary $x\in M$.
#2. Translate "$x$ is in the left side" into a logical statement, one operation after the other.
#3. Change this statement with a law of logic, for example De Morgan or the distributive law.
#4. Translate the new statement back into sets. It must be the right side.
#5. If every step is an equivalence, both inclusions are proved at the same time.

## Proof by cases
### Cases for the position of x
Sometimes the equality of two sets follows from other equations. Then the position of $x$ decides which equation helps.

@ twoways

### No cancelling
From $A\cup B=A\cup C$ alone you cannot conclude $B=C$. Inside $A$ the sets $B$ and $C$ may differ without changing the union. The intersection with $A$ sees exactly this part.

| Position of $x$ | Union with $A$ | Intersection with $A$ |
| $x\in A$ | says nothing about $B$ | shows whether $x\in B$ |
| $x\notin A$ | shows whether $x\in B$ | says nothing about $B$ |

@ cancel

### Carrying out the cases
Prove one inclusion. The other one follows by exchanging the roles.

#1. Let $x\in B$.
#2. In the first case $x\in A$ holds. Use the equation with the intersection.
#3. In the second case $x\notin A$ holds. Use the equation with the union.
#4. Show in both cases that $x\in C$.
''',
  '2.2': r'''
## Negation of a statement
### Exact opposite of a statement
The negation (Negation) of a statement is true exactly when the statement is false. It must not be a different statement that only sounds opposite. The negation of "all are green" is "at least one is not green".

@ green

### Statements with quantifiers
A negation moves through the quantifiers from the left to the right. Each one is exchanged, and the variable with its number set stays.

$$! \neg(\forall x\in M:P(x))\iff\exists x\in M:\neg P(x) $$

$$! \neg(\exists x\in M:P(x))\iff\forall x\in M:\neg P(x) $$

The set $M$ is not negated. "Not for all real numbers" still speaks about real numbers.

### Negation of an implication
An implication is false in only one case: the condition holds, but the conclusion does not. So its negation is no implication, but an "and".

$$! \neg(A\Rightarrow B)\iff A\land\neg B $$

@ broken

## Negation of comparisons
### Opposite signs
At the end the negation reaches a comparison. It can be written without the sign $\neg$.

| Statement | Negation |
| $x<a$ | $x\ge a$ |
| $x\le a$ | $x>a$ |
| $x=a$ | $x<a\lor x>a$ |

### Boundary value
The boundary value (Randwert) belongs to exactly one of the two statements. The number 3 does not fulfil $x<3$, so it must fulfil the negation $x\ge 3$.

@ line

### Negated equation
Two real numbers that are not equal are in an order: one is smaller. So $\ne$ can be replaced by "smaller or larger".

@ sides

## Truth of the result
Either the statement or its negation is true, never both. To decide, look at the number set. $\exists x\in\mathbb{Z}:2x=5$ is false, because $x=2.5$ is not a whole number. In $\mathbb{R}$ the same statement is true.

@ between

## Negating step by step
Do not try to guess the result in words. Change one sign after the other.

#1. Write $\neg$ in front of the whole statement.
#2. Exchange the first quantifier and move $\neg$ behind it. Repeat this for all quantifiers.
#3. If an implication follows, keep the condition and negate only the conclusion. Join them with $\land$.
#4. Replace the negated comparison with the table above.
#5. Check that no forbidden sign is left. Read the result aloud.

For example, $\forall x\in\mathbb{R}\ \exists y\in\mathbb{Z}:y>x$ becomes $\exists x\in\mathbb{R}\ \forall y\in\mathbb{Z}:y\le x$.

@ steps
''',
  '2.3': r'''
## Sets and logic
### Statement about elements as sets
A statement about elements can be written as a statement about sets. The variable $x$ and the quantifier then disappear.

@ dictionary

### From the condition to the set
The conditions inside a statement describe a set.

| Condition for $x$ | Set |
| $x\in A\land x\in B$ | $A\cap B$ |
| $x\in A\lor x\in B$ | $A\cup B$ |
| $x\in A\land x\notin B$ | $A\setminus B$ |

### Set difference
The set difference (Differenzmenge) $A\setminus B$ contains the elements of $A$ that are not in $B$. The order matters: $\{1,2\}\setminus\{2,3\}=\{1\}$, but $\{2,3\}\setminus\{1,2\}=\{3\}$.

@ differences

## Existence as a set relation
### Set that is not empty
The empty set (leere Menge) $\emptyset$ has no element. So "there is an $x$ with this property" says that the set of these $x$ is not empty.

$$! \exists x:\ x\in S\iff S\ne\emptyset $$

@ notempty

### Witness
A witness (Beispiel, Zeuge) is a concrete element of the set. One witness proves existence. In $\{x\in\mathbb{Z}\mid x>7\}$ the number 8 is a witness.

@ eight

## Universal statements as set relations
### Comparing two sets
A rule "for all $x$" with an implication compares two sets.

### Inclusion
If every element of $S$ is also an element of $T$, then $S$ is a subset of $T$. This is the definition of the inclusion (Inklusion).

$$! \forall x:\ (x\in S\Rightarrow x\in T)\iff S\subseteq T $$

@ within

### Condition with two parts
If the left side of the implication contains two conditions, first unite them to one set. Two conditions joined with $\land$ give an intersection. This whole set stands on the left of $\subseteq$.

@ two

### Disjoint sets
Two sets are disjoint (disjunkt) if they have no common element. Then "being in $S$" excludes "being in $T$".

$$! \forall x:\ (x\in S\Rightarrow x\notin T)\iff S\cap T=\emptyset $$

@ t0

### Inclusion without elements outside
An inclusion can also be written with an empty difference. Nothing of $S$ lies outside $T$.

$$! S\subseteq T\iff S\setminus T=\emptyset $$

@ inside

## Translating step by step
Look at the quantifier first. It decides which kind of set relation you get.

#1. For $\exists$, collect all conditions in one set and write that it is not empty.
#2. For $\forall$ with $\Rightarrow$, build one set from the left side and one from the right side.
#3. If the conclusion is "$x\in T$", write $\subseteq$. If it is "$x\notin T$", write an empty intersection.
#4. Give the reason with the definition of the operation and of the relation.
#5. Test the result with small sets such as $\{1,2\}$ and $\{2,3\}$.
''',
  '2.4': r'''
## Power set
### Definition of a power set
The power set (Potenzmenge) $P(A)$ is the set of all subsets of $A$.

$$! P(A)=\{X\mid X\subseteq A\} $$

@ lattice

### Subsets that always belong
The empty set and $A$ itself are subsets of $A$. So both are elements of every power set $P(A)$.

@ bothends

### Number of elements
For each element of $A$ there are two choices: it belongs to the subset or not. So a set with $n$ elements has $2^{n}$ subsets.

$$! |P(A)|=2^{|A|} $$

@ t0

@ choices

## Elements and subsets
### Sets as elements
The elements of a power set are sets. For $A=\{1,2\}$ the following holds:

| Statement | True? |
| $1\in A$ | yes |
| $\{1\}\subseteq A$ | yes |
| $\{1\}\in P(A)$ | yes |
| $1\in P(A)$ | no, 1 is not a set of elements of $A$ |

### Main translation
Almost every proof with power sets begins with this step. It replaces "is an element" by "is a subset".

$$! X\in P(A)\iff X\subseteq A $$

## Power sets and set operations
### Intersections and unions of power sets
A set $X$ lies in an intersection exactly if it lies in both parts. For unions this is more difficult.

### Subset of an intersection
$X\subseteq A\cap B$ means: every element of $X$ lies in $A$ and in $B$. This is the same as $X\subseteq A$ and $X\subseteq B$.

@ lens

### Subset of a union
If $X\subseteq A$ or $X\subseteq B$, then $X\subseteq A\cup B$. The other direction can fail. A set may take some elements from $A$ and other ones from $B$. Then it lies in neither of them completely.

@ mixed

### Difference and the empty set
The empty set belongs to every power set. So it is an element of $P(A\setminus B)$, but never of $P(A)\setminus P(B)$, because it is taken away with $P(B)$. The empty set is a good first test in such tasks.

@ emptytest

## Proof with power sets
Work with an arbitrary subset, not with a single element.

#1. Take an arbitrary $X$ from the left side.
#2. Translate $X\in P(\ldots)$ into $X\subseteq\ldots$
#3. Use an arbitrary $x\in X$ if you have to show an inclusion.
#4. Translate the result back into $P(\ldots)$.
#5. If $P(A)\subseteq P(B)$ is given, insert a well chosen subset. $A$ itself is always an element of $P(A)$.

## Search for a counterexample
One example is enough to refute a statement (Gegenbeispiel).

#1. Take very small sets, for example with one element each.
#2. Write out all power sets completely.
#3. Compare both sides. Look at $\emptyset$ and at sets that mix elements of $A$ and $B$.
#4. Name the set that lies in only one of the two sides.
''',
  '2.5': r'''
## Function
### Domain and codomain
A function (Abbildung, Funktion) $f\colon A\to B$ gives every $x\in A$ exactly one value $f(x)\in B$. $A$ is the domain (Definitionsmenge) and $B$ the codomain (Zielmenge).

@ valid

### Image and preimage
$f(x)$ is the image (Bild) of $x$. Every $x$ with $f(x)=y$ is a preimage (Urbild) of $y$. An element $y$ can have no preimage, one or several.

@ preimages

## Properties of a function
### Number of preimages
The number of preimages decides about all three properties.

@ maps

### Injective
A function is injective (injektiv) if different inputs always have different images. Each $y$ has at most one preimage.

$$! \forall x,x'\in A:\ f(x)=f(x')\Rightarrow x=x' $$

@ oneway

### Surjective
A function is surjective (surjektiv) if every element of the codomain is reached. Each $y$ has at least one preimage.

$$! \forall y\in B\ \exists x\in A:\ f(x)=y $$

@ reached

### Bijective
A function is bijective (bijektiv) if it is injective and surjective. Each $y$ has exactly one preimage, so the function can be reversed.

$$! \forall y\in B:\ \text{exactly one }x\in A\text{ has }f(x)=y $$

@ pairs

## Importance of the sets
### Same formula with other sets
The formula alone does not decide. Domain and codomain belong to the function.

- $x\mapsto x+0.5$ is no function from $\mathbb{Z}$ to $\mathbb{Z}$, because its values are not whole numbers.
- $x\mapsto 5x$ reaches every real number from $\mathbb{R}$. From $\mathbb{Z}$ to $\mathbb{Z}$ it misses the number 1.
- $x\mapsto x^{4}$ is not injective on $\mathbb{R}$. On the numbers $x\ge 0$ it is.

@ five

### Graph of a real function
Draw horizontal lines through the graph. If every line meets the graph at most once, the function is injective. If every line meets it at least once, the function is surjective.

@ horizontal

## Testing injectivity
Work with the equation $f(x)=f(x')$.

#1. Write $f(x)=f(x')$ for arbitrary $x,x'$ of the domain.
#2. Simplify until $x=x'$ remains. Every step must be allowed.
#3. If a second solution appears, for example with another sign, choose two different numbers with the same image.

@ sameheight

## Testing surjectivity
Work with the equation $f(x)=y$.

#1. Take an arbitrary $y$ from the codomain and solve $f(x)=y$ for $x$.
#2. Check whether this $x$ always exists and lies in the domain.
#3. If yes, insert it and confirm $f(x)=y$.
#4. If not, name one value $y$ that is never reached and give the reason.
''',
  '2.6': r'''
## Composition
### One function after the other
The composition (Verkettung, Komposition) carries out two functions one after the other. For $f\colon A\to B$ and $g\colon B\to C$ it leads from $A$ to $C$.

$$! (g\circ f)(x)=g(f(x)) $$

@ way

### Order
The right function acts first. For $f(x)=x+4$ and $g(x)=3x$ we get $(g\circ f)(1)=g(5)=15$, but $(f\circ g)(1)=f(3)=7$. So the order usually matters.

@ order

### Intermediate set
The set $B$ in the middle is the place where both functions meet. $g$ only gets the values $f(x)$. Elements of $B$ that $f$ does not reach have no influence on $g\circ f$.

@ unused

## Properties of a composition
### Properties that are kept
If both functions have a property, their composition has it too.

### Injectivity of a composition
Injective functions never bring two different elements together. If this holds in both steps, it holds for the whole way.

$$! f,g\text{ injective}\Rightarrow g\circ f\text{ injective} $$

@ apart

### Surjectivity of a composition
To reach an element of $C$, first find a preimage in $B$, then a preimage of it in $A$.

$$! f,g\text{ surjective}\Rightarrow g\circ f\text{ surjective} $$

@ backwards

## Conclusions from the composition
### Information that can be recovered
In the other direction only a part of the information can be recovered.

@ halfback

### What the first function must do
Suppose $f$ sends two different elements to the same value. Then $g$ gets the same input twice and cannot separate them any more. So a loss in the first step can never be repaired.

@ lost

### What the second function must do
If an element of $C$ is reached at the end, it is a value of $g$. So a surjective composition says something about $g$. It does not say that $f$ reaches all of $B$: $g$ may ignore elements of $B$ that $f$ misses.

@ missed

## Proof for a composition
Write down first what is given and what must be shown, both with the definition.

#1. For injectivity, assume $g(f(x))=g(f(x'))$.
#2. Remove the outer function first with the injectivity of $g$. Then remove $f$.
#3. For surjectivity, begin with an arbitrary $z\in C$.
#4. Take a $y\in B$ with $g(y)=z$, then an $x\in A$ with $f(x)=y$. Insert and check.

## Search for a counterexample
Use small finite sets and draw the arrows.

#1. Decide which function should fail and which composition should still work.
#2. Take a set $B$ with one element more than necessary.
#3. Draw the arrows of $f$ so that one element of $B$ is missed.
#4. Let $g$ send this element to a point that is reached anyway.
#5. Check both properties with the arrows.
''',
  '3.1': r'''
## Relation on a set
### Set of ordered pairs
A relation (Relation) $R$ on a set $M$ is a set of ordered pairs of elements of $M$. Instead of $(x,y)\in R$ you can write $x\,R\,y$.

$$! R\subseteq M\times M $$

@ tableform

### Drawing a relation
Every element of $M$ is a point. Every pair $(x,y)$ is an arrow from $x$ to $y$. A pair $(x,x)$ is a loop (Schleife).

@ draw

## Properties of a relation
### One exception is enough
Each property is a rule for all elements. One exception destroys it.

@ relations

### Reflexive
A relation is reflexive (reflexiv) if every element is related to itself. Every point needs a loop, also a point without any other arrow.

$$! \forall x\in M:\ (x,x)\in R $$

@ loops

### Symmetric
A relation is symmetric (symmetrisch) if every arrow has an arrow back. A loop is its own way back.

$$! \forall x,y\in M:\ (x,y)\in R\Rightarrow(y,x)\in R $$

@ wayback

### Transitive
A relation is transitive (transitiv) if every way with two steps has a direct arrow.

$$! \forall x,y,z\in M:\ (x,y)\in R\land(y,z)\in R\Rightarrow(x,z)\in R $$

The points $x$ and $z$ may be equal. If there are arrows from $x$ to $y$ and back, transitivity demands loops at both points.

@ back

## Rules without a case
Symmetry and transitivity are implications. They only say something if there is an arrow. Without a matching arrow the condition is false, and the rule holds automatically (leere Aussage).

Reflexivity is different. It has no condition, so it demands loops as soon as $M$ is not empty. Always compare with $M$, not only with the pairs in $R$.

@ empty

## Checking a finite relation
Go through the pairs in a fixed order, so that you forget none.

#1. Draw all points of $M$ and all arrows of $R$.
#2. For reflexivity, look for $(x,x)$ for each $x\in M$. A missing one is a counterexample.
#3. For symmetry, look for $(y,x)$ for each pair $(x,y)$ with $x\ne y$.
#4. For transitivity, take each pair $(x,y)$ and each pair that begins with $y$. Look for the direct pair.
#5. Give the missing pair as a reason, or say that all cases were checked.

For example, $\{(1,2),(2,1)\}$ on $\{1,2\}$ is symmetric. It is not reflexive, because $(1,1)$ is missing. It is not transitive, because $1\to2\to1$ demands $(1,1)$ too.
''',
  '3.2': r'''
## Equivalence relation
An equivalence relation (Äquivalenzrelation) is reflexive, symmetric and transitive. It says that two elements are equal in one respect, for example "has the same colour as".

@ colours

## Divisibility of a difference
### Definition of divides
A whole number $m$ divides (teilt) $n$ if $n=k\cdot m$ for some $k\in\mathbb{Z}$. Short: $m\mid n$.

@ jump

### Rules for divisibility
Three simple facts are enough for the proof.

- $m$ divides 0, because $0=0\cdot m$.
- If $m$ divides $n$, it also divides $-n$.
- If $m$ divides $n$ and $n'$, it also divides $n+n'$.

@ mirrored

### Congruence
Two whole numbers are congruent (kongruent) modulo $m$ if $m$ divides their difference. This is the same as having the same remainder when divided by $m$.

$$! a\equiv b\ (\text{mod }m)\iff m\mid a-b $$

For $m=5$ the numbers 3, 8 and $-2$ are congruent.

@ five

## Proving an equivalence relation
Each fact about divisibility gives one property.

#1. Reflexive: calculate $a-a$ and show that $m$ divides it.
#2. Symmetric: assume $a-b=km$. Write $b-a$ with the help of this equation.
#3. Transitive: assume $a-b=km$ and $b-c=lm$. Add both equations, so that $b$ disappears.
#4. In each case name the new factor and say that it is a whole number.

@ add

## Equivalence class
### Definition of an equivalence class
The equivalence class (Äquivalenzklasse) of $a$ contains all elements that are related to $a$. The element $a$ is a representative (Vertreter) of its class.

$$! [a]=\{b\in\mathbb{Z}\mid b\,R\,a\} $$

@ threeclasses

### Classes of a congruence
All numbers with the same remainder form one class. You reach the next member by adding or subtracting $m$.

$$! [a]=\{a+km\mid k\in\mathbb{Z}\} $$

@ classes

### Equal and different classes
Two classes are either equal or disjoint. $[a]=[b]$ holds exactly if $a\,R\,b$. So $[3]$ and $[8]$ modulo 5 are two names for the same class.

@ nohalf

### Partition of the set
The classes together contain every element exactly once. An equivalence relation divides a set into classes (Zerlegung).

@ partition

## Finding all classes
Use the possible remainders.

#1. The remainders when dividing by $m$ are $0,1,\ldots,m-1$.
#2. Take each remainder as a representative and write down its class.
#3. Show that every number lies in one of them: it has one of these remainders.
#4. Show that they are different: the difference of two different remainders is smaller than $m$ and not 0.
#5. Count them. There are $m$ classes.
''',
  '3.3': r'''
## Mathematical induction
### Two proofs for all numbers
Mathematical induction (vollständige Induktion) proves a statement $A(n)$ for all natural numbers. It needs only two proofs instead of infinitely many.

@ t0

### Base case
The base case (Induktionsanfang) proves the first statement, usually $A(1)$. Insert the number on both sides and compare.

@ first

### Induction hypothesis
The induction hypothesis (Induktionsvoraussetzung) assumes $A(k)$ for one arbitrary $k$. You do not assume that it holds for all numbers.

@ onestep

### Induction step
The induction step (Induktionsschritt) shows: if $A(k)$ holds, then $A(k+1)$ holds too.

$$! A(1)\quad\text{and}\quad(A(k)\Rightarrow A(k+1)\text{ for all }k) $$

Both parts are necessary. Without the base case the chain never starts, without the step it never goes on.

@ link

## Induction for sums
### Known part of the sum
In a sum up to $k+1$ the first $k$ terms are the sum that is already known. Only one term is new.

$$! \underbrace{a_1+\ldots+a_k}_{\text{known}}+a_{k+1} $$

@ newTerm

### New term
The new term is found by inserting $k+1$ into the formula of the terms. For even numbers $2n$ it is $2(k+1)=2k+2$, not $2k+1$.

@ nextdots

### Target
The target (Zielformel) is the right side of the statement with $k+1$ instead of $n$. Write it down before calculating. Then you know what the result must look like.

@ goal

### Picture of a sum
A picture often shows why a formula holds. Two equal staircases form a rectangle.

@ stairs

## Algebra in the step
After inserting the hypothesis, two terms must be united to the target.

- Take out a common factor instead of multiplying everything.
- Write both terms with the same denominator.
- Remember the binomial formula $(k+1)^2=k^2+2k+1$.

For the even numbers with the formula $n(n+1)$ the step is $k(k+1)+2(k+1)=(k+1)(k+2)$. This is the target.

## Writing an induction proof
Use the same structure every time.

#1. Base case: insert $n=1$ on the left and on the right.
#2. Hypothesis: write the statement for one $k\in\mathbb{N}$.
#3. Target: write the statement for $k+1$.
#4. Step: start with the left side for $k+1$ and separate the last term.
#5. Replace the known sum with the hypothesis. Mark this place.
#6. Simplify until the target appears. Finish with the conclusion for all $n$.
''',
  '3.4': r'''
## Divisibility relation
On the natural numbers $a$ divides (teilt) $b$ if $b$ is a multiple of $a$. The factor $k$ is a natural number too.

$$! a\mid b\iff\exists k\in\mathbb{N}:\ b=k\cdot a $$

So $4\mid20$, because $20=5\cdot4$. But $4\nmid10$.

@ groups

## Properties of divisibility
### Replacing divides by an equation
Every proof replaces "divides" by the equation $b=ka$ and calculates.

### Reflexive
Every number divides itself with the factor 1.

### Transitive
If $a\mid b$ and $b\mid c$, there are two equations. Insert one into the other. The new factor is the product of both factors.

@ chain

### Symmetric or not
Symmetric would mean that $a\mid b$ always gives $b\mid a$. A small number and a true multiple of it are enough to test this.

@ oneway

### Antisymmetric
A relation is antisymmetric (antisymmetrisch) if arrows in both directions are possible only between equal elements.

$$! a\,R\,b\land b\,R\,a\Rightarrow a=b $$

Antisymmetric is not the opposite of symmetric. Equality has both properties.

@ oneWay

### Product equal to one
If $b=ka$ and $a=lb$, then $a=lk\cdot a$ and so $lk=1$. With natural numbers this is possible only for $l=k=1$. In $\mathbb{Z}$ the factors $-1$ would also be allowed.

@ products

## Order relation
### Definition of an order relation
An order relation (Ordnungsrelation, Halbordnung) is reflexive, antisymmetric and transitive. It arranges elements by "smaller" and "larger".

| Property | Equivalence relation | Order relation |
| Reflexive | yes | yes |
| Transitive | yes | yes |
| Symmetric | yes | not demanded |
| Antisymmetric | not demanded | yes |

### Partial and total order
In an order two elements may have no relation at all. Such an order is called partial. If any two elements can be compared, the order is total (total).

@ t0

## Classifying a relation
Check the four properties one after the other and then compare with the table.

#1. Write the relation as an equation with a natural factor.
#2. Prove reflexivity by naming the factor for $a\,R\,a$.
#3. Prove transitivity by inserting the equations.
#4. For symmetry, look for a pair with only one direction.
#5. For antisymmetry, assume both directions and show $a=b$.
#6. Decide: with symmetry it can be an equivalence relation, with antisymmetry an order relation.
''',
  '3.5': r'''
## Order relation
### Order of the real numbers
An order relation (Ordnungsrelation) is reflexive, antisymmetric and transitive. The usual example is $\le$ on the real numbers.

@ threeparts

### Properties of the order of the numbers
For real numbers the three properties are basic rules.

- Reflexive: $x\le x$.
- Antisymmetric: from $x\le y$ and $y\le x$ follows $x=y$.
- Transitive: from $x\le y$ and $y\le z$ follows $x\le z$.

The relation $<$ is not reflexive, so it is not an order in this sense.

@ transitive

## Order of pairs
### Componentwise order
Points in the plane $\mathbb{R}^{2}$ are pairs. The componentwise order (komponentenweise Ordnung) compares the first numbers and the second numbers. Both comparisons must be true.

$$! (x_1,y_1)\,S\,(x_2,y_2)\iff x_1\le x_2\land y_1\le y_2 $$

@ corner

### Picture of the order
All points that are larger than a point lie to the right and above it, including the borders.

@ t0

### Properties of the pair order
Each property of $S$ follows from the same property of $\le$. It is used twice, once for each component.

Two pairs are equal exactly if both components are equal. This is important for antisymmetry.

$$! (x_1,y_1)=(x_2,y_2)\iff x_1=x_2\land y_1=y_2 $$

## Comparable elements
### Definition of comparable
Two elements $a,b$ are comparable (vergleichbar) if $a\,S\,b$ or $b\,S\,a$. In a total order (totale Ordnung) any two elements are comparable.

@ line

### Real numbers
Of two real numbers one is always smaller or equal. So $\le$ is a total order on $\mathbb{R}$.

### Pairs without an order
In the plane one point can win in the first component and lose in the second. Then neither direction holds. For $(5,0)$ and $(2,7)$ we have $5>2$ and $0<7$.

@ quarters

## Proving the order for pairs
Translate every statement about pairs into two statements about numbers.

#1. Name the pairs with their components, for example $(x_1,y_1)$ and $(x_2,y_2)$.
#2. Reflexive: check both components of a pair with itself.
#3. Antisymmetric: write down the four inequalities and get two equations.
#4. Transitive: use three pairs. Join the inequalities of the first components and then those of the second ones.
#5. For comparability, look for a counterexample: make one component larger and the other one smaller.
''',
  '3.6': r'''
## Induction for inequalities
### Difference from an equation
An inequality (Ungleichung) can be proved by induction as in 3.3. The difference: the result does not have to be equal to the target. It is enough if it is at least as large.

@ enough

### Chain of estimates
An estimate (Abschätzung) replaces a value by a smaller one. Several estimates form a chain. All signs must point in the same direction.

$$! \text{left side}\ge\text{middle}\ge\text{target} $$

@ chain

### Multiplying an inequality
If both sides are multiplied by a positive number, the sign stays. From $a\ge b$ follows $2a\ge2b$.

@ double

## Powers of two
### Next power
Each power (Potenz) is twice the one before.

$$! 2^{k+1}=2\cdot2^{k}=2^{k}+2^{k} $$

So the hypothesis for $2^{k}$ can be used directly.

@ doubling

### Growth
A linear expression grows by the same amount in each step, while a power doubles. After a few steps the power is far ahead.

@ growth

## Remaining inequality
### Comparing without powers
After using the hypothesis, an inequality without powers is left. It compares two simple expressions in $k$.

### Difference test
Calculate the difference of both sides. If it is not negative, the inequality holds.

$$! a\ge b\iff a-b\ge0 $$

For example, $3k\ge k+2$ holds, because $3k-(k+2)=2k-2\ge0$ for all $k\ge1$.

@ gap

### Condition for k
The remaining inequality may be true only from a certain $k$ on. Always say where $k\ge1$ is used. If it fails for small numbers, these cases must be checked separately.

@ fromone

## Stronger statement
A statement is stronger (stärker) if the other one follows from it. For $n\ge1$, "at least $5n$" is stronger than "at least $n+4$", because $5n\ge n+4$.

A stronger statement has a stronger target, but also a stronger hypothesis. So its proof can be equally easy. It must also be true at the beginning. Therefore check the first values before you start.

## Writing the proof
Name the three parts clearly.

#1. Base case: calculate both sides for $n=1$ and compare.
#2. Hypothesis: assume the inequality for one $k\ge1$.
#3. Target: write the inequality for $k+1$ and simplify its right side.
#4. Step: write $2^{k+1}$ as $2\cdot2^{k}$ and insert the hypothesis.
#5. Show that the result is at least the target. Use the difference test.
#6. Write the complete chain once more in one line.
''',
  '4.1': r'''
## Sequence
### Definition of a sequence
A sequence (Folge) gives each index $n=0,1,2,\ldots$ a number $a_n$. There are two ways to describe it.

@ indexed

### Recursive definition
A recursive definition (rekursive Definition) names the initial value (Anfangswert) and a rule that leads from one term to the next. To find $a_{100}$ you need all terms before it.

@ chainrule

### Explicit formula
An explicit formula (explizite Formel) gives $a_n$ directly from $n$. For $a_0=4$, $a_{n+1}=a_n+3$ it is $a_n=4+3n$.

@ twoWays

## Geometric sequence
### Same factor in each step
A geometric sequence (geometrische Folge) multiplies by the same factor $q$ in each step. After $n$ steps the factor has been used $n$ times.

$$! a_{n+1}=q\cdot a_n\Rightarrow a_n=a_0\cdot q^{n} $$

@ factor

### Guessing a formula
Do not calculate the terms completely, but keep the factors visible: $a_0,\ a_0q,\ a_0q^{2},\ a_0q^{3}$. The exponent is equal to the index.

@ factors

### Proof of the formula
The guess is proved by induction. In the base case use $q^{0}=1$. In the step, start with the recursive rule, insert the hypothesis for $a_k$ and use $q\cdot q^{k}=q^{k+1}$.

## Recursion with an additional number
### Added number in each step
In $b_{n+1}=q\,b_n+c$ a number $c$ is added in each step. This is no geometric sequence, but it can be turned into one.

### Fixed point
A fixed point (Fixpunkt) is a value that does not change under the rule. If the sequence starts there, it stays there.

$$! s=q\,s+c\iff s=\frac{c}{1-q}\quad(q\ne1) $$

@ rest

### Shift
The distance (Abstand) from the fixed point is multiplied by $q$ in each step. So $b_n-s$ is a geometric sequence.

$$! b_{n+1}-s=q\,(b_n-s) $$

@ shift

### Explicit formula with a shift
Solve for $b_n$ at the end.

$$! b_n=(b_0-s)\,q^{n}+s $$

For $b_0=5$, $b_{n+1}=2b_n-3$ the fixed point is $s=3$. So $b_n=2\cdot2^{n}+3$, with the terms $5,7,11,19$.

@ shifted

## Influence of the initial value
The initial value appears only in the factor $b_0-s$. The base $q$ and the fixed point $s$ come from the rule and stay the same.

- If $b_0=s$, the factor is 0 and the sequence is constant.
- If $b_0>s$ and $q>1$, the sequence grows. If $b_0<s$, it falls.

@ start

## Finding and proving a formula
First find the formula, then prove it.

#1. Calculate the first three or four terms.
#2. For a pure multiplication, read off $a_0$ and $q$.
#3. With an additional number, solve $s=qs+c$ and look at $b_n-s$.
#4. Write the formula and test it with $n=0$ and $n=1$.
#5. Prove it by induction with the recursive rule.
#6. For a general initial value, repeat the calculation with the letter $b_0$.
''',
  '4.2': r'''
## Cardinality
### Size of a set
The cardinality (Mächtigkeit) says how many elements a set has. For infinite sets we do not count, we compare.

### Sets of the same size
Two sets have the same cardinality (gleichmächtig) if there is a bijection between them. Each element of one set gets exactly one partner in the other.

A part of an infinite set can be as large as the whole set. With $n\mapsto n+5$ the numbers from 6 on are as many as all natural numbers.

@ pairs

### Countable
A set is countably infinite (abzählbar unendlich) if it has a bijection with $\mathbb{N}$. In other words: all its elements can be written in one list, so that each one has a finite place in it.

$$! X\text{ countably infinite}\iff\text{there is a bijection }\mathbb{N}\to X $$

@ wholelist

## Methods of listing
### Every element after finitely many steps
A list must reach every element after finitely many steps. This is the main difficulty.

@ zigzag

### Taking turns
Two lists are united by taking elements in turn: the first of $X$, the first of $Y$, the second of $X$, and so on. If one list were written completely first, the other one would never begin. The positive and the negative numbers can be listed in this way.

@ turns

### Finite blocks
If every element of a list belongs to a finite block, write one block after the other. For $X\times\{p,q\}$ each block contains the two pairs with the same first element.

@ blocks

### Diagonal method
Pairs of natural numbers form an infinite table. Its diagonals are finite. In each diagonal the sum of both numbers is the same. So all pairs, and with them all fractions, can be listed (Cantors erstes Diagonalverfahren).

@ diagonals

Fractions appear several times, for example $\frac{1}{2}$ and $\frac{2}{4}$. Repetitions are skipped.

## Cantor–Bernstein–Schröder theorem
### Two injections are enough
Often two injections are easier to find than one bijection. An injection $X\to Y$ says that $X$ is at most as large as $Y$. The theorem (Satz von Cantor-Bernstein-Schröder) says that two such injections are enough.

$$! X\to Y\text{ and }Y\to X\text{ injective}\Rightarrow X,Y\text{ have the same cardinality} $$

@ bothways

### Coding by numbers
A pair $(m,n)$ can be coded injectively as $2^{m}\cdot3^{n}$. Different pairs give different numbers, because the prime factorisation is unique. This gives an injection into $\mathbb{N}$ without a list.

@ codes

## Uncountable sets
Not every infinite set is countable. The power set of an infinite set is always larger than the set itself. This is Cantor's theorem, which is proved in 4.4. So its elements cannot be listed (überabzählbar).

@ toomany

## Deciding on countability
Choose the easiest of the three ways.

#1. Try a formula $\mathbb{N}\to X$ and check with 2.5 that it is injective and surjective.
#2. Otherwise describe a list and say why each element has a finite place and appears only once.
#3. Otherwise give one injection $\mathbb{N}\to X$ and one injection $X\to\mathbb{N}$.
#4. For a union, think about common elements. They must be skipped.
#5. For a power set, use Cantor's theorem.
''',
  '4.3': r'''
## Fibonacci sequence
In the Fibonacci sequence (Fibonacci-Folge) each term is the sum of the two terms before. Because the rule looks back two steps, two initial values are needed.

$$! F_{n+2}=F_{n+1}+F_n $$

@ t0

With other initial values the same rule gives another sequence. The numbers $2,1,3,4,7,11$ also follow it.

## Powers that follow the rule
### Trying a power
Look for a sequence $r^{n}$ that fulfils the same rule. Then an explicit formula can be built from it.

### Characteristic equation
Insert $r^{n}$ into the rule and divide by $r^{n}$. The result is the characteristic equation (charakteristische Gleichung).

$$! r^{n+2}=r^{n+1}+r^{n}\iff r^{2}=r+1\quad(r\ne0) $$

@ zeros

### Solving with the quadratic formula
A quadratic equation $x^{2}+px+q=0$ has the solutions of the $pq$-formula.

$$! x=-\frac{p}{2}\pm\sqrt{\left(\frac{p}{2}\right)^{2}-q} $$

The two solutions of the characteristic equation are called $\varphi$ and $\psi$. $\varphi\approx1.618$ is the golden ratio (goldener Schnitt), and $\psi\approx-0.618$.

### Combination of two solutions
If two sequences follow the rule, then every multiple and every sum of them also follows it. So the initial values can be reached by choosing suitable factors for $\varphi^{n}$ and $\psi^{n}$.

$$! F_n=c\,\varphi^{n}+d\,\psi^{n} $$

@ roots

## Induction with two predecessors
### Two earlier terms
The rule uses two earlier terms. So the proof does too (Induktion mit zwei Vorgängern).

### Two base cases
The step needs $A(k)$ and $A(k+1)$. The first time these are $A(0)$ and $A(1)$. Both must be checked directly.

@ twofeet

### Step with two hypotheses
Assume the formula for $k$ and $k+1$ and prove it for $k+2$.

$$! A(0),\ A(1),\quad A(k)\land A(k+1)\Rightarrow A(k+2) $$

@ two

## Proof of an explicit formula
The characteristic equation does the main work.

#1. Check the formula for $n=0$ and $n=1$.
#2. Write the recursive rule for $F_{k+2}$ and insert both formulas.
#3. Sort the terms: those with $\varphi$ together and those with $\psi$ together.
#4. Take out the smaller power: $\varphi^{k+1}+\varphi^{k}=\varphi^{k}(\varphi+1)$.
#5. Replace $\varphi+1$ by $\varphi^{2}$. Do the same with $\psi$.
#6. Compare with the formula for $k+2$.
''',
  '4.4': r'''
## Comparing cardinalities
$\operatorname{card}(A)$ is the cardinality (Mächtigkeit) of $A$. Sets are compared by functions.

| Notation | Meaning |
| $\operatorname{card}(A)\le\operatorname{card}(B)$ | There is an injection $A\to B$ |
| $\operatorname{card}(A)=\operatorname{card}(B)$ | There is a bijection $A\to B$ |
| $\operatorname{card}(A)<\operatorname{card}(B)$ | An injection exists, but no bijection |

## Function on subsets
### Image of a subset
A function $f\colon A\to B$ can also be applied to subsets. The image of a subset (Bildmenge) $X\subseteq A$ contains the images of its elements.

$$! f(X)=\{f(x)\mid x\in X\} $$

So $f$ gives a new function from $P(A)$ to $P(B)$ that sends $X$ to $f(X)$.

@ imageSet

### Different subsets
Two different subsets $X\ne Y$ differ in at least one element, for example $x\in X$ and $x\notin Y$. If $f$ is injective, no other element has the image $f(x)$. So $f(x)$ lies in $f(X)$, but not in $f(Y)$.

@ imagesdiffer

## Set and power set
### Cantor's theorem
The power set is always larger than the set. This is Cantor's theorem (Satz von Cantor).

$$! \operatorname{card}(A)<\operatorname{card}(P(A)) $$

@ t0

### Injection into the power set
The function $a\mapsto\{a\}$ sends each element to the set that contains only this element. Different elements give different sets.

@ single

### Diagonal set
Suppose any function $f\colon A\to P(A)$ is given. Each $a$ gets a subset $f(a)$. Now ask for each $a$ whether it lies in its own subset. The diagonal set (Diagonalmenge) collects those that do not.

$$! D=\{a\in A\mid a\notin f(a)\} $$

@ diagonal

$D$ is a subset of $A$. But it differs from every $f(a)$ at the place $a$. So no function $A\to P(A)$ is surjective.

## Proof by contradiction
The diagonal argument (Diagonalverfahren) is written as a contradiction.

#1. Assume that $f\colon A\to P(A)$ is surjective.
#2. Define $D$ as above. Then there must be a $d$ with $f(d)=D$.
#3. Case $d\in D$: by the definition of $D$ then $d\notin f(d)=D$.
#4. Case $d\notin D$: then $d\notin f(d)$, so $d$ fulfils the condition and $d\in D$.
#5. Both cases are impossible. So $f$ does not exist.

## No largest cardinality
The theorem can be used for every set, also for a power set. $A,\ P(A),\ P(P(A)),\ldots$ become larger and larger. If somebody names a largest set, its power set refutes the claim.

@ growing
''',
  '4.5': r'''
## Functions with the values 0 and 1
### Sequence of zeros and ones
A function $f\colon\mathbb{N}\to\{0,1\}$ is an infinite sequence of zeros and ones. It answers a yes-or-no question for every natural number.

@ yesno

### Function and subset
Such a function describes a subset of $\mathbb{N}$: exactly the numbers with the value 1. The other way round, every subset gives one function. This is a bijection.

$$! f\ \longleftrightarrow\ \{n\in\mathbb{N}\mid f(n)=1\} $$

@ switches

### Support
The set of all places where the value is not 0 is called the support (Träger).

@ support

### Almost all
"For almost all $n$" (für fast alle) means: for all except finitely many. If $f(n)=0$ for almost all $n$, the support is finite. So these functions belong to the finite subsets of $\mathbb{N}$.

@ tail

## Coding a finite set
### Sum of powers of two
A finite set of natural numbers can be coded by one number (Codierung). Each element gives one power of two.

$$! E\mapsto\sum_{n\in E}2^{n} $$

For $E=\{1,4\}$ the number is $2+16=18$.

@ binary

### Uniqueness
The code is a number in the binary system. The digits 1 stand exactly at the places from $E$. Every number has only one binary representation, so different sets have different codes. This gives an injection into the natural numbers.

@ digits

### At least infinitely many
A set with an injection into $\mathbb{N}$ could still be finite. The sets $\{1\},\{2\},\{3\},\ldots$ are infinitely many different ones. Together both facts give a countably infinite set.

## All functions
### Infinite supports
Without the condition "almost all", the support can be any subset, also an infinite one. Then a list is no longer possible.

### Diagonal argument for sequences
Suppose all sequences stand in a list. Go along the diagonal and exchange every digit. The new sequence differs from the first one at place 1, from the second one at place 2, and so on. So it is not in the list (Diagonalverfahren).

$$! g(n)=1-f_n(n) $$

@ flip

### Why this does not refute the first case
For functions with finite support the new sequence $g$ may have infinitely many ones. Then it does not belong to the set, and there is no contradiction.

## Deciding on countability
Compare the set with subsets of $\mathbb{N}$.

#1. Find the support and describe the set by subsets.
#2. If all supports are finite, give an injection with powers of two.
#3. Show that there are infinitely many elements.
#4. If all subsets are allowed, use the diagonal argument or Cantor's theorem.
''',
  '4.6': r'''
## Structure of an induction proof
### Chain of steps
An induction proof is a chain of steps: $A(1)\Rightarrow A(2)\Rightarrow A(3)\Rightarrow\ldots$ If only one of these steps is broken, everything behind it is unproved.

@ broken

### Step for every k
The induction step must work for every $k\ge1$, also for the smallest one. A proof that uses a picture of a large group easily forgets the small cases.

@ brokenlink

### Hypothesis for groups
A statement such as "in every group of $n$ persons all have property $E$" speaks about every group of this size. The hypothesis may be used for different groups of size $k$, but only for one group at a time.

## Overlapping groups
### Two groups of size k
Some proofs remove one element from a group of $k+1$, and then another one. This gives two groups of size $k$.

$$! |G_1\cap G_2|=(k+1)-2=k-1 $$

@ groups

### Common element
If the two groups have a common element (gemeinsames Element), it connects them. What the first group shares with this element, the second one shares too.

@ bridge

### Empty intersection
If the intersection is empty (leer), nothing connects the two groups. Each one can have its own property. The formula $k-1$ shows for which $k$ this happens.

@ overlap

## Typical errors in induction
### Checklist for a doubtful proof
Check a doubtful proof for these points.

| Error | Example |
| Missing base case | $n=n+1$ passes the step, but no start is true |
| Step fails for small $k$ | An element is used that does not exist yet |
| Hypothesis used for the wrong size | $A(k+1)$ is already assumed |

### False statement with a correct base case
If a statement is false, there is a first number for which it fails. The step just before this number must contain the error. So test the statement for $n=1,2,3$ and look at the first failure.

## Finding the error
Do not only say that the statement is false. Name the exact place.

#1. Check the base case.
#2. Write down which groups the step uses and how large they are.
#3. Write down which common element the proof needs.
#4. Insert the smallest $k$ and draw the groups.
#5. Say which conclusion fails there, and which step $A(k)\Rightarrow A(k+1)$ is missing.
#6. Explain why all later steps do not help.
''',
  '5.1': r'''
## Group
### Definition of a group
A group (Gruppe) $(G,*)$ is a set $G$ with an operation $*$ that fulfils four conditions, the group axioms (Gruppenaxiome).

### Closure
The result of the operation always lies in the set again (Abgeschlossenheit).

$$! \forall a,b\in G:\ a*b\in G $$

@ closed

### Associativity
Brackets may be moved (Assoziativität). The order of the elements stays the same.

$$! (a*b)*c=a*(b*c) $$

@ brackets

### Neutral element
There is one element $e$ that changes nothing (neutrales Element). It is the same for all $a$.

$$! \exists e\in G\ \forall a\in G:\ a*e=e*a=a $$

@ nothing

### Inverse element
Every element has a partner that leads back to $e$ (inverses Element). The partner must lie in $G$ too.

$$! \forall a\in G\ \exists b\in G:\ a*b=b*a=e $$

@ t4

A group is commutative (abelsch) if additionally $a*b=b*a$ holds.

## Neutral element of common operations
### Neutral elements in a table
The neutral element depends on the operation and must belong to the set.

| Operation | Neutral element |
| $+$ on numbers | 0 |
| $\cdot$ on numbers | 1 |
| Maximum | smallest element, if there is one |
| Minimum | largest element, if there is one |
| $\cup$ on $P(A)$ | $\emptyset$ |

### Finding it by a condition
For an unusual operation, write $a*e=a$ and ask which $e$ fulfils this for all $a$. For the minimum $\min(a,e)=a$ means $e\ge a$. So $e$ would have to be at least as large as every element.

### Intersection
For sets, $X\cap E=X$ means $X\subseteq E$. So look for an element of the power set that contains all others.

@ biggest

## Failing inverses
Many structures have a neutral element, but no inverses. Operations that can only make something larger, or only smaller, have no way back.

With the minimum, $\min(a,b)\le a$ always holds. If $a$ is smaller than the neutral element, no $b$ leads back to it.

@ oneway

## Structures between set and group
A set with a closed and associative operation is a semigroup (Halbgruppe). With a neutral element it is a monoid (Monoid). With inverses it is a group.

@ nested

## Testing a structure
Check the axioms in this order and stop at the first failure if only "group or not" is asked.

#1. Closure: combine two arbitrary elements. Look for a result outside the set.
#2. Associativity: name the known rule or calculate both sides.
#3. Neutral element: solve $a*e=a$. Check that $e$ is the same for all $a$ and lies in the set.
#4. Inverse: solve $a*b=e$ for an arbitrary $a$. Check that $b$ lies in the set.
#5. For "no group", name one element and the axiom that fails.
#6. Name the neutral element even if the structure is no group.
''',
  '5.2': r'''
## Pigeonhole principle
### More objects than boxes
If more objects than boxes are distributed, one box contains at least two objects (Schubfachprinzip). It does not say which box.

@ t0

### General form
If $n$ objects are distributed to $m$ boxes, at least one box contains $n/m$ objects, rounded up.

$$! \text{at least }\left\lceil\frac{n}{m}\right\rceil\text{ objects in one box} $$

@ rounded

### Guaranteed number
How many objects are necessary so that one box surely contains $r$ objects? Imagine the worst case: every box contains exactly $r-1$ objects. Then one more object is enough.

$$! n=m\,(r-1)+1 $$

With 4 boxes and $r=3$ these are $4\cdot2+1=9$ objects.

@ worst

### Objects and boxes
The most important step is the choice. The objects (Objekte) are the things that are distributed, for example people. The boxes (Schubfächer) are the possible values, for example the colours of their shirts.

@ shirts

## Selections without order
### Definition of a combination
In a selection without order (Kombination) only the chosen things matter, not their sequence.

@ same

### Without repetition
Each thing can be chosen at most once. The number of ways to choose $k$ of $n$ things is the binomial coefficient (Binomialkoeffizient).

$$! \binom{n}{k}=\frac{n!}{k!\,(n-k)!}=\frac{n(n-1)\cdots(n-k+1)}{k!} $$

The numerator counts ordered selections. Each selection appears there $k!$ times, so we divide.

@ orders

### With repetition
Now a kind may be chosen several times. Write $k$ stars for the chosen things and $n-1$ bars that separate the $n$ kinds. Every selection is one arrangement of stars and bars.

@ stars

$$! \binom{n+k-1}{k} $$

For 4 kinds and 2 choices the number is $\binom{5}{2}=10$.

## Restrictions
### At most and at least
Words like "at most" and "at least" restrict the selection.

### Counting the opposite
Often the forbidden cases are easier to count (Gegenereignis).

$$! \text{allowed}=\text{all}-\text{forbidden} $$

"At most two of the same kind" among three things forbids only one pattern: all three are of the same kind. For each kind there is exactly one such selection.

@ opposite

## Choosing the method
Answer three questions about the task.

#1. Is something guaranteed ("at least two in the same …")? Then name the objects and the boxes and use the pigeonhole principle.
#2. Is something counted? Decide whether the order matters.
#3. Decide whether repetition is allowed.
#4. Insert $n$ for the number of kinds and $k$ for the number of choices.
#5. For a restriction, count all selections and subtract the forbidden ones.
#6. Test the formula with very small numbers and a complete list.
''',
  '5.3': r'''
## Subgroup
### Definition of a subgroup
A subgroup (Untergruppe) $H$ of a group $(G,*)$ is a subset that is itself a group with the same operation.

@ insideG

### What is inherited
Associativity holds in $G$ for all elements, so it also holds in $H$. Three things are left to check.

- $H$ contains the neutral element of $G$.
- $H$ is closed (abgeschlossen): with $a,b\in H$ also $a*b\in H$.
- With $a\in H$ also its inverse lies in $H$.

@ nested

## Subgroup criterion
### One condition instead of three
The three points can be united to one condition (Untergruppenkriterium). $H$ must not be empty.

$$! H\ne\emptyset\quad\text{and}\quad a,b\in H\Rightarrow a*b^{-1}\in H $$

### Why it is enough
With $b=a$ we get $a*a^{-1}=e\in H$. With $a=e$ we get $b^{-1}\in H$. Then $a*b=a*(b^{-1})^{-1}$ also lies in $H$.

### Form for addition
In an additive group the inverse of $b$ is $-b$. The criterion becomes $a-b\in H$.

### Form for multiplication
In a multiplicative group the inverse of $b$ is $\frac{1}{b}$. The criterion becomes $\frac{a}{b}\in H$. The set must not contain 0.

## Typical sets
### Form of the elements
Describe the elements of $H$ by a form with a letter. Then the calculation is short.

| Set | Form of an element |
| Multiples of 5 | $5k$ with $k\in\mathbb{Z}$ |
| Fractions | $\frac{p}{q}$ with $p,q\in\mathbb{Z}$, $q\ne0$ |
| Complex numbers with $\|z\|=1$ | $z\cdot\bar{z}=1$ |

### Sets with one direction
A subset with only positive elements is closed under addition, but the inverses are missing. So closure alone is not enough.

@ oneSide

### Condition with the modulus
For complex numbers the modulus (Betrag) of a product is the product of the moduli. A condition on $|z|$ can be tested with this rule.

$$! |z\cdot w|=|z|\cdot|w|,\qquad\left|\frac{z}{w}\right|=\frac{|z|}{|w|} $$

@ unitcircle

## Testing a subset
First name the operation and its neutral element in $G$.

#1. Check whether the neutral element lies in $H$. If not, $H$ is no subgroup.
#2. Take two arbitrary elements of $H$ and write them in their form.
#3. Calculate $a-b$ or $\frac{a}{b}$.
#4. Bring the result into the form of the elements of $H$.
#5. If this fails, give two concrete elements whose result lies outside.
''',
  '5.4': r'''
## Ring
A ring (Ring) has two closed operations. Addition forms a commutative group (abelsche Gruppe). Multiplication is associative and distributes over addition. This course allows rings without a multiplicative identity.

@ laws

## Distributive laws
The distributive laws (Distributivgesetze) apply on both sides.

$$! a(b+c)=ab+ac $$

$$! (a+b)c=ac+bc $$

@ rectangle

## Additive identity
The additive identity (Nullelement) leaves every element unchanged under the first operation. Call it $e$. If the operation is union, $e$ must add no elements, so it is the empty set.

$$! a\cup\varnothing=a $$

@ addnothing

## Additive inverse
An additive inverse (additives Inverses) brings an element back to the additive identity. For ordinary addition, $4+(-4)=0$. For union, a nonempty set cannot return to the empty set because union never removes an element.

@ union

## Multiplicative identity
A multiplicative identity (Einselement) must leave every element unchanged on both sides. For intersection on the power set of $A$, this is $A$ itself. Every allowed subset $X$ is already inside $A$.

$$! X\cap A=A\cap X=X $$

@ cutwhole

## Ring test
Use the actual operations given, even when addition means maximum or union.

#1. Check both operations for closure.
#2. Apply 5.1 to the first operation. Record its identity and the inverse of each element. Check commutativity.
#3. Check associativity of the second operation and both distributive laws.
#4. Look for a two-sided multiplicative identity separately. Give a counterexample for each failed classification.

## Field
### Definition of a field
A field (Körper) is a ring with commutative multiplication, an identity distinct from zero and an inverse for every nonzero element.

@ nested

### Multiplicative inverse
A multiplicative inverse (multiplikatives Inverses) gives the multiplicative identity when multiplied by the original element. Whether the inverse belongs to the set matters. For example, the inverse of 2 exists in the rational numbers but is missing from the integers.

@ reciprocal

### Field test
Only a ring can pass the field test (Körpertest).

#1. Check that multiplication commutes and that the two identities exist and differ.
#2. For arbitrary nonzero $a$, solve $ab=1$. Check that $b$ belongs to the set.
#3. One missing inverse rules out a field even if the ring test passed.
''',
  '5.5': r'''
## Ordered field
### Field with an order
In a field (Körper) you can add, subtract, multiply and divide. An ordered field (angeordneter Körper) also has a total order that fits these operations. Examples are $\mathbb{Q}$ and $\mathbb{R}$.

@ which

### Order axioms
Two rules connect the order with the operations (Anordnungsaxiome).

$$! a\le b\Rightarrow a+c\le b+c $$

$$! a\ge0\land b\ge0\Rightarrow a\cdot b\ge0 $$

@ shift

### Three cases
For every $a$ exactly one of these cases holds (Trichotomie): $a>0$, $a=0$ or $a<0$. Most proofs split into these cases.

@ cases

## Simple consequences
### Facts that need a proof
Nothing else may be used without a proof. The following facts are needed most often.

### Changing the sign
If $a<0$, add $-a$ to both sides. This gives $0<-a$.

$$! a<0\iff-a>0 $$

@ mirror

### Minus times minus
In every field $(-a)\cdot(-b)=a\cdot b$ holds. So $a$ and $-a$ have the same square.

$$! (-a)^{2}=a^{2} $$

@ square

### No zero divisors
In a field a product is zero only if one factor is zero (Nullteilerfreiheit). So a product of two numbers that are not zero is not zero either.

$$! a\cdot b=0\iff a=0\lor b=0 $$

@ zerotable

## Squares
### Square is never negative
A square (Quadrat) is never negative, because one of the numbers $a$ and $-a$ is always at least 0.

@ t0

### The number one
The number 1 is a square, because $1=1\cdot1$. In a field $1\ne0$ holds. Both facts together decide on which side of 0 it lies.

@ rightofzero

### Fields without an order
In $\mathbb{C}$ the equation $i^{2}=-1$ holds. The square of $i$ would be negative. So $\mathbb{C}$ cannot be an ordered field.

## Strict inequality
$a>0$ means $a\ge0$ and $a\ne0$. A strict inequality therefore needs two arguments: the axiom gives $\ge$, and the missing zero divisors exclude $=$.

## Proof in an ordered field
Only use axioms and facts that have been proved.

#1. Write down the assumption and the target.
#2. Split into the cases $a>0$, $a=0$, $a<0$ if the sign is unknown.
#3. In the negative case work with $-a$ instead of $a$.
#4. Apply the axiom for products to the positive numbers.
#5. Exclude the value 0 if a strict sign is demanded.
#6. Name the rule that you used in each line.
''',
  '5.6': r'''
## Counting sequences
### Order and repetition
A PIN, a code or a word is a sequence (Folge) of signs at fixed places. The order matters: 12 and 21 are different. A zero at the beginning is a sign like every other one.

@ twelve

### Product rule
If a choice is made in several steps, the numbers of possibilities are multiplied (Produktregel).

$$! n_1\cdot n_2\cdot\ldots\cdot n_k $$

@ t0

## Sequences with repetition
If every sign may be used again, each of the $k$ places has all $n$ possibilities (Variation mit Wiederholung).

$$! n^{k} $$

There are $5^{3}=125$ words with three letters from five letters.

@ places

## Sequences without repetition
If all signs must be different, every step has one possibility less (Variation ohne Wiederholung).

$$! n\cdot(n-1)\cdots(n-k+1)=\frac{n!}{(n-k)!} $$

There are $5\cdot4\cdot3=60$ words with three different letters from five letters.

@ less

## Exactly m different signs
### Two steps of the choice
"Exactly two different signs" is a condition for the whole sequence. Divide the choice into two steps.

@ twosteps

### Choosing the signs
First choose which signs appear. Their order does not matter here, so use the binomial coefficient (Binomialkoeffizient).

$$! \binom{n}{2}=\frac{n(n-1)}{2} $$

@ which

### Distributing them
Then every place gets one of the two signs. This gives $2^{k}$ sequences. But two of them use only one sign, for example AAAA and BBBB. They must be subtracted.

$$! \binom{n}{2}\cdot(2^{k}-2) $$

For words with three letters from five letters this is $10\cdot(8-2)=60$.

@ twoSigns

### Exactly and at most
"At most two" also contains the sequences with one sign. Read the word exactly before you subtract or add.

@ atmost

## Finding the number
Answer the questions in this order.

#1. How many places $k$ and how many signs $n$ are there?
#2. Does the order matter? For a code the answer is yes.
#3. May signs be repeated? Choose $n^{k}$ or the falling product.
#4. For "exactly", first choose the signs and then distribute them.
#5. Subtract the sequences that do not use all chosen signs.
#6. Check that your number is not larger than $n^{k}$.
''',
  '5.7': r'''
## Choosing a team
### Binomial coefficient
A team (Mannschaft) is a selection without order. The number of ways to choose $k$ of $n$ persons is the binomial coefficient (Binomialkoeffizient).

$$! \binom{n}{k}=\frac{n!}{k!\,(n-k)!} $$

### Remaining persons
Choosing the team also fixes the rest. So $\binom{n}{k}=\binom{n}{n-k}$.

@ rest

## Several teams
### One team after the other
Teams are chosen one after the other. After the first team fewer persons are left.

@ left

### Product of the choices
Multiply the numbers of possibilities (Produktregel). For a team of 2 and a team of 3 from 9 persons:

$$! \binom{9}{2}\cdot\binom{7}{3}=36\cdot35=1260 $$

The persons who are left need no choice.

@ twoTeams

### Order of the choices
It does not matter which team is chosen first: $\binom{9}{3}\cdot\binom{6}{2}=84\cdot15=1260$ gives the same.

@ either

## Teams that can be told apart
### Definition of distinguishable teams
Two teams are distinguishable (unterscheidbar) if they have different sizes, names or numbers. Then every choice in sequence is really a different result.

@ swap

### Equal teams without names
If $m$ teams have the same size and no names (ununterscheidbar), the sequence of the choices creates the same division several times. The $m$ teams can be written in $m!$ orders. So divide by $m!$.

@ twice

$$! \frac{\binom{n}{k}\cdot\binom{n-k}{k}\cdots\binom{k}{k}}{m!}\qquad(n=m\cdot k) $$

For 4 persons in two pairs this is $\frac{6\cdot1}{2}=3$. A list confirms it: AB|CD, AC|BD, AD|BC.

### Mixed sizes
Divide only for teams with the same size. A team of 4 and a team of 3 can never be exchanged.

## Solving a team task
Imagine how the choice is made and what the result looks like.

#1. Write down the number of persons and the size of each team.
#2. Choose the teams one after the other. The upper number falls by the size of the team before.
#3. Multiply the binomial coefficients.
#4. Look for teams with the same size and without names.
#5. Divide by the factorial of their number.
#6. Test the method with 4 persons and a complete list.
''',
  '6.1': r'''
## Partition of a set
A partition (Partition, Zerlegung) divides a set into subsets, called blocks (Blöcke). Three conditions must hold:

- No block is empty.
- Two different blocks have no common element.
- Together the blocks contain all elements.

The blocks have no names and no order. $\{1,2\},\{3\}$ and $\{3\},\{1,2\}$ are the same partition.

@ conditions

## Stirling number of the second kind
### Definition of the Stirling number
The Stirling number (Stirling-Zahl zweiter Art) $S(n,k)$ is the number of partitions of a set with $n$ elements into exactly $k$ blocks.

@ partition

### Simple values
Some values follow directly from the meaning.

- $S(n,1)=1$: all elements are together.
- $S(n,n)=1$: each element is alone.
- $S(n,k)=0$ for $k>n$: there are not enough elements.
- $S(n,2)=2^{n-1}-1$.

@ edges

### Formula for the calculation
The formula adds and subtracts terms with alternating signs.

$$! S(n,k)=\frac{1}{k!}\sum_{j=0}^{k}(-1)^{k-j}\binom{k}{j}j^{n} $$

The term for $j=0$ is 0 for $n\ge1$. The last term, $j=k$, always has a plus sign. For $S(4,2)$:

$$ S(4,2)=\frac{1}{2}\left(-2\cdot1^{4}+1\cdot2^{4}\right)=\frac{14}{2}=7 $$

### Meaning of the factor
The sum counts the distributions to $k$ boxes with names, without an empty box. Without names, every partition was counted $k!$ times. So the formula divides by $k!$.

@ names

## Balls and boxes
### Boxes as blocks
Different balls (Bälle) in identical boxes (Kisten) are a partition. A box with its balls is a block.

@ boxes

### No empty box
If no box may stay empty, there are exactly as many blocks as boxes. The number is $S(n,k)$.

@ twoboxes

### Empty boxes allowed
Now the number of filled boxes can be anything from 1 to $k$. Identical empty boxes cannot be told apart. So add the cases (Summenregel).

$$! S(n,1)+S(n,2)+\ldots+S(n,k) $$

@ sumcases

## Solving a distribution task
Decide first what can be told apart.

#1. Check: are the objects different and the boxes identical? Only then use Stirling numbers directly.
#2. Ask whether empty boxes are allowed.
#3. Choose one number $S(n,k)$ or the sum over all possible numbers of filled boxes.
#4. Write out all terms of the formula with their signs, then calculate.
#5. Check that the result is a whole number.
''',
  '6.2': r'''
## Divisibility
### Definition of divides
A number $p$ divides (teilt) $n$ if $n=k\cdot p$ with $k\in\mathbb{Z}$. Short: $p\mid n$.

### Multiples and sums
If two numbers are multiples of $p$, their sum and their difference are too. A multiple of $p$ stays one if it is multiplied by a whole number.

$$! p\mid x\land p\mid y\Rightarrow p\mid ux+vy $$

@ steps

### One divisible part
Let $p\mid x$. Then the sum $x+y$ is divisible exactly if $y$ is divisible. The part $x$ does not change the remainder.

$$! p\mid x\Rightarrow(p\mid x+y\iff p\mid y) $$

For $p=5$: $10+7$ is not divisible by 5, because 10 is and 7 is not.

@ parts

## Prime number
### Two positive divisors
A prime number (Primzahl) has exactly two positive divisors, 1 and itself. So it cannot be divided among several factors.

@ norectangle

### Euclid's lemma
If a prime divides a product, it divides at least one factor (Lemma von Euklid).

$$! p\mid x\cdot y\Rightarrow p\mid x\lor p\mid y $$

@ t0

For a number that is not prime this can fail: $6\mid 4\cdot9$, but 6 divides neither 4 nor 9.

### Product without a divisible factor
Read in the other direction: if $p$ divides neither $x$ nor $y$, it does not divide $x\cdot y$.

## True, false or conditional
### Three possible answers
In a task with letters some properties are given and others are open. There are three possible answers.

| Answer | Meaning |
| Always true | Follows for all permitted values |
| Always false | Impossible for all permitted values |
| Conditionally true | Depends on a letter without information |

### Finding the condition
The condition (Bedingung) must be necessary and sufficient. It names exactly those values for which the statement is true. Example: $p\nmid y$ is given. Then $p\mid m\cdot y$ holds exactly if $p\mid m$.

### Common factor
Several terms with the same factor are taken together before you use Euclid's lemma: $my+ny=(m+n)\cdot y$. The condition then concerns the whole sum $m+n$, not $m$ and $n$ alone.

@ rectangle

## Examining an expression
Simplify until only one product is left.

#1. Mark all letters that are divisible by $p$ and those that are not.
#2. Leave out all terms that contain a divisible factor.
#3. If nothing remains, the statement is always true.
#4. Otherwise take out a common factor.
#5. Apply Euclid's lemma. A factor that is not divisible can be left out.
#6. If a letter without information remains, state the condition. If only factors that are not divisible remain, the statement is always false.
''',
  '6.3': r'''
## Meaning of a recursion
A recursion formula (Rekursionsformel) calculates a number from numbers for smaller sets. It can be proved by counting: both sides count the same things.

$$! S(n,k)=S(n-1,k-1)+k\cdot S(n-1,k) $$

$S(n,k)$ is the number of partitions of $n$ elements into $k$ blocks, see 6.1.

## Proof by counting
### One special element
The idea of a combinatorial proof (kombinatorischer Beweis) is to look at one special element. All partitions are divided into cases according to its position.

### Two cases
Look at the last element $n$. Either it is alone in its block, or it has company. Both cannot happen at the same time, and there is no third possibility.

@ cases

### Sum rule
If cases exclude each other and cover everything, their numbers are added (Summenregel).

@ apart

### Product rule
If a result is made in two independent steps, their numbers are multiplied (Produktregel).

@ rows

## Removing an element
### Remaining elements and blocks
Take the element $n$ away and look at what is left. The number of remaining elements is $n-1$ in both cases. The number of remaining blocks is different.

### Element alone
If $\{n\}$ is a block of its own, this block disappears completely. The other elements form one block less.

@ gone

### Element with others
If $n$ lies in a larger block, this block stays when $n$ is removed. All $k$ blocks remain nonempty.

@ stays

### Way back
A counting argument needs the way back as well. Count in how many ways $n$ can be put back. If it was alone, there is only one way. If not, it can go into any of the existing blocks.

@ threeways

## Example with small numbers
### Three elements in two blocks
The three partitions of $\{1,2,3\}$ into two blocks are $\{1,2\},\{3\}$ and $\{1,3\},\{2\}$ and $\{1\},\{2,3\}$. In the first one 3 is alone. In the other two, 3 was added to the partition $\{1\},\{2\}$. So $S(3,2)=1+2\cdot1=3$.

@ allthree

### Table of Stirling numbers
Each entry is calculated from the row above: the number to the upper left plus $k$ times the number directly above.

| $n$ | $k=1$ | $k=2$ | $k=3$ | $k=4$ |
| 1 | 1 | | | |
| 2 | 1 | 1 | | |
| 3 | 1 | 3 | 1 | |
| 4 | 1 | 7 | 6 | 1 |

@ triangle

## Writing the proof
Use words for the ideas and formulas for the numbers.

#1. Say what $S(n,k)$ counts and choose the special element.
#2. Name the two cases and why they are complete and exclusive.
#3. For each case, describe what remains after the removal.
#4. Count the ways back and multiply.
#5. Add both numbers with the sum rule.
''',
  '6.4': r'''
## Counting a union
$|A|$ is the number of elements of a finite set $A$. Common elements are counted twice in $|A|+|B|$. They must be subtracted once.

$$! |A\cup B|=|A|+|B|-|A\cap B| $$

@ twoSets

## Inclusion–exclusion for three sets
### Formula for three sets
The principle of inclusion and exclusion (Siebformel, Inklusion–Exklusion) corrects the count step by step.

$$! |A\cup B\cup C|=|A|+|B|+|C|-|A\cap B|-|A\cap C|-|B\cap C|+|A\cap B\cap C| $$

### Why the last term is added
An element in all three sets is counted three times by the single sets. The three intersections remove it three times. So it has to be added once again.

@ three

### Pattern of the signs
Single sets have a plus, intersections of two sets a minus, intersections of three sets a plus. With more sets the signs continue to alternate.

@ alternate

## Exactly and at least
### Only in two of the sets
"5 like tea and coffee" includes those who also like milk. $|A\cap B|$ always contains the triple intersection (Dreifachschnitt).

$$! \text{only in }A\text{ and }B:\ |A\cap B|-|A\cap B\cap C| $$

@ lens

### Diagram
In a Venn diagram (Venn-Diagramm) start in the middle and go outwards. Each area gets the number that is still missing.

@ inside

## Unknown number
### Seven known numbers
The formula contains eight numbers. If seven are known, the eighth can be calculated.

### All belong to one set
"Everybody takes at least one" means that the union contains all persons. Then $|A\cup B\cup C|$ is the total number. If some take none, subtract them from the total number first.

@ outside

### Example with numbers
Of 40 people 25 like tea, 20 coffee and 10 milk. 8 like tea and coffee, 5 tea and milk, 3 all three. Everybody likes something. How many like coffee and milk?

$$ 40=25+20+10-8-5-x+3\Rightarrow x=5 $$

@ filled

## Solving a task with three sets
Translate every number before you calculate.

#1. Name the sets with letters.
#2. Assign each number to a set, an intersection or the union.
#3. Write the formula with all signs and insert the numbers. Use $x$ for the unknown one.
#4. Solve the equation.
#5. Check: $x$ is not negative, not larger than its single sets and not smaller than the triple intersection.
''',
  '6.5': r'''
## Arrangements with fewer persons than seats
$m$ persons take $n$ different seats, $n\ge m$. The first one has $n$ possibilities, the next one $n-1$, and so on (Variation ohne Wiederholung).

$$! n\cdot(n-1)\cdots(n-m+1)=\frac{n!}{(n-m)!} $$

Some seats stay empty. They may be used after the break too.

@ seats

## Fixed point
### Same place as before
A person who sits on the old seat again is a fixed point (Fixpunkt). An arrangement without a fixed point is a derangement (fixpunktfreie Anordnung).

@ t0

### Bad events
Let $A_i$ be the set of all arrangements in which person $i$ sits on the old seat. An arrangement is allowed if it lies in none of these sets. It may lie in several of them at the same time, so the sets overlap.

@ overlap

## Inclusion–exclusion
### All minus the forbidden ones
The number of allowed arrangements is the total number minus the size of a union. The principle from 6.4 (Siebformel) gives alternating signs.

$$! \text{allowed}=\text{all}-\sum|A_i|+\sum|A_i\cap A_j|-\ldots $$

### Size of one intersection
If $j$ certain persons sit on their old seats, these $j$ seats are taken. The other $m-j$ persons choose from $n-j$ seats. It is not important what they do, even if some of them also return to the old seat.

$$! \frac{(n-j)!}{(n-m)!} $$

@ fixed

### Number of intersections
There are $\binom{m}{j}$ ways to choose the $j$ persons who stay. All these intersections have the same size. So each sum becomes one product.

@ terms

## Small example
Two persons A and B sit on three seats 1, 2, 3. A was on 1 and B on 2.

- All arrangements: $3\cdot2=6$.
- One person on the old seat: $\binom{2}{1}\cdot2=4$.
- Both on the old seats: $\binom{2}{2}\cdot1=1$.

So $6-4+1=3$ arrangements are allowed. The list confirms it: A on 2 and B on 1, A on 2 and B on 3, A on 3 and B on 1.

## Developing the formula
Build the formula from its meaning.

#1. Write the number of all arrangements. This is the term for $j=0$.
#2. Define the bad events $A_i$.
#3. Calculate the size of an intersection of $j$ events.
#4. Multiply by the number of ways to choose the $j$ persons.
#5. Give each term the sign $(-1)^{j}$.
#6. Write the sum from $j=0$ to $m$ and test it with small numbers.
''',
  '6.6': r'''
## Positional numeral system
### Value of a place
In a positional system (Stellenwertsystem) the value of a digit depends on its place. The base $b$ (Basis) says how many digits there are and how fast the values grow.

$$! (d_k\ldots d_1d_0)_b=d_k\cdot b^{k}+\ldots+d_1\cdot b+d_0 $$

### Digits
In the system with base $b$ only the digits $0,1,\ldots,b-1$ are used. The number $b$ itself is always written as 10.

| System | Base | Digits | Place values |
| Binary (Dualsystem, Binärsystem) | 2 | 0, 1 | 1, 2, 4, 8, 16, 32 |
| Ternary (Dreiersystem, Ternärsystem) | 3 | 0, 1, 2 | 1, 3, 9, 27 |
| Base five (Fünfersystem) | 5 | 0 to 4 | 1, 5, 25, 125 |

@ places

## Division with remainder
### Quotient and remainder
Every whole number can be divided by $b$ with a remainder (Division mit Rest). The remainder is smaller than $b$.

$$! n=q\cdot b+r,\qquad0\le r<b $$

@ groups

### Last digit
The remainder $r$ is the last digit of $n$ in base $b$, because all other places are multiples of $b$. The quotient $q$ contains the digits in front of it.

@ split

## Converting to another base
### Digits from the remainders
Repeat the division with the quotient. Each remainder gives one digit, from the right to the left (Restverfahren).

#1. Divide the number by $b$. Write down quotient and remainder.
#2. Divide the quotient by $b$ again.
#3. Stop when the quotient is 0.
#4. Read the remainders from the bottom to the top.

For 23 in base 4:

| Division | Remainder |
| $23=5\cdot4+3$ | 3 |
| $5=1\cdot4+1$ | 1 |
| $1=0\cdot4+1$ | 1 |

The result is $(113)_4$.

@ divisions

### Second way with place values
Find the largest place value that fits into the number. Take it as often as possible and continue with the rest. For 23 in base 4: once 16, rest 7. Once 4, rest 3. Three times 1.

## Converting back
Multiply every digit by its place value and add. This is also the check: $(113)_4=1\cdot16+1\cdot4+3\cdot1=23$.

Also check that no digit is as large as the base. If one is, a division was stopped too early.

@ placevalue
''',
  '7.1': r'''
## Complex number
### Imaginary unit
A complex number (komplexe Zahl) has the form $z=a+bi$ with real numbers $a,b$. The imaginary unit (imaginäre Einheit) fulfils $i^{2}=-1$.

@ plane

### Real and imaginary part
$a$ is the real part (Realteil) and $b$ the imaginary part (Imaginärteil). In the complex plane (Gaußsche Zahlenebene) $z$ is the point $(a,b)$.

@ t0

### Calculating with complex numbers
Calculate as usual with brackets and replace $i^{2}$ by $-1$. For example, $(2+i)(1+3i)=2+6i+i+3i^{2}=-1+7i$.

@ multiply

### Conjugate and modulus
The conjugate (konjugiert komplexe Zahl) changes the sign of the imaginary part. The modulus (Betrag) is the distance from 0.

$$! \bar{z}=a-bi,\qquad|z|=\sqrt{a^{2}+b^{2}},\qquad z\cdot\bar{z}=|z|^{2} $$

@ mirror

### Inverse
To divide by $z$, multiply the numerator and the denominator by $\bar{z}$. Then the denominator is real.

$$! z^{-1}=\frac{\bar{z}}{|z|^{2}}\qquad(z\ne0) $$

For $z=1+2i$ this gives $z^{-1}=\frac{1-2i}{5}=\frac{1}{5}-\frac{2}{5}i$.

@ inverse

## Polar coordinates
### Distance and angle
Polar coordinates (Polarkoordinaten) describe $z$ by its distance $r$ from 0 and its angle $\varphi$ to the positive real axis.

$$! z=r\,(\cos\varphi+i\sin\varphi),\qquad r=|z| $$

@ polar

### Finding the angle
For $a\ne0$ the tangent of $\varphi$ is $\frac{b}{a}$. Calculate the angle and look at the quadrant of the point. For $-1+\sqrt{3}\,i$ the point lies at the upper left, $r=2$ and $\varphi=\frac{2\pi}{3}$.

@ quadrant

### Multiplication as a movement
Lengths are multiplied and angles are added. So multiplication by $z$ is a rotation by $\varphi$ and a stretching by $r$ (Drehstreckung).

$$! |z\cdot w|=|z|\cdot|w|,\qquad\text{angle}(z\cdot w)=\text{angle}(z)+\text{angle}(w) $$

@ turn

### Powers
For a power, take the power of the length and the multiple of the angle.

$$! z^{n}=r^{n}\,(\cos n\varphi+i\sin n\varphi) $$

For small exponents you can also square several times: $z^{4}=(z^{2})^{2}$.

@ powers

## Quadratic equation
### Completing the square
In $\mathbb{C}$ every quadratic equation (quadratische Gleichung) $w^{2}+pw+q=0$ has solutions. Complete the square (quadratische Ergänzung).

$$! \left(w+\frac{p}{2}\right)^{2}=\frac{p^{2}}{4}-q $$

If the right side is a negative number $-d$, its square roots are $\pm i\sqrt{d}$.

### Linear factors
If $w_1,w_2$ are the solutions, the polynomial is the product of linear factors (Linearfaktoren).

$$! w^{2}+pw+q=(w-w_1)(w-w_2) $$

For $w^{2}-4w+13=0$ we get $(w-2)^{2}=-9$, so $w=2\pm3i$.

## Working with a complex number
The form decides how easy a calculation is.

#1. For sums, conjugates and inverses use $a+bi$.
#2. For products and high powers use polar coordinates.
#3. Draw the point before you determine its angle.
#4. For an equation, complete the square and take both roots.
#5. Check solutions by inserting them, and the factors by multiplying them.
''',
  '7.2': r'''
## Vector space
A vector space (Vektorraum) is a set of vectors that can be added and multiplied by numbers. In $\mathbb{R}^{3}$ both happen in each component.

$$ (1,2,0)+3\cdot(0,1,1)=(1,5,3) $$

@ addmultiply

## Subspace
### Three conditions for a subspace
A subspace (Unterraum, Untervektorraum) is a subset $U$ of a vector space that is a vector space itself. Three conditions must hold.

- $U$ contains the zero vector (Nullvektor).
- With $u,v\in U$ also $u+v\in U$.
- With $u\in U$ and $\lambda\in\mathbb{R}$ also $\lambda u\in U$.

@ line

### Picture of a subspace
In $\mathbb{R}^{3}$ the subspaces are the zero point, lines through 0, planes through 0 and the whole space. A plane beside 0 is not a subspace.

@ origin

### Sets given by equations
If all equations have only multiples of the variables on the left and 0 on the right (homogen), the solutions form a subspace. If a number other than 0 stands on the right, the zero vector is missing.

@ rightside

## Basis and dimension
### As few vectors as possible
A basis describes a subspace with as few vectors as possible.

@ dims

### Spanning vectors
Vectors span (erzeugen) $U$ if every element of $U$ is a linear combination (Linearkombination) of them: a sum of multiples.

@ reach

### Linearly independent
Vectors are linearly independent (linear unabhängig) if none of them is superfluous. Only the combination with all factors 0 gives the zero vector.

### Definition of basis and dimension
A basis (Basis) spans $U$ and is linearly independent. The number of its vectors is the dimension (Dimension).

$$! \dim U=\text{number of vectors in a basis} $$

## Finding a basis from equations
Every independent equation takes away one freedom. The free variables give the basis vectors.

@ parameters

#1. Solve the equations for as few variables as possible.
#2. Call the other variables free and name them $s,t$.
#3. Write the general vector only with $s$ and $t$.
#4. Separate it into one vector for $s$ and one for $t$.
#5. These vectors span $U$. They are independent, because each free variable stands alone in one component.

For $x+3y-z=0$ take $y=s$ and $z=t$, so $x=-3s+t$. The general vector is $s(-3,1,0)+t(1,0,1)$. The dimension is 2.

## Checking a subset
Start with the easiest test.

#1. Insert the zero vector. If it does not fulfil the equations, the set is no subspace.
#2. Take two vectors of the set and add them. Insert the sum into the equations.
#3. Do the same with a multiple.
#4. For a subspace, find a basis and count its vectors.
#5. Insert the basis vectors into the original equations as a check.
''',
  '7.3': r'''
## Equations in the complex numbers
### Number of solutions
In $\mathbb{C}$ an equation of degree $n$ has exactly $n$ solutions if multiple ones are counted several times (Fundamentalsatz der Algebra).

@ count

### Square root of a negative number
The equation $z^{2}=-d$ with $d>0$ has two solutions, because $(i\sqrt{d})^{2}=-d$.

$$! z^{2}=-d\iff z=\pm i\sqrt{d} $$

@ updown

### Quadratic equation
Complete the square (quadratische Ergänzung), then take the root. If the coefficients are real, two solutions that are not real are conjugates of each other.

For $z^{2}-6z+10=0$ we get $(z-3)^{2}=-1$, so $z=3\pm i$.

@ pair

### Linear factors
Each solution $z_k$ gives a factor $(z-z_k)$, called a linear factor (Linearfaktor).

$$ z^{2}-6z+10=(z-3-i)(z-3+i) $$

## Roots of a complex number
### Polar form of the equation
For $z^{n}=w$ use polar coordinates (Polarkoordinaten). Write $w=R\,(\cos\alpha+i\sin\alpha)$.

### Length of the roots
The power multiplies lengths. So all solutions have the same length, the real $n$-th root of $R$.

$$! |z|=\sqrt[n]{R} $$

@ samecircle

### Angles of the roots
The power multiplies the angle by $n$. But an angle is only fixed up to full turns of $2\pi$. After dividing by $n$ these turns give different angles.

$$! \varphi_k=\frac{\alpha+2\pi k}{n},\qquad k=0,1,\ldots,n-1 $$

@ thirds

### Position of the roots
The $n$ solutions form a regular polygon on a circle around 0. The distance between two neighbours is always the angle $\frac{2\pi}{n}$.

@ roots

## Changing to the form a + bi
Use $a=r\cos\varphi$ and $b=r\sin\varphi$. These values are needed most often.

| Angle | $\cos$ | $\sin$ |
| $\frac{\pi}{6}$ | $\frac{\sqrt{3}}{2}$ | $\frac{1}{2}$ |
| $\frac{\pi}{4}$ | $\frac{\sqrt{2}}{2}$ | $\frac{\sqrt{2}}{2}$ |
| $\frac{\pi}{3}$ | $\frac{1}{2}$ | $\frac{\sqrt{3}}{2}$ |
| $\frac{\pi}{2}$ | 0 | 1 |

For other quadrants the numbers are the same, only the signs change. Left of the imaginary axis the cosine is negative, below the real axis the sine is negative.

@ triangle

## Solving a power equation
Do not calculate with $(a+bi)^{n}$, but with lengths and angles.

#1. Draw the right side $w$ and read off $R$ and $\alpha$.
#2. Calculate the $n$-th root of $R$.
#3. Calculate the first angle $\frac{\alpha}{n}$.
#4. Add $\frac{2\pi}{n}$ until you have $n$ angles.
#5. Change every solution to the form $a+bi$.
#6. Check one solution by taking its power.

For $z^{2}=9i$ the length is 3 and the angles are $\frac{\pi}{4}$ and $\frac{5\pi}{4}$.
''',
  '7.4': r'''
## Linear combination
### Sum of multiples
A linear combination (Linearkombination) of vectors is a sum of multiples: $\lambda_1v_1+\ldots+\lambda_kv_k$. The numbers $\lambda_i$ are called coefficients (Koeffizienten).

@ sum

### Span
The span (Spann, lineare Hülle) contains all linear combinations. It is always a subspace.

$$! \operatorname{span}(v_1,\ldots,v_k)=\{\lambda_1v_1+\ldots+\lambda_kv_k\mid\lambda_i\in\mathbb{R}\} $$

@ t0

## Linear independence
### One representation of the zero vector
Vectors are linearly independent (linear unabhängig) if the zero vector has only one representation, the one with all coefficients 0.

### Superfluous vector
If one vector is a combination of the others, the vectors are dependent (linear abhängig). It can be left out without making the span smaller.

$$! w\in\operatorname{span}(u,v)\Rightarrow\operatorname{span}(u,v,w)=\operatorname{span}(u,v) $$

@ three

### Basis of a span
Leave out superfluous vectors until the rest is independent. The rest is a basis (Basis) of the span, and its number of vectors is the dimension.

## Membership in the span
### One equation for each component
The question "Is $w$ in the span?" is a system of linear equations (lineares Gleichungssystem). Each component gives one equation.

For $w=(5,1,3)$ and $u=(1,0,1)$, $v=(1,1,0)$ the equation $w=\lambda u+\mu v$ gives

$$ \lambda+\mu=5,\qquad\mu=1,\qquad\lambda=3 $$

The last two equations demand $\lambda+\mu=4$. This contradicts the first one, so $w$ does not lie in the span.

@ onplane

### Solution and representation
If the system has a solution, the coefficients are the wanted representation (Darstellung). All equations must be fulfilled, not only the ones used for solving.

## Extending to a basis
### Adding a vector outside the span
An independent list can be extended to a basis of the whole space (Basisergänzung). Add a vector that does not lie in the span so far.

@ extend

### Suitable vectors
Try the unit vectors (Einheitsvektoren) $e_1,e_2,e_3$. At least one of them lies outside the span if the span is not the whole space.

@ unitvectors

### When to stop
In $\mathbb{R}^{n}$ a basis has exactly $n$ vectors. $n$ independent vectors are always a basis.

@ stopat

## Working with a list of vectors
The same system of equations answers all questions.

#1. Set $\lambda_1v_1+\ldots+\lambda_kv_k=0$ and solve. A solution that is not zero shows a superfluous vector.
#2. Leave this vector out and check the rest again.
#3. Count the remaining vectors to get the dimension.
#4. For a given $w$, replace 0 by $w$ and solve again. Check all components.
#5. To extend the list, test unit vectors one after the other.
''',
  '7.5': r'''
## Linear independence
### Definition of linearly independent
Vectors $v_1,\ldots,v_k$ are linearly independent (linear unabhängig) if only the trivial combination gives the zero vector.

$$! \lambda_1v_1+\ldots+\lambda_kv_k=0\Rightarrow\lambda_1=\ldots=\lambda_k=0 $$

### Trivial combination
With all coefficients equal to 0 the result is always the zero vector. So the question is not whether a solution exists, but whether it is the only one.

@ closedway

### Linear dependence
Vectors are linearly dependent (linear abhängig) if there is another solution. Then at least one coefficient is not 0, and the vector belonging to it is a combination of the others.

@ t0

## Special cases
### Judging at once
Some lists can be judged at once.

### Two vectors
Two vectors are dependent exactly if one is a multiple of the other. Compare the quotients of the components. $(2,-1)$ and $(-6,3)$ are dependent, because $(-6,3)=-3\cdot(2,-1)$.

@ sameline

### Zero vector in the list
A list that contains the zero vector is always dependent. Its coefficient can be chosen freely.

@ freefactor

### Too many vectors
In $\mathbb{R}^{n}$ more than $n$ vectors are always dependent. With $n$ or fewer vectors both is possible.

@ threeinplane

### Hidden sum
A vector can be the sum or the difference of others without looking similar. For example, $(3,1,2)=(1,0,1)+(2,1,1)$. No vector is a multiple of another one, but the three are dependent.

@ plane

## System of equations
### Setting up the equations
The definition gives one equation for each component (homogenes Gleichungssystem). For $(1,2)$ and $(3,5)$:

$$ \lambda+3\mu=0,\qquad2\lambda+5\mu=0 $$

From the first equation $\lambda=-3\mu$. The second one becomes $-\mu=0$. So $\mu=0$ and $\lambda=0$, and the vectors are independent.

### Fewer independent equations
If one equation follows from the others, it gives no information. Then there can be fewer real equations than unknowns, and other solutions exist.

## Test with the definition
Even if you see the answer, write the calculation.

#1. Write the combination and set it equal to the zero vector.
#2. Write one equation for each component.
#3. Solve the system with all equations.
#4. If all coefficients must be 0, the vectors are independent.
#5. If one can be chosen freely, choose the value 1 for it and write down the relation.
#6. Check the relation by inserting the vectors.
''',
  '7.6': r'''
## Three properties of a list
Statements about vectors often mix three terms. Keep them apart.

| Term | Question |
| Linearly independent (linear unabhängig) | Is no vector superfluous? |
| Spanning (erzeugend) | Is every vector reached? |
| Basis (Basis) | Are both true? |

@ t0

## Smaller and larger lists
### Opposite behaviour
Independence and spanning behave in opposite ways if the list changes.

@ sizes

### Leaving out a vector
If a relation existed among fewer vectors, it could be extended with the coefficient 0 to the larger list. So every part of an independent list is independent.

@ part

### Adding a vector
A new vector can destroy independence. This happens if it lies in the span of the others. The span itself can only grow or stay equal.

@ grow

### Spanning without a basis
A spanning list may contain superfluous vectors. Then it is no basis. But a basis can be made from it by leaving them out.

@ remove

## Theorems about bases
### Two theorems without a proof
Two theorems are used without a proof here.

### Existence
Every vector space has a basis (Basisexistenzsatz). For infinite dimension this uses the axiom of choice. The space $\{0\}$ has the empty list as its basis.

### Dimension
All bases of a finite-dimensional space have the same number of vectors. Only for this reason can we speak of the dimension (Dimension).

$$! |B|=|B'|=\dim V $$

@ twobases

### Counting in dimension n
In a space of dimension $n$, exactly $n$ vectors that are independent are a basis. The same is true for exactly $n$ vectors that span the space.

@ halfwork

## Two dependent vectors
Let $\lambda v+\mu w=0$ with coefficients that are not both 0. If $\lambda\ne0$, divide by it and get $v=-\frac{\mu}{\lambda}w$. If $\lambda=0$, then $\mu\ne0$ and $w=0$. In both cases one vector is a multiple of the other.

It is not always true that each one is a multiple of the other: $(0,0)=0\cdot(1,2)$, but $(1,2)$ is no multiple of $(0,0)$.

## Judging a statement
Decide first whether you look for a proof or for a counterexample.

#1. Translate the terms with the definition.
#2. Test the statement in $\mathbb{R}^{2}$ with $e_1$ and $e_2$. Also try the zero vector and equal vectors.
#3. If a test fails, write it down as a counterexample.
#4. Otherwise start the proof with an arbitrary combination that is equal to 0.
#5. If a theorem is needed, name it.
''',
  '8.1': r'''
## Polynomials as vectors
### Adding and multiplying polynomials
Polynomials (Polynome) can be added and multiplied by numbers. So they form a vector space, and all terms of linear algebra can be used.

@ column

### Polynomial space
$P_2$ is the space of all polynomials with degree at most 2 (Polynomraum). The zero polynomial belongs to it.

$$! P_2=\{a+bx+cx^{2}\mid a,b,c\in\mathbb{R}\} $$

### Standard basis
The polynomials $1,x,x^{2}$ are the standard basis (Standardbasis). So $\dim P_2=3$, although the highest exponent is 2.

@ three

## Comparing coefficients
### Equal coefficients
Two polynomials are equal exactly if all their coefficients are equal (Koeffizientenvergleich). So one equation between polynomials becomes three equations between numbers.

$$! a+bx+cx^{2}=a'+b'x+c'x^{2}\iff a=a',\ b=b',\ c=c' $$

@ compare

### Zero polynomial
The zero polynomial has all coefficients equal to 0. A polynomial that is zero only at some places is not the zero polynomial.

@ someplaces

## Coordinates in a basis
### Definition of the coordinates
If $B=(b_1,b_2,b_3)$ is a basis, every $p$ has exactly one representation. Its factors are the coordinates (Koordinaten) of $p$ in $B$.

$$! p=\lambda_1b_1+\lambda_2b_2+\lambda_3b_3\iff[p]_B=\begin{pmatrix}\lambda_1\\\lambda_2\\\lambda_3\end{pmatrix} $$

@ coordinates

### Role of the basis
The same polynomial has different coordinates in different bases. The order of the basis vectors decides the order of the coordinates. A basis vector itself always has one coordinate 1 and all others 0.

@ twoorders

### Choosing a simple basis
In the standard basis the coordinates are simply the coefficients. For $p=4-x^{2}$ they are $(4,0,-1)$. A missing power gives a 0.

## Checking a basis
In a space of dimension 3, three independent vectors are already a basis.

#1. Write $\lambda_1b_1+\lambda_2b_2+\lambda_3b_3=0$.
#2. Sort by powers: constant terms, terms with $x$, terms with $x^{2}$.
#3. Set every coefficient equal to 0. This gives three equations.
#4. Show that only $\lambda_1=\lambda_2=\lambda_3=0$ solves them.
#5. Name the reason: three independent vectors in dimension 3 form a basis.

## Calculating coordinates
The same equations appear again, now with another right side.

#1. Set the combination equal to $p$.
#2. Sort by powers and compare the coefficients with those of $p$.
#3. Solve the system. Adding all equations is sometimes a short way.
#4. Write the factors in the order of the basis.
#5. Check: insert the factors and multiply out.

For $b_1=1$, $b_2=1+x$ and $p=5+2x$ in $P_1$ we get $\lambda_2=2$ and $\lambda_1=3$.

@ system
''',
  '8.2': r'''
## Linear map
A map $f\colon V\to W$ between vector spaces is linear (linear) if it respects sums and multiples.

$$! f(u+v)=f(u)+f(v),\qquad f(\lambda v)=\lambda f(v) $$

Both conditions can be united: $f(\lambda u+\mu v)=\lambda f(u)+\mu f(v)$.

@ sumtosum

## Kernel and image
### Two subspaces of a linear map
Two subspaces show what a linear map does.

@ two

### Kernel
The kernel (Kern) contains all vectors that are sent to 0. It is a subspace of the domain $V$.

$$! \ker f=\{v\in V\mid f(v)=0\} $$

@ tozero

### Image
The image (Bild) contains all values. It is a subspace of the codomain $W$. The images of a basis of $V$ span it.

$$! \operatorname{im}f=\{f(v)\mid v\in V\}=\operatorname{span}(f(e_1),\ldots,f(e_n)) $$

@ t2

## Connection with injective and surjective
### Two quick answers
Kernel and image answer both questions without a long proof.

### Injective
If $f(u)=f(v)$, then $f(u-v)=0$. So two vectors with the same value differ by a vector of the kernel.

$$! f\text{ injective}\iff\ker f=\{0\} $$

@ differ

### Surjective
A linear map is surjective if its image is the whole codomain. For this it is enough to compare dimensions.

$$! f\text{ surjective}\iff\dim\operatorname{im}f=\dim W $$

@ fills

## Dimension formula
### Formula of the dimensions
Every dimension of the domain either disappears in the kernel or appears in the image (Dimensionsformel).

$$! \dim\ker f+\dim\operatorname{im}f=\dim V $$

@ split

### Consequence for the size
A linear map from a larger into a smaller space can never be injective. A linear map from a smaller into a larger space can never be surjective.

@ sizes

## Examining a linear map
The example is $f(x,y,z)=(x-z,2x-2z)$.

#1. Linearity: insert $\lambda u+\mu v$ and separate the parts of $u$ and $v$.
#2. Kernel: set every component equal to 0 and solve. Here $x=z$, and $y$ is free.
#3. Write the solution with parameters: $y(0,1,0)+z(1,0,1)$. These vectors are a basis of the kernel.
#4. Image: calculate $f(e_1)=(1,2)$, $f(e_2)=(0,0)$, $f(e_3)=(-1,-2)$.
#5. Leave out superfluous vectors. The basis of the image is $(1,2)$.
#6. Check the dimension formula: $2+1=3$.
#7. Conclude: the kernel is not $\{0\}$ and the image is not $\mathbb{R}^{2}$. So $f$ is neither injective nor surjective.
''',
  '8.3': r'''
## Two subspaces
### New subspaces from two others
Let $U$ and $W$ be subspaces of the same space $V$. From them, new subspaces can be made.

@ twolines

### Intersection
The intersection (Durchschnitt) $U\cap W$ contains the vectors that lie in both. It is always a subspace and contains at least the zero vector.

@ planes

### Sum
The sum (Summe) contains all sums of a vector from $U$ and a vector from $W$.

$$! U+W=\{u+w\mid u\in U,\ w\in W\} $$

The union $U\cup W$ is usually no subspace. The sum is the smallest subspace that contains both.

@ t1

## Bases of sum and intersection
### Two different calculations
The two are calculated in different ways.

### Basis of the sum
A basis of $U$ and a basis of $W$ together span $U+W$. Vectors that are superfluous must be left out.

### Basis of the intersection
A vector of the intersection fulfils the conditions of both subspaces. Write down all conditions together and solve them.

For $U=\{(x,x,z)\}$ and $W=\{(x,y,0)\}$ the common vectors are $(x,x,0)$. So $(1,1,0)$ is a basis of the intersection.

@ common

## Dimension formula for subspaces
Common directions are counted twice in $\dim U+\dim W$. So they are subtracted once (Dimensionsformel). This is like counting the union of two sets.

$$! \dim(U+W)=\dim U+\dim W-\dim(U\cap W) $$

@ shared

In the example above: $2+2-1=3$. So the sum is the whole space $\mathbb{R}^{3}$.

## Direct sum
### Intersection with only the zero vector
A sum is direct (direkte Summe) if the intersection contains only the zero vector. It is written $U\oplus W$.

$$! U\cap W=\{0\} $$

@ onlyzero

### Unique decomposition
In a direct sum every vector has exactly one decomposition $u+w$. If there is a common vector $d\ne0$, then $u+w=(u+d)+(w-d)$ is a second one.

@ onlyone

## Extending vectors to a basis
Independent vectors in $\mathbb{R}^{n}$ can be extended with unit vectors to a basis (Basisergänzung).

#1. Check that the given vectors are independent.
#2. Count how many vectors are missing up to $n$.
#3. Add unit vectors that do not lie in the span so far. Zeros in the given vectors help you to choose.
#4. Prove with a combination equal to 0 that all vectors together are independent.

@ fill

## Working with sum and intersection
Use the formula as a check at the end.

#1. Write a basis for each subspace and note the dimensions.
#2. Solve the common conditions to get the intersection.
#3. Unite the bases and leave out superfluous vectors to get the sum.
#4. Insert all four dimensions into the formula.
#5. The sum is direct exactly if the intersection has dimension 0.
''',
  '8.4': r'''
## Linear map
### Two conditions of a linear map
A map $f$ is linear (linear) if two conditions hold for all vectors $u,v$ and all numbers $\lambda$.

$$! f(u+v)=f(u)+f(v) $$

$$! f(\lambda v)=\lambda f(v) $$

### Additive
The first condition is called additive (additiv). It does not matter whether you add before or after the map.

@ additive

### Homogeneous
The second condition is called homogeneous (homogen). A factor can be taken in front of the map.

@ square

## Zero vector as a quick test
### Image of the zero vector
With $\lambda=0$ the second condition gives a necessary property (notwendige Bedingung).

$$! f\text{ linear}\Rightarrow f(0)=0 $$

@ zero

### Conclusion that is allowed
If $f(0)\ne0$, the map is not linear. This is the contraposition of the rule above.

### Conclusion that is not allowed
If $f(0)=0$, the map can still be nonlinear. For example, $q(x,y)=(x^{2},y)$ sends 0 to 0. But $q(2,0)=(4,0)$ and $2\,q(1,0)=(2,0)$.

@ onlyoneway

## Recognising linear formulas
### Components of a linear map
In $\mathbb{R}^{n}$ a map is linear exactly if every component is a sum of multiples of the variables.

| Component | Linear? |
| $3x-y$ | yes |
| $y$ | yes |
| $x-4$ | no, a constant is added |
| $xy$ | no, variables are multiplied |
| $\|x\|$ | no, negative factors fail |

### Translation
A map that adds a fixed vector is a translation (Verschiebung). It moves every point, also the zero point. Together with a linear map it is called affine (affin).

@ shift

### Stretching
A map that multiplies every vector by the same number is a stretching (Streckung). The zero point does not move.

@ twice

## Examining a map
Start with the quick test. It can save you all other work.

#1. Insert the zero vector. If the result is not 0, the map is not linear, and you are finished.
#2. Otherwise take arbitrary $u=(x_1,y_1)$ and $v=(x_2,y_2)$.
#3. Calculate $f(u+v)$ and sort it into $f(u)+f(v)$.
#4. Calculate $f(\lambda u)$ and take out $\lambda$.
#5. If one step fails, give a concrete counterexample with numbers.
''',
  '8.5': r'''
## Linear map given on a basis
### Images of a basis are enough
A linear map is completely fixed by the images of a basis (Prinzip der linearen Fortsetzung). Every vector is a combination of the basis vectors, and the map keeps the factors.

$$! v=\lambda b_1+\mu b_2\Rightarrow h(v)=\lambda h(b_1)+\mu h(b_2) $$

@ factors

### Why a basis is needed
The basis spans the space, so every vector is reached. It is independent, so the factors are unique and there is no contradiction.

## Finding the factors
### Two equations for the factors
For $v=(x,y)$ the factors depend on $x$ and $y$. Two components give two equations.

For $b_1=(1,0)$ and $b_2=(1,1)$ the equation $(x,y)=\lambda b_1+\mu b_2$ gives $\lambda+\mu=x$ and $\mu=y$. So $\lambda=x-y$ and $\mu=y$.

### Adding and subtracting equations
If both equations contain the same terms with different signs, add them to remove one unknown. Subtract them to remove the other one.

## Isomorphism
### Definition of an isomorphism
An isomorphism (Isomorphismus) is a linear and bijective map. Two spaces with an isomorphism between them have the same structure. For finite dimension this means the same dimension.

@ same

### Criterion with a basis
A linear map is an isomorphism exactly if it sends a basis to a basis. It is enough to check one basis.

$$! h\text{ isomorphism}\iff h(b_1),\ldots,h(b_n)\text{ is a basis} $$

So every basis is sent to a basis, also the standard basis. Two properties are kept: independence, because $h$ is injective, and spanning, because $h$ is surjective.

@ basistobasis

## Inverse map
### Sending every image back
The inverse map (Umkehrabbildung) $h^{-1}$ sends every image back. It is linear too.

$$! h^{-1}(h(b_i))=b_i $$

@ backhome

### Formula of the inverse
If $h$ sends $b_1,b_2$ to $e_1,e_2$, then the inverse sends $e_1$ to $b_1$ and $e_2$ to $b_2$. Since $(a,b)=ae_1+be_2$:

$$! h^{-1}(a,b)=a\,b_1+b\,b_2 $$

@ back

## Working with a map given on a basis
Follow the factors, not the components.

#1. Write $(x,y)$ as a combination of the basis vectors and solve for the factors.
#2. Replace each basis vector by its image. Keep the factors.
#3. Simplify to get the formula of $h$. Test it with the basis vectors.
#4. Show that the images are a basis. Then $h$ is an isomorphism.
#5. Find $h^{-1}$ with the images of $e_1,e_2$, or solve $h(x,y)=(a,b)$.
#6. Check with $h^{-1}(h(x,y))=(x,y)$.
''',
  '8.6': r'''
## Representation matrix
### Rows and columns
A matrix (Matrix) is a table of numbers. An $m\times n$ matrix has $m$ rows (Zeilen) and $n$ columns (Spalten).

@ rowscolumns

### Standard matrix of a linear map
Every linear map $f\colon\mathbb{R}^{n}\to\mathbb{R}^{m}$ has a matrix (Darstellungsmatrix). Its columns are the images of the unit vectors.

$$! F=\begin{pmatrix}\vert&&\vert\\f(e_1)&\cdots&f(e_n)\\\vert&&\vert\end{pmatrix} $$

@ columns

### Size of the matrix
The number of columns is the dimension of the domain. The number of rows is the dimension of the codomain. A map from $\mathbb{R}^{4}$ to $\mathbb{R}^{2}$ has a $2\times4$ matrix.

@ size

### Reading the matrix from the formula
Each component of the formula gives one row. For $f(x,y)=(4x-y,3y)$ the rows are $(4,-1)$ and $(0,3)$. A missing variable gives a 0.

## Matrix product
### Row by column
The product (Matrixprodukt) $GF$ is calculated row by column. The entry in row $i$ and column $j$ comes from row $i$ of $G$ and column $j$ of $F$.

$$! (GF)_{ij}=\sum_kG_{ik}F_{kj} $$

@ product

### Condition for the sizes
The left matrix must have as many columns as the right one has rows.

$$! (m\times k)\cdot(k\times n)=(m\times n) $$

@ fit

## Product and composition
### Matrix of a composition
The matrix product was made so that it describes the composition (Verkettung). The right matrix belongs to the map that acts first.

$$! g\circ f\text{ has the matrix }GF $$

@ orderofmaps

### Exchanging the order
$FG$ belongs to $f\circ g$. This map starts in another space, so $GF$ and $FG$ can have different sizes. Even if the sizes agree, the results are usually different.

@ sizes

## Finding the matrix of a composition
Two ways must lead to the same result.

#1. Find $F$ and $G$ from the images of the unit vectors.
#2. Write the sizes below the matrices and check the inner numbers.
#3. Calculate each entry of $GF$ as row times column.
#4. Second way: insert the formula of $f$ into $g$ and simplify.
#5. Read the matrix from the new formula and compare.
#6. For $FG$, first say from which space to which space the composition leads.
''',
  '8.7': r'''
## Matrix times vector
### Sizes of the product
A matrix with $n$ columns can be multiplied by a vector with $n$ components. The result has as many components as the matrix has rows.

$$! (m\times n)\cdot(n\times1)=(m\times1) $$

There are two ways to see the same product.

@ rowtimes

### Row view
Each row gives one component. Multiply the entries of the row by the entries of the vector and add (Skalarprodukt).

@ t0

### Column view
The product is a linear combination of the columns (Linearkombination der Spalten). The components of the vector are the factors.

$$! Av=v_1\cdot\text{column}_1+v_2\cdot\text{column}_2+\ldots+v_n\cdot\text{column}_n $$

For the columns $(1,3)$, $(2,1)$ and $v=(2,-1)$ this is $2\cdot(1,3)-(2,1)=(0,5)$.

@ columnView

## Multiplying by a unit vector
### Column of the matrix
The unit vector (Einheitsvektor) $e_j$ has a 1 at place $j$ and zeros everywhere else. In the column view all factors except one are 0.

$$! Ae_j=\text{column}_j $$

@ select

### Meaning for linear maps
The map $v\mapsto Av$ is linear. Its values on the unit vectors are the columns of $A$. This is why the columns of a representation matrix are the images of the basis vectors.

## Calculating the product
Write the vector as a column on the right of the matrix.

#1. Check the sizes: number of columns equal to number of components.
#2. Take the first row and multiply it entry by entry by the vector.
#3. Add the products. Be careful with negative signs.
#4. Repeat this for every row.
#5. Check the result with the column view.
''',
  '8.8': r'''
## Adding matrices
### Entry by entry
Matrices (Matrizen) of the same size are added entry by entry (Matrizenaddition).

$$! (A+B)_{ij}=A_{ij}+B_{ij} $$

@ entries

### Multiplying by a number
Every entry is multiplied by the number (Skalarmultiplikation). So $2A=A+A$.

$$! (\lambda A)_{ij}=\lambda\cdot A_{ij} $$

@ every

## Multiplying matrices
The product is not calculated entry by entry. Each entry is a row of the left matrix times a column of the right one.

@ dimensions

For example:

$$ \begin{pmatrix}1&3\\0&2\end{pmatrix}\begin{pmatrix}4&1\\1&0\end{pmatrix}=\begin{pmatrix}7&1\\2&0\end{pmatrix} $$

The entry at the upper left is $1\cdot4+3\cdot1=7$.

## Calculation rules
### Rules in a table
Many rules are the same as for numbers, but not all of them.

| Rule | For matrices |
| $A+B=B+A$ | always |
| $(AB)C=A(BC)$ | always |
| $A(B+C)=AB+AC$ | always |
| $AB=BA$ | usually wrong |
| $AB=0\Rightarrow A=0\lor B=0$ | usually wrong |

### Not commutative
Matrix multiplication is not commutative (nicht kommutativ). In $AB$ the rows come from $A$, in $BA$ from $B$. In the example above the other order gives $\begin{pmatrix}4&14\\1&3\end{pmatrix}$.

@ orders

### One example is enough
To refute a general rule, one counterexample suffices. For particular matrices $AB=BA$ can still be true, for example if one of them is the identity matrix.

## Comparing both products
Calculate both products completely before you compare.

#1. Write down the rows of the left matrix and the columns of the right one.
#2. Calculate the four entries of $AB$.
#3. Exchange the matrices and calculate $BA$ in the same way.
#4. Compare entry by entry. One different entry means that the matrices are different.
#5. Write the conclusion for the general rule.

@ bothorders
''',
  '9.1': r'''
## Coordinates in a basis
The coordinates $[v]_B$ of a vector (Koordinatenvektor) are the factors with which the basis vectors of $B$ give $v$.

$$! v=\lambda_1b_1+\lambda_2b_2\iff[v]_B=\begin{pmatrix}\lambda_1\\\lambda_2\end{pmatrix} $$

@ stepsto

## Matrix of a map in two bases
### From coordinates to coordinates
A linear map $f\colon V\to W$ can be described with a basis $B$ of the domain and a basis $C$ of the codomain. The matrix $M$ (Darstellungsmatrix) sends coordinates in $B$ to coordinates in $C$.

$$! [f(v)]_C=M\cdot[v]_B $$

@ t0

### Meaning of the columns
Column $j$ belongs to the basis vector $b_j$. It contains the coordinates of $f(b_j)$ in the basis $C$.

$$! j\text{-th column of }M=[f(b_j)]_C $$

@ steps

### Size of the matrix
There is one column for each vector of $B$ and one row for each vector of $C$. The map itself does not change if the bases change. Only its matrix does.

@ size

## Finding coordinates in the second basis
To get the coordinates of a vector $w$ in $C$, solve $w=\lambda_1c_1+\lambda_2c_2+\ldots$ This is a system of equations. It has the same left side for every $w$.

For $c_1=(1,1)$, $c_2=(0,1)$ and $w=(3,5)$ we get $\lambda_1=3$ and $\lambda_2=2$. So $[w]_C=(3,2)$.

## Finding the matrix
Do not mix up the vectors and their coordinates.

#1. Insert each basis vector $b_j$ into the formula of $f$. The result is an ordinary vector.
#2. Write this vector as a combination of the vectors of $C$.
#3. Solve the system for the factors.
#4. Write the factors as column $j$.
#5. Check each column: the combination must give $f(b_j)$ again.

## Using the matrix
The matrix only works with coordinates in $B$.

#1. Find the coordinates $[u]_B$ of the vector $u$.
#2. Multiply: $M\cdot[u]_B$ gives $[f(u)]_C$.
#3. Check: build the vector from these coordinates and the basis $C$.
#4. Compare it with $f(u)$ from the formula.
''',
  '9.2': r'''
## Matrix product
### Entry of a product
The entry in row $i$ and column $j$ of $AB$ is row $i$ of $A$ times column $j$ of $B$ (Zeile mal Spalte).

$$! \begin{pmatrix}a&b\\c&d\end{pmatrix}\begin{pmatrix}p&q\\r&s\end{pmatrix}=\begin{pmatrix}ap+br&aq+bs\\cp+dr&cq+ds\end{pmatrix} $$

@ rowcolumn

### Column view
Column $j$ of $AB$ is $A$ times column $j$ of $B$. So each column can be calculated on its own.

@ column

## Matrix and map
### Map of a matrix
Every matrix $A$ gives a linear map $f_A(x)=Ax$. Its standard representation matrix (Standarddarstellungsmatrix) is $A$ itself, because $f_A(e_j)$ is column $j$ of $A$.

@ firstcolumn

### Composition
In $f_A\circ f_B$ the map $f_B$ acts first. Matrix multiplication is associative (assoziativ), so the brackets can be moved:

$$! (f_A\circ f_B)(x)=A(Bx)=(AB)x $$

@ t0

### Order of the factors
The order of the matrices is the same as the order of the maps in $f_A\circ f_B$. In both cases you read the actions from the right to the left.

@ right

### Different orders
$AB\ne BA$ means that the two maps give different results in the other order. For example, let one map stretch the first component and the other one exchange both components. Then it matters whether you stretch first or exchange first.

@ swap

## Finding the matrix of a composition
You can check the result with one vector.

#1. Decide which map acts first. Its matrix stands on the right.
#2. Check that the sizes fit.
#3. Calculate the product row by column.
#4. Test it with $e_1$: first apply the right matrix, then the left one.
#5. The result must be the first column of the product.
''',
  '9.3': r'''
## Endomorphism
### One basis for input and output
An endomorphism (Endomorphismus) is a linear map from a space to itself. The same basis $B$ can be used for the input and for the output.

$$! [f(v)]_B=M\cdot[v]_B $$

@ selfmap

### Columns of the matrix
Column $j$ contains the coordinates of $f(b_j)$ in the same basis $B$.

$$! f(b_1)=m_{11}b_1+m_{21}b_2,\qquad f(b_2)=m_{12}b_1+m_{22}b_2 $$

The factors of one image stand below each other, not beside each other.

@ below

## Basis vectors that only stretch
### Eigenvector and eigenvalue
Sometimes $f(b)$ is a multiple of $b$. Then $b$ is called an eigenvector (Eigenvektor) and the factor $\lambda$ is its eigenvalue (Eigenwert).

$$! f(b)=\lambda b $$

@ t0

### Diagonal matrix
If both basis vectors are only stretched, the matrix is diagonal (Diagonalmatrix). The factors stand on the diagonal, and all other entries are 0.

$$! f(b_1)=\lambda_1b_1,\ f(b_2)=\lambda_2b_2\Rightarrow M=\begin{pmatrix}\lambda_1&0\\0&\lambda_2\end{pmatrix} $$

A good basis can make a map much simpler. In the standard basis the same map may have a matrix without any zero.

@ diagonal

## Finding the matrix in one basis
### Steps to the matrix
The example is $f(x,y)=(3x+y,2y)$ with $b_1=(1,0)$ and $b_2=(1,-1)$.

#1. Calculate the images: $f(b_1)=(3,0)$ and $f(b_2)=(2,-2)$.
#2. Write each image as a combination of $b_1$ and $b_2$: $(3,0)=3b_1$ and $(2,-2)=2b_2$.
#3. Put the factors of the first image into the first column: $(3,0)$.
#4. Put the factors of the second image into the second column: $(0,2)$.
#5. Check with one vector, for example $b_1+b_2$: the coordinates $(1,1)$ become $(3,2)$, and $3b_1+2b_2=(5,-2)=f(2,-1)$.

### Common mistake
Do not write the images themselves into the matrix. $(2,-2)$ is a vector in standard coordinates. The column needs its coordinates in $B$.
''',
  '9.4': r'''
## Identity matrix
The identity matrix (Einheitsmatrix) has ones along the main diagonal and zeros everywhere else. In each row the 1 copies one coordinate and the 0 ignores the other. The vector stays unchanged.

$$! I=\begin{pmatrix}1&0\\0&1\end{pmatrix} $$

@ identity

## Determinant
The determinant (Determinante) measures signed area scaling. A zero value means the columns collapse into fewer dimensions and the matrix cannot be inverted.

$$! \det\begin{pmatrix}a&b\\c&d\end{pmatrix}=ad-bc $$

@ area

## Inverse matrix
### Reversing a transformation
An inverse matrix (inverse Matrix) reverses a transformation. If $A$ takes $x$ to $y$, multiplying $y$ by $A^{-1}$ gives $x$ again. Multiplying in either order must give the identity matrix.

$$! A^{-1}A=AA^{-1}=I $$

@ undo

### Inversion of a 2×2 matrix
The four entries change places or signs before scaling (Matrixinversion).

#1. Calculate $ad-bc$. Stop if it is zero.
#2. Swap the diagonal entries.
#3. Change the signs of the other entries.
#4. Divide each entry by the determinant.

$$! \begin{pmatrix}a&b\\c&d\end{pmatrix}^{-1}=\frac{1}{ad-bc}\begin{pmatrix}d&-b\\-c&a\end{pmatrix} $$

@ inversion

## Change of basis
### Other reference directions
A change of basis (Basiswechsel) describes the same vector using different reference directions.

@ twonames

### Change-of-basis matrix
The change-of-basis matrix (Basiswechselmatrix) has the vectors of $B$ as columns in standard coordinates. The first coordinate multiplies the first column and the second coordinate multiplies the second column. Swapping the columns changes the meaning of the coordinates.

$$! P=\begin{pmatrix}\vert&\vert\\b_1&b_2\\\vert&\vert\end{pmatrix} $$

$$! u=P[u]_B $$

@ ascolumns

### Inverse change-of-basis matrix
The inverse change-of-basis matrix (inverse Basiswechselmatrix) converts standard coordinates back to coordinates in $B$. Multiply $u=P[u]_B$ on the left by $P^{-1}$. The two matrices cancel, leaving the coordinates you need.

@ conversion

## Coordinates of a vector in a basis
### Weights of the basis vectors
The vector coordinates (Vektorkoordinaten) tell you how much of each basis vector builds $u$. Read the weights in basis order.

$$! u=x_1b_1+x_2b_2 $$

$$! [u]_B=\begin{pmatrix}x_1\\x_2\end{pmatrix} $$

### Calculation of vector coordinates in a basis
Use the inverse to find both weights at once.

#1. Write the basis vectors as columns of $P$.
#2. Calculate $P^{-1}$.
#3. Multiply by the vector in standard coordinates.

$$! [u]_B=P^{-1}u $$

#4. Verify the result by checking that $x_1b_1+x_2b_2=u$.
''',
  '9.5': r'''
## Identity map
The identity map (identische Abbildung) leaves every vector unchanged: $\operatorname{id}_{U}(u)=u$. It is injective and surjective.

@ self

## One-sided inverses
### Left inverse and right inverse
Let $f\colon U\to V$ and $g\colon V\to U$ be two maps with

$$! g\circ f=\operatorname{id}_{U} $$

Then $g$ is a left inverse (Linksinverse) of $f$, and $f$ is a right inverse (Rechtsinverse) of $g$.

@ t0

### Meaning
$f$ moves $u$ into the space $V$, and $g$ brings it back. No information about $u$ is lost on the way.

@ thereback

### Example with different dimensions
Let $f(t)=(t,2t)$ and $g(x,y)=x$. Then $g(f(t))=t$. But $f(g(x,y))=(x,2x)$ is usually not $(x,y)$. So the other composition does not have to be the identity.

@ lost

## Consequences for the two maps
### What the equation says
Both facts follow from the equation and the definitions. Linearity is not even needed.

### Information that is kept
If $f$ sent two different vectors to the same value, $g$ could not find out which one was the start. So $g\circ f$ could not be the identity.

@ lostone

### Elements that are reached
Every $u\in U$ appears at the end of the way $u\mapsto f(u)\mapsto u$. The last step is made by $g$. So we already know an element of $V$ that $g$ sends to $u$.

@ waythrough

## Proof with a composition
### Steps of the proof
Use what is given: the equation $g(f(u))=u$ for all $u\in U$.

#1. For injectivity, assume $f(u)=f(u')$ and write the target $u=u'$.
#2. Apply $g$ to both sides. Equal inputs give equal outputs.
#3. Use the given equation on both sides.
#4. For surjectivity, take an arbitrary element $u$ of the codomain $U$.
#5. Name a preimage of $u$ in $V$ with the help of $f$.
#6. Insert it into $g$ and check with the given equation.

### Kernel as a second way
For a linear map $f$ injectivity means $\ker f=\{0\}$. So you can also start with $f(u)=0$ and apply $g$. This way needs $g(0)=0$.
''',
  '9.6': r'''
## Invertible matrix
### Definition of an invertible matrix
A square matrix $A$ is invertible (invertierbar) if there is a matrix $A^{-1}$ with

$$! A\,A^{-1}=A^{-1}A=I $$

@ undo

### Product of invertible matrices
If $A$ and $B$ are invertible, their product is too. The order turns round, like taking off shoes before socks.

$$! (AB)^{-1}=B^{-1}A^{-1} $$

@ shoes

### Matrix and map
$A$ represents the linear map $f$. It is invertible exactly if $f$ is an isomorphism.

## Change of basis
### Translating coordinates
A change-of-basis matrix (Basiswechselmatrix) translates coordinates from one basis into another one. It describes no movement: the vector stays the same.

$$! [v]_{B}=P\,[v]_{B'} $$

@ translate

### Always invertible
You can always translate back. The way back is described by $P^{-1}$. So every change-of-basis matrix is invertible.

## Two matrices for one map
### Formula for the new matrix
Let $A$ belong to the bases $B,C$ and $A'$ to the bases $B',C'$. $P$ translates from $B'$ to $B$, and $Q$ translates from $C'$ to $C$.

@ t0

Read the product from the right to the left: translate into the old basis, apply the map, translate into the new basis.

$$! A'=Q^{-1}AP $$

### Solved for the old matrix
Multiply by $Q$ from the left and by $P^{-1}$ from the right. The side matters, because matrices do not commute.

$$! A=Q\,A'P^{-1} $$

## Property of the map
Some properties belong to the map, not to the chosen basis. Invertibility and rank are two of them. Single entries depend on the basis.

@ factors

## Proving an equivalence
### Two directions of the proof
"Exactly if" (genau dann, wenn) needs two directions.

#1. Write the relation between $A$ and $A'$ and say why $P$ and $Q$ are invertible.
#2. First direction: assume that $A$ is invertible. Look at $A'$ as a product.
#3. Use the rule for products of invertible matrices.
#4. Second direction: assume that $A'$ is invertible. Use the equation solved for $A$.
#5. You can also write down the inverse and check it by multiplying.

### Second way with the map
Both matrices represent the same map $f$. So both statements mean "$f$ is an isomorphism". This argument needs no calculation.
''',
  '10.1': r'''
## Representation matrix
The standard representation matrix (Darstellungsmatrix) of $f\colon\mathbb{R}^{n}\to\mathbb{R}^{m}$ has the columns $f(e_1),\ldots,f(e_n)$. Each component of the formula gives one row with its coefficients.

For $f(x,y,z)=(x+2z,y-z)$ the rows are $(1,0,2)$ and $(0,1,-1)$.

## Kernel as a system of equations
### Solutions of Av = 0
The kernel (Kern) is the solution set of $Av=0$. Each row of the matrix is one equation with 0 on the right side.

$$! \ker f=\{v\in\mathbb{R}^{n}\mid Av=0\} $$

@ rowsaszero

### Free variables
More unknowns than independent equations leave free variables (freie Variablen). Each free variable gives one basis vector of the kernel.

In the example $x=-2z$ and $y=z$. With $z=1$ the basis vector is $(-2,1,1)$.

@ direction

## Image as a span of columns
### Span of the columns
The image (Bild) is the span of the columns, because $Av$ is a combination of them.

$$! \operatorname{im}f=\operatorname{span}(\text{columns of }A) $$

@ onto

### Basis of the image
Leave out columns that depend on the others. In $\mathbb{R}^{2}$ two columns that are not multiples of each other already form a basis of the whole plane.

### Rank
The dimension of the image is called the rank (Rang) of the matrix. It is at most as large as the number of rows and the number of columns.

@ limits

## Dimension formula
The sum of both dimensions is the dimension of the domain (Dimensionsformel), not of the codomain.

$$! \dim\ker f+\dim\operatorname{im}f=n $$

@ t0

In the example: $1+2=3$. If you know one of the dimensions, you also know the other one.

## Finding kernel and image
One matrix answers all questions.

#1. Write the matrix from the formula.
#2. Set every component equal to 0. Add or subtract equations to remove a variable.
#3. Choose the free variables and write the solution as multiples of fixed vectors.
#4. Insert each kernel vector into $f$. The result must be 0.
#5. Choose independent columns as a basis of the image.
#6. Add both dimensions and compare with $n$.
''',
  '10.2': r'''
## One map, two matrices
### Same map in another basis
An endomorphism $f$ has the standard matrix $A$ in the standard basis and a matrix $M$ in another basis $B$. Both describe the same map.

@ two

### Similar matrices
Two matrices that belong to the same endomorphism are called similar (ähnlich). They are connected by an invertible matrix $P$.

$$! M=P^{-1}AP $$

@ detour

## Change-of-basis matrix
### Basis vectors as columns
$P$ (Basiswechselmatrix) has the vectors of $B$ as columns. It turns coordinates in $B$ into standard coordinates.

$$! P=\begin{pmatrix}\vert&\vert\\b_1&b_2\\\vert&\vert\end{pmatrix} $$

@ t0

### Reading the formula
The product acts from the right to the left. $P$ changes to standard coordinates, $A$ applies the map, and $P^{-1}$ changes back to coordinates in $B$.

### Inverse of a 2×2 matrix
You need the inverse matrix from 9.4.

$$! \begin{pmatrix}a&b\\c&d\end{pmatrix}^{-1}=\frac{1}{ad-bc}\begin{pmatrix}d&-b\\-c&a\end{pmatrix} $$

## First way with the images
Work directly with the basis vectors, as in 9.3.

#1. Calculate $Ab_1$ and $Ab_2$.
#2. Write each result as a combination of $b_1$ and $b_2$.
#3. Put the factors into the columns of $M$.

For $A$ with the rows $(4,0),(1,3)$ and $b_1=(1,1)$, $b_2=(0,1)$: $Ab_1=(4,4)=4b_1$ and $Ab_2=(0,3)=3b_2$. So $M$ is diagonal with 4 and 3.

@ stretch

## Second way with the formula
### Steps with the inverse
Calculate $P^{-1}AP$ and compare.

#1. Write the basis vectors as columns of $P$. Keep their order.
#2. Calculate $P^{-1}$ and check $P^{-1}P=I$.
#3. Calculate $AP$ first. Its columns are $Ab_1$ and $Ab_2$.
#4. Multiply by $P^{-1}$ from the left.
#5. Compare with the first way.

### Check without an inverse
The formula is equivalent to $PM=AP$. This check needs only two products.

## What stays the same
Similar matrices have the same determinant and the same sum of the diagonal entries, called the trace (Spur). If one of these numbers is different, there is a mistake.

@ trace
''',
  '10.3': r'''
## Kernel and image of a small map
For a map from $\mathbb{R}^{2}$ to $\mathbb{R}^{2}$ there are only three cases. The rank (Rang), the dimension of the image, decides.

| Rank | Kernel | Image |
| 2 | only 0 | whole plane |
| 1 | a line through 0 | a line through 0 |
| 0 | whole plane | only 0 |

@ cases

## Dependent rows and columns
### Determinant zero
In a $2\times2$ matrix the rows are dependent exactly if the columns are dependent. Then the determinant is 0 and the rank is smaller than 2.

@ multiples

### Dependent equations
If one component is a multiple of the other, the second equation gives no new information (überflüssige Gleichung). One equation for two unknowns leaves one free variable.

@ sameline

### Dependent columns
If one column is a multiple of the other, all values lie on one line. Any column that is not 0 is a basis of the image.

@ t0

## Kernel and image are different spaces
### Inputs and outputs
The kernel lies in the domain and the image in the codomain. Even if both are $\mathbb{R}^{2}$, their vectors have different meanings: inputs that disappear, and outputs that appear.

@ inputs

### Example with numbers
For $f(x,y)=(x+3y,2x+6y)$ the second component is twice the first one.

- Kernel: $x+3y=0$, so $x=-3y$. A basis is $(-3,1)$.
- Image: the columns are $(1,2)$ and $(3,6)$. A basis is $(1,2)$.

## Dimension formula
The dimension of the domain is divided between kernel and image (Dimensionsformel).

$$! \dim\ker f+\dim\operatorname{im}f=\dim\mathbb{R}^{2}=2 $$

In the example: $1+1=2$. So a map with a kernel other than $\{0\}$ cannot reach the whole plane.

@ balance

## Finding both spaces
Write each space as a set and as a span.

#1. Set both components equal to 0.
#2. Look for a multiple. If there is one, leave out the superfluous equation.
#3. Express one variable by the other one and name the basis vector of the kernel.
#4. Write down $f(e_1)$ and $f(e_2)$ and leave out a dependent vector.
#5. Insert the dimensions into the formula.
''',
  '10.4': r'''
## Square of a sum
### Matrix times itself
For matrices the square means $M^{2}=M\cdot M$. It is not the matrix with squared entries.

@ notentries

### Multiplying out
Brackets may be multiplied out (Distributivgesetz), but the order of the factors must stay the same.

$$! (A+B)^{2}=(A+B)(A+B)=A^{2}+AB+BA+B^{2} $$

@ t0

### Mixed terms
$AB$ and $BA$ are the two mixed terms (gemischte Terme). For numbers they are equal, and so $2ab$ appears in the binomial formula (binomische Formel).

@ squares

## Condition for the binomial formula
### Difference from the number formula
Compare the correct result with the formula for numbers.

$$! (A+B)^{2}-(A^{2}+2AB+B^{2})=BA-AB $$

So the binomial formula holds for two matrices exactly if they commute (kommutieren).

$$! (A+B)^{2}=A^{2}+2AB+B^{2}\iff AB=BA $$

### Matrices that commute
Some pairs always commute:

- a matrix and the identity matrix or a multiple of it,
- a matrix and its own powers,
- a matrix and its inverse,
- two diagonal matrices.

@ commute

## Other formulas
The same care is necessary in other rules.

| For numbers | For matrices |
| $(a-b)^{2}=a^{2}-2ab+b^{2}$ | $A^{2}-AB-BA+B^{2}$ |
| $(a+b)(a-b)=a^{2}-b^{2}$ | $A^{2}-AB+BA-B^{2}$ |
| $(ab)^{2}=a^{2}b^{2}$ | $(AB)^{2}=ABAB$ |

## Comparing both sides
Calculate the left and the right side separately.

#1. Add $A+B$ and multiply the result by itself.
#2. Calculate $A^{2}$, $B^{2}$ and $AB$ as products.
#3. Add $A^{2}+2AB+B^{2}$ entry by entry.
#4. Compare both results.
#5. Calculate $BA$. The difference of the results must be $BA-AB$.
#6. Write the reason: the matrices commute, or they do not.
''',
  '10.5': r'''
## Maps between different spaces
### Size of the matrix
A linear map $\mathbb{R}^{n}\to\mathbb{R}^{m}$ has an $m\times n$ matrix: one column for each input component, one row for each output component.

@ three

### Finding a matrix quickly
Write each component of the formula as a row of coefficients. For $f(x,y)=(3y,x-y)$ the rows are $(0,3)$ and $(1,-1)$. Do not forget the 0 for a missing variable.

### Names of the variables
Both maps may use the letters $x,y$. In $g\circ f$ the letters of $g$ stand for the components of $f(x,y)$. So give them new names, for example $a,b,c$, before you insert.

## Composition of maps
### Which map acts first
In $g\circ f$ the map $f$ acts first. Its codomain must be the domain of $g$.

@ t0

### Product of the matrices
The composition has the matrix $GF$ (Matrizenmultiplikation). The matrix of the first map stands on the right.

$$! g\circ f\text{ has the matrix }G\cdot F $$

### Sizes
The space in the middle appears twice and disappears in the product.

$$! (p\times m)\cdot(m\times n)=(p\times n) $$

@ sizes

## Dimensions and lost information
If the space in the middle is larger than the first one, nothing has to be lost: $GF$ can be invertible. If it is smaller, the composition can never be injective. Its rank is at most the dimension of the middle space.

$$! \operatorname{rank}(GF)\le\min(\operatorname{rank}G,\operatorname{rank}F) $$

@ narrow

## Calculating the matrix of a composition
The example is $f(x,y)=(x,2y,x)$ and $g(a,b,c)=(a-c,b)$.

#1. Write $F$ with the rows $(1,0),(0,2),(1,0)$ and $G$ with the rows $(1,0,-1),(0,1,0)$.
#2. Check the sizes: $2\times3$ times $3\times2$ gives $2\times2$.
#3. Multiply each row of $G$ by each column of $F$. The result has the rows $(0,0),(0,2)$.
#4. Check by inserting: $g(x,2y,x)=(0,2y)$.
#5. The matrix of this formula must be the same.
''',
  '10.6': r'''
## Homogeneous system
### Right sides are zero
A system of linear equations is homogeneous (homogenes Gleichungssystem) if every right side is 0. Short: $Av=0$.

@ zeros

### Trivial solution
The zero vector always solves it (triviale Lösung). The interesting question is whether there are other solutions.

@ origin

### Solution space
The solutions form a subspace (Lösungsraum), the kernel of the matrix $A$. Sums and multiples of solutions are solutions again.

@ t0

## Gaussian elimination
### Three row operations
Gaussian elimination (Gauß-Verfahren) makes the system simpler without changing its solutions. Three row operations (Zeilenumformungen) are allowed:

- exchange two rows,
- multiply a row by a number other than 0,
- add a multiple of one row to another row.

@ rowStep

### Echelon form
In the row echelon form (Zeilenstufenform) every row begins further to the right than the row above it. The first entry of a row that is not 0 is called a pivot (Pivot).

@ echelon

### Zero row
A zero row (Nullzeile) shows that an equation was a combination of the others. It gives no condition and can be left out.

@ copy

## Free variables and dimension
Columns without a pivot belong to free variables (freie Variablen). The number of pivots is the rank.

$$! \dim(\text{solution space})=n-\operatorname{rank}A $$

$n$ is the number of variables. If there are more variables than equations, there is always at least one free variable.

@ countfree

## Solving the system
The example is $x+y+z=0$ and $2x+3y+z=0$.

#1. Write only the coefficients in rows, because the right side stays 0: $(1,1,1)$ and $(2,3,1)$.
#2. Subtract multiples of the first row so that zeros appear below its pivot. The second row becomes $(0,1,-1)$.
#3. Repeat this with the next row until the echelon form is reached.
#4. Choose the free variables. Here $z=t$.
#5. Solve from the bottom to the top: $y=t$ and $x=-2t$.
#6. Write the solution set as a span: $\{t(-2,1,1)\mid t\in\mathbb{R}\}$. The basis vector is $(-2,1,1)$, and the dimension is 1.
#7. Insert the basis vector into all original equations.
''',
};
