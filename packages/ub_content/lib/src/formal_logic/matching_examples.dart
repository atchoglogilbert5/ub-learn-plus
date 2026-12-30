// One solved task for every exercise of the sheets: the same kind of task with the
// same parts, but with other formulas, relations, structures and stories. The sheets
// themselves are not copied; the app opens them on the page of the course.
const Map<String, ({String problem, String solution})> formalLogicExamples = {
  '1.1': (problem: r'''
Consider the formulas $F_{1} = (A \lor B) \land \neg A$, $F_{2} = \neg (B \Rightarrow A)$ and $F_{3} = ((A \lor B) \land \neg A) \Rightarrow B$.

List all partial formulas of $F_{1}$. Is each of the three formulas a tautology? Is it satisfiable, and by which valuation? Which of the three are equivalent to each other?
''', solution: r'''
The partial formulas of $F_{1}$ are $A$, $B$, $A \lor B$, $\neg A$ and $F_{1}$ itself.

| $A$ | $B$ | $A \lor B$ | $F_{1}$ | $B \Rightarrow A$ | $F_{2}$ | $F_{3}$ |
| 0 | 0 | 0 | 0 | 1 | 0 | 1 |
| 0 | 1 | 1 | 1 | 0 | 1 | 1 |
| 1 | 0 | 1 | 0 | 1 | 0 | 1 |
| 1 | 1 | 1 | 0 | 1 | 0 | 1 |

$F_{1}$ and $F_{2}$ are satisfiable with $A=0$, $B=1$, but they are no tautologies. $F_{3}$ is true in every row, so it is a tautology and every valuation satisfies it.

The columns of $F_{1}$ and $F_{2}$ agree, so $F_{1} \equiv F_{2}$. $F_{3}$ differs from both in the first row, so it is equivalent to neither.
'''),
  '1.2': (problem: r'''
On an island live only cats, who always tell the truth, and foxes, who always lie.

(a) $A$ says: "Both of us are foxes." What are $A$ and $B$?

(b) $A$ says: "I am a fox, or $B$ is a cat." What are $A$ and $B$?

(c) $A$ says: "Exactly one of us three is a cat." $B$ says: "All of us are foxes." What are $A$, $B$ and $C$?

(d) $A$ says: "$B$ is a cat." $B$ says: "$A$ and $C$ are of different types." What is $C$?

(e) $A$ says: "$B$ and $C$ are of different types." Someone asks $C$: "Are $A$ and $B$ of different types?" What does $C$ answer?
''', solution: r'''
Let $A$ mean "$A$ is a cat", and so on. If $A$ says $S$, then $A \Leftrightarrow S$ is true.

(a) $A \Leftrightarrow (\neg A \land \neg B)$. With $A=1$ the right side is 0, a contradiction. So $A=0$, and the right side must be 0, so $B=1$. $A$ is a fox and $B$ is a cat.

(b) $A \Leftrightarrow (\neg A \lor B)$. With $A=0$ the right side is 1, a contradiction. So $A=1$, and then $B=1$. Both are cats.

(c) If $B$ were a cat, "all are foxes" would be false, a contradiction. So $B$ is a fox and not all are foxes. If $A$ were a fox too, $C$ would have to be the only cat. But then the sentence of $A$ would be true. So $A$ is a cat, and $A$ is the only one: $B$ and $C$ are foxes.

(d) $A \Leftrightarrow B$ says that $A$ and $B$ are of the same type. If both are cats, $C$ differs from $A$, so $C$ is a fox. If both are foxes, the sentence of $B$ is false, so $C$ is like $A$, a fox. In both cases $C$ is a fox.

(e) $A \Leftrightarrow (B \oplus C)$ gives $A \oplus B \equiv C$. If $C$ is a cat, $A$ and $B$ are of different types and $C$ says so. If $C$ is a fox, they are of the same type and $C$ lies. The answer is always "Yes".
'''),
  '1.3': (problem: r'''
(a) Find a formula with $\Leftrightarrow$ that is a tautology, and one with $\Leftrightarrow$ that is unsatisfiable.

(b) Let $F$ be a formula with the connectives $\neg$, $\land$ and $\lor$. Prove: if $F$ has $k$ occurrences of $\land$ and $\lor$ together, then $F$ has exactly $k+1$ occurrences of atomic formulas.
''', solution: r'''
(a) $A \Leftrightarrow A$ is always true. $A \Leftrightarrow \neg A$ is never true, because both sides always differ.

(b) Use induction on the structure of the formula. An atomic formula has $k=0$ and one occurrence of an atom, so $k+1=1$ is right.

Let $F = \neg G$. The negation adds neither an atom nor $\land$ or $\lor$. So the statement holds for $F$, because it holds for $G$.

Let $F = G \land H$ or $F = G \lor H$, where $G$ has $k$ and $H$ has $m$ of the connectives. By induction there are $(k+1)+(m+1)$ occurrences of atoms. $F$ has $k+m+1$ of the connectives, and $(k+m+1)+1$ is the same number.
'''),
  '1.4': (problem: r'''
(a) Prove that for each formula $F$ there is an equivalent formula $G$ with only $\neg$ and $\lor$.

(b) Prove that there is a formula $F$ without an equivalent formula $G$ that uses only $\land$ and $\Rightarrow$.

(c) NAND is defined by $A \mid B = \neg (A \land B)$. Prove that for each formula $F$ there is an equivalent formula $G$ with only NAND.
''', solution: r'''
(a) $\neg$ and $\lor$ are allowed. By De Morgan $A \land B \equiv \neg (\neg A \lor \neg B)$. Also $A \Rightarrow B \equiv \neg A \lor B$, and $A \Leftrightarrow B$ is $(A \Rightarrow B) \land (B \Rightarrow A)$. Replace the connectives from the inside to the outside.

(b) Set all atoms to 1. Then every formula with only $\land$ and $\Rightarrow$ is 1, because $1 \land 1 = 1$ and $1 \Rightarrow 1 = 1$. This follows by induction on the structure. But $F = \neg A$ is 0 for $A=1$, so no such $G$ is equivalent to it.

(c) By (a) it is enough to express $\neg$ and $\lor$. We have $\neg A \equiv A \mid A$, because $\neg (A \land A) \equiv \neg A$. And $A \lor B \equiv \neg (\neg A \land \neg B) \equiv (A \mid A) \mid (B \mid B)$.
'''),
  '2.1': (problem: r'''
(a) Prove the absorption laws $A \land (A \lor B) \equiv A$ and $A \lor (A \land B) \equiv A$ with a truth table.

(b) Let $F \oplus G := (F \land \neg G) \lor (\neg F \land G)$. Prove $F \oplus G \equiv (F \lor G) \land \neg (F \land G)$ only with the calculation rules. Name each rule.

(c) In the same way prove $(F \oplus G) \land \neg (F \Rightarrow H) \equiv \neg (F \Rightarrow (G \lor H))$.
''', solution: r'''
(a) Both columns agree with the column of $A$:

| $A$ | $B$ | $A \lor B$ | $A \land (A \lor B)$ | $A \land B$ | $A \lor (A \land B)$ |
| 0 | 0 | 0 | 0 | 0 | 0 |
| 0 | 1 | 1 | 0 | 0 | 0 |
| 1 | 0 | 1 | 1 | 0 | 1 |
| 1 | 1 | 1 | 1 | 1 | 1 |

(b) Start with the right side. De Morgan gives $(F \lor G) \land (\neg F \lor \neg G)$.

Distributivity gives $(F \land \neg F) \lor (F \land \neg G) \lor (G \land \neg F) \lor (G \land \neg G)$.

The first and the last part are unsatisfiable and can be left out. Commutativity gives $(F \land \neg G) \lor (\neg F \land G)$, which is $F \oplus G$.

(c) By the definition of $\Rightarrow$, De Morgan and double negation, $\neg (F \Rightarrow H) \equiv \neg (\neg F \lor H) \equiv F \land \neg H$.

So the left side is $((F \land \neg G) \lor (\neg F \land G)) \land F \land \neg H$. Distributivity gives $(F \land \neg G \land F \land \neg H) \lor (\neg F \land G \land F \land \neg H)$.

The second part contains $\neg F \land F$ and drops out. With idempotence $F \land \neg G \land \neg H$ is left.

The right side is $\neg (\neg F \lor G \lor H) \equiv F \land \neg G \land \neg H$ by De Morgan and double negation. Both sides are equivalent to the same formula.
'''),
  '2.2': (problem: r'''
Let $A \circ B := A \land \neg B$. Find a proof or a counterexample for each statement.

(a) $\circ$ is commutative.

(b) $\oplus$ is commutative.

(c) $\circ$ is associative.

(d) $\oplus$ is associative.
''', solution: r'''
(a) False. For $A=1$ and $B=0$, $A \circ B = 1$ but $B \circ A = 0$.

(b) True. $A \oplus B$ is 1 exactly when the two values differ. This does not depend on the order.

(c) False. Take $A=1$, $B=0$, $C=1$. Then $(A \circ B) \circ C = 1 \circ 1 = 0$, but $A \circ (B \circ C) = 1 \circ 0 = 1$.

(d) True. $A \oplus B$ is the remainder of $A+B$ divided by 2. So $(A \oplus B) \oplus C$ and $A \oplus (B \oplus C)$ are both the remainder of $A+B+C$ divided by 2.
'''),
  '2.3': (problem: r'''
Find a proof or a counterexample for each statement.

(a) If $F \lor G$ is a tautology and $F$ is unsatisfiable, then $G$ is a tautology.

(b) If $F$ is satisfiable and $G$ is satisfiable, then $F \land G$ is satisfiable.

(c) If $G$ is unsatisfiable and $F \Rightarrow G$ is a tautology, then $F$ is unsatisfiable.

(d) If $F \lor G$ is a tautology, then $F$ is a tautology or $G$ is a tautology.
''', solution: r'''
(a) True. Take any valuation. $F \lor G$ is 1 and $F$ is 0, so $G$ is 1. This holds for every valuation.

(b) False. Take $F = A$ and $G = \neg A$. Each is satisfiable, but $A \land \neg A$ is not. The two valuations are different ones.

(c) True. Take any valuation. $F \Rightarrow G$ is 1 and $G$ is 0. So $F$ must be 0, for every valuation.

(d) False. Take $F = A$ and $G = \neg A$. $A \lor \neg A$ is a tautology, but neither $A$ nor $\neg A$ is one.
'''),
  '2.4': (problem: r'''
(a) Find three formulas $F_{1}$, $F_{2}$, $F_{3}$ that use only $\oplus$ and atoms, so that any two are jointly satisfiable, but $F_{1} \land F_{2} \land F_{3}$ is not satisfiable.

(b) Find five formulas so that any four are jointly satisfiable, but all five together are not.
''', solution: r'''
(a) Take $F_{1} = A \oplus B$, $F_{2} = B \oplus C$ and $F_{3} = A \oplus C$. Each says that two atoms differ.

$F_{1} \land F_{2}$ is true for $A=1$, $B=0$, $C=1$. $F_{1} \land F_{3}$ is true for $A=1$, $B=0$, $C=0$. $F_{2} \land F_{3}$ is true for $A=1$, $B=1$, $C=0$.

All three together would need three different truth values for $A$, $B$ and $C$. There are only two, so this is impossible.

(b) Take $A_{1}$, $A_{2}$, $A_{3}$, $A_{4}$ and $G = \neg (A_{1} \land A_{2} \land A_{3} \land A_{4})$.

Without $G$, set all atoms to 1. Without one $A_{i}$, set this atom to 0 and the rest to 1. Then $G$ is true too.

All five are impossible: the atoms would all be 1, and then $G$ is 0.
'''),
  '3.1': (problem: r'''
Transform into conjunctive and into disjunctive normal form:

$$ F = \neg\left(A \land \neg(B \lor \neg(C \land D))\right) $$

$$ G = \neg(A \Rightarrow \neg B) \lor (C \land \neg D \land E) $$

How many rows would the truth tables have?
''', solution: r'''
Move the negations of $F$ inwards with De Morgan and remove double negations:

$$ F \equiv \neg A \lor (B \lor \neg(C \land D)) \equiv \neg A \lor B \lor \neg C \lor \neg D $$

This is a CNF with one clause, and also a DNF with four terms of one literal each.

For $G$ replace $\Rightarrow$: $\neg (\neg A \lor \neg B) \equiv A \land B$. This gives the DNF:

$$ G \equiv (A \land B) \lor (C \land \neg D \land E) $$

For the CNF distribute $\lor$ over $\land$. Each literal of the first term meets each literal of the second:

$$ (A \lor C) \land (A \lor \neg D) \land (A \lor E) \land (B \lor C) \land (B \lor \neg D) \land (B \lor E) $$

$F$ has 4 atoms, so $2^{4}=16$ rows. $G$ has 5 atoms, so $2^{5}=32$ rows.
'''),
  '3.2': (problem: r'''
Use the marking algorithm. Which formulas are satisfiable? Give all valuations that satisfy them.

$F = A \land (\neg A \lor B) \land (\neg B \lor \neg C) \land (\neg A \lor \neg B \lor D) \land (\neg D \lor C)$

$G = (A \land B \Rightarrow C) \land (1 \Rightarrow B) \land (B \Rightarrow D) \land (C \land D \Rightarrow E) \land (D \land E \Rightarrow A) \land (E \Rightarrow 0)$

$H = A_{1} \land (\neg A_{1} \lor A_{2}) \land (\neg A_{2} \lor \neg A_{3} \lor A_{4}) \land (\neg A_{4} \lor A_{3}) \land (\neg A_{3} \lor \neg A_{5}) \land (\neg A_{1} \lor \neg A_{4} \lor A_{5})$
''', solution: r'''
$F$: mark the fact $A$. Then $A \Rightarrow B$ marks $B$, $A \land B \Rightarrow D$ marks $D$, and $D \Rightarrow C$ marks $C$. Now $B$ and $C$ are marked, so $\neg B \lor \neg C$ is violated. $F$ is unsatisfiable.

$G$: mark $B$, then $D$. No other rule can be used: $C$ needs $A$, $E$ needs $C$, and $A$ needs $E$. $E$ is not marked, so $G$ is satisfiable with $B=D=1$ and $A=C=E=0$.

There is no other valuation. $E=0$ is required, so $C \land D \Rightarrow E$ gives $C=0$, and $A \land B \Rightarrow C$ gives $A=0$.

$H$: mark $A_{1}$, then $A_{2}$. Nothing else can be marked, so $H$ is satisfiable with $A_{1}=A_{2}=1$ and the rest 0.

Look for more: $A_{2}=1$ gives $A_{3} \Rightarrow A_{4}$, and $A_{4} \Rightarrow A_{3}$ is there too. So $A_{3}=A_{4}$. If both are 1, one clause needs $A_{5}=0$ and another $A_{5}=1$. So both are 0. Then $A_{5}$ is free, and there are exactly two valuations: $A_{5}=0$ or $A_{5}=1$.
'''),
  '3.3': (problem: r'''
(a) Kim, Leo, Mia and Noah are invited to a game night. Kim: "If Leo and Mia come, I will not come." Leo: "If Noah comes, I will come." Mia: "If Kim comes, I will not come." Noah: "Mia and I will both come." Write one Horn formula $F$. Is it satisfiable? Give all valuations.

(b) Next week Olga is invited too. Kim: "If Mia and Noah come, I will not come." Leo: "If Olga comes, I will come." Mia: "If Leo and Olga come, I will come." Noah: "If Mia and Kim come, I will come." Olga: "I will come anyway." Write one Horn formula $G$. Is it satisfiable? Give all valuations.
''', solution: r'''
Let $K$, $L$, $M$, $N$ and $O$ mean that the person comes.

(a) $F = (\neg L \lor \neg M \lor \neg K) \land (\neg N \lor L) \land (\neg K \lor \neg M) \land M \land N$. Every clause has at most one positive literal.

Mark $M$ and $N$, then $L$. The clauses without a positive literal need $K$ too, and $K$ is not marked. So $F$ is satisfiable.

$M=N=1$ is required, and this forces $L=1$. Then $\neg K \lor \neg M$ forces $K=0$. This is the only valuation.

(b) $G = (\neg M \lor \neg N \lor \neg K) \land (\neg O \lor L) \land (\neg L \lor \neg O \lor M) \land (\neg M \lor \neg K \lor N) \land O$.

Mark $O$, then $L$, then $M$. $K$ is not marked, so $G$ is satisfiable, and $O=L=M=1$ holds in every valuation.

If $K=1$, then $N=1$ because of Noah's rule. But then Kim's rule is violated. So $K=0$. Now all clauses are true, whatever $N$ is. There are two valuations: $N=0$ and $N=1$.
'''),
  '3.4': (problem: r'''
(a) Show that a formula in CNF is satisfiable if each clause contains at least one literal without $\neg$.

(b) Show that $A \oplus B$ has no equivalent Horn formula.

(c) Let $F$ be in CNF with length $n$. Describe an algorithm that decides in polynomial time whether $F$ is a tautology. What is its run time?
''', solution: r'''
(a) Set all atoms to 1. Each clause has a literal without $\neg$, which is now 1. So every clause is 1, and so is $F$.

(b) First a property of all Horn formulas $H$: if two valuations satisfy $H$, then so does the valuation that sets exactly the atoms to 1 that are 1 in both.

Suppose a clause were false for this new valuation. Then all its negated atoms are 1 there, so they are 1 in both old valuations. These satisfy the clause, so its positive literal is 1 in both. But then it is 1 in the new valuation too, a contradiction.

$A \oplus B$ is true for $(1,0)$ and for $(0,1)$. The atoms that are 1 in both give $(0,0)$, but there $A \oplus B$ is false. So no Horn formula is equivalent to it.

(c) A CNF is a tautology exactly when every clause is one. A clause is a tautology exactly when it contains an atom and its negation. If not, set all its literals to 0.

Read the clauses one by one. Keep an array with two marks for each atom: "seen positive" and "seen negative". If both marks are set for one atom, the clause is fine. At the end of a clause delete only the marks that you set. If a clause ends without such an atom, answer "no".

Each symbol is looked at a constant number of times, so the run time is $O(n)$, with $O(n)$ memory.
'''),
  '4.1': (problem: r'''
(a) Prove that $G$ follows from $F \lor G$ and $\neg F$.

(b) Let $L$ be a literal. Prove that $F \lor G$ follows from $L \Rightarrow F$ and $\neg L \Rightarrow G$.
''', solution: r'''
(a) Take any valuation that satisfies $F \lor G$ and $\neg F$. Then $F$ is 0. Since $F \lor G$ is 1, $G$ must be 1.

(b) Take any valuation that satisfies both premises. There are two cases.

If $L$ is 1, then $L \Rightarrow F$ gives that $F$ is 1. If $L$ is 0, then $\neg L$ is 1 and $\neg L \Rightarrow G$ gives that $G$ is 1. In both cases $F \lor G$ is 1.
'''),
  '4.2': (problem: r'''
(a) Let $T$ be a rooted tree in which each vertex has at most two children, and which has a path of length $n$ from the root for every $n$. Show that $T$ contains an infinite path.

(b) Show that an infinite tree need not even have a path of length 3 if a vertex may have infinitely many neighbours.
''', solution: r'''
(a) $T$ has infinitely many vertices, because there are vertices at every distance from the root. Build the path step by step, so that below its last vertex there are always infinitely many vertices.

Start with the root. If the last vertex $v$ has infinitely many vertices below it, they are spread over at most two children. So at least one child also has infinitely many vertices below it. Go to this child. This never ends, so the path is infinite.

(b) Take a root with the children $1,2,3,\ldots$ and nothing else. This tree has infinitely many vertices. Each path has at most length 2: from one child over the root to another child.

The step in (a) fails here. The infinitely many vertices are spread over infinitely many children, and each of them has nothing below it.
'''),
  '4.3': (problem: r'''
Find all valuations of $A_{1}, A_{2}, \ldots$ that satisfy the infinite set $M = \{A_{1} \Rightarrow A_{2}, A_{2} \Rightarrow A_{3}, A_{3} \Rightarrow A_{4}, \ldots\}$. Explain why there are no more.
''', solution: r'''
One valuation sets all atoms to 0. For each $k \ge 1$ there is another one: $A_{n}=0$ for $n<k$ and $A_{n}=1$ for $n \ge k$. For $k=1$ all atoms are 1.

They satisfy $M$: a formula $A_{n} \Rightarrow A_{n+1}$ is false only for $A_{n}=1$ and $A_{n+1}=0$. This change from 1 to 0 never happens.

There are no more: let a valuation satisfy $M$. If no atom is 1, it is the first one. If not, let $k$ be the smallest number with $A_{k}=1$. All atoms before it are 0. By induction all later ones are 1, because $A_{n}=1$ and $A_{n} \Rightarrow A_{n+1}$ give $A_{n+1}=1$. So it is the valuation for this $k$.
'''),
  '4.4': (problem: r'''
Look at four infinite trees. $T_{1}$ is a path that starts at a vertex and goes on forever to the right. $T_{2}$ is a path that goes on forever in both directions. $T_{3}$ is $T_{1}$ with one extra leaf at its second vertex. $T_{4}$ is $T_{1}$ with one extra leaf at every vertex.

Which tree is a subtree of another one, and which is not?
''', solution: r'''
$T_{1}$ is a subtree of all others: in $T_{2}$ delete everything to the left of one vertex, in $T_{3}$ and $T_{4}$ delete the extra leaves.

$T_{3}$ is a subtree of $T_{4}$: keep only the leaf at the second vertex. It is no subtree of $T_{1}$ or $T_{2}$, because it has a vertex with 3 neighbours. There every vertex has at most 2, and deleting never adds neighbours.

$T_{2}$ is not a subtree of $T_{1}$, $T_{3}$ or $T_{4}$. It would need two infinite paths that start at one vertex and go apart. In the three other trees an infinite path can only go to the right, so two of them always meet.

$T_{4}$ is not a subtree of any other tree. It has infinitely many vertices with 3 neighbours. $T_{3}$ has only one, $T_{1}$ and $T_{2}$ have none.
'''),
  '5.1': (problem: r'''
Transform into CNF:

$$ F = (A \lor B) \land (A \Rightarrow C) \land \neg C $$

$$ G = (A \lor B) \land \neg(A \land (B \Rightarrow C)) \land A \land (A \Rightarrow C) $$

Determine $\operatorname{Res}^{0}(F)$, $\operatorname{Res}^{1}(F)$ and $\operatorname{Res}^{2}(F)$. Is $F$ satisfiable? Apply the resolution calculus to $G$. Is $G$ satisfiable?
''', solution: r'''
The clauses of $F$ are $\operatorname{Res}^{0}(F) = \{\{A,B\}, \{\neg A,C\}, \{\neg C\}\}$.

$\{A,B\}$ and $\{\neg A,C\}$ give $\{B,C\}$. $\{\neg A,C\}$ and $\{\neg C\}$ give $\{\neg A\}$. So $\operatorname{Res}^{1}(F)$ has these two clauses in addition.

$\{A,B\}$ and $\{\neg A\}$ give $\{B\}$, and so do $\{B,C\}$ and $\{\neg C\}$. So $\operatorname{Res}^{2}(F)$ also contains $\{B\}$. It has 6 clauses.

$\{B\}$ has no partner with $\neg B$, so nothing new appears. The empty clause is not there, so $F$ is satisfiable, with $A=0$, $B=1$, $C=0$.

For $G$: $\neg (A \land (\neg B \lor C)) \equiv \neg A \lor (B \land \neg C) \equiv (\neg A \lor B) \land (\neg A \lor \neg C)$. The clauses are $\{A,B\}$, $\{\neg A,B\}$, $\{\neg A,\neg C\}$, $\{A\}$ and $\{\neg A,C\}$.

$\{A\}$ and $\{\neg A,C\}$ give $\{C\}$. $\{A\}$ and $\{\neg A,\neg C\}$ give $\{\neg C\}$. Both together give the empty clause. $G$ is unsatisfiable.
'''),
  '5.2': (problem: r'''
(a) Show with resolution that $F = (A \land \neg B) \lor (B \land C) \lor (\neg A \land \neg B) \lor (B \land \neg C)$ is a tautology.

(b) Show with resolution that $\neg A \Rightarrow D$ follows from $\{\neg A \Rightarrow B, B \Rightarrow C, \neg D \Rightarrow \neg C\}$.
''', solution: r'''
(a) $F$ is a tautology exactly when $\neg F$ is unsatisfiable. De Morgan turns the DNF directly into a CNF. The clauses of $\neg F$ are $\{\neg A,B\}$, $\{\neg B,\neg C\}$, $\{A,B\}$ and $\{\neg B,C\}$.

$\{\neg A,B\}$ and $\{A,B\}$ give $\{B\}$. $\{\neg B,\neg C\}$ and $\{\neg B,C\}$ give $\{\neg B\}$. Together they give the empty clause. So $\neg F$ is unsatisfiable and $F$ is a tautology.

(b) Add the negated conclusion: $\neg (\neg A \Rightarrow D) \equiv \neg A \land \neg D$. The clauses are $\{A,B\}$, $\{\neg B,C\}$, $\{D,\neg C\}$, $\{\neg A\}$ and $\{\neg D\}$.

$\{A,B\}$ and $\{\neg A\}$ give $\{B\}$. With $\{\neg B,C\}$ this gives $\{C\}$. With $\{D,\neg C\}$ this gives $\{D\}$. With $\{\neg D\}$ this gives the empty clause. So the conclusion follows.
'''),
  '5.3': (problem: r'''
(a) Show that a formula in CNF is satisfiable if each clause contains $A$ or $\neg B$. Is the same true if each clause contains $A$ or $\neg A$?

(b) Let $F$ be in CNF with clauses of length at most two. Show that every resolvent also has length at most two. How many different clauses can there be with 5 atomic formulas, so that the algorithm must stop?
''', solution: r'''
(a) Set $A=1$ and $B=0$. Then $A$ and $\neg B$ are both 1, so every clause is 1. For $A$ or $\neg A$ it is not true: each clause of $\{A\}$, $\{\neg A\}$ contains one of them, but together they are unsatisfiable.

(b) Resolving removes one literal from each parent. At most one literal is left in each, so the resolvent has at most two.

With 5 atoms there are 10 literals. There is 1 empty clause, there are 10 clauses with one literal and $\binom{10}{2} = 45$ with two. That makes 56.

Every useful step adds a new clause, so there are at most 56. For $n$ atoms the number is $1 + 2n + \binom{2n}{2}$, which is $O(n^{2})$.
'''),
  '5.4': (problem: r'''
True or false? Give a reason or a counterexample.

(a) The resolution calculus is still correct if we may add a literal to a clause, so that $\{A\}$ also yields $\{A,B\}$.

(b) The resolution calculus is still correct if $\{A,B\}$ and $\{\neg A,C\}$ may yield $\{B\}$.

(c) If the clause $\{A\}$ is there, the clause $\{A,B\}$ can be left out.

(d) If $L$ occurs in some clauses but the opposite literal occurs in no clause, all clauses with $L$ can be left out.
''', solution: r'''
(a) True. If $\{A\}$ is true, then $\{A,B\}$ is true too. New clauses follow from the old ones, so the empty clause can only appear if the set is unsatisfiable. The normal steps are still allowed, so nothing is lost.

(b) False. $\{A,B\}$, $\{\neg A,C\}$, $\{\neg B\}$ would yield $\{B\}$ and then the empty clause. But $A=1$, $B=0$, $C=1$ satisfies all three.

(c) True. Every valuation that makes $\{A\}$ true also makes $\{A,B\}$ true. So the longer clause changes nothing.

(d) True. If the remaining clauses are satisfiable, set $L$ to 1 in addition. This makes no remaining clause false, because the opposite literal does not occur. And the clauses with $L$ become true. If the remaining clauses are unsatisfiable, the whole set is too.
'''),
  '6.1': (problem: r'''
A machine overheats. It has four switches $A$, $B$, $C$ and $D$, and one correct switch stops it. If $B$ is pressed, $A$ must be pressed too. If $C$ is pressed, $D$ must be pressed too. If $D$ is pressed, then $A$ or $B$ (or both) must be pressed. Pressing neither $A$ nor $C$ leads to a fire.

Translate this into a formula and use the tableau calculus.

(a) Can the machine be stopped, so is the formula satisfiable?

(b) Which switch is the correct one?
''', solution: r'''
The formula is $(B \Rightarrow A) \land (C \Rightarrow D) \land (D \Rightarrow (A \lor B)) \land (A \lor C)$.

(a) Write the four parts under each other. Expand $A \lor C$ and look at the branch with $A$.

$B \Rightarrow A$ splits into $\neg B$ and $A$. Follow $\neg B$. $C \Rightarrow D$ splits into $\neg C$ and $D$. Follow $\neg C$. $D \Rightarrow (A \lor B)$ splits into $\neg D$ and $A \lor B$. Follow $\neg D$.

The branch contains $A$, $\neg B$, $\neg C$ and $\neg D$. It is finished and open, so the formula is satisfiable and the machine can be stopped.

(b) The open branch gives $A=1$ and $B=C=D=0$, so press only $A$. No other single switch works: $B$ alone needs $A$, $C$ alone needs $D$, and $D$ alone violates $A \lor C$.
'''),
  '6.2': (problem: r'''
(a) Prove with the tableau calculus that $B$ follows from $A \lor B$ and $\neg A$.

(b) Show with the tableau calculus that $F = ((A \lor B) \land (A \Rightarrow B)) \Rightarrow B$ is a tautology.

(c) The tableau for $F$ has only closed paths. Is $\neg F$ a tautology?

(d) The finished tableau for $\neg F$ has an open path. Can $F$ be a tautology?
''', solution: r'''
(a) Start with $A \lor B$, $\neg A$ and the negated conclusion $\neg B$. $A \lor B$ splits. The branch with $A$ closes because of $\neg A$, the branch with $B$ closes because of $\neg B$. So there is no countermodel.

(b) Start with $\neg F$. This gives $A \lor B$, $A \Rightarrow B$ and $\neg B$ on one branch.

$A \lor B$ splits into $A$ and $B$. The branch with $B$ closes. On the branch with $A$, $A \Rightarrow B$ splits into $\neg A$ and $B$. The first closes with $A$, the second with $\neg B$. All branches are closed, so $F$ is a tautology.

(c) Yes. Closed paths only mean that $F$ is unsatisfiable. So $F$ is 0 for every valuation, and $\neg F$ is always 1.

(d) No. The open path gives a valuation with $\neg F = 1$, so $F = 0$ there.
'''),
  '6.3': (problem: r'''
A relation $R$ is called circular if $(x,y) \in R$ and $(y,z) \in R$ imply $(z,x) \in R$.

(a) Show that $R$ is an equivalence relation if and only if $R$ is reflexive and circular.

(b) Let $R$ be reflexive and transitive. What is wrong with this proof? "Let $(x,y) \in R$. By reflexivity $(x,x) \in R$ and $(y,y) \in R$. By transitivity $(y,x) \in R$. So $R$ is symmetric."
''', solution: r'''
(a) Let $R$ be an equivalence relation. Then it is reflexive. If $(x,y)$ and $(y,z)$ are in $R$, transitivity gives $(x,z)$ and symmetry gives $(z,x)$. So $R$ is circular.

Now let $R$ be reflexive and circular. Symmetric: let $(x,y) \in R$. By reflexivity $(y,y) \in R$. Circular with $z=y$ gives $(y,x) \in R$.

Transitive: let $(x,y)$ and $(y,z)$ be in $R$. Circular gives $(z,x)$, and symmetry gives $(x,z)$. So $R$ is an equivalence relation.

(b) Transitivity needs two pairs in which the end of one is the start of the other. $(x,x),(x,y)$ and $(x,y),(y,y)$ only give $(x,y)$ again, never $(y,x)$. And the claim is false: $\le$ on $\mathbb{Z}$ is reflexive and transitive, but $1 \le 2$ and not $2 \le 1$.
'''),
  '6.4': (problem: r'''
Which relations on $\mathbb{Z}$ are equivalence relations? Give a reason or a counterexample, and list all classes of those that are.

1. $R = \{(a,a) : a \in \mathbb{Z}\}$

2. $R = \{(0,0)\}$

3. $R = \{(a,b) : a \ne b\}$

4. $R = \{(a,b) : a \cdot b \ge 0\}$

5. $R = \{(a,b) : a-b = 3k$ for some $k \in \mathbb{Z}\}$

6. $R = \{(a,b) : a^{2} = b^{2}\}$
''', solution: r'''
1. Yes. $R$ is equality, which is reflexive, symmetric and transitive. Every class has one element: $\{a\}$ for each $a \in \mathbb{Z}$.

2. No. $R$ is not reflexive, because $(1,1) \notin R$.

3. No. $R$ is not reflexive, because $1 \ne 1$ is false.

4. No. $R$ is not transitive: $(-1) \cdot 0 \ge 0$ and $0 \cdot 1 \ge 0$, but $(-1) \cdot 1 < 0$.

5. Yes. $a-a = 3 \cdot 0$. If $a-b = 3k$, then $b-a = 3(-k)$. If $a-b = 3k$ and $b-c = 3m$, then $a-c = 3(k+m)$. There are three classes, one for each remainder: the numbers $3k$, the numbers $3k+1$ and the numbers $3k+2$.

6. Yes. The three properties hold because they hold for equality of the squares. The classes are $\{0\}$ and $\{a,-a\}$ for each $a \ge 1$.
'''),
  '7.1': (problem: r'''
List all partial formulas and all terms of $F$ and $G$, and write down the matrix of both:

$$ F = \forall x\, P(x) \lor \exists y\, R(y,b) $$

$$ G = \exists x\, \forall y\,(R(x,g(y)) \land P(y)) \land P(b) $$

Find a structure that is a model for $F$ and one that is not. Do the same for $G$.
''', solution: r'''
Partial formulas of $F$: $P(x)$, $\forall x \, P(x)$, $R(y,b)$, $\exists y \, R(y,b)$ and $F$. Its terms are $x$, $y$ and $b$. The matrix is $P(x) \lor R(y,b)$.

Partial formulas of $G$: $R(x,g(y))$, $P(y)$, $R(x,g(y)) \land P(y)$, the same with $\forall y$ in front, the same with $\exists x \forall y$ in front, $P(b)$ and $G$. Its terms are $x$, $y$, $g(y)$ and $b$. The matrix is $(R(x,g(y)) \land P(y)) \land P(b)$.

Model for both: the universe $\{1\}$ with $b=1$, $g(1)=1$, $P=\{1\}$ and $R=\{(1,1)\}$. Every atomic formula is true, so $F$ and $G$ are true.

No model for both: the same universe, $b$ and $g$, but $P$ and $R$ are empty. $\forall x \, P(x)$ and $\exists y \, R(y,b)$ are false, so $F$ is false. $P(b)$ is false, so $G$ is false.
'''),
  '7.2': (problem: r'''
Which structures are models for $F = \forall x \exists y \, P(x,y) \land \exists x \forall y \, \neg P(y,x)$? Give a reason for each answer.

(a) The universe is $\{0,1,2,\ldots\}$, and $P(m,n)$ means $m<n$.

(b) The universe is $\{0,1,\ldots,9\}$, and $P(m,n)$ means $m \le n$.

(c) The universe is the set of all polynomials over $\mathbb{R}$, and $P(f,g)$ means that $g$ is the derivative of $f$.

(d) The universe is the set of all subsets of $\{0,1,2,\ldots\}$, and $P(A,B)$ means $B = A \cup \{0\}$.
''', solution: r'''
The first part says: every $x$ has a partner $y$ with $P(x,y)$. The second says: there is an $x$ that is not the partner of any $y$.

(a) Model. For $x$ take $y=x+1$. For the second part take $x=0$: no number $y$ is smaller than 0.

(b) No model. The first part is true with $y=x$. But each $x$ is the partner of itself, because $x \le x$. So the second part is false.

(c) No model. Every polynomial has a derivative that is a polynomial, so the first part is true. But every polynomial also is a derivative, for example of its integral. So the second part is false.

(d) Model. For $A$ take $B = A \cup \{0\}$. For the second part take the empty set: $A \cup \{0\}$ always contains 0, so it is never empty.
'''),
  '7.3': (problem: r'''
Show with a counterexample that the two formulas are not equivalent.

(a) $\forall x \exists y \, P(x,y)$ and $\forall y \exists x \, P(x,y)$

(b) $(\forall x \, F) \lor (\forall x \, G)$ and $\forall x \, (F \lor G)$
''', solution: r'''
(a) Take the universe $\{1,2\}$ and let $P$ hold only for $(1,1)$ and $(2,1)$. The left formula is true: for both $x$ take $y=1$. The right one is false: for $y=2$ there is no $x$ with $P(x,2)$.

(b) Take the universe $\{1,2\}$, $F = P(x)$ and $G = Q(x)$. Let $P$ hold only for 1 and $Q$ only for 2.

The right formula is true: 1 has $P$ and 2 has $Q$. The left one is false: $P$ does not hold for 2, and $Q$ does not hold for 1.
'''),
  '7.4': (problem: r'''
(a) Find a formula without free variables and without $=$ that is satisfiable only if the universe has at least four elements.

(b) Find a formula with $=$ and without free variables, so that all its models have at most three elements.
''', solution: r'''
(a) Use two predicates. They sort the elements into four kinds, and each kind must exist:

$$ \exists x\,(P(x) \land Q(x)) \land \exists x\,(P(x) \land \neg Q(x)) \land $$

$$ \exists x\,(\neg P(x) \land Q(x)) \land \exists x\,(\neg P(x) \land \neg Q(x)) $$

An element is of only one kind, so four different elements are needed. The universe $\{1,2,3,4\}$ with $P=\{1,2\}$ and $Q=\{1,3\}$ is a model, so the formula is satisfiable.

(b) Among any four elements two must be equal:

$$ \forall x\,\forall y\,\forall z\,\forall u\,(x=y \lor x=z \lor x=u \lor y=z \lor y=u \lor z=u) $$

If a model had four different elements, all six equations would be false for them.
'''),
  '8.1': (problem: r'''
Show $F \equiv G$ only with the transformation rules, where

$$ F = \neg\exists x\,\forall y\,(P(x) \land \neg Q(y)) \land \forall z\,\forall x\,R(x,z) $$

$$ G = \forall z\,\forall x\,\exists y\,((\neg P(x) \land R(x,z)) \lor (Q(y) \land R(x,z))) $$
''', solution: r'''
Move the negation inwards. It turns $\exists x$ into $\forall x$ and $\forall y$ into $\exists y$. De Morgan and double negation give:

$$ F \equiv \forall x\,\exists y\,(\neg P(x) \lor Q(y)) \land \forall z\,\forall x\,R(x,z) $$

Two $\forall$ may be swapped, so the second part is $\forall x \forall z \, R(x,z)$. $\forall x$ can be joined over $\land$:

$$ F \equiv \forall x\,(\exists y\,(\neg P(x) \lor Q(y)) \land \forall z\,R(x,z)) $$

$z$ is not free on the left and $y$ is not free on the right. So both quantifiers can be moved to the front:

$$ F \equiv \forall x\,\forall z\,\exists y\,((\neg P(x) \lor Q(y)) \land R(x,z)) $$

Swap $\forall x$ and $\forall z$. Distributivity in the matrix gives $(\neg P(x) \land R(x,z)) \lor (Q(y) \land R(x,z))$. This is $G$.
'''),
  '8.2': (problem: r'''
Bring both formulas into the normal form with only $\forall$ at the front and a matrix in CNF:

$$ F = \forall x\,\exists y\,R(x,y) \Rightarrow \forall y\,P(y) $$

$$ G = \neg\forall x\,\exists y\,(P(x) \lor Q(y)) \land P(y) $$

$$ \qquad \land\; \forall x\,\forall y\,(R(x,y) \Rightarrow P(x)) $$
''', solution: r'''
$F$: replace $\Rightarrow$ and rename the second $y$ to $z$. This gives $\neg \forall x \exists y \, R(x,y) \lor \forall z \, P(z)$. Move the negation inwards: $\exists x \forall y \, \neg R(x,y) \lor \forall z \, P(z)$.

Move the quantifiers to the front: $\exists x \forall y \forall z \, (\neg R(x,y) \lor P(z))$. No $\forall$ stands before $\exists x$, so $x$ becomes a new constant $a$:

$$ \forall y\,\forall z\,(\neg R(a,y) \lor P(z)) $$

$G$: the $y$ in the part $P(y)$ is free. Rename it to $u$ and bind it with $\exists u$ at the front. Rename the variables of the last part to $v$ and $w$.

The first part becomes $\exists x \forall y \, (\neg P(x) \land \neg Q(y))$. The last one becomes $\forall v \forall w \, (\neg R(v,w) \lor P(v))$.

With all quantifiers at the front, the prefix is $\exists u \exists x \forall y \forall v \forall w$. $u$ and $x$ become the new constants $a$ and $b$:

$$ \forall y\,\forall v\,\forall w\,(\neg P(b) \land \neg Q(y) \land P(a) \land (\neg R(v,w) \lor P(v))) $$

The matrix is in CNF with four clauses.
'''),
  '8.3': (problem: r'''
Prove that no formula of predicate logic without free variables that only contains $\land$, $\lor$, $\forall$, $\exists$, variables and predicate symbols is valid. Is such a formula satisfiable? What changes if function symbols are allowed too?
''', solution: r'''
Take the universe $\{1\}$ and let no predicate hold for anything. Then every atomic formula is false.

By induction every such formula is false. $\land$ and $\lor$ of two false formulas are false. $\forall x \, F$ and $\exists x \, F$ have the value of $F$ for $x=1$, which is false. So the formula is not valid.

It is satisfiable. Let all predicates hold for everything. Then every atomic formula is true, and the same induction shows that the whole formula is true.

Function symbols change nothing. In the universe $\{1\}$ every function has the value 1, so every term is 1. The proof uses only that all atomic formulas have the same value.
'''),
  '8.4': (problem: r'''
Let $x$ not occur freely in $H_{2}$. Prove only with the transformation rules:

$$ \forall x\,(H_1 \Rightarrow H_2) \equiv (\exists x\,H_1) \Rightarrow H_2 $$

$$ \exists x\,(H_1 \Rightarrow H_2) \equiv (\forall x\,H_1) \Rightarrow H_2 $$
''', solution: r'''
Left formula: replace $\Rightarrow$ to get $\forall x \, (\neg H_{1} \lor H_{2})$.

$x$ is not free in $H_{2}$, so the quantifier is only needed for the left part: $(\forall x \, \neg H_{1}) \lor H_{2}$.

Take the negation out: $\neg (\exists x \, H_{1}) \lor H_{2}$. This is $(\exists x \, H_{1}) \Rightarrow H_{2}$.

Right formula: in the same way $\exists x \, (\neg H_{1} \lor H_{2}) \equiv (\exists x \, \neg H_{1}) \lor H_{2} \equiv \neg (\forall x \, H_{1}) \lor H_{2}$. This is $(\forall x \, H_{1}) \Rightarrow H_{2}$.

Each step uses one rule, and the condition on $x$ is needed only for moving the quantifier.
'''),
  '9.1': (problem: r'''
Bring the formulas into normal form and check with the resolution calculus whether they are satisfiable:

$$ F = \forall x\,(P(x) \lor Q(f(x))) \land \forall x\,\neg Q(x) $$

$$ G = \neg\exists x\,\neg[(P(x) \Rightarrow Q(f(x))) \land (Q(x) \Rightarrow R(f(x))) $$

$$ \qquad \land\; P(x) \land \neg R(f(f(y)))] $$
''', solution: r'''
$F$: rename the second $x$ to $z$. The normal form is $\forall x \forall z \, ((P(x) \lor Q(f(x))) \land \neg Q(z))$ with the clauses $\{P(x),Q(f(x))\}$ and $\{\neg Q(z)\}$.

The substitution $z \mapsto f(x)$ gives the resolvent $\{P(x)\}$. No clause contains $\neg P$, so nothing new appears. The empty clause is not there, so $F$ is satisfiable. A model: $P$ holds for everything, $Q$ for nothing.

$G$: $\neg \exists x \, \neg$ is $\forall x$. $y$ is free, so it is bound by $\exists y$ at the front and becomes a new constant $a$. The clauses are $\{\neg P(x),Q(f(x))\}$, $\{\neg Q(x),R(f(x))\}$, $\{P(x)\}$ and $\{\neg R(f(f(a)))\}$.

$\{P(x)\}$ and $\{\neg P(x),Q(f(x))\}$ give $\{Q(f(x))\}$. Rename the second clause to $\{\neg Q(z),R(f(z))\}$. With $z \mapsto f(x)$ this gives $\{R(f(f(x)))\}$.

With $x \mapsto a$ and the last clause this gives the empty clause. $G$ is unsatisfiable.
'''),
  '9.2': (problem: r'''
In each (nonempty) office there is someone such that, if anyone at all drinks coffee, then this person drinks coffee:

$$ F = \exists x\,(\exists y\,P(y) \Rightarrow P(x)) $$

Show with the resolution calculus that $F$ is valid.
''', solution: r'''
$F$ is valid exactly when $\neg F$ is unsatisfiable. Move the negation inwards:

$$ \neg F \equiv \forall x\,(\exists y\,P(y) \land \neg P(x)) \equiv \forall x\,\exists y\,(P(y) \land \neg P(x)) $$

$y$ stands behind $\forall x$, so it becomes $f(x)$ with a new function $f$: $\forall x \, (P(f(x)) \land \neg P(x))$.

The clauses are $\{P(f(x))\}$ and $\{\neg P(z)\}$, with a new name for the variable of the second. The substitution $z \mapsto f(x)$ gives the empty clause. So $\neg F$ is unsatisfiable and $F$ is valid.
'''),
  '9.3': (problem: r'''
A library has two strict rules for its catalogues. 1. Each catalogue lists all books that do not list themselves. 2. No catalogue lists a book that lists itself. Catalogues are books too.

Show that there is no catalogue. Translate the two rules and "there is a catalogue" into formulas $F$, $G$ and $H$, and show with the resolution calculus that $F \land G \land H$ is unsatisfiable.
''', solution: r'''
The universe is the set of all books. $C(x)$ means "$x$ is a catalogue", $L(x,y)$ means "$x$ lists $y$".

$F = \forall x \forall y \, ((C(x) \land \neg L(y,y)) \Rightarrow L(x,y))$ gives the clause $\{\neg C(x),L(y,y),L(x,y)\}$.

$G = \forall x \forall y \, ((C(x) \land L(y,y)) \Rightarrow \neg L(x,y))$ gives the clause $\{\neg C(x),\neg L(y,y),\neg L(x,y)\}$.

$H = \exists x \, C(x)$ gives $\{C(a)\}$ with a new constant $a$.

With $x \mapsto a$, $H$ and $F$ give $\{L(y,y),L(a,y)\}$, and $H$ and $G$ give $\{\neg L(y,y),\neg L(a,y)\}$.

With $y \mapsto a$ both literals of each clause become equal. This leaves $\{L(a,a)\}$ and $\{\neg L(a,a)\}$, which give the empty clause. So there is no catalogue.
'''),
  '9.4': (problem: r'''
"Everybody has helped Kim. Kim has helped nobody but Leo." Conclude with the resolution calculus with identity that Kim is Leo.

Choose the universe "all people", the constants $k$ for Kim and $l$ for Leo, and translate the sentences into $G$ and $H$. Show that $F = G \land H \land \neg (k=l)$ is unsatisfiable. What is the Herbrand universe of $F$?
''', solution: r'''
Let $T(x,y)$ mean "$x$ has helped $y$". Then $G = \forall x \, T(x,k)$ and $H = \forall y \, (T(k,y) \Rightarrow y=l)$.

The clauses are $\{T(x,k)\}$, $\{\neg T(k,y),y=l\}$ and $\{\neg (k=l)\}$.

$G$ also speaks about Kim: $x \mapsto k$ gives $T(k,k)$. In $H$ use $y \mapsto k$. The resolvent is $\{k=l\}$. With $\{\neg (k=l)\}$ this gives the empty clause.

So $k=l$ follows from the two sentences. $F$ has the constants $k$ and $l$ and no function symbol, so the Herbrand universe is $\{k,l\}$.
'''),
  '10.1': (problem: r'''
Bring $F = \forall x \, (P(x) \lor \neg Q(x)) \land \forall x \, (\neg P(x) \lor P(g(x)))$ into normal form and apply the resolution calculus. Is $F$ satisfiable?
''', solution: r'''
Rename the second $x$ to $y$ and move it to the front:

$$ \forall x\,\forall y\,((P(x) \lor \neg Q(x)) \land (\neg P(y) \lor P(g(y)))) $$

The clauses are $\{P(x),\neg Q(x)\}$ and $\{\neg P(y),P(g(y))\}$. With $y \mapsto x$ they give $\{\neg Q(x),P(g(x))\}$.

Resolving again with the second clause gives $\{\neg Q(x),P(g(g(x)))\}$, then the same with one more $g$, and so on. The calculus never stops and never gives the empty clause, so it gives no answer by itself.

A model decides it: take the universe $\{1\}$ with $g(1)=1$, and let $P$ hold for 1. Both clauses are true, so $F$ is satisfiable.
'''),
  '10.2': (problem: r'''
The worlds are the weeks $1,2,3,\ldots$, and from a week you reach all later weeks. $K$ means "the café is open", $S$ means "it is sunny" and $T$ means "the train is on time". Write as formulas of modal logic:

(a) "The café will be open in all later weeks."

(b) "It will not be sunny in all later weeks."

(c) "Whenever the café is not open, the train is not on time."

(d) "Whenever the café is open, the train is on time."

Is $F = F_{1} \land F_{2} \land F_{3} \land F_{4}$ satisfiable? Is $F$ valid for this frame?
''', solution: r'''
(a) $F_{1} = \Box K$

(b) $F_{2} = \neg \Box S$, which is the same as $\diamond \neg S$.

(c) $F_{3} = \Box (\neg K \Rightarrow \neg T)$

(d) $F_{4} = \Box (K \Rightarrow T)$

$F$ is satisfiable. Let $K$ and $T$ be true in every week and $S$ in none. Then at week 1 all later weeks have $K$, some later week has no $S$, and both implications hold in every later week.

$F$ is not valid. Let $K$ be false in every week. Then $F_{1}$ is false at week 1, and so is $F$.
'''),
  '10.3': (problem: r'''
Let $W = \{1,2,3,4,5,6\}$ and let $R$ be the relation $<$. $A$ is true at $n$ if $n$ is even, and $B$ is true at $n$ if $n \ge 3$. Find the truth values at $s=1$ and at $s=4$.

(a) $F_{1} = \diamond \Box A$

(b) $F_{2} = \Box \diamond A$

(c) $F_{3} = \diamond \Box B$

(d) $F_{4} = \Box (A \Rightarrow B)$
''', solution: r'''
World 1 sees 2 to 6, world 4 sees 5 and 6, and world 6 sees nothing. So at world 6 every $\Box$ is true and every $\diamond$ is false.

(a) True at both. $\Box A$ is true at 6, and both 1 and 4 see world 6.

(b) False at both. $\diamond A$ is false at 6, because 6 has no successor. Both 1 and 4 see world 6.

(c) True at both, with world 6 again.

(d) At $s=1$ it is false: world 2 has $A$ but not $B$. At $s=4$ it is true: at 5 $A$ is false, and at 6 both $A$ and $B$ are true.
'''),
  '10.4': (problem: r'''
Which formulas are tautologies? Prove it, or give a structure and a world where the formula is false.

(a) $H_{1} = \Box F \Rightarrow F$

(b) $H_{2} = F \Rightarrow \diamond F$

(c) $H_{3} = \Box (F \land G) \Rightarrow \Box F$

(d) $H_{4} = \diamond \diamond F \Rightarrow \diamond F$
''', solution: r'''
(a) No tautology. Take one world $w$ without an edge, and let $F$ be false there. $\Box F$ is true because there is no successor, but $F$ is false.

(b) No tautology. Take the same frame and let $F$ be true at $w$. There is no successor, so $\diamond F$ is false.

(c) Tautology. Let $\Box (F \land G)$ be true at any world $s$. Then $F \land G$ is true at every successor of $s$, so $F$ is true there too. That is $\Box F$ at $s$.

(d) No tautology. Take the worlds $w$, $u$, $v$ with the edges $w \to u$ and $u \to v$, and let $F$ be true only at $v$. $\diamond F$ is true at $u$, so $\diamond \diamond F$ is true at $w$. But $w$ sees only $u$, where $F$ is false.
'''),
  '11.1': (problem: r'''
Determine the modal rank of each formula.

(a) $F_{1} = \diamond (\Box A \lor \diamond \diamond B)$

(b) $F_{2} = \diamond \Box A \land \Box (\neg \diamond A \Rightarrow \Box \Box B)$

(c) $F_{3} = \neg \Box \diamond (A \land \Box \neg \diamond (B \lor \diamond A))$

(d) $F_{4} = \Box (\diamond (A \lor \neg \Box \Box B) \land \diamond \diamond \diamond (\Box A \land B))$
''', solution: r'''
(a) $\Box A$ has rank 1 and $\diamond \diamond B$ has rank 2. The larger one is 2, and the outer $\diamond$ adds 1. The rank is 3.

(b) $\diamond \Box A$ has rank 2. In the second part $\neg \diamond A$ has rank 1 and $\Box \Box B$ rank 2, so with the outer $\Box$ it is 3. The larger one is 3.

(c) From the inside: $\diamond A$ has rank 1, $\diamond (B \lor \diamond A)$ rank 2, with $\Box \neg$ rank 3. $\land$ keeps 3, $\diamond$ makes 4 and $\Box$ makes 5. Negations change nothing. The rank is 5.

(d) $\Box \Box B$ has rank 2, so the first part has rank 3. $\Box A$ has rank 1, so $\diamond \diamond \diamond (\Box A \land B)$ has rank 4. The larger one is 4, and the outer $\Box$ makes 5.
'''),
  '11.2': (problem: r'''
Use the tableau calculus to decide whether the formulas are satisfiable. Do not simplify them first.

(a) $F_{1} = \diamond (A \lor B) \land \Box (\neg A \land \diamond \neg B)$

(b) $F_{2} = \diamond (A \land \Box B) \land \Box (\neg A \lor \diamond \neg B)$
''', solution: r'''
(a) Start at world $w$ with $\diamond (A \lor B)$ and $\Box (\neg A \land \diamond \neg B)$. The $\diamond$ creates a world $u$ with $w \to u$ and $A \lor B$. The $\Box$ adds $\neg A \land \diamond \neg B$ at $u$, so $\neg A$ and $\diamond \neg B$.

This $\diamond$ creates a world $v$ with $u \to v$ and $\neg B$. The $\Box$ at $w$ does not reach $v$, because there is no edge $w \to v$.

At $u$, $A \lor B$ splits. The branch with $A$ closes because of $\neg A$. The branch with $B$ stays open: at $u$ are $B$ and $\neg A$, at $v$ is $\neg B$. $F_{1}$ is satisfiable, with $w \to u \to v$ and $B$ only at $u$.

(b) The $\diamond$ creates $u$ with $w \to u$, $A$ and $\Box B$. The $\Box$ at $w$ adds $\neg A \lor \diamond \neg B$ at $u$, which splits.

The branch with $\neg A$ closes because of $A$ at $u$. In the other branch $\diamond \neg B$ creates $v$ with $u \to v$ and $\neg B$. $\Box B$ at $u$ adds $B$ at $v$, so this branch closes too. $F_{2}$ is unsatisfiable.
'''),
  '11.3': (problem: r'''
Use the tableau calculus.

(a) Show that $\Box (F \Rightarrow G) \Rightarrow (\Box F \Rightarrow \Box G)$ is a tautology.

(b) Show that $\Box (F \land G) \Leftrightarrow (\Box F \land \Box G)$ is a tautology. First replace $\Leftrightarrow$ by a formula with only $\neg$, $\land$, $\lor$, $\Box$ and $\diamond$.
''', solution: r'''
(a) Negate the formula. At world $w$ this gives $\Box (F \Rightarrow G)$, $\Box F$ and $\neg \Box G$. The last one is $\diamond \neg G$.

The $\diamond$ creates $u$ with $w \to u$ and $\neg G$. The two $\Box$ add $F \Rightarrow G$ and $F$ at $u$. $F \Rightarrow G$ splits into $\neg F$, which closes with $F$, and $G$, which closes with $\neg G$. All branches are closed.

(b) Write $X$ for $\Box (F \land G)$ and $Y$ for $\Box F \land \Box G$. $X \Leftrightarrow Y$ is $(\neg X \lor Y) \land (\neg Y \lor X)$. Its negation is $(X \land \neg Y) \lor (Y \land \neg X)$, so the tableau begins with two branches.

Branch $X \land \neg Y$: $\neg Y$ is $\diamond \neg F \lor \diamond \neg G$ and splits. In both cases a world $u$ is created, with $\neg F$ or with $\neg G$. $\Box (F \land G)$ adds $F$ and $G$ at $u$, so both close.

Branch $Y \land \neg X$: $\neg X$ is $\diamond \neg (F \land G)$. It creates $u$ with $\neg F \lor \neg G$, which splits. $\Box F$ and $\Box G$ add $F$ and $G$ at $u$, so both close. All branches are closed.
'''),
  '11.4': (problem: r'''
Let $F = \diamond (\diamond A \land B) \Rightarrow \diamond A$.

(a) Show with the tableau calculus that $F$ is not a tautology.

(b) Prove that $F$ is a tautology if only transitive frames are allowed.
''', solution: r'''
(a) Negate $F$. At world $w$ this gives $\diamond (\diamond A \land B)$ and $\neg \diamond A$, which is $\Box \neg A$.

The $\diamond$ creates $u$ with $w \to u$, $\diamond A$ and $B$. $\Box \neg A$ adds $\neg A$ at $u$. $\diamond A$ creates $v$ with $u \to v$ and $A$. The $\Box$ at $w$ does not reach $v$.

The branch is finished and open. It gives a counterexample: $w \to u \to v$, $B$ only at $u$ and $A$ only at $v$. At $w$ the left side is true and $\diamond A$ is false.

(b) Let the frame be transitive, and let $\diamond (\diamond A \land B)$ be true at $w$. Then there is a world $u$ with $w \to u$ where $\diamond A$ is true. So there is a world $v$ with $u \to v$ where $A$ is true.

By transitivity $w \to v$. So $w$ sees a world with $A$, and $\diamond A$ is true at $w$. In the tableau $\Box \neg A$ now also adds $\neg A$ at $v$, and the branch closes.
'''),
};
