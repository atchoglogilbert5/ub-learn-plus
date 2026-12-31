// Tasks like the ones on the exercise sheets, with other values and stories.
const formalLogicPracticeQuestions = r'''
# 1.1 > 1.1.2.3
? In how many of the 8 rows is $(P \lor Q) \Rightarrow (Q \land R)$ true?
= 4
! It is false when $P \lor Q$ is true and $Q \land R$ is false. $P \lor Q$ is true in 6 rows, and in 2 of them $Q = R = 1$. So it is false in 4 rows and true in 4.

# 1.1 > 1.1.1.4
? How many different subformulas does $\neg (P \land Q) \lor (P \land Q)$ have?
= 5
! They are $P$, $Q$, $P \land Q$, $\neg (P \land Q)$ and the whole formula. $P \land Q$ counts only once.

# 1.1 > 1.1.3
? What is $((P \Rightarrow Q) \land \neg Q) \Rightarrow \neg P$?
+ A tautology, so it is also satisfiable
- Satisfiable, but no tautology
- Unsatisfiable
- A tautology, but not satisfiable
! It could only be false with $P=1$, $Q=0$. But then $P \Rightarrow Q$ is false, so the left side is false. Every tautology is satisfiable.

# 1.1 > 1.1.4
? Which formula is equivalent to $(P \land Q) \lor \neg Q$?
+ $Q \Rightarrow P$
- $P \Rightarrow Q$
- $P \land Q$
- $\neg Q$
! Both are false only for $P=0$, $Q=1$. Two formulas are equivalent if their columns in the truth table agree.

# 1.1 > 1.1.2.2
? Which valuation satisfies $(P \lor Q) \land \neg P$?
+ $P=0$, $Q=1$
- $P=1$, $Q=0$
- $P=1$, $Q=1$
- $P=0$, $Q=0$
! $\neg P$ needs $P=0$, and then $P \lor Q$ needs $Q=1$. So the formula is satisfiable, but no tautology.

# 1.2 (a) > 1.2.2.3
? Each person always lies or always tells the truth. $A$ says: "Exactly one of us two tells the truth." What is certain?
+ $B$ lies
- $B$ tells the truth
- $A$ tells the truth
- $A$ lies
! If $A$ tells the truth, $B$ must lie. If $A$ lies, it is not exactly one, so $B$ lies too.

# 1.2 (b) > 1.2.3.3
? Each person always lies or always tells the truth. $A$ says: "If I tell the truth, then $B$ does too." What are $A$ and $B$?
+ Both tell the truth
- Only $A$ tells the truth
- Only $B$ tells the truth
- Both lie
! If $A$ lied, the left side of "if" would be false and the sentence true. So $A$ tells the truth, and then $B$ does too.

# 1.2 (c) > 1.2.3.4
? Each person always lies or always tells the truth. $A$: "None of us three tells the truth." $B$: "Exactly two of us lie." Who tells the truth?
+ Only $B$
- Only $C$
- $B$ and $C$
- Nobody
! $A$ cannot tell the truth, so $A$ lies and somebody tells the truth. If $B$ lied, $C$ would be the only honest one. Then exactly two would lie, and the sentence of $B$ would be true.

# 1.2 (d) > 1.2.2.2
? Each person always lies or always tells the truth. Ada says "Ben lies". Ben says "We both tell the truth". Who tells the truth?
+ Only Ada
- Only Ben
- Both
- Nobody
! If Ben told the truth, Ada would too, but she says that he lies. So Ben lies, and Ada's sentence is true.

# 1.2 (d) > 1.2.3.4
? Each person always lies or always tells the truth. $A$: "$B$ tells the truth." $B$: "$A$ and $C$ are of the same kind." What is $C$?
+ $C$ tells the truth
- $C$ lies
- $C$ is like $A$, so it depends
- This cannot be decided
! $A$ and $B$ are of the same kind. If both are honest, $C$ is like $A$. If both lie, $C$ differs from $A$. In both cases $C$ is honest.

# 1.2 (e) > 1.2.3.5
? Each person always lies or always tells the truth. $A$ says: "$B$ lies." Someone asks $B$: "Does $A$ lie?" What does $B$ answer?
+ Always "Yes"
- Always "No"
- "Yes" only if $B$ tells the truth
- This cannot be decided
! $A$ and $B$ are of different kinds. If $B$ is honest, $A$ lies and $B$ says so. If $B$ lies, $A$ is honest and $B$ lies about it.

# 1.3 (a) > 1.3.1.1
? In how many of the 8 rows is $P \oplus Q \oplus R$ true?
= 4
! It is true when an odd number of atoms is true: 3 rows with one true atom and 1 row with three.

# 1.3 (a) > 1.3.1.3
? Which formula is unsatisfiable?
+ $P \oplus P$
- $P \oplus \neg P$
- $P \oplus Q$
- $(P \oplus Q) \oplus Q$
! $\oplus$ is true only for different values, and $P$ never differs from itself. $P \oplus \neg P$ is a tautology.

# 1.3 (a) > 1.3.1.3
? Which formula is a tautology?
+ $P \oplus \neg P$
- $P \oplus P$
- $P \oplus Q$
- $\neg (P \oplus Q)$
! $P$ and $\neg P$ always have different values.

# 1.3 (b) > 1.3.2.2
? How many nodes does the syntax tree of $\neg (P \land Q) \lor \neg P$ have?
= 7
! There are 3 leaves ($P$, $Q$, $P$), one $\land$, two $\neg$ and one $\lor$.

# 1.3 (b) > 1.3.2.1
? No atom occurs twice in $(P \land Q) \lor \neg R$. How many subformulas does it have?
= 6
! They are $P$, $Q$, $R$, $P \land Q$, $\neg R$ and the whole formula. The formula also has 6 symbols without brackets.

# 1.3 (b) > 1.3.4
? No atom occurs twice in $F$. Why does $F$ have as many subformulas as symbols?
+ Each symbol belongs to exactly one subformula, and no two of them are equal
- Each atom has exactly one connective
- Each subformula has the same length
- There are as many atoms as connectives
! Each atom is a subformula, and each connective is the main symbol of one. If an atom occurred twice, equal subformulas would count only once.

# 1.4 (a) > 1.4.1.2
? How do you write $P \lor Q$ with only $\neg$ and $\land$?
+ $\neg (\neg P \land \neg Q)$
- $\neg (P \land Q)$
- $\neg P \land \neg Q$
- $\neg (\neg P \land Q)$
! This is De Morgan's law with double negation. With $\neg$, $\land$ and $\lor$ you can then write every formula.

# 1.4 (b) > 1.4.3.2
? Why can no formula with only $\land$ and $\lor$ be equivalent to $\neg P$?
+ All these formulas are true if all atoms are true
- They always need two different atoms
- De Morgan's law does not hold for them
- They are always satisfiable
! With all atoms true, $\land$ and $\lor$ only give 1. But $\neg P$ is then 0.

# 1.4 (c) > 1.4.2.3
? $N(P,Q)$ stands for $\neg (P \land Q)$. Which formula is equivalent to $\neg P$?
+ $N(P,P)$
- $N(P,Q)$
- $N(P,N(P,P))$
- $N(N(P,P),N(P,P))$
! $N(P,P)$ is $\neg (P \land P)$, which is $\neg P$.

# 1.4 (c) > 1.4.2.3
? $P \downarrow Q$ stands for $\neg (P \lor Q)$. Which formula is equivalent to $P \lor Q$?
+ $(P \downarrow Q) \downarrow (P \downarrow Q)$
- $(P \downarrow P) \downarrow (Q \downarrow Q)$
- $P \downarrow Q$
- $(P \downarrow P) \downarrow Q$
! $X \downarrow X$ is $\neg X$. So you negate $P \downarrow Q$ once more.

# 1.4 (c) > 1.4.2.3
? $P \downarrow Q$ stands for $\neg (P \lor Q)$. Which formula is equivalent to $P \land Q$?
+ $(P \downarrow P) \downarrow (Q \downarrow Q)$
- $(P \downarrow Q) \downarrow (P \downarrow Q)$
- $\neg (P \downarrow Q)$
- $(P \downarrow Q) \downarrow P$
! It is $\neg P \downarrow \neg Q$, so $\neg (\neg P \lor \neg Q) \equiv P \land Q$.

# 2.1 (a) > 2.1.1.2
? The rows are $PQ = 00, 01, 10, 11$. Which column do $\neg (P \lor Q)$ and $\neg P \land \neg Q$ both have?
+ 1, 0, 0, 0
- 1, 1, 1, 0
- 0, 1, 1, 1
- 0, 0, 0, 1
! $P \lor Q$ is false only for $P=Q=0$. Only there both negations are true.

# 2.1 (b) > 2.1.4
? Simplify $(P \Rightarrow Q) \land (P \Rightarrow \neg Q)$.
+ $\neg P$
- $\neg Q$
- $P$
- $P \land \neg Q$
! It is $(\neg P \lor Q) \land (\neg P \lor \neg Q)$, so $\neg P \lor (Q \land \neg Q)$, which is $\neg P$.

# 2.1 (b) > 2.1.1.3
? You multiply out $(\neg F \lor G) \land (\neg G \lor F)$. Which two parts drop out, and why?
+ $\neg F \land F$ and $G \land \neg G$, because they are unsatisfiable
- $\neg F \land \neg G$ and $G \land F$, because they are unsatisfiable
- $\neg F \land F$ and $G \land \neg G$, because they are tautologies
- None, because all four parts are needed
! What remains is $(\neg F \land \neg G) \lor (F \land G)$, the definition of $\Leftrightarrow$.

# 2.1 (c) > 2.1.2
? Which formula is equivalent to $\neg (P \Rightarrow (Q \lor R))$?
+ $P \land \neg Q \land \neg R$
- $\neg P \land \neg Q \land \neg R$
- $P \land (\neg Q \lor \neg R)$
- $\neg P \lor Q \lor R$
! An implication is false only if its left side is true and its right side false. $Q \lor R$ is false only if both are.

# 2.2 (a) > 2.2.4
? $P \circ Q$ stands for $P \land \neg Q$. Which properties does it have?
+ Neither commutative nor associative
- Commutative and associative
- Only commutative
- Only associative
! $1 \circ 0 = 1$, but $0 \circ 1 = 0$. And $(1 \circ 0) \circ 1 = 0$, but $1 \circ (0 \circ 1) = 1$.

# 2.2 (a) > 2.2.1.2
? Which valuation shows that $\Rightarrow$ is not commutative?
+ $P=0$, $Q=1$
- $P=0$, $Q=0$
- $P=1$, $Q=1$
- There is none
! $0 \Rightarrow 1$ is true, but $1 \Rightarrow 0$ is false. For equal values both directions agree.

# 2.2 (b) > 2.2.1.2
? Why is $\Leftrightarrow$ commutative?
+ It is true exactly when both sides have the same value, in any order
- It is always true
- It consists of two $\Rightarrow$, and $\Rightarrow$ is commutative
- It is associative
! $F \Leftrightarrow G$ and $G \Leftrightarrow F$ have the same column in the truth table.

# 2.2 (c) > 2.2.2
? Which valuation shows that $\Rightarrow$ is not associative?
+ $P=0$, $Q=0$, $R=0$
- $P=1$, $Q=1$, $R=1$
- $P=1$, $Q=0$, $R=0$
- $P=0$, $Q=0$, $R=1$
! There $(P \Rightarrow Q) \Rightarrow R$ is $1 \Rightarrow 0$, so 0, but $P \Rightarrow (Q \Rightarrow R)$ is 1.

# 2.2 (d) > 2.2.3
? When is $(P \Leftrightarrow Q) \Leftrightarrow R$ true?
+ When an odd number of the three atoms is true
- Only when all three atoms have the same value
- When an even number of the three atoms is true
- When at least two atoms are true
! The rows are 001, 010, 100 and 111. $P \Leftrightarrow (Q \Leftrightarrow R)$ is true in the same rows, so $\Leftrightarrow$ is associative.

# 2.3 (a) > 2.3.1.1
? $F$ is a tautology and $G$ is satisfiable. What is certain about $F \land G$?
+ It is satisfiable
- It is a tautology
- It is unsatisfiable
- Nothing
! Take a valuation that satisfies $G$. $F$ is true for every valuation, so also for this one.

# 2.3 (a) > 2.3.3
? $F$ and $F \Rightarrow G$ are tautologies. What is $G$?
+ A tautology
- Satisfiable, but perhaps no tautology
- Unsatisfiable
- This cannot be decided
! For every valuation $F$ is 1 and $F \Rightarrow G$ is 1. So $G$ is 1 every time.

# 2.3 (b) > 2.3.2.2
? $F$ and $F \Rightarrow G$ are both satisfiable. Which example shows that $G$ need not be satisfiable?
+ $F=P$, $G=P \land \neg P$
- $F=P$, $G=P$
- $F=P \lor \neg P$, $G=P \land \neg P$
- $F=P \land \neg P$, $G=P$
! $P \Rightarrow (P \land \neg P)$ is true for $P=0$, and $F$ is true for $P=1$. With $F=P \lor \neg P$ the implication would never be true.

# 2.3 (c) > 2.3.3
? $F \Rightarrow G$ is a tautology and $G$ is unsatisfiable. What is $F$?
+ Unsatisfiable
- A tautology
- Satisfiable, but not a tautology
- This cannot be decided
! $G$ is always false. The implication is always true, so $F$ must always be false too.

# 2.3 (c) > 2.3.3
? $F$ is satisfiable and $F \Rightarrow G$ is a tautology. What is certain?
+ $G$ is satisfiable
- $G$ is a tautology
- $F$ is a tautology
- $G \Rightarrow F$ is a tautology
! Take a valuation with $F=1$. There $F \Rightarrow G$ is 1, so $G$ is 1 too.

# 2.3 (d) > 2.3.4
? $F=P \land Q$ and $G=P$. What do they show?
+ $F$ can be satisfiable and $F \Rightarrow G$ a tautology, although $G$ is no tautology
- If $F \Rightarrow G$ is a tautology, then $G$ is one
- $F \Rightarrow G$ is no tautology
- $G$ is unsatisfiable
! $(P \land Q) \Rightarrow P$ always holds, but $P$ is false for $P=0$.

# 2.4 (a) > 2.4.2
? You have $P$ and $Q$. Which formula goes with them, so that any two are jointly satisfiable, but not all three?
+ $\neg (P \land Q)$
- $\neg P$
- $P \lor Q$
- $P \Rightarrow Q$
! With $P$ alone set $Q=0$, with $Q$ alone set $P=0$. Only $P$ and $Q$ together make it false.

# 2.4 (a) > 2.4.1.1
? Are $P \Rightarrow Q$, $Q \Rightarrow \neg P$ and $P \lor Q$ jointly satisfiable?
+ Yes, with $P=0$ and $Q=1$
- Yes, with $P=1$ and $Q=0$
- Yes, with $P=1$ and $Q=1$
- No
! $P=1$ would force $Q=1$ and then $P=0$. With $P=0$, $Q$ must be true, and this works.

# 2.4 (b) > 2.4.2
? You have $P$, $Q$ and $R$. Which formula goes with them, so that any three are jointly satisfiable, but not all four?
+ $\neg (P \land Q \land R)$
- $\neg P$
- $\neg (P \land Q)$
- $P \lor Q \lor R$
! If one atom is left out, set it to 0 and the others to 1. $\neg P$ already contradicts $P$ alone, and $\neg (P \land Q)$ already contradicts $P$ and $Q$.

# 3.1 > 3.1.3.2
? What is the CNF of $P \Rightarrow (Q \land R)$?
+ $(\neg P \lor Q) \land (\neg P \lor R)$
- $(\neg P \land Q) \lor (\neg P \land R)$
- $\neg P \lor (Q \land R)$
- $(P \lor Q) \land (P \lor R)$
! $\neg P \lor (Q \land R)$ is equivalent, but only distributing $\lor$ over $\land$ gives an AND of clauses.

# 3.1 > 3.1.3.2
? What is the DNF of $(P \lor Q) \land \neg R$?
+ $(P \land \neg R) \lor (Q \land \neg R)$
- $(P \lor \neg R) \land (Q \lor \neg R)$
- $P \lor (Q \land \neg R)$
- $(P \land Q) \lor \neg R$
! $\neg R$ must be joined to both parts of the disjunction.

# 3.1 > 3.1.3.3
? What do you get from $\neg (P \lor \neg (Q \land R))$?
+ $\neg P \land Q \land R$, which is a CNF and a DNF
- $\neg P \lor (Q \land R)$, which is a DNF
- $\neg P \land (\neg Q \lor \neg R)$, which is a CNF
- $P \land Q \land R$, which is a CNF and a DNF
! De Morgan and double negation. A single term is a DNF, and at the same time three clauses with one literal each.

# 3.1 > 3.1.3.2
? How many clauses does the CNF of $(A \land B) \lor (C \land D)$ get by distributing?
= 4
! Every literal of one term meets every literal of the other: $(A \lor C) \land (A \lor D) \land (B \lor C) \land (B \lor D)$.

# 3.1 > 3.1.4
? A formula has 6 different atoms. How many rows does its truth table have?
= 64
! Each atom has two values: $2^{6}=64$.

# 3.2 > 3.2.2.2
? The facts are $A$ and $B$. The rules are $(A \land B) \Rightarrow C$, $C \Rightarrow D$, $E \Rightarrow F$ and $(D \land E) \Rightarrow G$. How many atoms get marked?
= 4
! $A$ and $B$ give $C$, and $C$ gives $D$. $E$ is never marked, so $F$ and $G$ are not marked either.

# 3.2 > 3.2.2.1
? Is $A \land (A \Rightarrow B) \land ((A \land B) \Rightarrow C) \land (\neg B \lor \neg C)$ satisfiable?
+ No, because $B$ and $C$ are both marked
- Yes, with $A=B=C=1$
- Yes, if only $A$ is true
- Yes, because $\neg B \lor \neg C$ has no positive literal
! $A$ gives $B$, and both give $C$. Then $\neg B \lor \neg C$ is false.

# 3.2 > 3.2.1.2
? How do you write the clause $\neg A \lor \neg B$ as an implication for the marking algorithm?
+ $(A \land B) \Rightarrow 0$
- $1 \Rightarrow (A \land B)$
- $A \Rightarrow B$
- $(A \lor B) \Rightarrow 0$
! Negated atoms go to the left. Without a positive literal the right side is 0. If $A$ and $B$ are both marked, the formula is unsatisfiable.

# 3.2 > 3.2.3.3
? How many valuations of $A$, $B$, $C$ satisfy $A \land (\neg A \lor B) \land (\neg B \lor \neg C)$?
= 1
! $A=1$ forces $B=1$, and this forces $C=0$.

# 3.2 > 3.2.3.3
? How many valuations of $A$, $B$, $C$ satisfy $(1 \Rightarrow B) \land (B \Rightarrow C) \land (A \Rightarrow C)$?
= 2
! $B$ and $C$ are marked, so they must be 1. $A$ is not marked, but it may be 0 or 1. The algorithm gives only the smallest solution, so look for more.

# 3.3 (a) > 3.3.1.3
? Which sentence does not give a Horn clause?
+ If it rains, you take the bus or the train
- If it rains, you take the bus
- You never take the bus and the train together
- If it rains and you are late, you take the train
! The bus and the train are both positive literals in the same clause. A Horn clause has at most one.

# 3.3 (a) > 3.3.1.2
? $L$: Leo comes. $K$: Kim comes. Leo says: "If Kim comes, I will not come." Which clause is it?
+ $\neg K \lor \neg L$
- $K \lor \neg L$
- $\neg K \lor L$
- $K \land \neg L$
! $K \Rightarrow \neg L$ is $\neg K \lor \neg L$. It has no positive literal, so it is a Horn clause.

# 3.3 (a) > 3.3.3.2
? The clauses are $\neg M \lor L$, $M$ and $N$. How many valuations of $L$, $M$, $N$ satisfy all of them?
= 1
! $M=N=1$ is required, and $M \Rightarrow L$ forces $L=1$.

# 3.3 (b) > 3.3.1.1
? "If the door is open ($D$) and the alarm is on ($A$), the siren sounds ($S$)." Which clause is it?
+ $\neg D \lor \neg A \lor S$
- $D \lor A \lor \neg S$
- $\neg D \lor \neg A \lor \neg S$
- $D \lor A \lor S$
! $(D \land A) \Rightarrow S$ is $\neg (D \land A) \lor S$. De Morgan gives the clause.

# 3.3 (b) > 3.3.3.1
? "$S$ comes in any case. If $S$ comes, $P$ comes. If $P$ and $S$ come, $Q$ comes. If $Q$ and $S$ come, $R$ comes." How many atoms does the marking algorithm mark?
= 4
! The fact $S$ is marked first, then $P$, $Q$ and $R$. No clause forbids anything, so this is the only valuation.

# 3.4 (a) > 3.4.1.2
? Each clause of a CNF contains at least one negated atom. Which valuation certainly satisfies it?
+ All atoms are 0
- All atoms are 1
- Every second atom is 1
- This depends on the formula
! Every negated atom becomes 1, so every clause is true.

# 3.4 (b) > 3.4.2.3
? Why does $P \lor Q$ have no equivalent Horn formula?
+ It is true for $(1,0)$ and $(0,1)$, but false for $(0,0)$
- It contains two atoms
- It is no tautology
- It has no DNF
! If two valuations satisfy a Horn formula, then so does the one with only the common ones. For $(1,0)$ and $(0,1)$ this is $(0,0)$.

# 3.4 (c) > 3.1.2.2
? Which DNF is unsatisfiable?
+ $(P \land \neg P) \lor (Q \land R \land \neg Q)$
- $(P \land \neg Q) \lor (Q \land \neg Q)$
- $(P \land Q) \lor (P \land \neg P)$
- $(\neg P \land \neg Q) \lor (R \land \neg R)$
! A DNF is unsatisfiable only if every term contains an atom and its negation.

# 3.4 (c) > 3.1.2.2
? How many of the four terms in $(A \land \neg B) \lor (B \land \neg B) \lor (A \land C \land \neg A) \lor \neg C$ are satisfiable?
= 2
! $A \land \neg B$ and $\neg C$ have no complementary pair.

# 3.4 (c) > 3.1.2.2
? When is a formula in DNF satisfiable?
+ As soon as one term contains no atom together with its negation
- Only if no term contains an atom together with its negation
- Always
- Only if every atom occurs in every term
! Set the literals of this term to 1. So one pass over the terms is enough, and the time is polynomial.

# 4.1 (a) > 4.1.1.3
? Which inference is sound?
+ From $P \Rightarrow Q$ and $\neg Q$ to $\neg P$
- From $P \Rightarrow Q$ and $\neg P$ to $\neg Q$
- From $P \lor Q$ to $P$
- From $P \Rightarrow Q$ to $Q$
! If $P$ were true, $Q$ would be true too, but $\neg Q$ is a premise.

# 4.1 (a) > 4.1.3.2
? A rule goes from $P \Rightarrow Q$ to $Q \Rightarrow P$. Which valuation shows that it is not sound?
+ $P=0$, $Q=1$
- $P=1$, $Q=0$
- $P=1$, $Q=1$
- $P=0$, $Q=0$
! There $P \Rightarrow Q$ is true and $Q \Rightarrow P$ is false. With $P=1$ and $Q=0$ the premise is already false.

# 4.1 (a) > 4.1.1.3
? What follows from $\neg (F \land G)$ and $G$?
+ $\neg F$
- $F$
- $\neg G$
- Nothing
! $F \land G$ is 0 and $G$ is 1, so $F$ is 0.

# 4.1 (b) > 4.1.2
? You prove that $F \lor G$ follows from $F \lor L$ and $G \lor \neg L$. What do you use in the case $L=1$?
+ $\neg L$ is 0, so $G$ is 1
- $L$ is 1, so $F$ is 1
- $\neg L$ is 0, so $F$ is 1
- $L$ is 1, so $G$ is 0
! $G \lor \neg L$ must be 1. In the case $L=0$ the other premise gives $F=1$. In both cases $F \lor G$ is 1.

# 4.2 (a) > 4.2.2.3
? Every node of a rooted tree has finitely many children, and no branch is infinite. What follows?
+ The tree is finite
- The tree is infinite
- Every node has exactly one child
- All branches have the same length
! If the tree were infinite, König's lemma would give an infinite branch.

# 4.2 (a) > 4.2.3.3
? A tree has infinitely many vertices, and each vertex has finitely many neighbours. You build an infinite path. Which child do you go to?
+ One with infinitely many vertices below it
- The one with the most children
- Any child
- One without children
! Infinitely many vertices are spread over finitely many children, so at least one child has infinitely many below it. There you go on in the same way.

# 4.2 (b) > 4.2.4.2
? The root of a tree has infinitely many children. Below child number $n$ hangs a single path of length $n$. What is true?
@ infinite_children
+ The tree is infinite but has no infinite branch
- König's lemma gives an infinite branch
- The tree is finite
- Every node has finitely many children
! Each branch ends after finitely many steps. The lemma does not apply, because the root has infinitely many children.

# 4.3 > 4.3.2.2
? What do the models of all $P_{i} \Rightarrow P_{i+1}$ with $i \ge 1$ look like?
+ Once an atom is true, all later ones are true
- Once an atom is false, all later ones are false
- All atoms have the same value
- All atoms are true
! A true $P_{i}$ forces $P_{i+1}$. A false $P_{i}$ forces nothing for the next atom.

# 4.3 > 4.3.4
? How many models does the set of $P_{1}$ and all $P_{i} \Leftrightarrow \neg P_{i+1}$ with $i \ge 1$ have?
= 1
! $P_{1}$ is true, so $P_{2}$ is false, $P_{3}$ is true, and so on. Every value is fixed.

# 4.3 > 4.3.2.2
? A valuation satisfies all $A_{n+1} \Rightarrow A_{n}$ with $n \ge 1$, and $A_{5}=1$. Which atoms are certainly 1?
+ $A_{1}$ to $A_{5}$
- $A_{5}$ and all later ones
- Only $A_{5}$
- All atoms
! $A_{5} \Rightarrow A_{4}$ gives $A_{4}=1$, and so on down to $A_{1}$. Nothing is said about $A_{6}$.

# 4.3 > 4.3.2.3
? What do all models of $A_{n+1} \Rightarrow A_{n}$ for $n \ge 1$ look like?
+ All atoms are 1, or exactly the first $k$ atoms are 1 for some $k \ge 0$
- All atoms are 1, or all atoms are 0, and nothing else
- Exactly one atom is 1
- From some atom on, all later ones are 1
! Once an atom is 0, all later ones are 0 too. Otherwise a later 1 would force the earlier one to be 1.

# 4.3 > 4.3.4
? How many valuations satisfy all $A_{n+1} \Rightarrow A_{n}$ with $n \ge 1$, and $\neg A_{4}$?
= 4
! $A_{4}=0$ makes all later atoms 0. The first $k$ atoms are 1, with $k=0,1,2,3$.

# 4.4 > 4.4.1.1
? How many edges does a tree with 10 vertices have?
= 9
! A tree with $n$ vertices always has $n-1$ edges.

# 4.4 > 4.4.3.2
? In a tree every vertex has degree at most 3. Can it contain a vertex with 4 neighbours as part of a subtree?
+ No, a subtree cannot have a larger degree
- Yes, if the tree is infinite
- Yes, if the tree has more than 5 vertices
- No, because 4 neighbours form a cycle
! Deleting vertices and edges never increases a degree.

# 4.4 > 4.4.3.4
? $T$ is a path that goes on forever to the right, $T'$ one that goes on forever in both directions. Which is a subtree of the other?
@ endless_paths
+ $T$ is a subtree of $T'$, but not the other way round
- $T'$ is a subtree of $T$, but not the other way round
- Each is a subtree of the other
- Neither
! Delete everything to the left of one vertex of $T'$. But $T$ has a last vertex on the left, so no path can go on forever to both sides.

# 4.4 > 4.4.3.3
? One infinite tree has infinitely many vertices with 3 neighbours, another one has only one such vertex, and no vertex has more than 3. Can the tree with infinitely many be a subtree of the other?
+ No, deleting never adds neighbours
- Yes, because both are infinite
- Yes, if you delete enough vertices
- This depends on the drawing
! Every vertex with 3 neighbours in a subtree needs at least 3 neighbours in the large tree.

# 5.1 > 5.1.2.1
? What is the resolvent of $\{P,\neg Q,R\}$ and $\{Q,R,S\}$?
+ $\{P,R,S\}$
- $\{P,S\}$
- $\{P,Q,R,S\}$
- $\{P,\neg Q,S\}$
! Only $Q$ and $\neg Q$ are removed. $R$ stays and stands in the set once.

# 5.1 > 5.1.5
? What is true of the clauses $\{A,B\}$, $\{\neg A,B\}$, $\{A,\neg B\}$ and $\{\neg A,\neg B\}$?
+ They are unsatisfiable
- They are satisfied by $A=1$, $B=0$
- They are satisfied by $A=0$, $B=0$
- They are satisfiable, because there is no unit clause
! $\{A,B\}$ and $\{\neg A,B\}$ give $\{B\}$. $\{A,\neg B\}$ and $\{\neg A,\neg B\}$ give $\{\neg B\}$. Together they give the empty clause.

# 5.1 > 3.1.3.3
? What is the CNF of $\neg (P \land (Q \Rightarrow R))$?
+ $(\neg P \lor Q) \land (\neg P \lor \neg R)$
- $\neg P \land (Q \lor \neg R)$
- $(\neg P \lor \neg Q) \land (\neg P \lor R)$
- $\neg P \lor (Q \land \neg R)$
! $\neg (Q \Rightarrow R)$ is $Q \land \neg R$. Distributing $\neg P \lor (Q \land \neg R)$ gives two clauses. The form before that is a DNF.

# 5.1 > 5.1.3.1
? $F$ has the clauses $\{A\}$, $\{\neg A,B\}$ and $\{\neg B\}$. How many clauses does $\operatorname{Res}^{1}(F)$ contain?
= 5
! The three old clauses stay. New are $\{B\}$ from $\{A\}$, $\{\neg A,B\}$ and $\{\neg A\}$ from $\{\neg A,B\}$, $\{\neg B\}$.

# 5.1 > 5.1.4
? $\operatorname{Res}^{1}(F)$ contains $\{B\}$ and $\{\neg B\}$. What does this mean?
+ $\operatorname{Res}^{2}(F)$ contains the empty clause, so $F$ is unsatisfiable
- $F$ is satisfiable with $B=1$
- $\operatorname{Res}^{2}(F)$ contains $\{B,\neg B\}$, so $F$ is a tautology
- Nothing, other clauses are needed
! The resolvent of $\{B\}$ and $\{\neg B\}$ is the empty clause.

# 5.2 (a) > 5.2.2.3
? You show with resolution that $(P \land Q) \Rightarrow P$ is valid. Which clauses do you start with?
+ $\{P\}$, $\{Q\}$, $\{\neg P\}$
- $\{\neg P,\neg Q,P\}$
- $\{P,Q\}$, $\{\neg P\}$
- $\{\neg P\}$, $\{\neg Q\}$, $\{P\}$
! The negation is $P \land Q \land \neg P$, so there are three unit clauses.

# 5.2 (a) > 5.2.2.2
? You show with resolution that $F=(P \land \neg Q) \lor Q \lor \neg P$ is a tautology. Which clauses do you start with?
+ $\{\neg P,Q\}$, $\{\neg Q\}$, $\{P\}$
- $\{P,\neg Q\}$, $\{Q\}$, $\{\neg P\}$
- $\{P\}$, $\{\neg Q\}$, $\{Q\}$, $\{\neg P\}$
- $\{P,Q\}$, $\{\neg P,\neg Q\}$
! You need the clauses of $\neg F$. De Morgan turns each term of the DNF into one clause with negated literals.

# 5.2 (b) > 5.2.1.3
? Does $P \Rightarrow R$ follow from $P \Rightarrow Q$ and $Q \Rightarrow R$? Which clauses do you refute?
+ $\{\neg P,Q\}$, $\{\neg Q,R\}$, $\{P\}$, $\{\neg R\}$
- $\{\neg P,Q\}$, $\{\neg Q,R\}$, $\{\neg P,R\}$
- $\{\neg P,Q\}$, $\{\neg Q,R\}$, $\{\neg P\}$, $\{R\}$
- $\{P,\neg Q\}$, $\{Q,\neg R\}$, $\{P\}$, $\{\neg R\}$
! The premises stay as they are. The negated conclusion is $P \land \neg R$.

# 5.2 (b) > 5.2.2.4
? You show with resolution that $P \Rightarrow S$ follows from $P \Rightarrow Q$, $Q \Rightarrow R$ and $R \Rightarrow S$. With how many clauses do you start?
= 5
! Three from the premises, and $\{P\}$ and $\{\neg S\}$ from the negated conclusion $\neg (P \Rightarrow S)$.

# 5.3 (a) > 5.3.1.1
? Each clause of a CNF contains at least one positive literal. What is certain?
+ It is satisfiable, because all atoms can be set to 1
- It is satisfiable, because all atoms can be set to 0
- It is unsatisfiable
- It is a tautology
! Every clause then has a true literal. The same works with negative literals and the value 0.

# 5.3 (b) > 5.3.3.1
? How many clauses without a complementary pair exist over 3 atoms, counting the empty clause?
= 27
! Each atom is positive, negative or missing, so there are $3 \cdot 3 \cdot 3 = 27$.

# 5.3 (b) > 3.2.2.1
? The clauses are $\{A\}$, $\{\neg A,B\}$, $\{\neg B,C\}$ and $\{\neg C,D,E\}$. How many atoms does unit propagation set to true?
= 3
! $A$ forces $B$, and $B$ forces $C$. Then $\{D,E\}$ is left, which is no unit clause.

# 5.3 (b) > 5.3.2
? All clauses have at most two literals. Why do resolvents also have at most two?
+ The resolved literals drop out, so at most one is left from each parent
- Resolvents are always shorter than both parents
- Clauses with three literals are deleted
- There are only two atoms
! For example $\{A,B\}$ and $\{\neg A,C\}$ give $\{B,C\}$. So there are only $O(n^{2})$ different clauses.

# 5.3 (b) > 5.3.3.1
? How many clauses with exactly two different literals can you form from 3 atoms and their negations?
= 15
! There are 6 literals, and $\binom{6}{2}=15$. The number grows with the square of the number of atoms.

# 5.4 (a) > 5.4.1.2
? Someone shortens the clause $\{P,\neg P,Q\}$ to $\{Q\}$. Which valuation shows that this is wrong?
+ $P=1$, $Q=0$
- $P=1$, $Q=1$
- $P=0$, $Q=1$
- None, the step is correct
! The old clause is always true, but $\{Q\}$ is false for $Q=0$. So the calculus could find a contradiction that is not there.

# 5.4 (b) > 5.1.2.3
? Which clause can one correct resolution step derive from $\{P,Q\}$ and $\{\neg P,\neg Q\}$?
+ $\{Q,\neg Q\}$
- The empty clause
- $\{P\}$
- $\{\neg Q\}$
! One step removes only one pair. Removing $P$ and $\neg P$ leaves $Q$ and $\neg Q$.

# 5.4 (b) > 5.4.2
? A wrong rule derives the empty clause from $\{P,Q\}$ and $\{\neg P,\neg Q\}$. Which valuation shows the mistake?
+ $P=1$, $Q=0$
- $P=1$, $Q=1$
- $P=0$, $Q=0$
- None, the clauses are unsatisfiable
! It satisfies both clauses, so they cannot be contradictory.

# 5.4 (c) > 5.4.1.2
? A rule derives $\{Q,R\}$ from $\{P,\neg P,Q\}$ and $\{P,\neg P,R\}$. Why is it wrong?
+ For $Q=R=0$ both old clauses are true, but the new one is false
- The two clauses have no literal in common
- The result must be $\{Q\}$
- It is correct
! Both old clauses are tautologies. From tautologies only tautologies follow.

# 5.4 (d) > 5.4.3.4
? Why can the clause $\{P,\neg P,Q\}$ be left out?
+ It is true for every valuation
- It is false for every valuation
- It contains three literals
- It can never be resolved
! So it changes nothing about which valuations satisfy the whole set.

# 6.1 (a) > 6.1.3.1
? How many open branches does the finished tableau for $(P \lor Q) \land (\neg P \lor R)$ have?
= 3
! There are four branches. Only the one with $P$ and $\neg P$ closes.

# 6.1 (a) > 6.1.3.1
? What does the finished tableau for $P \land (P \Rightarrow Q) \land \neg Q$ show?
+ All branches close, so it is unsatisfiable
- All branches close, so it is valid
- One branch stays open, so it is satisfiable
- Two branches stay open, so it has two models
! $P \Rightarrow Q$ splits into $\neg P$ and $Q$. The first contradicts $P$, the second $\neg Q$.

# 6.1 (a) > 6.1.4
? "Pressing neither $A$ nor $B$ leads to disaster." Which formula describes what must hold?
+ $A \lor B$
- $\neg A \land \neg B$
- $\neg A \lor \neg B$
- $A \land B$
! The disaster is $\neg A \land \neg B$. It must not happen, and its negation is $A \lor B$.

# 6.1 (b) > 6.1.4
? $(C \Rightarrow A) \land (B \Rightarrow D) \land (A \lor B)$ must hold, and exactly one button is pressed. Which one?
+ $A$
- $B$
- $C$
- $D$
! $B$ alone would need $D$, and $C$ alone would need $A$. $D$ alone violates $A \lor B$. With $A$ alone all three parts are true.

# 6.2 (a) > 6.2.1.3
? You test with a tableau whether $Q$ follows from $P \lor Q$ and $\neg P$. What do you start with?
+ $P \lor Q$, $\neg P$ and $\neg Q$
- $P \lor Q$, $\neg P$ and $Q$
- $\neg (P \lor Q)$, $P$ and $\neg Q$
- Only $\neg Q$
! Take the premises as they are and negate only the conclusion.

# 6.2 (a) > 6.2.1.3
? You prove with a tableau that $\neg P$ follows from $P \Rightarrow Q$ and $\neg Q$. What do you start with?
+ $P \Rightarrow Q$, $\neg Q$ and $P$
- $P \Rightarrow Q$, $\neg Q$ and $\neg P$
- $\neg (P \Rightarrow Q)$, $Q$ and $P$
- $P \Rightarrow Q$ and $Q$
! You add the negated conclusion, and $\neg \neg P$ is $P$. The tableau splits into $\neg P$ and $Q$, and both branches close.

# 6.2 (b) > 6.2.2.1
? The tableau for the negation of $(P \lor Q) \Rightarrow P$ has an open branch. Which valuation does it give?
+ $P=0$, $Q=1$
- $P=1$, $Q=0$
- $P=1$, $Q=1$
- $P=0$, $Q=0$
! The negation gives $P \lor Q$ and $\neg P$. The branch with $Q$ stays open.

# 6.2 (c) > 6.2.2.2
? The finished tableau for $F$ has no closed path. What is certain?
+ $F$ is satisfiable, but perhaps no tautology
- $F$ is a tautology
- $\neg F$ is satisfiable
- $F$ is unsatisfiable
! Example: the tableau for $P$ has one open path, but $P$ is no tautology. To test for a tautology you need the tableau for $\neg F$.

# 6.2 (d) > 6.2.1.2
? The tableau for $\neg F$ has only closed paths. What is $F$?
+ A tautology
- Unsatisfiable
- Satisfiable, but no tautology
- This cannot be decided
! Closed paths only mean that $\neg F$ is unsatisfiable. So $F$ is true for every valuation.

# 6.3 (a) > 6.3.1.2
? $R=\{(1,2),(2,3)\}$ on $\{1,2,3\}$. How many pairs must you add at least to make it reflexive and transitive?
@ pairs_chain
= 4
! You need $(1,1)$, $(2,2)$, $(3,3)$ and $(1,3)$.

# 6.3 (a) > 6.3.2.3
? Euclidean means that $xRy$ and $xRz$ imply $yRz$. Which pair is missing in $R=\{(1,2)\}$ on $\{1,2\}$?
@ pairs_single
+ $(2,2)$
- $(1,1)$
- $(2,1)$
- None
! Take $x=1$ and $y=z=2$. Then $2R2$ must hold.

# 6.3 (a) > 6.3.2.3
? Euclidean means that $xRy$ and $xRz$ imply $yRz$. $R$ is reflexive and Euclidean, and $xRy$. How do you get $yRx$?
+ Use $xRy$ and $xRx$
- Use $xRy$ and $yRy$
- Use $xRy$ twice
- Use $yRy$ and $xRx$
! With $z=x$ the rule gives $yRx$. Reflexivity provides $xRx$. So $R$ is symmetric.

# 6.3 (a) > 6.3.2.2
? Euclidean means that $xRy$ and $xRz$ imply $yRz$. $R$ is symmetric and Euclidean, with $xRy$ and $yRz$. How do you get $xRz$?
+ From $yRx$ and $yRz$
- From $xRy$ and $yRy$
- From $zRy$ and $xRx$
- From $xRy$ alone
! Symmetry turns $xRy$ into $yRx$. Both pairs then start with $y$, so the rule gives $xRz$, and $R$ is transitive.

# 6.3 (b) > 6.3.3.2
? "$R$ is symmetric and transitive. From $xRy$ follow $yRx$ and $xRx$. So $R$ is reflexive." Where is the mistake?
+ There may be an $x$ without any $y$ with $xRy$
- $yRx$ does not follow from $xRy$
- $xRx$ does not follow from $xRy$ and $yRx$
- Symmetric relations are never reflexive
! Then the proof cannot start for this $x$. The empty relation on $\{1\}$ is symmetric and transitive, but not reflexive.

# 6.4 1. > 6.4.1.2
? Is $R=\emptyset$ on $\{1,2,3\}$ an equivalence relation?
+ No, it is not reflexive
- No, it is not symmetric
- No, it is not transitive
- Yes, with three classes
! $(1,1)$ is missing. Symmetric and transitive hold, because there is no pair that could break them.

# 6.4 2. > 6.4.2.1
? All pairs of integers are in $R$. How many equivalence classes does $R$ have?
= 1
! $R$ is reflexive, symmetric and transitive, and every number is related to every other. The only class is $\mathbb{Z}$.

# 6.4 3. > 6.4.1.1
? $R$ contains $(a,b)$ exactly when $a \ge b$, on $\mathbb{Z}$. Is it an equivalence relation?
+ No, it is not symmetric
- No, it is not reflexive
- No, it is not transitive
- Yes, with one class for each number
! $2 \ge 1$ holds, but $1 \ge 2$ does not.

# 6.4 4. > 6.4.1.3
? $xRy$ means $|x-y| \le 1$ on $\mathbb{Z}$. Is it an equivalence relation?
+ No, it is not transitive
- No, it is not symmetric
- No, it is not reflexive
- Yes
! $1R2$ and $2R3$ hold, but $|1-3| = 2$.

# 6.4 5. > 6.4.3
? $xRy$ means that $x-y$ is divisible by 4, on $\mathbb{Z}$. How many equivalence classes are there?
= 4
! There is one class for each remainder: 0, 1, 2 and 3.

# 6.4 6. > 6.4.1.2
? $R$ contains $(a,b)$ exactly when the greatest common divisor of $a$ and $b$ is 3, on $\mathbb{Z}$. Is it an equivalence relation?
+ No, $(1,1)$ is not in $R$
- No, $(3,6)$ is in $R$, but $(6,3)$ is not
- Yes, with the multiples of 3 as a class
- Yes, because the greatest common divisor is symmetric
! $\gcd(1,1)=1$, so $R$ is not reflexive. Symmetry holds, but is not enough.

# 7.1 > 7.1.3
? The universe is $\{1,2,3\}$, $P$ holds for 1 and 2, and $f(1)=2$, $f(2)=3$, $f(3)=1$. For how many $x$ is $P(f(x))$ true?
= 2
! $P(f(1))$ is $P(2)$ and $P(f(3))$ is $P(1)$, both true. $P(f(2))$ is $P(3)$, which is false.

# 7.1 > 7.1.2.2
? How many subformulas does $\forall x \, P(x) \land \exists y \, R(b,y)$ have?
= 5
! They are $P(x)$, $\forall x \, P(x)$, $R(b,y)$, $\exists y \, R(b,y)$ and the whole formula. Terms are no formulas.

# 7.1 > 7.1.2.3
? Which terms occur in $\forall x \exists y \, R(x,f(y)) \lor P(a)$?
+ $x$, $y$, $f(y)$ and $a$
- $x$, $y$ and $a$
- $R(x,f(y))$ and $P(a)$
- $f(y)$ and $P(a)$
! Variables, constants and functions of terms are terms. $R(\ldots)$ and $P(\ldots)$ are formulas, because they are true or false.

# 7.1 > 7.1.2.4
? What is the matrix of $\exists x \forall y \, (P(y) \land R(g(x),y)) \land P(b)$?
+ $(P(y) \land R(g(x),y)) \land P(b)$
- $\exists x \forall y$
- $P(y) \land R(g(x),y)$
- $P(b)$
! For the matrix you delete all quantifiers together with their variables. The rest stays.

# 7.1 > 7.1.4
? Which structure with the universe $\{1,2\}$ and $a=1$ is a model of $\exists x \, \neg P(x) \land \forall y \, R(a,y)$?
+ $P=\{1\}$, $R=\{(1,1),(1,2)\}$
- $P=\{1,2\}$, $R=\{(1,1),(1,2)\}$
- $P=\{1\}$, $R=\{(1,1),(2,1)\}$
- $P=\emptyset$, $R=\{(1,2)\}$
! 2 is not in $P$, and 1 is related to both elements. The other structures break one of the two parts.

# 7.2 > 7.2.2.3
? The universe is $\{1,2,3\}$ and $R(x,y)$ means $x<y$. Which sentence is true?
+ $\exists x \forall y \, \neg R(x,y)$
- $\forall x \exists y \, R(x,y)$
- $\exists x \forall y \, R(x,y)$
- $\forall x \forall y \, (R(x,y) \lor R(y,x))$
! Take $x=3$: no element is larger. This also refutes $\forall x \exists y \, R(x,y)$.

# 7.2 > 7.2.1.3
? The universe is $\{0,1,2,3\}$. For how many $x$ is $\exists y \, (y+y=x)$ true?
= 2
! It holds for 0 with $y=0$ and for 2 with $y=1$. 1 and 3 are odd.

# 7.2 (a) > 7.2.4
? $F=\forall x \exists y \, P(x,y) \land \exists x \, \neg P(x,x)$. The universe is $\mathbb{N}$, and $P(m,n)$ means $m \ge n$. Is it a model?
+ No, because $P(x,x)$ always holds
- No, because 1 has no partner $y$
- Yes, with $y=x$ for both parts
- Yes, because $1 \ge 2$ is false
! The left part is true with $y=x$. But $m \ge m$ holds for every number, so $\exists x \, \neg P(x,x)$ is false.

# 7.2 (b) > 7.2.3
? $F=\forall x \exists y \, P(x,y) \land \exists x \, \neg P(x,x)$. The universe is $\{0,1,2,3,4\}$, and $P(m,n)$ means $m>n$. Is it a model?
+ No, 0 has no partner $y$
- No, 4 has no partner $y$
- No, because $P(x,x)$ always holds
- Yes, both parts are true
! No element is smaller than 0. In a finite universe with $>$ or $<$ there is always such a last element.

# 7.2 (c) > 7.2.4
? $F=\forall x \exists y \, P(x,y) \land \exists x \, \neg P(x,x)$. The universe is the set of all polynomials, and $P(f,g)$ means that $f$ is the derivative of $g$. Is it a model?
+ Yes, every polynomial has an integral, and $x$ is not its own derivative
- No, not every polynomial has an integral
- No, every polynomial is its own derivative
- No, the polynomial 0 has no partner
! The partner $g$ of $f$ is an integral of $f$. The derivative of $x$ is 1. For $f=0$ every constant is a partner.

# 7.2 (d) > 7.2.4
? $F=\forall x \exists y \, P(x,y) \land \exists x \, \neg P(x,x)$. The universe is the set of all subsets of $\mathbb{N}$, and $P(A,B)$ means that $A$ and $B$ are disjoint. Is it a model?
+ Yes, take $B=\emptyset$, and $\{1\}$ is not disjoint from itself
- No, $\mathbb{N}$ has no partner
- No, every set is disjoint from itself
- No, $\emptyset$ has no partner
! $\emptyset$ is disjoint from every set, even from $\mathbb{N}$. And $\{1\} \cap \{1\}=\{1\}$ is not empty.

# 7.3 (a) > 7.3.1.2
? The universe is $\{a,b\}$ and $R$ holds only for $(a,b)$ and $(b,a)$. What is true?
+ $\forall x \exists y \, R(x,y)$ is true, $\exists y \forall x \, R(x,y)$ is false
- $\forall x \exists y \, R(x,y)$ is false, $\exists y \forall x \, R(x,y)$ is true
- Both are true
- Both are false
! Every element has a partner, but it is a different one each time. No single $y$ works for both.

# 7.3 (a) > 7.2.2.3
? Which sentence is true over the natural numbers $0,1,2,\ldots$?
+ $\exists x \forall y \, (x \le y)$
- $\exists x \forall y \, (y \le x)$
- $\forall x \exists y \, (y < x)$
- $\exists x \forall y \, (x < y)$
! Take $x=0$. With $<$ it fails, because $0<0$ is false.

# 7.3 (b) > 7.3.3
? The universe is $\{1,2\}$. Which choice shows that $\exists x \, F \land \exists x \, G$ and $\exists x \, (F \land G)$ are not equivalent?
+ $F$ holds only for 1, $G$ only for 2
- $F$ and $G$ hold only for 1
- $F$ and $G$ hold for nothing
- $F$ holds for both, $G$ only for 2
! Then each of the two exists, but no element has both properties.

# 7.4 (a) > 7.4.2.2
? How many inequalities do you need to say that 5 objects are pairwise different?
= 10
! There is one for each pair, and 5 objects have $\frac{5 \cdot 4}{2} = 10$ pairs.

# 7.4 (a) > 7.4.3.2
? Which formula without $=$ is satisfiable only if the universe has at least two elements?
+ $\exists x \, P(x) \land \exists x \, \neg P(x)$
- $\exists x \exists y \, (P(x) \land P(y))$
- $\exists x \, P(x) \lor \exists x \, \neg P(x)$
- $\exists x \, (P(x) \land \neg P(x))$
! One element cannot have $P$ and not have it. In the formula with $x$ and $y$ both may be the same element.

# 7.4 (a) > 7.4.3.1
? How many elements must a model of $\exists x \exists y \exists z \, (R(x,y) \land R(y,z) \land R(x,z)) \land \forall x \, \neg R(x,x)$ have at least?
= 3
! No element is related to itself. So $x \ne y$, $y \ne z$ and $x \ne z$. This is how you force three elements without $=$.

# 7.4 (b) > 7.4.2.3
? What does $\forall x \forall y \forall z \, (x=y \lor x=z \lor y=z)$ say?
+ There are at most two objects
- There are at least two objects
- There are at least three objects
- There are exactly three objects
! Among any three objects two are equal, so three different ones do not exist.

# 7.4 (b) > 7.4.2.3
? You want a formula whose models have at most three elements: among any four elements two are equal. How many equations stand between the $\lor$?
= 6
! There are $\binom{4}{2}=6$ pairs of four variables.

# 8.1 > 8.1.1.2
? What is $\neg \forall x \exists y \, R(x,y)$ equivalent to?
+ $\exists x \forall y \, \neg R(x,y)$
- $\forall x \exists y \, \neg R(x,y)$
- $\exists x \exists y \, \neg R(x,y)$
- $\forall x \forall y \, \neg R(x,y)$
! The negation moves inwards and changes every quantifier on its way.

# 8.1 > 8.1.1.4
? What is $\forall x \, (P(x) \land Q(x))$ equivalent to?
+ $\forall x \, P(x) \land \forall x \, Q(x)$
- $\forall x \, P(x) \lor \forall x \, Q(x)$
- $\exists x \, P(x) \land \exists x \, Q(x)$
- $\forall x \, (P(x) \lor Q(x))$
! $\forall$ can be split over $\land$. Over $\lor$ this is not possible.

# 8.1 > 8.1.1.2
? What is $\neg \exists x \forall y \, (P(x) \lor \neg Q(y))$ equivalent to?
+ $\forall x \exists y \, (\neg P(x) \land Q(y))$
- $\forall x \exists y \, (\neg P(x) \lor Q(y))$
- $\exists x \forall y \, (\neg P(x) \land Q(y))$
- $\forall x \forall y \, (\neg P(x) \land Q(y))$
! Each quantifier flips when the negation passes it. De Morgan turns $\lor$ into $\land$.

# 8.1 > 8.1.1.5
? $z$ is not free in $F$. What is $F \lor \exists z \, G$ equivalent to?
+ $\exists z \, (F \lor G)$
- $\forall z \, (F \lor G)$
- $\exists z \, F \land \exists z \, G$
- $F \lor \forall z \, G$
! A quantifier may be moved over a part in which its variable is not free.

# 8.2 > 8.2.2.1
? What is the Skolem form of $\exists x \forall y \exists z \, R(x,y,z)$?
+ $\forall y \, R(c,y,f(y))$
- $\forall y \, R(c,y,d)$
- $\forall y \, R(f(y),y,c)$
- $\forall y \, R(f(y),y,g(y))$
! No $\forall$ stands before $x$, so it becomes a constant. $z$ depends on $y$.

# 8.2 > 8.2.2.3
? You Skolemize $\forall x \exists y \forall z \exists u \, S(x,y,z,u)$. How many arguments does the function for $u$ have?
= 2
! Before $u$ stand the universal variables $x$ and $z$. $y$ is not universal.

# 8.2 > 8.2.1.4
? In $P(y) \land \forall y \, Q(y)$ the $y$ in $P(y)$ is free. What do you do for the normal form?
+ Rename the bound $y$, and bind the free one with $\exists y$ at the front
- Bind the free $y$ with the $\forall y$ that is already there
- Delete $P(y)$
- Bind the free $y$ with $\forall y$ at the front
! $\forall y$ reaches only $Q(y)$. After renaming you get $\exists y \forall z \, (P(y) \land Q(z))$, and then $y$ becomes a new constant.

# 8.2 > 8.2.3.2
? What is a prenex form of $\forall x \, P(x) \Rightarrow \exists y \, Q(y)$?
+ $\exists x \exists y \, (\neg P(x) \lor Q(y))$
- $\forall x \exists y \, (\neg P(x) \lor Q(y))$
- $\exists x \exists y \, (P(x) \lor Q(y))$
- $\forall x \exists y \, (P(x) \land Q(y))$
! First replace $\Rightarrow$: $\neg \forall x \, P(x) \lor \exists y \, Q(y)$. The negation turns $\forall x$ into $\exists x$.

# 8.2 > 8.2.1.2
? You bring $\forall x \, R(x) \land \exists x \, P(x)$ into normal form. What is the first step?
+ Rename the second $x$: $\forall x \, R(x) \land \exists z \, P(z)$
- Join them: $\forall x \, (R(x) \land P(x))$
- Join them: $\exists x \, (R(x) \land P(x))$
- Delete the $\exists x$
! The two $x$ have nothing to do with each other. Each quantifier needs its own variable before you move it.

# 8.3 > 8.3.1
? Which structure is a model of $\exists x \, P(x) \land \exists x \, \neg P(x)$?
+ Universe $\{1,2\}$, $P$ holds only for 1
- Universe $\{1\}$, $P$ holds for 1
- Universe $\{1,2\}$, $P$ holds for both
- Universe $\{1,2\}$, $P$ holds for none
! You need one object with $P$ and one without it.

# 8.3 > 7.4.2.2
? How many elements must a model of $\exists x \exists y \exists z \, (x \ne y \land y \ne z)$ have at least?
= 2
! $x$ and $z$ may be the same object. So two elements are enough.

# 8.3 > 8.3.2.3
? A formula contains only $\land$, $\lor$, $\Rightarrow$, $\forall$, $\exists$, variables and predicates. Which structure certainly satisfies it?
+ All predicates hold for everything
- No predicate holds for anything
- The universe is infinite
- There is no such structure for all of them
! Then every atomic formula is true. $\land$, $\lor$, $\Rightarrow$ and the quantifiers turn true parts into true formulas.

# 8.3 > 8.3.2.2
? $\exists x \, P(x)$ contains no negation. Is it valid?
+ No, it is false if $P$ holds for nothing
- Yes, every formula without negation is valid
- Yes, because it is satisfiable
- No, it is unsatisfiable
! Satisfiable means true in at least one structure, valid means true in all of them.

# 8.3 > 8.3.4
? Every formula without negation is satisfied if all predicates hold for everything. What changes if function symbols are allowed too?
+ Nothing, functions only give names to more elements
- Such formulas can become unsatisfiable
- All such formulas become valid
- The universe must become infinite
! If a predicate holds for everything, it also holds for $f(x)$.

# 8.4 > 8.1.2
? What is a prenex form of $\exists x \, P(x) \land \exists x \, Q(x)$?
+ $\exists x \exists y \, (P(x) \land Q(y))$
- $\exists x \, (P(x) \land Q(x))$
- $\forall x \exists y \, (P(x) \land Q(y))$
- $\exists x \exists y \, (P(x) \lor Q(y))$
! The two objects may be different, so the second variable must be renamed first.

# 8.4 > 8.4.3.1
? What is a prenex form of $(\forall x \, P(x)) \Rightarrow Q(a)$?
+ $\exists x \, (P(x) \Rightarrow Q(a))$
- $\forall x \, (P(x) \Rightarrow Q(a))$
- $\exists x \, (P(x) \land Q(a))$
- $\forall x \, (P(x) \land Q(a))$
! It is $\neg \forall x \, P(x) \lor Q(a)$. The negation turns $\forall$ into $\exists$.

# 8.4 > 8.4.2.1
? $x$ is not free in $H_{1}$. What is $\exists x \, (H_{1} \lor H_{2})$ equivalent to?
+ $H_{1} \lor \exists x \, H_{2}$
- $\exists x \, H_{1} \land H_{2}$
- $H_{1} \lor \forall x \, H_{2}$
- $H_{1} \lor H_{2}$
! The quantifier is needed only for the part in which $x$ is free.

# 8.4 > 8.4.2.1
? Why may the quantifiers be swapped in $\forall y \exists x \, (P(y) \land Q(x))$?
+ Each part contains only one of the two variables
- Quantifiers can always be swapped
- There is a $\land$ in the formula
- $P$ and $Q$ are different predicates
! You can move both quantifiers inwards to $\forall y \, P(y) \land \exists x \, Q(x)$ and take them out again in the other order.

# 8.4 > 7.3.1.1
? In which formula may the quantifiers not be swapped?
+ $\forall y \exists x \, R(x,y)$
- $\forall y \exists x \, (P(y) \lor Q(x))$
- $\exists x \exists y \, R(x,y)$
- $\forall x \forall y \, R(x,y)$
! With $\forall y \exists x$ the $x$ may depend on $y$. In $R(x,y)$ both variables stand in one part, so they cannot be separated.

# 9.1 > 9.1.2.3
? Which substitution unifies $P(f(x),y)$ and $P(z,g(z))$?
+ $z \mapsto f(x)$, $y \mapsto g(f(x))$
- $z \mapsto x$, $y \mapsto g(x)$
- $x \mapsto z$, $y \mapsto g(z)$
- They cannot be unified
! The first places give $z \mapsto f(x)$. Then $g(z)$ becomes $g(f(x))$, and $y$ takes this value.

# 9.1 > 9.1.2.4
? Can $R(x,x)$ and $R(a,b)$ be unified, if $a$ and $b$ are different constants?
+ No, $x$ would have to be $a$ and $b$ at once
- Yes, with $x \mapsto a$
- Yes, with $x \mapsto b$
- Yes, with $x \mapsto a$, $b \mapsto a$
! A substitution replaces only variables, and a variable the same way everywhere.

# 9.1 > 8.1.1.2
? What do you get from $\neg \exists x \, \neg F$?
+ $\forall x \, F$
- $\exists x \, F$
- $\forall x \, \neg F$
- $\neg \forall x \, F$
! The negation turns $\exists x$ into $\forall x$, and the two negations in front of $F$ cancel.

# 9.1 > 9.1.1.1
? Which clause belongs to $P(f(x)) \Rightarrow Q(x)$?
+ $\{\neg P(f(x)),Q(x)\}$
- $\{P(f(x)),Q(x)\}$
- $\{P(f(x)),\neg Q(x)\}$
- $\{\neg P(f(x))\}$ and $\{Q(x)\}$
! $A \Rightarrow B$ is $\neg A \lor B$, and this is one clause with two literals.

# 9.1 > 9.1.3.1
? What is the resolvent of $\{\neg Q(x),R(f(x))\}$ and $\{Q(a)\}$?
+ $\{R(f(a))\}$
- $\{R(f(x))\}$
- $\{R(a)\}$
- $\{\neg Q(a),R(f(a))\}$
! The substitution $x \mapsto a$ must be used in the whole clause.

# 9.1 > 8.2.1.4
? In $\forall x \, (P(x) \land \neg Q(y))$ the $y$ is free. What does it become in the clauses?
+ A new constant
- A function of $x$
- A variable that is bound by $\forall$
- It is deleted
! The free $y$ is bound by $\exists y$ at the very front. No $\forall$ stands before it, so it becomes a constant.

# 9.2 > 7.3.3
? Which structure refutes $\forall x \, (P(x) \lor Q(x)) \Rightarrow (\forall x \, P(x) \lor \forall x \, Q(x))$?
+ Universe $\{1,2\}$, $P$ only for 1, $Q$ only for 2
- Universe $\{1\}$, $P$ for 1, $Q$ for none
- Universe $\{1,2\}$, $P$ and $Q$ for both
- Universe $\{1,2\}$, $P$ for none, $Q$ only for 1
! Every element has one of the properties, but neither property holds for all elements.

# 9.2 > 9.2.4
? You refute the negation of $\exists y \forall x \, R(x,y) \Rightarrow \forall x \exists y \, R(x,y)$. Which clauses do you get?
+ $\{R(x,c)\}$, $\{\neg R(d,y)\}$
- $\{R(c,y)\}$, $\{\neg R(x,d)\}$
- $\{R(x,f(x))\}$, $\{\neg R(d,y)\}$
- $\{R(x,c)\}$, $\{\neg R(y,f(y))\}$
! The left side gives $\forall x \, R(x,c)$. The negated right side is $\exists x \forall y \, \neg R(x,y)$, so $x$ becomes a constant $d$.

# 9.2 > 9.2.2.2
? $F=\exists x \, (P(x) \Rightarrow \forall y \, P(y))$. What is $\neg F$ equivalent to?
+ $\forall x \exists y \, (P(x) \land \neg P(y))$
- $\forall x \exists y \, (\neg P(x) \lor P(y))$
- $\exists x \forall y \, (P(x) \land \neg P(y))$
- $\forall x \forall y \, (P(x) \land \neg P(y))$
! $\neg (A \Rightarrow B)$ is $A \land \neg B$. The negation turns $\exists x$ into $\forall x$ and $\forall y$ into $\exists y$.

# 9.2 > 8.2.2.3
? $\neg F$ is $\forall x \exists y \, (P(x) \land \neg P(y))$. Which clauses do you get?
+ $\{P(x)\}$ and $\{\neg P(f(z))\}$
- $\{P(x),\neg P(f(x))\}$
- $\{P(x)\}$ and $\{\neg P(z)\}$, both for all values
- $\{P(a)\}$ and $\{\neg P(z)\}$
! $y$ stands behind $\forall x$, so it becomes $f(x)$. $x \mapsto f(z)$ gives the empty clause, so $F$ is valid.

# 9.3 > 9.3.2.2
? "No robot ($R$) helps itself ($H(x,x)$)." Which formula is it?
+ $\forall x \, (R(x) \Rightarrow \neg H(x,x))$
- $\forall x \, (R(x) \land \neg H(x,x))$
- $\exists x \, (R(x) \land \neg H(x,x))$
- $\forall x \, (\neg H(x,x) \Rightarrow R(x))$
! "No $A$ is $B$" means that every $A$ is not $B$. With $\land$ everything would be a robot.

# 9.3 > 9.3.2.3
? All cats sleep. Nothing that sleeps works. Tom is a cat. What follows?
+ Tom does not work
- Tom works
- Nothing works
- Everything that does not work is a cat
! Put Tom into both rules: he sleeps, so he does not work.

# 9.3 > 9.3.3
? $B(x)$: $x$ is a barber. $S(x,y)$: $x$ shaves $y$. Which clause belongs to $\forall x \forall y \, ((B(x) \land \neg S(y,y)) \Rightarrow S(x,y))$?
+ $\{\neg B(x),S(y,y),S(x,y)\}$
- $\{\neg B(x),\neg S(y,y),S(x,y)\}$
- $\{B(x),\neg S(y,y),S(x,y)\}$
- $\{\neg B(x)\}$, $\{S(y,y)\}$ and $\{S(x,y)\}$
! The left side is negated: $\neg B(x) \lor S(y,y)$. Then comes the right side.

# 9.3 > 9.3.3
? Which clause belongs to "There is a barber", $\exists x \, B(x)$?
+ $\{B(a)\}$ with a new constant $a$
- $\{B(x)\}$
- $\{\neg B(a)\}$
- $\{B(f(x))\}$
! $\{B(x)\}$ would say that everybody is a barber.

# 9.4 > 9.4.4.3
? There are the constants $a$ and $b$ and the unary function $f$. How many elements of the Herbrand universe contain $f$ at most twice?
= 6
! They are $a$, $f(a)$, $f(f(a))$, and the same three with $b$.

# 9.4 > 9.4.2.2
? You know $f(a)=b$ and $f(b)=a$. What is $f(f(a))$?
+ $a$
- $b$
- $f(a)$
- It cannot be decided
! Replace the inner $f(a)$ by $b$. Then $f(b)=a$.

# 9.4 > 9.4.3.2
? $T(x,y)$: $x$ trusts $y$. $e$ is Eva, $t$ is Tom. How do you write "Eva trusts nobody but Tom"?
+ $\forall y \, (T(e,y) \Rightarrow y=t)$
- $T(e,t)$
- $\forall y \, (y=t \Rightarrow T(e,y))$
- $\exists y \, (T(e,y) \land y=t)$
! If Eva trusts somebody, then it is Tom. $T(e,t)$ alone would allow that she also trusts others.

# 9.4 > 9.4.3.3
? You have $\forall x \, T(x,e)$ and $\forall y \, (T(e,y) \Rightarrow y=t)$. How do you get $e=t$?
+ Put $e$ for $x$ and for $y$
- Put $t$ for $x$ and for $y$
- Put $e$ for $x$ and $t$ for $y$
- It does not follow
! Everybody trusts Eva, so she trusts herself: $T(e,e)$. The other sentence then gives $e=t$.

# 9.4 > 9.4.4.1
? A formula contains the constants $a$ and $b$, but no function symbol. What is its Herbrand universe?
+ $\{a,b\}$
- $\{a,b,f(a),f(b),\ldots\}$
- $\emptyset$
- All variables of the formula
! It contains all terms without variables. Without functions these are only the constants.

# 10.1 > 10.1.4
? Is $\forall x \, P(x) \land \exists x \, \neg P(f(x))$ satisfiable?
+ No, because $f(x)$ is also an element
- Yes, with one element
- Yes, with two elements, if $P$ holds for one of them
- Yes, but only with infinitely many elements
! $P$ holds for all elements, so also for every value $f(x)$.

# 10.1 > 10.1.3.2
? How many elements must a model of $\forall x \, R(x,f(x)) \land \forall x \, \neg R(x,x)$ have at least?
= 2
! With one element $f(x)=x$, which is a contradiction. With two elements let $f$ swap them.

# 10.1 > 10.1.2.2
? What is a resolvent of $\{P(x),Q(x)\}$ and $\{\neg Q(y),Q(f(y))\}$?
+ $\{P(x),Q(f(x))\}$
- $\{P(x)\}$
- $\{P(f(x)),Q(x)\}$
- $\{P(x),\neg Q(f(x))\}$
! With $y \mapsto x$ the literals $Q(x)$ and $\neg Q(x)$ drop out.

# 10.1 > 10.1.2.3
? The resolution calculus produces longer and longer clauses, but never the empty clause. How do you show that the formula is satisfiable?
+ Give a structure in which it is true
- Stop after ten steps
- Show that all clauses contain a negation
- Show that its negation is satisfiable
! In first-order logic the calculus need not end for satisfiable formulas. One model settles it.

# 10.2 > 10.2.2.2
? "Whatever happens, the server can always recover ($E$) later." Which formula is it?
+ $\Box \diamond E$
- $\diamond \Box E$
- $\Box E$
- $\diamond E$
! At every reachable state there must be a further reachable state with $E$.

# 10.2 > 10.2.2.2
? "A state can be reached from which on the error ($E$) never occurs." Which formula is it?
+ $\diamond \Box \neg E$
- $\Box \diamond \neg E$
- $\Box \neg E$
- $\diamond \neg E$
! "Can be reached" is $\diamond$. "From which on never" is $\Box \neg E$ at that state.

# 10.2 > 10.2.3
? Is $\Box A \land \diamond \neg B \land \Box (A \Rightarrow B)$ satisfiable?
+ No, some later day would have $B$ and $\neg B$
- Yes, with $A$ and $B$ on every day
- Yes, if $A$ never holds
- No, because $\Box A$ is unsatisfiable
! On the day with $\neg B$, $A$ holds because of $\Box A$, and then $B$ holds because of the implication. An unsatisfiable formula is not valid either.

# 10.2 (a) > 10.2.2.1
? $L$: the bus is late. The worlds are the days, and each day sees all later ones. How do you write "The bus will be late on all later days"?
+ $\Box L$
- $\diamond L$
- $L$
- $\diamond \Box L$
! $\Box$ means "at all worlds that you can reach". $\diamond L$ would mean "on some later day".

# 10.2 (b) > 10.2.2.3
? $L$: the bus is late. How do you write "The bus will not be late on all later days", so at least once it is on time?
+ $\neg \Box L$
- $\Box \neg L$
- $\neg \diamond L$
- $\Box L$
! $\neg \Box L$ is the same as $\diamond \neg L$. $\Box \neg L$ would mean that it is never late.

# 10.2 (c) > 10.2.2.4
? How do you write "Whenever $A$ does not hold, $B$ does not hold either" for all later days?
+ $\Box (\neg A \Rightarrow \neg B)$
- $\neg \Box (A \Rightarrow B)$
- $\Box \neg A \Rightarrow \Box \neg B$
- $\Box (A \Rightarrow B)$
! "Whenever" speaks about every single later day, so the whole implication stands behind $\Box$.

# 10.2 (d) > 10.2.2.4
? How do you write "Whenever $A$ holds, $B$ holds too" for all later days?
+ $\Box (A \Rightarrow B)$
- $\Box A \Rightarrow \Box B$
- $\diamond (A \Rightarrow B)$
- $\Box (A \land B)$
! $\Box A \Rightarrow \Box B$ says less: it is already true if $A$ fails on one later day.

# 10.3 > 10.3.1.2
? The edges are $1 \to 2$, $1 \to 3$, $2 \to 3$ and $3 \to 3$. $P$ holds only at 3. At how many worlds is $\Box P$ true?
@ worlds_loop
= 2
! 2 and 3 only see 3. World 1 also sees 2, where $P$ is false.

# 10.3 > 10.3.2.1
? The edges are $1 \to 2$ and $2 \to 3$. $P$ holds only at 3. Where is $\diamond \diamond P$ true?
@ worlds_line
+ Only at 1
- Only at 2
- At 1 and 2
- At 3
! $\diamond P$ is true only at 2, and only 1 has an edge to 2.

# 10.3 (a) > 10.3.2.2
? The worlds are 0 to 4, and each world sees all larger ones. $A$ holds at the even numbers. Where is $\diamond \Box A$ true?
@ worlds_even
+ At 0, 1, 2 and 3
- At all worlds
- Only at 4
- Nowhere
! World 4 sees nothing, so $\Box A$ is true there. All others see world 4. At 4 itself every $\diamond$ is false.

# 10.3 (b) > 10.3.1.3
? The worlds are 0 to 4, and each world sees all larger ones. $A$ holds at the even numbers. Where is $\Box \diamond A$ true?
@ worlds_even
+ Only at 4
- At 0, 1, 2 and 3
- At all worlds
- Nowhere
! $\diamond A$ is false at 4, because 4 sees nothing. The worlds 0 to 3 see 4, so $\Box \diamond A$ is false there. At 4 every $\Box$ is true.

# 10.3 (c) > 10.3.2.2
? The worlds are 0 to 4, and each world sees all larger ones. $B$ holds at the numbers below 3. What are the values of $\diamond \Box B$ at 0 and at 4?
@ worlds_small
+ True at 0, false at 4
- False at 0, true at 4
- True at both
- False at both
! World 0 sees world 4, where $\Box B$ is true because 4 sees nothing. World 4 has no successor for the $\diamond$.

# 10.3 (d) > 10.3.3
? The worlds are 0 to 4, and each world sees all larger ones. $A$ holds at the even numbers, $B$ at the numbers below 3. What are the values of $\Box (B \Rightarrow A)$ at 0 and at 2?
@ worlds_both
+ False at 0, true at 2
- True at 0, false at 2
- True at both
- False at both
! World 0 sees 1, where $B$ holds but not $A$. World 2 sees only 3 and 4, where $B$ is false.

# 10.4 > 10.4.3
? On which frames is $P \Rightarrow \Box \diamond P$ valid?
+ On all symmetric frames
- On all transitive frames
- On all reflexive frames
- On all frames
! From every successor there must be a way back to the world with $P$.

# 10.4 (a) > 10.4.2.3
? Which frame refutes $\Box P \Rightarrow \diamond P$?
+ One world without an edge
- One world with an edge to itself
- Two worlds, each with an edge to the other
- None, it is valid on all frames
! Without successors $\Box P$ is true and $\diamond P$ is false. As soon as there is a successor, the implication holds.

# 10.4 (b) > 10.4.2.2
? Which structure refutes $\diamond P \Rightarrow P$ at $w$?
+ $w \to u$, and $P$ holds only at $u$
- $w \to u$, and $P$ holds only at $w$
- One world without an edge, and $P$ does not hold
- $w \to w$, and $P$ holds at $w$
! $\diamond P$ is true at $w$ because of $u$, but $P$ is false at $w$.

# 10.4 (c) > 10.4.2.4
? Which structure refutes $\Box P \Rightarrow \Box \Box P$ at $w$?
+ $w \to u \to v$, and $P$ holds only at $u$
- $w \to u \to v$, and $P$ holds only at $v$
- $w \to u$, and $P$ holds at $u$
- One world without an edge
! $w$ sees only $u$, so $\Box P$ is true. But $u$ sees $v$ without $P$, so $\Box P$ is false at $u$ and $\Box \Box P$ is false at $w$.

# 10.4 (d) > 10.4.2.4
? Which structure refutes $\diamond P \Rightarrow \diamond \diamond P$ at $w$?
+ $w \to u$ with no other edge, and $P$ holds at $u$
- $w \to u \to v$, and $P$ holds at $u$ and $v$
- $w \to w$, and $P$ holds at $w$
- One world without an edge
! $\diamond P$ is true at $w$. For $\diamond \diamond P$ you need two steps, but $u$ has no successor. Without any edge $\diamond P$ would already be false.

# 11.1 > 11.1.2.1
? What is the modal rank of $\diamond P \land \diamond Q \land \diamond R \land \Box \neg P$?
= 1
! The four operators stand next to each other, not inside each other.

# 11.1 (a) > 11.1.1.2
? What is the modal rank of $\Box (P \Rightarrow \diamond (Q \land \Box R))$?
= 3
! $\Box R$ has rank 1, $\diamond (Q \land \Box R)$ has rank 2, and the outer $\Box$ makes it 3.

# 11.1 (a) > 11.1.3
? What is the modal rank of $\diamond (A \land \diamond \Box \diamond B)$?
= 4
! $\diamond \Box \diamond B$ has rank 3, and the outer $\diamond$ adds 1.

# 11.1 (b) > 11.1.2.1
? What is the modal rank of $\Box \diamond A \Rightarrow \diamond (\Box \Box B \land \neg A)$?
= 3
! The left side has rank 2. On the right $\Box \Box B$ has rank 2, and with the outer $\diamond$ it is 3. The larger number counts.

# 11.1 (c) > 11.1.2.3
? What is the modal rank of $\diamond \neg \Box (A \lor \neg \Box \diamond (A \land \diamond \Box B))$?
= 6
! From the inside: $\diamond \Box B$ is 2, then $\diamond$ 3, $\Box$ 4, $\Box$ 5 and $\diamond$ 6. $\neg$, $\land$ and $\lor$ change nothing.

# 11.1 (d) > 11.1.3
? What is the modal rank of $\Box \Box (\neg B \land \diamond (\diamond A \lor \neg \Box B)) \land \Box \diamond A$?
= 4
! $\diamond A$ and $\Box B$ have rank 1, so $\diamond (\ldots)$ has rank 2. With $\Box \Box$ it is 4. The part $\Box \diamond A$ has only rank 2.

# 11.2 (a) > 11.2.2.2
? The tableau starts with $\diamond P \land \diamond Q \land \Box R$ at $w$. How many new worlds does it create?
= 2
! Each $\diamond$ creates its own world. $\Box R$ only puts $R$ into both.

# 11.2 (a) > 11.2.2.3
? The tableau has the worlds $w \to u \to v$ and no other edges. At $w$ stands $\Box R$. Where do you add $R$?
@ worlds_box
+ Only at $u$
- At $u$ and $v$
- At $w$, $u$ and $v$
- Only at $v$
! $\Box$ reaches only worlds with an edge from $w$. There is no edge $w \to v$, unless the frame is transitive.

# 11.2 (b) > 11.2.4
? The tableau starts with $\diamond P \land \Box (\neg P \lor Q)$ at $w$. What holds at the new world on the open branch?
+ $P$ and $Q$
- $P$ and $\neg P$
- $\neg P$ and $Q$
- $P$ and $\neg Q$
! The $\diamond$ gives $P$, the $\Box$ gives $\neg P \lor Q$. The branch with $\neg P$ closes.

# 11.2 (b) > 11.2.3.1
? The tableau starts with $\diamond (P \land Q) \land \Box (\neg P \lor \neg Q)$ at $w$. What is the result?
+ Both branches close at the new world, so it is unsatisfiable
- One branch stays open with $P$ and $\neg Q$
- One branch stays open with $\neg P$ and $\neg Q$
- It is satisfiable without a new world
! The new world gets $P$, $Q$ and $\neg P \lor \neg Q$. The split gives $\neg P$ or $\neg Q$, and both contradict.

# 11.3 (a) > 11.3.1.3
? You show that $\Box P \Rightarrow \Box (P \lor Q)$ is valid. What stands at the new world when the branch closes?
+ $P$, $\neg P$ and $\neg Q$
- $P$ and $Q$
- $\neg P$ and $\neg Q$, without $P$
- $P$ and $\neg Q$, without $\neg P$
! The negation gives $\diamond \neg (P \lor Q)$, so $\neg P$ and $\neg Q$. The $\Box P$ adds $P$.

# 11.3 (a) > 11.3.1.2
? You show that $\Box (F \Rightarrow G) \Rightarrow (\diamond F \Rightarrow \diamond G)$ is a tautology. What stands at $w$ after the negation?
+ $\Box (F \Rightarrow G)$, $\diamond F$ and $\Box \neg G$
- $\Box (F \Rightarrow G)$, $\diamond F$ and $\diamond \neg G$
- $\diamond (F \land \neg G)$, $\diamond F$ and $\Box \neg G$
- $\Box (F \Rightarrow G)$, $\Box \neg F$ and $\diamond G$
! $\neg (X \Rightarrow (Y \Rightarrow Z))$ gives $X$, $Y$ and $\neg Z$. And $\neg \diamond G$ is $\Box \neg G$.

# 11.3 (b) > 10.4.1.2
? Which model refutes $(\diamond P \land \diamond Q) \Rightarrow \diamond (P \land Q)$?
+ Two successors, one only with $P$, one only with $Q$
- One successor with $P$ and $Q$
- Two successors, both with $P$ and $Q$
- A world without successors
! Both $\diamond$ on the left are true, but no successor has $P$ and $Q$ together.

# 11.3 (b) > 11.3.2.1
? How do you write $X \Leftrightarrow Y$ with only $\neg$, $\land$ and $\lor$?
+ $(\neg X \lor Y) \land (\neg Y \lor X)$
- $(X \lor Y) \land (\neg X \lor \neg Y)$
- $(X \land Y) \lor \neg X$
- $(\neg X \lor Y) \lor (\neg Y \lor X)$
! These are the two implications. $(X \lor Y) \land (\neg X \lor \neg Y)$ says the opposite, that exactly one is true.

# 11.3 (b) > 11.2.2.4
? In the tableau stands $\neg (\diamond F \lor \diamond G)$ at $w$. What do you get?
+ $\Box \neg F$ and $\Box \neg G$ on the same branch
- $\Box \neg F$ and $\Box \neg G$ on two branches
- $\diamond \neg F$ and $\diamond \neg G$ on the same branch
- $\neg \Box F$ and $\neg \Box G$ on two branches
! De Morgan gives $\neg \diamond F \land \neg \diamond G$, and $\land$ does not split. $\neg \diamond$ is $\Box \neg$.

# 11.4 (a) > 11.4.3.3
? The only edges are $w \to u$ and $u \to v$. Where must $P$ hold, so that $\Box P \Rightarrow \Box \Box P$ is false at $w$?
@ worlds_transitive
+ At $u$, but not at $v$
- At $v$, but not at $u$
- At $u$ and $v$
- Only at $w$
! $\Box P$ at $w$ needs $P$ at $u$. $\Box \Box P$ fails because $v$ has no $P$.

# 11.4 (a) > 11.4.3.2
? $\Box P \Rightarrow \Box (\Box P \lor Q)$ is to be false at $w$. What must hold at some successor $u$ of $w$?
+ $P$, but neither $\Box P$ nor $Q$
- $\Box P$, but not $Q$
- $Q$, but not $P$
- Neither $P$ nor $Q$
! $\Box P$ at $w$ gives $P$ at $u$. The right side fails at $u$ only if $\Box P$ and $Q$ are both false there, so $u$ needs a successor without $P$.

# 11.4 (b) > 11.4.1
? The edges are $1 \to 2$, $2 \to 3$ and $3 \to 4$. How many edges are missing for a transitive frame?
@ worlds_four
= 3
! The edges $1 \to 3$, $2 \to 4$ and $1 \to 4$ are missing.

# 11.4 (b) > 11.4.2.2
? The frame is transitive, $\Box P$ holds at $w$, and $w \to u$. Why does $\Box P$ hold at $u$?
+ Every world that $u$ sees is also seen by $w$
- $u$ sees no other world
- $u$ also sees $w$
- $P$ holds at every world of the frame
! From $w \to u$ and $u \to v$ follows $w \to v$, so $P$ holds at $v$.
''';
