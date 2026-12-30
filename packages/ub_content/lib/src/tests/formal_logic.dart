// Test questions for Formal Logic. The format is described at parseQuestions.
const formalLogicQuestions = r'''
# 1.1
? How many different subformulas does $P \land \neg Q$ have?
= 4
! They are $P$, $Q$, $\neg Q$ and the whole formula.

# 1.1
? How many valuations must you check for a formula with 4 different atoms?
= 16
! Each atom is 0 or 1, so there are $2^{4} = 16$ rows.

# 1.1
? A formula is true in some rows of its truth table and false in others. What is it?
+ Satisfiable but not valid
- Valid
- Unsatisfiable
- Both valid and satisfiable
! One true row is enough for satisfiable. Valid needs every row to be true.

# 1.2
? "The light $L$ can be on only if there is power $P$." Which formula is it?
+ $L \Rightarrow P$
- $P \Rightarrow L$
- $L \Leftrightarrow P$
- $L \land P$
! "Only if" gives a necessary condition. There may be power while the light is off.

# 1.2
? A library opens if staff are present ($S$) and the alarm ($A$) is off. What is the opening condition?
+ $S \land \neg A$
- $S \lor \neg A$
- $\neg (S \land A)$
- $S \Rightarrow A$
! Both conditions are required, and "off" is the negation of $A$.

# 1.3
? When is $P \oplus Q$ true?
+ When exactly one of the two is true
- When at least one of the two is true
- When both are true
- When both have the same value
! Exclusive OR is false when both are true.

# 1.3
? How many different subformulas does $(P \land P) \lor Q$ have?
= 4
! The two leaves $P$ are the same formula. The tree has five nodes but only four different subformulas.

# 1.4
? Which formula is equivalent to $P \Rightarrow Q$?
+ $\neg P \lor Q$
- $P \lor \neg Q$
- $\neg P \land Q$
- $\neg (P \lor Q)$
! Both are false only for $P=1$, $Q=0$.

# 1.4
? Which set of connectives is functionally complete?
+ $\{\neg, \land\}$
- $\{\land, \lor\}$
- $\{\lor\}$
- $\{\land\}$
! OR follows from De Morgan. Without negation, a formula is always true when all atoms are true, so $\neg P$ cannot be expressed.

# 1.4
? How do you write $\neg (P \lor Q)$ with only $\neg$ and $\land$?
+ $\neg P \land \neg Q$
- $\neg P \land Q$
- $\neg (P \land Q)$
- $P \land \neg Q$
! De Morgan: neither of the two is true.

# 2.1
? Simplify $\neg (\neg P \lor Q)$.
+ $P \land \neg Q$
- $P \lor \neg Q$
- $\neg P \land Q$
- $P \land Q$
! De Morgan gives $\neg \neg P \land \neg Q$, and the double negation disappears.

# 2.1
? Simplify $(P \lor Q) \land (P \lor \neg Q)$.
+ $P$
- $Q$
- $P \land Q$
- It is always true
! Distributivity gives $P \lor (Q \land \neg Q)$, and the bracket is always false.

# 2.1
? Which formula is equivalent to $P \lor (P \land Q)$?
+ $P$
- $Q$
- $P \land Q$
- $P \lor Q$
! This is the absorption law. If $P \land Q$ is true, $P$ is true anyway.

# 2.2
? Which connective is not commutative?
+ $\Rightarrow$
- $\land$
- $\lor$
- $\oplus$
! $P \Rightarrow Q$ and $Q \Rightarrow P$ differ for $P=1$, $Q=0$.

# 2.2
? What does associativity allow?
+ Moving the brackets
- Swapping the operands
- Removing a negation
- Leaving out an operand
! Swapping operands is commutativity.

# 2.3
? What does it mean that $H$ follows from $\Gamma$?
+ Every model of $\Gamma$ is a model of $H$
- Some model of $\Gamma$ is a model of $H$
- $\Gamma$ and $H$ have the same models
- $H$ is valid
! One model of $\Gamma$ in which $H$ is false refutes the consequence.

# 2.3
? Which statement is true?
+ $P \land Q$ entails $Q$
- $P$ entails $Q$
- $P \lor Q$ entails $P$
- $P \lor Q$ entails $P \land Q$
! Every valuation that makes $P \land Q$ true has $Q=1$.

# 2.3
? $F$ is valid. What do you know about $\neg F$?
+ It is unsatisfiable
- It is valid
- It is satisfiable but not valid
- Nothing
! $F$ is true in every row, so $\neg F$ is false in every row.

# 2.4
? $F$ and $G$ are each satisfiable. What follows for $F \land G$?
+ Nothing, it may be unsatisfiable
- It is satisfiable
- It is valid
- It is unsatisfiable
! $P$ and $\neg P$ are both satisfiable, but not together.

# 2.4
? Are $P \lor Q$, $\neg P$ and $\neg Q$ jointly satisfiable?
+ No
- Yes, with $P=1$ and $Q=0$
- Yes, with $P=0$ and $Q=0$
- Yes, with $P=0$ and $Q=1$
! $\neg P$ and $\neg Q$ force $P=Q=0$, and then $P \lor Q$ is false.

# 3.1
? Which formula is in CNF?
+ $(P \lor \neg Q) \land R$
- $(P \land Q) \lor R$
- $\neg (P \lor Q) \land R$
- $P \Rightarrow Q$
! CNF is an AND of clauses, and each clause is an OR of literals. A negation may only stand directly in front of an atom.

# 3.1
? What is a literal?
+ An atom or its negation
- Any formula without brackets
- An AND of atoms
- Only an atom that is not negated
! $P$ and $\neg P$ are literals. $\neg \neg P$ and $P \land Q$ are not.

# 3.1
? What is the DNF of $P \land (Q \lor R)$?
+ $(P \land Q) \lor (P \land R)$
- $(P \lor Q) \land (P \lor R)$
- $P \lor (Q \land R)$
- $(P \land Q) \land R$
! AND is distributed over OR, so the outer connective becomes OR.

# 3.2
? Which clause is a Horn clause?
+ $\neg P \lor \neg Q \lor R$
- $P \lor Q$
- $P \lor Q \lor \neg R$
- $\neg P \lor Q \lor R$
! A Horn clause has at most one positive literal.

# 3.2
? Which rule is the clause $\neg P \lor \neg Q \lor R$?
+ $(P \land Q) \Rightarrow R$
- $(P \lor Q) \Rightarrow R$
- $R \Rightarrow (P \land Q)$
- $P \Rightarrow (Q \land R)$
! If both $P$ and $Q$ hold, only $R$ can make the clause true.

# 3.2
? Marking: the fact is $X$, the rules are $X \Rightarrow Y$, $Y \Rightarrow Z$ and $V \Rightarrow W$. How many atoms get marked?
= 3
! $X$, then $Y$, then $Z$. $V$ is never marked, so $W$ is not either.

# 3.3
? "Whenever a machine is faulty ($F$) it is serviced ($S$)." Which clause is it?
+ $\neg F \lor S$
- $F \lor \neg S$
- $F \land S$
- $\neg F \lor \neg S$
! $F \Rightarrow S$ becomes $\neg F \lor S$.

# 3.3
? You know $O$, $O \Rightarrow P$ and $\neg P$. What does that mean?
+ The three statements contradict each other
- $P$ is true
- $O$ is false
- They are all true for $O=1$, $P=1$
! $O$ forces $P$, which $\neg P$ forbids.

# 3.4
? When is a DNF satisfiable?
+ When at least one term has no complementary pair
- When all terms have no complementary pair
- When it has more than one term
- Always
! One term without a conflict can be made true, and that is enough for an OR.

# 3.4
? How do you satisfy a set of clauses that contain only negative literals?
+ Set all atoms to false
- Set all atoms to true
- It is impossible
- Set exactly one atom to true
! Then every negated atom is true.

# 4.1
? What does it mean that an inference rule is sound?
+ True premises guarantee a true conclusion
- Its conclusion is always true
- It can derive every true formula
- Its premises are always true
! Deriving everything that follows would be completeness.

# 4.1
? What follows from $P \lor Q$ and $\neg Q \lor R$?
+ $P \lor R$
- $P \land R$
- $Q$
- $R$
! This is resolution on $Q$. If $P$ and $R$ were both false, $Q$ would have to be true and false.

# 4.1
? What follows from $H \Rightarrow J$ and $J$?
+ Nothing about $H$
- $H$
- $\neg H$
- $H \land J$
! Concluding $H$ would confuse the implication with its converse.

# 4.2
? What does König's lemma say?
+ An infinite, finitely branching tree has an infinite branch
- Every infinite tree has an infinite branch
- Every finite tree has a longest branch
- Every infinite tree branches infinitely
! Without finite branching it fails: a root can have infinitely many finite branches of growing length.

# 4.2
? Every node of an infinite tree has at most 3 children. How many infinite branches are guaranteed?
+ At least one
- Exactly one
- At least three
- None
! König's lemma gives one branch, and it need not be the only one.

# 4.3
? What does the compactness theorem say about an infinite set of formulas?
+ It is satisfiable if every finite subset is satisfiable
- It is satisfiable if every single formula is satisfiable
- It is never satisfiable
- It is always equivalent to one formula
! Single formulas are not enough: $P$ and $\neg P$ are each satisfiable.

# 4.3
? How many models does the set of all $P_{i} \Leftrightarrow P_{i+1}$ with $i \ge 1$ have?
= 2
! All atoms have the same value: all true or all false.

# 4.3
? Which valuation satisfies all formulas $P_{i} \lor P_{i+1}$?
+ All atoms true
- All atoms false
- Only $P_{1}$ true
- There is none
! In each pair of neighbors at least one atom must be true.

# 4.4
? What is a tree?
+ A connected graph without cycles
- Any graph without cycles
- Any connected graph
- A graph in which every vertex has two neighbors
! A graph without cycles that is not connected is a forest.

# 4.4
? Why is a tree with a vertex of degree 3 never part of a path?
+ Every vertex of a path has degree at most 2
- A path has too few vertices
- A path contains a cycle
- A path is not a tree
! Deleting vertices or edges cannot increase a degree.

# 5.1
? What is the resolvent of $\{X,Y\}$ and $\{\neg X,Z\}$?
+ $\{Y,Z\}$
- $\{X,Y,Z\}$
- $\{Y\}$
- The empty clause
! The pair $X$ and $\neg X$ is removed, and the rest is united.

# 5.1
? What does it mean if you derive the empty clause?
+ The clause set is unsatisfiable
- The clause set is valid
- The clause set is satisfiable
- You need more clauses
! No valuation satisfies the empty clause, and every derived clause follows from the set.

# 5.1
? What is the result of resolving $\{B\}$ with $\{\neg B\}$?
+ The empty clause
- $\{B, \neg B\}$
- $\{B\}$
- Resolution is not possible
! After removing the pair, nothing is left.

# 5.2
? How do you show with resolution that $H$ is valid?
+ Derive the empty clause from $\neg H$
- Derive the empty clause from $H$
- Derive $H$ from the empty clause
- Show that $H$ has no resolvents
! $H$ is valid exactly when $\neg H$ is unsatisfiable.

# 5.2
? Which set do you refute to show that $H$ follows from $\Gamma$?
+ $\Gamma$ together with $\neg H$
- $\Gamma$ together with $H$
- Only $\neg H$
- $\neg \Gamma$ together with $H$
! A model of $\Gamma$ and $\neg H$ would be a countermodel.

# 5.3
? How many different unit clauses can you build from 5 atoms, positive and negative?
= 10
! Each atom gives two literals: $2 \cdot 5 = 10$.

# 5.3
? Why does propositional resolution always end if you only add new clauses?
+ There are only finitely many clauses over finitely many atoms
- Every resolvent is shorter than its parents
- The empty clause is always found
- Each clause may be used only once
! Resolvents can be longer than their parents, but the supply of possible clauses is finite.

# 5.4
? What does the clause $P \lor \neg P$ tell you about $P$?
+ Nothing
- $P$ is true
- $P$ is false
- The clause set is unsatisfiable
! It is a tautology and can be deleted.

# 5.4
? A rule derives $P$ from $P \lor Q$. Which valuation shows that it is not sound?
+ $P=0$, $Q=1$
- $P=1$, $Q=0$
- $P=1$, $Q=1$
- $P=0$, $Q=0$
! The premise is true and the conclusion false. For $P=Q=0$ the premise is false already.

# 5.4
? How many complementary pairs does one resolution step remove?
= 1
! Removing two pairs at once is not sound. From $\{P,Q\}$ and $\{\neg P,\neg Q\}$ you may not derive the empty clause.

# 6.1
? What does a disjunction do in a tableau?
+ It splits the branch
- It adds both parts to the same branch
- It closes the branch
- It is ignored
! A conjunction adds both parts to one branch, a disjunction offers alternatives.

# 6.1
? When does a branch close?
+ When it contains an atom and its negation
- When all formulas are decomposed
- When it contains only negated atoms
- When it has been split
! A branch that is fully decomposed without a conflict stays open and gives a model.

# 6.1
? How many open branches does the finished tableau for $P \land (Q \lor R)$ have?
= 2
! One branch contains $P$ and $Q$, the other $P$ and $R$.

# 6.2
? What do you start with to show that $F$ is valid with a tableau?
+ $\neg F$
- $F$
- All atoms of $F$
- $F \lor \neg F$
! If all branches close, no valuation makes $F$ false.

# 6.2
? The tableau for $\neg F$ has a finished open branch. What does it show?
+ $F$ is not valid
- $F$ is valid
- $F$ is unsatisfiable
- $\neg F$ is valid
! The branch describes a valuation in which $F$ is false.

# 6.3
? Which property does the relation $\{(a,a),(b,b),(a,b)\}$ on $\{a,b\}$ not have?
+ Symmetric
- Reflexive
- Transitive
- It has all three
! $(a,b)$ is in the relation but $(b,a)$ is not.

# 6.3
? What does transitive mean?
+ $xRy$ and $yRz$ imply $xRz$
- $xRy$ implies $yRx$
- $xRx$ for all $x$
- $xRy$ and $xRz$ imply $yRz$
! "$xRy$ and $xRz$ imply $yRz$" is the Euclidean property.

# 6.4
? $xRy$ means $|x| = |y|$ on $\mathbb{Z}$. What is the class of 3?
+ $\{3,-3\}$
- $\{3\}$
- $\{0,3\}$
- All positive integers
! Exactly 3 and $-3$ have the absolute value 3.

# 6.4
? Which statement about two equivalence classes is true?
+ They are equal or have no common element
- They always have a common element
- They have the same size
- One contains the other
! That is why the classes form a partition.

# 6.4
? How many equivalence classes does "has the same parity" have on the integers?
= 2
! The even numbers and the odd numbers.

# 7.1
? Which of these is a term?
+ $f(a)$
- $P(a)$
- $\forall x \, P(x)$
- $\neg P(a)$
! A term names an object. A predicate applied to terms is a formula.

# 7.1
? What does a structure for a first-order formula contain?
+ A nonempty universe and a meaning for every symbol
- Only truth values for the predicates
- Only a universe
- A proof of the formula
! Constants, functions and predicates all need an interpretation.

# 7.2
? The universe is $\{a,b\}$ and $P$ holds only for $a$. Which sentence is true?
+ $\exists x \, P(x)$
- $\forall x \, P(x)$
- $\neg \exists x \, P(x)$
- $P(b)$
! $a$ is a witness, and $b$ refutes the universal sentence.

# 7.2
? How do you refute $\forall x \exists y \, R(x,y)$?
+ Find one $x$ for which no $y$ works
- Find one $y$ that does not work for all $x$
- Find one pair with $\neg R(x,y)$
- Show that no $y$ works for any $x$
! Each $x$ may have its own $y$, so one failing pair is not enough.

# 7.3
? Which sentence is true over the integers?
+ $\forall x \exists y \, (y > x)$
- $\exists y \forall x \, (y > x)$
- $\exists x \forall y \, (x \ge y)$
- $\forall x \forall y \, (y > x)$
! For each $x$ choose $y = x+1$. There is no largest integer.

# 7.3
? Which implication always holds?
+ $\exists y \forall x \, R(x,y) \Rightarrow \forall x \exists y \, R(x,y)$
- $\forall x \exists y \, R(x,y) \Rightarrow \exists y \forall x \, R(x,y)$
- $\exists x \, P(x) \Rightarrow \forall x \, P(x)$
- $\forall x \exists y \, R(x,y) \Rightarrow \forall x \forall y \, R(x,y)$
! One $y$ that works for everyone also works for each single $x$.

# 7.4
? What does $\forall x \forall y \, (x = y)$ say about the universe?
+ It has exactly one element
- It has at most two elements
- It is infinite
- It is empty
! All elements are equal, and a universe is never empty.

# 7.4
? How many inequalities do you need to say that 4 objects are pairwise different?
= 6
! $C(4,2) = 6$ pairs.

# 7.4
? Which sentence says that there are at least two objects?
+ $\exists x \exists y \, (x \ne y)$
- $\exists x \exists y \, (x = y)$
- $\forall x \forall y \, (x \ne y)$
- $\exists x \exists y \, (P(x) \land P(y))$
! Two variables alone may name the same object, so the inequality is needed.

# 7.2
? In a finite universe, what does $\forall x \, P(x)$ correspond to?
+ An AND over all elements
- An OR over all elements
- An implication
- A negation
! $\exists x \, P(x)$ corresponds to an OR.

# 8.1
? What is $\neg \exists x \, P(x)$ equivalent to?
+ $\forall x \, \neg P(x)$
- $\exists x \, \neg P(x)$
- $\neg \forall x \, P(x)$
- $\forall x \, P(x)$
! Nobody satisfies $P$ exactly when everybody fails $P$.

# 8.1
? What is $\neg \forall x \, (P(x) \Rightarrow Q(x))$ equivalent to?
+ $\exists x \, (P(x) \land \neg Q(x))$
- $\exists x \, (P(x) \Rightarrow \neg Q(x))$
- $\forall x \, (P(x) \land \neg Q(x))$
- $\exists x \, (\neg P(x) \lor Q(x))$
! The quantifier changes, and a negated implication is "premise and not conclusion".

# 8.2
? What is prenex form?
+ All quantifiers stand at the front
- There are no quantifiers
- All quantifiers are universal
- Every clause has one positive literal
! The part without quantifiers behind the prefix is called the matrix.

# 8.2
? What is the Skolem form of $\forall x \exists y \, R(x,y)$?
+ $\forall x \, R(x,f(x))$
- $\forall x \, R(x,c)$
- $R(c,f(c))$
- $\exists y \, R(f(y),y)$
! $y$ may depend on $x$, so a new function is needed and not a constant.

# 8.2
? What is the Skolem form of $\exists x \, P(x)$?
+ $P(c)$ with a new constant $c$
- $P(f(x))$ with a new function $f$
- $\forall x \, P(x)$
- $P(x)$
! No universal quantifier stands before $\exists x$, so a constant is enough.

# 8.2
? What does Skolemization preserve?
+ Satisfiability
- Logical equivalence
- Validity
- The number of quantifiers
! The new symbols change the language, so the formulas are only equisatisfiable.

# 8.3
? How do you show that a formula is satisfiable?
+ Give one structure in which it is true
- Show that it is true in all structures
- Give one structure in which it is false
- Show that its negation is valid
! One model is enough.

# 8.3
? What is true of $\exists x \, P(x)$?
+ It is satisfiable but not valid
- It is valid
- It is unsatisfiable
- It is neither satisfiable nor valid
! It is false when $P$ is empty and true when $P$ contains an element.

# 8.4
? In $P(x) \land \forall x \, Q(x)$, which $x$ is free?
+ The $x$ in $P(x)$
- The $x$ in $Q(x)$
- Both
- Neither
! The quantifier only reaches as far as $Q(x)$.

# 8.4
? What is a prenex form of $\forall x \, P(x) \lor \forall x \, Q(x)$?
+ $\forall x \forall y \, (P(x) \lor Q(y))$
- $\forall x \, (P(x) \lor Q(x))$
- $\exists x \forall y \, (P(x) \lor Q(y))$
- $\forall x \exists y \, (P(x) \lor Q(y))$
! The second variable must be renamed first. With only one shared $x$ the formula would be weaker, because each object could satisfy a different part.

# 9.1
? Which substitution unifies $P(x,a)$ and $P(b,y)$?
+ $x \mapsto b$, $y \mapsto a$
- $x \mapsto a$, $y \mapsto b$
- $x \mapsto y$
- They cannot be unified
! Compare the arguments one after the other. Both become $P(b,a)$.

# 9.1
? Can $x$ and $f(x)$ be unified?
+ No, $x$ occurs in $f(x)$
- Yes, with $x \mapsto f(x)$
- Yes, with $x \mapsto a$
- Only if $f$ is a constant
! The substitution would never come to an end.

# 9.1
? What is the resolvent of $\{\neg P(x),Q(x)\}$ and $\{P(c)\}$?
+ $\{Q(c)\}$
- $\{Q(x)\}$
- $\{P(c),Q(c)\}$
- The empty clause
! The substitution $x \mapsto c$ is applied to the whole clause.

# 9.2
? What happens when first-order resolution runs on a satisfiable set of clauses?
+ It may run forever
- It always ends
- It derives the empty clause
- It finds a model
! New terms can appear again and again. If the set is unsatisfiable, the empty clause can be found.

# 9.2
? Which structure shows that $\exists x \, P(x)$ does not imply $\forall x \, P(x)$?
+ Universe $\{a,b\}$ and $P$ holds only for $a$
- Universe $\{a\}$ and $P$ holds for $a$
- Universe $\{a,b\}$ and $P$ holds for both
- Universe $\{a,b\}$ and $P$ holds for neither
! The premise must be true and the conclusion false.

# 9.3
? "Every registered user has an account." Which formula is it?
+ $\forall x \, (R(x) \Rightarrow A(x))$
- $\forall x \, (R(x) \land A(x))$
- $\exists x \, (R(x) \Rightarrow A(x))$
- $\forall x \, (A(x) \Rightarrow R(x))$
! With AND it would claim that everything is registered and has an account.

# 9.3
? "Some device is active and damaged." Which formula is it?
+ $\exists x \, (A(x) \land D(x))$
- $\exists x \, (A(x) \Rightarrow D(x))$
- $\forall x \, (A(x) \land D(x))$
- $\exists x \, A(x) \land \exists x \, D(x)$
! With two separate quantifiers it could be two different devices.

# 9.4
? What does the Herbrand universe of the constant $a$ and the unary function $f$ contain?
+ $a, f(a), f(f(a)), \ldots$
- Only $a$
- $a$ and $f(a)$
- All variables
! It contains every term without variables that can be built.

# 9.4
? What follows from $a = b$ and $P(a)$?
+ $P(b)$
- $\neg P(b)$
- $P(x)$ for every $x$
- Nothing
! Equal objects can be replaced by each other.

# 9.4
? How many elements does the Herbrand universe have if there are the constants $a$ and $b$ and no function?
= 2
! Without a function no further terms can be built.

# 10.1
? What proves directly that a first-order formula is satisfiable?
+ A model
- A long run of resolution without the empty clause
- A proof of its negation
- A closed tableau
! Resolution that has not found a contradiction yet may still find one.

# 10.1
? Is $\forall x \, (P(x) \Rightarrow P(f(x))) \land P(a)$ satisfiable?
+ Yes, with one element, $f(a) = a$ and $P(a)$ true
- No, because the terms never end
- Only in an infinite universe
- No, because $P(a)$ contradicts the rule
! A single element is enough here.

# 10.2
? When is $\Box A$ true at a world?
+ When $A$ is true at all accessible worlds
- When $A$ is true at some accessible world
- When $A$ is true at the world itself
- When $A$ is true at all worlds of the model
! Only the accessible worlds count.

# 10.2
? "Some future day is dry" ($D$). Which formula is it?
+ $\diamond D$
- $\Box D$
- $\neg \diamond D$
- $D$
! Diamond needs at least one accessible world.

# 10.3
? A world has no successors. What holds there?
+ $\Box P$ is true and $\diamond P$ is false
- $\Box P$ is false and $\diamond P$ is true
- Both are true
- Both are false
! "All successors" holds trivially, and "some successor" cannot be fulfilled.

# 10.3
? World $w$ has the successors $u$ and $v$. $A$ is true at $u$ and false at $v$. What holds at $w$?
+ $\diamond A$ but not $\Box A$
- $\Box A$ but not $\diamond A$
- Both
- Neither
! $u$ is a witness, and $v$ is a counterexample.

# 10.3
? The edges are $w \to u$, $w \to v$ and $u \to t$. $P$ holds only at $t$. Is $\Box \diamond P$ true at $w$?
+ No, because $v$ has no successor
- Yes, because $t$ is reachable
- Yes, because $u$ reaches $t$
- No, because $P$ is false at $u$
! $\diamond P$ must hold at both $u$ and $v$.

# 10.4
? On which frames is $\Box P \Rightarrow P$ valid?
+ On reflexive frames
- On all frames
- On symmetric frames
- On no frames
! The world must be able to see itself. A symmetric frame can have a world without any edge.

# 10.4
? What is $\neg \Box P$ equivalent to?
+ $\diamond \neg P$
- $\Box \neg P$
- $\neg \diamond P$
- $\diamond P$
! "Not at all successors" means "at some successor not".

# 10.4
? How do you refute that a modal formula is valid?
+ Give a frame, a valuation and a world where it is false
- Give a world where it is true
- Show that it contains a box
- Show that it is false in all models
! Small frames with one or two worlds are often enough.

# 11.1
? What is the modal rank of $P \lor \Box Q$?
= 1
! $P$ has rank 0, $\Box Q$ has rank 1, and OR takes the maximum.

# 11.1
? What is the modal rank of $\diamond (\Box P \land \diamond \Box Q)$?
= 3
! Inside the bracket the maximum is 2, and the outer diamond adds 1.

# 11.1
? What does the modal rank count?
+ The deepest nesting of modal operators
- The number of modal operators
- The number of worlds
- The number of atoms
! $\Box P \land \Box Q$ has two operators but rank 1.

# 11.2
? What does $\diamond P$ at $w$ do in a tableau?
+ It creates a new accessible world with $P$
- It adds $P$ to all accessible worlds
- It adds $P$ at $w$
- It splits the branch
! A box, in contrast, adds its formula to every accessible world.

# 11.2
? When does a branch close in a modal tableau?
+ When $P$ and $\neg P$ stand at the same world
- When $P$ and $\neg P$ stand at any two worlds
- When a world has no successors
- When a box is decomposed
! At different worlds an atom may have different values.

# 11.2
? A box stands at $w$, and a diamond creates another successor of $w$. What must you do?
+ Apply the box to the new world too
- Nothing, the box was already used
- Close the branch
- Delete the box
! A box holds for all accessible worlds, also for those created later.

# 11.3
? What is $\neg \diamond P$ equivalent to?
+ $\Box \neg P$
- $\diamond \neg P$
- $\neg \Box P$
- $\Box P$
! No accessible world satisfies $P$.

# 11.3
? Which formula is valid on all frames?
+ $\Box (P \land Q) \Rightarrow \Box P$
- $\Box P \Rightarrow P$
- $P \Rightarrow \diamond P$
- $\Box P \Rightarrow \diamond P$
! The other formulas fail at a world without successors when $P$ is chosen suitably.

# 11.4
? The edges are $w \to u$ and $u \to v$. Which edge is missing for a transitive frame?
+ $w \to v$
- $v \to w$
- $u \to w$
- $w \to w$
! From $wRu$ and $uRv$ must follow $wRv$.

# 11.4
? Which formula is valid on all transitive frames?
+ $\Box P \Rightarrow \Box \Box P$
- $\Box P \Rightarrow P$
- $P \Rightarrow \Box P$
- $\diamond P \Rightarrow \Box P$
! Whatever is reachable in two steps is also reachable in one step.
''';
