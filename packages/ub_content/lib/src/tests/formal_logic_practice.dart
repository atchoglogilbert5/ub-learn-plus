// Tasks like the ones on the exercise sheets, with other values and stories.
const formalLogicPracticeQuestions = r'''
# 1.1
? In how many of the 8 rows is $(P \lor Q) \Rightarrow (Q \land R)$ true?
= 4
! It is false when $P \lor Q$ is true and $Q \land R$ is false. $P \lor Q$ is true in 6 rows, and in 2 of them $Q = R = 1$. So it is false in 4 rows and true in 4.

# 1.1
? How many different subformulas does $\neg (P \land Q) \lor (P \land Q)$ have?
= 5
! They are $P$, $Q$, $P \land Q$, $\neg (P \land Q)$ and the whole formula. $P \land Q$ counts only once.

# 1.2
? Each person always lies or always tells the truth. Ada says "Ben lies". Ben says "We both tell the truth". Who tells the truth?
+ Only Ada
- Only Ben
- Both
- Nobody
! If Ben told the truth, Ada would too, but she says that he lies. So Ben lies, and Ada's sentence is true.

# 1.2
? Each person always lies or always tells the truth. $A$ says: "If I tell the truth, then $B$ does too." What are $A$ and $B$?
+ Both tell the truth
- Only $A$ tells the truth
- Only $B$ tells the truth
- Both lie
! If $A$ lied, the left side of "if" would be false and the sentence true. So $A$ tells the truth, and then $B$ does too.

# 1.3
? In how many of the 8 rows is $P \oplus Q \oplus R$ true?
= 4
! It is true when an odd number of atoms is true: 3 rows with one true atom and 1 row with three.

# 1.3
? How many nodes does the syntax tree of $\neg (P \land Q) \lor \neg P$ have?
= 7
! There are 3 leaves ($P$, $Q$, $P$), one $\land$, two $\neg$ and one $\lor$.

# 1.4
? $N(P,Q)$ stands for $\neg (P \land Q)$. Which formula is equivalent to $\neg P$?
+ $N(P,P)$
- $N(P,Q)$
- $N(P,N(P,P))$
- $N(N(P,P),N(P,P))$
! $N(P,P)$ is $\neg (P \land P)$, which is $\neg P$.

# 1.4
? Why can no formula with only $\land$ and $\lor$ be equivalent to $\neg P$?
+ All these formulas are true if all atoms are true
- They always need two different atoms
- De Morgan's law does not hold for them
- They are always satisfiable
! With all atoms true, $\land$ and $\lor$ only give 1. But $\neg P$ is then 0.

# 2.1
? Simplify $(P \Rightarrow Q) \land (P \Rightarrow \neg Q)$.
+ $\neg P$
- $\neg Q$
- $P$
- $P \land \neg Q$
! It is $(\neg P \lor Q) \land (\neg P \lor \neg Q)$, so $\neg P \lor (Q \land \neg Q)$, which is $\neg P$.

# 2.1
? Which formula is equivalent to $\neg (P \Rightarrow (Q \lor R))$?
+ $P \land \neg Q \land \neg R$
- $\neg P \land \neg Q \land \neg R$
- $P \land (\neg Q \lor \neg R)$
- $\neg P \lor Q \lor R$
! An implication is false only if its left side is true and its right side false. $Q \lor R$ is false only if both are.

# 2.2
? Which valuation shows that $\Rightarrow$ is not associative?
+ $P=0$, $Q=0$, $R=0$
- $P=1$, $Q=1$, $R=1$
- $P=1$, $Q=0$, $R=0$
- $P=0$, $Q=0$, $R=1$
! There $(P \Rightarrow Q) \Rightarrow R$ is $1 \Rightarrow 0$, so 0, but $P \Rightarrow (Q \Rightarrow R)$ is 1.

# 2.2
? $P \circ Q$ stands for $P \land \neg Q$. Which properties does it have?
+ Neither commutative nor associative
- Commutative and associative
- Only commutative
- Only associative
! $1 \circ 0 = 1$, but $0 \circ 1 = 0$. And $(1 \circ 0) \circ 1 = 0$, but $1 \circ (0 \circ 1) = 1$.

# 2.3
? $F$ is a tautology and $G$ is satisfiable. What is certain about $F \land G$?
+ It is satisfiable
- It is a tautology
- It is unsatisfiable
- Nothing
! Take a valuation that satisfies $G$. $F$ is true for every valuation, so also for this one.

# 2.3
? $F \Rightarrow G$ is a tautology and $G$ is unsatisfiable. What is $F$?
+ Unsatisfiable
- A tautology
- Satisfiable, but not a tautology
- This cannot be decided
! $G$ is always false. The implication is always true, so $F$ must always be false too.

# 2.4
? You have $P$ and $Q$. Which formula goes with them, so that any two are jointly satisfiable, but not all three?
+ $\neg (P \land Q)$
- $\neg P$
- $P \lor Q$
- $P \Rightarrow Q$
! With $P$ alone set $Q=0$, with $Q$ alone set $P=0$. Only $P$ and $Q$ together make it false.

# 2.4
? Are $P \Rightarrow Q$, $Q \Rightarrow \neg P$ and $P \lor Q$ jointly satisfiable?
+ Yes, with $P=0$ and $Q=1$
- Yes, with $P=1$ and $Q=0$
- Yes, with $P=1$ and $Q=1$
- No
! $P=1$ would force $Q=1$ and then $P=0$. With $P=0$, $Q$ must be true, and this works.

# 3.1
? What is the CNF of $P \Rightarrow (Q \land R)$?
+ $(\neg P \lor Q) \land (\neg P \lor R)$
- $(\neg P \land Q) \lor (\neg P \land R)$
- $\neg P \lor (Q \land R)$
- $(P \lor Q) \land (P \lor R)$
! $\neg P \lor (Q \land R)$ is equivalent, but only distributing $\lor$ over $\land$ gives an AND of clauses.

# 3.1
? What is the DNF of $(P \lor Q) \land \neg R$?
+ $(P \land \neg R) \lor (Q \land \neg R)$
- $(P \lor \neg R) \land (Q \lor \neg R)$
- $P \lor (Q \land \neg R)$
- $(P \land Q) \lor \neg R$
! $\neg R$ must be joined to both parts of the disjunction.

# 3.2
? The facts are $A$ and $B$. The rules are $(A \land B) \Rightarrow C$, $C \Rightarrow D$, $E \Rightarrow F$ and $(D \land E) \Rightarrow G$. How many atoms get marked?
= 4
! $A$ and $B$ give $C$, and $C$ gives $D$. $E$ is never marked, so $F$ and $G$ are not marked either.

# 3.2
? Is $A \land (A \Rightarrow B) \land ((A \land B) \Rightarrow C) \land (\neg B \lor \neg C)$ satisfiable?
+ No, because $B$ and $C$ are both marked
- Yes, with $A=B=C=1$
- Yes, if only $A$ is true
- Yes, because $\neg B \lor \neg C$ has no positive literal
! $A$ gives $B$, and both give $C$. Then $\neg B \lor \neg C$ is false.

# 3.3
? "If the door is open ($D$) and the alarm is on ($A$), the siren sounds ($S$)." Which clause is it?
+ $\neg D \lor \neg A \lor S$
- $D \lor A \lor \neg S$
- $\neg D \lor \neg A \lor \neg S$
- $D \lor A \lor S$
! $(D \land A) \Rightarrow S$ is $\neg (D \land A) \lor S$. De Morgan gives the clause.

# 3.3
? Which sentence does not give a Horn clause?
+ If it rains, you take the bus or the train
- If it rains, you take the bus
- You never take the bus and the train together
- If it rains and you are late, you take the train
! The bus and the train are both positive literals in the same clause. A Horn clause has at most one.

# 3.4
? Which DNF is unsatisfiable?
+ $(P \land \neg P) \lor (Q \land R \land \neg Q)$
- $(P \land \neg Q) \lor (Q \land \neg Q)$
- $(P \land Q) \lor (P \land \neg P)$
- $(\neg P \land \neg Q) \lor (R \land \neg R)$
! A DNF is unsatisfiable only if every term contains an atom and its negation.

# 3.4
? How many of the four terms in $(A \land \neg B) \lor (B \land \neg B) \lor (A \land C \land \neg A) \lor \neg C$ are satisfiable?
= 2
! $A \land \neg B$ and $\neg C$ have no complementary pair.

# 4.1
? Which inference is sound?
+ From $P \Rightarrow Q$ and $\neg Q$ to $\neg P$
- From $P \Rightarrow Q$ and $\neg P$ to $\neg Q$
- From $P \lor Q$ to $P$
- From $P \Rightarrow Q$ to $Q$
! If $P$ were true, $Q$ would be true too, but $\neg Q$ is a premise.

# 4.1
? A rule goes from $P \Rightarrow Q$ to $Q \Rightarrow P$. Which valuation shows that it is not sound?
+ $P=0$, $Q=1$
- $P=1$, $Q=0$
- $P=1$, $Q=1$
- $P=0$, $Q=0$
! There $P \Rightarrow Q$ is true and $Q \Rightarrow P$ is false. With $P=1$ and $Q=0$ the premise is already false.

# 4.2
? The root of a tree has infinitely many children. Below child number $n$ hangs a single path of length $n$. What is true?
+ The tree is infinite but has no infinite branch
- König's lemma gives an infinite branch
- The tree is finite
- Every node has finitely many children
! Each branch ends after finitely many steps. The lemma does not apply, because the root has infinitely many children.

# 4.2
? Every node of a rooted tree has finitely many children, and no branch is infinite. What follows?
+ The tree is finite
- The tree is infinite
- Every node has exactly one child
- All branches have the same length
! If the tree were infinite, König's lemma would give an infinite branch.

# 4.3
? What do the models of all $P_{i} \Rightarrow P_{i+1}$ with $i \ge 1$ look like?
+ Once an atom is true, all later ones are true
- Once an atom is false, all later ones are false
- All atoms have the same value
- All atoms are true
! A true $P_{i}$ forces $P_{i+1}$. A false $P_{i}$ forces nothing for the next atom.

# 4.3
? How many models does the set of $P_{1}$ and all $P_{i} \Leftrightarrow \neg P_{i+1}$ with $i \ge 1$ have?
= 1
! $P_{1}$ is true, so $P_{2}$ is false, $P_{3}$ is true, and so on. Every value is fixed.

# 4.4
? How many edges does a tree with 10 vertices have?
= 9
! A tree with $n$ vertices always has $n-1$ edges.

# 4.4
? In a tree every vertex has degree at most 3. Can it contain a vertex with 4 neighbours as part of a subtree?
+ No, a subtree cannot have a larger degree
- Yes, if the tree is infinite
- Yes, if the tree has more than 5 vertices
- No, because 4 neighbours form a cycle
! Deleting vertices and edges never increases a degree.

# 5.1
? What is the resolvent of $\{P,\neg Q,R\}$ and $\{Q,R,S\}$?
+ $\{P,R,S\}$
- $\{P,S\}$
- $\{P,Q,R,S\}$
- $\{P,\neg Q,S\}$
! Only $Q$ and $\neg Q$ are removed. $R$ stays and stands in the set once.

# 5.1
? What is true of the clauses $\{A,B\}$, $\{\neg A,B\}$, $\{A,\neg B\}$ and $\{\neg A,\neg B\}$?
+ They are unsatisfiable
- They are satisfied by $A=1$, $B=0$
- They are satisfied by $A=0$, $B=0$
- They are satisfiable, because there is no unit clause
! $\{A,B\}$ and $\{\neg A,B\}$ give $\{B\}$. $\{A,\neg B\}$ and $\{\neg A,\neg B\}$ give $\{\neg B\}$. Together they give the empty clause.

# 5.2
? You show with resolution that $(P \land Q) \Rightarrow P$ is valid. Which clauses do you start with?
+ $\{P\}$, $\{Q\}$, $\{\neg P\}$
- $\{\neg P,\neg Q,P\}$
- $\{P,Q\}$, $\{\neg P\}$
- $\{\neg P\}$, $\{\neg Q\}$, $\{P\}$
! The negation is $P \land Q \land \neg P$, so there are three unit clauses.

# 5.2
? Does $P \Rightarrow R$ follow from $P \Rightarrow Q$ and $Q \Rightarrow R$? Which clauses do you refute?
+ $\{\neg P,Q\}$, $\{\neg Q,R\}$, $\{P\}$, $\{\neg R\}$
- $\{\neg P,Q\}$, $\{\neg Q,R\}$, $\{\neg P,R\}$
- $\{\neg P,Q\}$, $\{\neg Q,R\}$, $\{\neg P\}$, $\{R\}$
- $\{P,\neg Q\}$, $\{Q,\neg R\}$, $\{P\}$, $\{\neg R\}$
! The premises stay as they are. The negated conclusion is $P \land \neg R$.

# 5.3
? How many clauses without a complementary pair exist over 3 atoms, counting the empty clause?
= 27
! Each atom is positive, negative or missing, so there are $3 \cdot 3 \cdot 3 = 27$.

# 5.3
? The clauses are $\{A\}$, $\{\neg A,B\}$, $\{\neg B,C\}$ and $\{\neg C,D,E\}$. How many atoms does unit propagation set to true?
= 3
! $A$ forces $B$, and $B$ forces $C$. Then $\{D,E\}$ is left, which is no unit clause.

# 5.4
? Which clause can one correct resolution step derive from $\{P,Q\}$ and $\{\neg P,\neg Q\}$?
+ $\{Q,\neg Q\}$
- The empty clause
- $\{P\}$
- $\{\neg Q\}$
! One step removes only one pair. Removing $P$ and $\neg P$ leaves $Q$ and $\neg Q$.

# 5.4
? A wrong rule derives the empty clause from $\{P,Q\}$ and $\{\neg P,\neg Q\}$. Which valuation shows the mistake?
+ $P=1$, $Q=0$
- $P=1$, $Q=1$
- $P=0$, $Q=0$
- None, the clauses are unsatisfiable
! It satisfies both clauses, so they cannot be contradictory.

# 6.1
? How many open branches does the finished tableau for $(P \lor Q) \land (\neg P \lor R)$ have?
= 3
! There are four branches. Only the one with $P$ and $\neg P$ closes.

# 6.1
? What does the finished tableau for $P \land (P \Rightarrow Q) \land \neg Q$ show?
+ All branches close, so it is unsatisfiable
- All branches close, so it is valid
- One branch stays open, so it is satisfiable
- Two branches stay open, so it has two models
! $P \Rightarrow Q$ splits into $\neg P$ and $Q$. The first contradicts $P$, the second $\neg Q$.

# 6.2
? The tableau for the negation of $(P \lor Q) \Rightarrow P$ has an open branch. Which valuation does it give?
+ $P=0$, $Q=1$
- $P=1$, $Q=0$
- $P=1$, $Q=1$
- $P=0$, $Q=0$
! The negation gives $P \lor Q$ and $\neg P$. The branch with $Q$ stays open.

# 6.2
? You test with a tableau whether $Q$ follows from $P \lor Q$ and $\neg P$. What do you start with?
+ $P \lor Q$, $\neg P$ and $\neg Q$
- $P \lor Q$, $\neg P$ and $Q$
- $\neg (P \lor Q)$, $P$ and $\neg Q$
- Only $\neg Q$
! Take the premises as they are and negate only the conclusion.

# 6.3
? $R=\{(1,2),(2,3)\}$ on $\{1,2,3\}$. How many pairs must you add at least to make it reflexive and transitive?
= 4
! You need $(1,1)$, $(2,2)$, $(3,3)$ and $(1,3)$.

# 6.3
? Euclidean means that $xRy$ and $xRz$ imply $yRz$. Which pair is missing in $R=\{(1,2)\}$ on $\{1,2\}$?
+ $(2,2)$
- $(1,1)$
- $(2,1)$
- None
! Take $x=1$ and $y=z=2$. Then $2R2$ must hold.

# 6.4
? $xRy$ means that $x-y$ is divisible by 4, on $\mathbb{Z}$. How many equivalence classes are there?
= 4
! There is one class for each remainder: 0, 1, 2 and 3.

# 6.4
? $xRy$ means $|x-y| \le 1$ on $\mathbb{Z}$. Is it an equivalence relation?
+ No, it is not transitive
- No, it is not symmetric
- No, it is not reflexive
- Yes
! $1R2$ and $2R3$ hold, but $|1-3| = 2$.

# 7.1
? The universe is $\{1,2,3\}$, $P$ holds for 1 and 2, and $f(1)=2$, $f(2)=3$, $f(3)=1$. For how many $x$ is $P(f(x))$ true?
= 2
! $P(f(1))$ is $P(2)$ and $P(f(3))$ is $P(1)$, both true. $P(f(2))$ is $P(3)$, which is false.

# 7.1
? Which variables are free in $\forall x \, R(x,f(y))$?
+ Only $y$
- Only $x$
- $x$ and $y$
- None
! $\forall x$ binds $x$. No quantifier binds $y$, also not inside $f(y)$.

# 7.2
? The universe is $\{1,2,3\}$ and $R(x,y)$ means $x<y$. Which sentence is true?
+ $\exists x \forall y \, \neg R(x,y)$
- $\forall x \exists y \, R(x,y)$
- $\exists x \forall y \, R(x,y)$
- $\forall x \forall y \, (R(x,y) \lor R(y,x))$
! Take $x=3$: no element is larger. This also refutes $\forall x \exists y \, R(x,y)$.

# 7.2
? The universe is $\{0,1,2,3\}$. For how many $x$ is $\exists y \, (y+y=x)$ true?
= 2
! It holds for 0 with $y=0$ and for 2 with $y=1$. 1 and 3 are odd.

# 7.3
? The universe is $\{a,b\}$ and $R$ holds only for $(a,b)$ and $(b,a)$. What is true?
+ $\forall x \exists y \, R(x,y)$ is true, $\exists y \forall x \, R(x,y)$ is false
- $\forall x \exists y \, R(x,y)$ is false, $\exists y \forall x \, R(x,y)$ is true
- Both are true
- Both are false
! Every element has a partner, but it is a different one each time. No single $y$ works for both.

# 7.3
? Which sentence is true over the natural numbers $0,1,2,\ldots$?
+ $\exists x \forall y \, (x \le y)$
- $\exists x \forall y \, (y \le x)$
- $\forall x \exists y \, (y < x)$
- $\exists x \forall y \, (x < y)$
! Take $x=0$. With $<$ it fails, because $0<0$ is false.

# 7.4
? How many inequalities do you need to say that 5 objects are pairwise different?
= 10
! There is one for each pair, and 5 objects have $\frac{5 \cdot 4}{2} = 10$ pairs.

# 7.4
? What does $\forall x \forall y \forall z \, (x=y \lor x=z \lor y=z)$ say?
+ There are at most two objects
- There are at least two objects
- There are at least three objects
- There are exactly three objects
! Among any three objects two are equal, so three different ones do not exist.

# 8.1
? What is $\neg \forall x \exists y \, R(x,y)$ equivalent to?
+ $\exists x \forall y \, \neg R(x,y)$
- $\forall x \exists y \, \neg R(x,y)$
- $\exists x \exists y \, \neg R(x,y)$
- $\forall x \forall y \, \neg R(x,y)$
! The negation moves inwards and changes every quantifier on its way.

# 8.1
? What is $\forall x \, (P(x) \land Q(x))$ equivalent to?
+ $\forall x \, P(x) \land \forall x \, Q(x)$
- $\forall x \, P(x) \lor \forall x \, Q(x)$
- $\exists x \, P(x) \land \exists x \, Q(x)$
- $\forall x \, (P(x) \lor Q(x))$
! $\forall$ can be split over $\land$. Over $\lor$ this is not possible.

# 8.2
? What is the Skolem form of $\exists x \forall y \exists z \, R(x,y,z)$?
+ $\forall y \, R(c,y,f(y))$
- $\forall y \, R(c,y,d)$
- $\forall y \, R(f(y),y,c)$
- $\forall y \, R(f(y),y,g(y))$
! No $\forall$ stands before $x$, so it becomes a constant. $z$ depends on $y$.

# 8.2
? You Skolemize $\forall x \exists y \forall z \exists u \, S(x,y,z,u)$. How many arguments does the function for $u$ have?
= 2
! Before $u$ stand the universal variables $x$ and $z$. $y$ is not universal.

# 8.3
? Which structure is a model of $\exists x \, P(x) \land \exists x \, \neg P(x)$?
+ Universe $\{1,2\}$, $P$ holds only for 1
- Universe $\{1\}$, $P$ holds for 1
- Universe $\{1,2\}$, $P$ holds for both
- Universe $\{1,2\}$, $P$ holds for none
! You need one object with $P$ and one without it.

# 8.3
? How many elements must a model of $\exists x \exists y \exists z \, (x \ne y \land y \ne z)$ have at least?
= 2
! $x$ and $z$ may be the same object. So two elements are enough.

# 8.4
? What is a prenex form of $\exists x \, P(x) \land \exists x \, Q(x)$?
+ $\exists x \exists y \, (P(x) \land Q(y))$
- $\exists x \, (P(x) \land Q(x))$
- $\forall x \exists y \, (P(x) \land Q(y))$
- $\exists x \exists y \, (P(x) \lor Q(y))$
! The two objects may be different, so the second variable must be renamed first.

# 8.4
? What is a prenex form of $(\forall x \, P(x)) \Rightarrow Q(a)$?
+ $\exists x \, (P(x) \Rightarrow Q(a))$
- $\forall x \, (P(x) \Rightarrow Q(a))$
- $\exists x \, (P(x) \land Q(a))$
- $\forall x \, (P(x) \land Q(a))$
! It is $\neg \forall x \, P(x) \lor Q(a)$. The negation turns $\forall$ into $\exists$.

# 9.1
? Which substitution unifies $P(f(x),y)$ and $P(z,g(z))$?
+ $z \mapsto f(x)$, $y \mapsto g(f(x))$
- $z \mapsto x$, $y \mapsto g(x)$
- $x \mapsto z$, $y \mapsto g(z)$
- They cannot be unified
! The first places give $z \mapsto f(x)$. Then $g(z)$ becomes $g(f(x))$, and $y$ takes this value.

# 9.1
? Can $R(x,x)$ and $R(a,b)$ be unified, if $a$ and $b$ are different constants?
+ No, $x$ would have to be $a$ and $b$ at once
- Yes, with $x \mapsto a$
- Yes, with $x \mapsto b$
- Yes, with $x \mapsto a$, $b \mapsto a$
! A substitution replaces only variables, and a variable the same way everywhere.

# 9.2
? Which structure refutes $\forall x \, (P(x) \lor Q(x)) \Rightarrow (\forall x \, P(x) \lor \forall x \, Q(x))$?
+ Universe $\{1,2\}$, $P$ only for 1, $Q$ only for 2
- Universe $\{1\}$, $P$ for 1, $Q$ for none
- Universe $\{1,2\}$, $P$ and $Q$ for both
- Universe $\{1,2\}$, $P$ for none, $Q$ only for 1
! Every element has one of the properties, but neither property holds for all elements.

# 9.2
? You refute the negation of $\exists y \forall x \, R(x,y) \Rightarrow \forall x \exists y \, R(x,y)$. Which clauses do you get?
+ $\{R(x,c)\}$, $\{\neg R(d,y)\}$
- $\{R(c,y)\}$, $\{\neg R(x,d)\}$
- $\{R(x,f(x))\}$, $\{\neg R(d,y)\}$
- $\{R(x,c)\}$, $\{\neg R(y,f(y))\}$
! The left side gives $\forall x \, R(x,c)$. The negated right side is $\exists x \forall y \, \neg R(x,y)$, so $x$ becomes a constant $d$.

# 9.3
? "No robot ($R$) helps itself ($H(x,x)$)." Which formula is it?
+ $\forall x \, (R(x) \Rightarrow \neg H(x,x))$
- $\forall x \, (R(x) \land \neg H(x,x))$
- $\exists x \, (R(x) \land \neg H(x,x))$
- $\forall x \, (\neg H(x,x) \Rightarrow R(x))$
! "No $A$ is $B$" means that every $A$ is not $B$. With $\land$ everything would be a robot.

# 9.3
? All cats sleep. Nothing that sleeps works. Tom is a cat. What follows?
+ Tom does not work
- Tom works
- Nothing works
- Everything that does not work is a cat
! Put Tom into both rules: he sleeps, so he does not work.

# 9.4
? There are the constants $a$ and $b$ and the unary function $f$. How many elements of the Herbrand universe contain $f$ at most twice?
= 6
! They are $a$, $f(a)$, $f(f(a))$, and the same three with $b$.

# 9.4
? You know $f(a)=b$ and $f(b)=a$. What is $f(f(a))$?
+ $a$
- $b$
- $f(a)$
- It cannot be decided
! Replace the inner $f(a)$ by $b$. Then $f(b)=a$.

# 10.1
? Is $\forall x \, P(x) \land \exists x \, \neg P(f(x))$ satisfiable?
+ No, because $f(x)$ is also an element
- Yes, with one element
- Yes, with two elements, if $P$ holds for one of them
- Yes, but only with infinitely many elements
! $P$ holds for all elements, so also for every value $f(x)$.

# 10.1
? How many elements must a model of $\forall x \, R(x,f(x)) \land \forall x \, \neg R(x,x)$ have at least?
= 2
! With one element $f(x)=x$, which is a contradiction. With two elements let $f$ swap them.

# 10.2
? "Whatever happens, the server can always recover ($E$) later." Which formula is it?
+ $\Box \diamond E$
- $\diamond \Box E$
- $\Box E$
- $\diamond E$
! At every reachable state there must be a further reachable state with $E$.

# 10.2
? "A state can be reached from which on the error ($E$) never occurs." Which formula is it?
+ $\diamond \Box \neg E$
- $\Box \diamond \neg E$
- $\Box \neg E$
- $\diamond \neg E$
! "Can be reached" is $\diamond$. "From which on never" is $\Box \neg E$ at that state.

# 10.3
? The edges are $1 \to 2$, $1 \to 3$, $2 \to 3$ and $3 \to 3$. $P$ holds only at 3. At how many worlds is $\Box P$ true?
= 2
! 2 and 3 only see 3. World 1 also sees 2, where $P$ is false.

# 10.3
? The edges are $1 \to 2$ and $2 \to 3$. $P$ holds only at 3. Where is $\diamond \diamond P$ true?
+ Only at 1
- Only at 2
- At 1 and 2
- At 3
! $\diamond P$ is true only at 2, and only 1 has an edge to 2.

# 10.4
? Which frame refutes $\Box P \Rightarrow \diamond P$?
+ One world without an edge
- One world with an edge to itself
- Two worlds, each with an edge to the other
- None, it is valid on all frames
! Without successors $\Box P$ is true and $\diamond P$ is false. As soon as there is a successor, the implication holds.

# 10.4
? On which frames is $P \Rightarrow \Box \diamond P$ valid?
+ On all symmetric frames
- On all transitive frames
- On all reflexive frames
- On all frames
! From every successor there must be a way back to the world with $P$.

# 11.1
? What is the modal rank of $\Box (P \Rightarrow \diamond (Q \land \Box R))$?
= 3
! $\Box R$ has rank 1, $\diamond (Q \land \Box R)$ has rank 2, and the outer $\Box$ makes it 3.

# 11.1
? What is the modal rank of $\diamond P \land \diamond Q \land \diamond R \land \Box \neg P$?
= 1
! The four operators stand next to each other, not inside each other.

# 11.2
? The tableau starts with $\diamond P \land \diamond Q \land \Box R$ at $w$. How many new worlds does it create?
= 2
! Each $\diamond$ creates its own world. $\Box R$ only puts $R$ into both.

# 11.2
? The tableau starts with $\diamond P \land \Box (\neg P \lor Q)$ at $w$. What holds at the new world on the open branch?
+ $P$ and $Q$
- $P$ and $\neg P$
- $\neg P$ and $Q$
- $P$ and $\neg Q$
! The $\diamond$ gives $P$, the $\Box$ gives $\neg P \lor Q$. The branch with $\neg P$ closes.

# 11.3
? You show that $\Box P \Rightarrow \Box (P \lor Q)$ is valid. What stands at the new world when the branch closes?
+ $P$, $\neg P$ and $\neg Q$
- $P$ and $Q$
- $\neg P$ and $\neg Q$, without $P$
- $P$ and $\neg Q$, without $\neg P$
! The negation gives $\diamond \neg (P \lor Q)$, so $\neg P$ and $\neg Q$. The $\Box P$ adds $P$.

# 11.3
? Which model refutes $(\diamond P \land \diamond Q) \Rightarrow \diamond (P \land Q)$?
+ Two successors, one only with $P$, one only with $Q$
- One successor with $P$ and $Q$
- Two successors, both with $P$ and $Q$
- A world without successors
! Both $\diamond$ on the left are true, but no successor has $P$ and $Q$ together.

# 11.4
? The edges are $1 \to 2$, $2 \to 3$ and $3 \to 4$. How many edges are missing for a transitive frame?
= 3
! The edges $1 \to 3$, $2 \to 4$ and $1 \to 4$ are missing.

# 11.4
? The only edges are $w \to u$ and $u \to v$. Where must $P$ hold, so that $\Box P \Rightarrow \Box \Box P$ is false at $w$?
+ At $u$, but not at $v$
- At $v$, but not at $u$
- At $u$ and $v$
- Only at $w$
! $\Box P$ at $w$ needs $P$ at $u$. $\Box \Box P$ fails because $v$ has no $P$.
''';
