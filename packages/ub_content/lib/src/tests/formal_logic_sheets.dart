// The exercises of the sheets, part by part, in their order. The sheets are only linked, so every task is in our own words.
const formalLogicSheetQuestions = r'''
# 1.1 > 1.1.1.4
? Which list contains all partial formulas of $F_{1}=(A \land B) \lor \neg A$?
+ $A$, $B$, $A \land B$, $\neg A$, $F_{1}$
- $A$, $B$, $A \land B$, $\neg A$
- $A$, $B$, $B \lor \neg A$, $\neg A$, $F_{1}$
- $A \land B$, $\neg A$, $F_{1}$
! Every node of the syntax tree gives a partial formula, also the atoms and $F_{1}$ itself. $B \lor \neg A$ is no node of the tree.

# 1.1 > 1.1.3
? What is $F_{1}=(A \land B) \lor \neg A$?
+ Satisfiable, but no tautology
- A tautology
- Unsatisfiable
- A tautology, but not satisfiable
! $A=0$ makes $F_{1}$ true. $A=1$, $B=0$ makes it false.

# 1.1 > 1.1.2.1
? $F_{2}=A \Rightarrow (A \Rightarrow B)$ is false for only one valuation. Which one?
+ $A=1$, $B=0$
- $A=0$, $B=0$
- $A=0$, $B=1$
- $A=1$, $B=1$
! The three valuations left satisfy $F_{2}$. So $F_{2}$ is satisfiable, but no tautology.

# 1.1 > 1.1.3
? What is $F_{3}=((A \Rightarrow B) \land A) \Rightarrow B$?
+ A tautology
- Satisfiable, but no tautology
- Unsatisfiable
- False for $A=1$, $B=0$
! If the left side is true, $A$ and $A \Rightarrow B$ are true. Then $B$ is true too. Every valuation satisfies $F_{3}$.

# 1.1 > 1.1.4
? $F_{1}=(A \land B) \lor \neg A$, $F_{2}=A \Rightarrow (A \Rightarrow B)$ and $F_{3}=((A \Rightarrow B) \land A) \Rightarrow B$. Which ones are equivalent?
+ Only $F_{1}$ and $F_{2}$
- Only $F_{1}$ and $F_{3}$
- Only $F_{2}$ and $F_{3}$
- All three
! In the rows $AB=00,01,10,11$ both $F_{1}$ and $F_{2}$ have the column $1,1,0,1$. $F_{3}$ has only ones.

# 1.2 (a) > 1.2.3.3
? Elves always tell the truth, vampires always lie. $A$ says: "At least one of us two is a vampire." What are $A$ and $B$?
+ $A$ is an elf, $B$ is a vampire
- $A$ is a vampire, $B$ is an elf
- Both are vampires
- Both are elves
! If $A$ were a vampire, the sentence would be true, and a vampire cannot say it. So $A$ is an elf, the sentence is true, and the vampire is $B$.

# 1.2 (b) > 1.2.3.2
? Elves always tell the truth, vampires always lie. $A$ says: "I am a vampire, and $B$ is not." What are $A$ and $B$?
+ Both are vampires
- $A$ is a vampire, $B$ is an elf
- $A$ is an elf, $B$ is a vampire
- Both are elves
! No elf says "I am a vampire". So $A$ lies. The sentence must be false, so $B$ is a vampire too.

# 1.2 (c) > 1.2.3.3
? Elves always tell the truth, vampires always lie. $A$: "All three of us are vampires." $B$: "Exactly one of us is an elf." What are $A$, $B$, $C$?
+ Only $B$ is an elf
- Only $C$ is an elf
- $B$ and $C$ are elves
- All three are vampires
! $A$ cannot be an elf, so $A$ lies and there is at least one elf. If $B$ lied, only $C$ would be an elf, and then the sentence of $B$ would be true. So $B$ is the only elf.

# 1.2 (d) > 1.2.3.3
? Elves always tell the truth, vampires always lie. $A$: "$B$ is a vampire." $B$: "$A$ and $C$ are of the same type." What is $C$?
+ $C$ is a vampire
- $C$ is an elf
- $C$ is of the same type as $A$
- That cannot be decided
! If $A$ is an elf, $B$ lies, so $C$ is a vampire. If $A$ is a vampire, $B$ tells the truth, so $C$ is a vampire like $A$.

# 1.2 (e) > 1.2.3.4
? Elves always tell the truth, vampires always lie. $A$ says: "$B$ and $C$ are of the same type." You ask $C$: "Are $A$ and $B$ of the same type?" What does $C$ answer?
+ "Yes"
- "No"
- "Yes" only if $C$ is an elf
- "Yes" only if $A$ is an elf
! If $A$ is an elf, $B$ and $C$ are equal: two elves give a true "yes", two vampires a false one. If $A$ is a vampire, $B$ and $C$ are different, and $C$ says "yes" again.

# 1.3 (a) > 1.3.1.3
? $A \oplus B$ is true exactly if $A$ and $B$ have different values. Which formula is a tautology?
+ $A \oplus \neg A$
- $A \oplus A$
- $A \oplus B$
- $\neg A \oplus \neg A$
! $A$ and $\neg A$ always have different values.

# 1.3 (a) > 1.3.1.3
? $A \oplus B$ is true exactly if $A$ and $B$ have different values. Which formula is unsatisfiable?
+ $A \oplus A$
- $A \oplus \neg A$
- $A \oplus B$
- $A \oplus (A \lor B)$
! $A$ never differs from itself. $A \oplus (A \lor B)$ is true for $A=0$, $B=1$.

# 1.3 (b) > 1.3.3.3
? No atom occurs twice. $G$ has $n$ symbols and $n$ partial formulas. How many partial formulas does $\neg G$ have?
+ $n+1$: those of $G$ and $\neg G$ itself
- $n$: the same as $G$
- $2n$: each one with and without $\neg$
- $n+2$: those of $G$, $\neg$ and $\neg G$
! $\neg G$ also has one symbol more, so both numbers stay equal. This is the induction step for $\neg$.

# 1.3 (b) > 1.3.4
? No atom occurs twice in $F=G \land H$. $G$ has $m$ and $H$ has $k$ partial formulas. Why does $F$ have exactly $m+k+1$?
+ $G$ and $H$ have no partial formula in common, and $F$ itself is added
- $G$ and $H$ have the same partial formulas
- The sign $\land$ is a partial formula
- $G$ and $H$ must have the same length
! A common partial formula would contain a common atom. The number of symbols is $m+k+1$ too, because $\land$ is added.

# 1.4 (a) > 1.4.1.2
? You want to use only $\neg$ and $\land$. What is $A \lor B$ equivalent to?
+ $\neg (\neg A \land \neg B)$
- $\neg A \land \neg B$
- $\neg (A \land B)$
- $\neg (\neg A \land B)$
! $A \lor B$ is false only if both are false. This is De Morgan's rule.

# 1.4 (a) > 1.4.2.1
? You want to use only $\neg$ and $\land$. What is $A \Rightarrow B$ equivalent to?
+ $\neg (A \land \neg B)$
- $\neg A \land B$
- $\neg (\neg A \land B)$
- $\neg (A \land B)$
! The implication is false only for $A=1$, $B=0$. So every formula can be rewritten with $\neg$ and $\land$, step by step from the inside.

# 1.4 (b) > 1.4.3.2
? Which formula has no equivalent formula with only $\land$ and $\lor$?
+ $\neg A$
- $\neg \neg A$
- $A \land (A \lor B)$
- $\neg (\neg A \lor \neg B)$
! $\neg \neg A \equiv A$ and $\neg (\neg A \lor \neg B) \equiv A \land B$, so these two need no $\neg$.

# 1.4 (b) > 1.4.3.1
? Which reason shows that $\neg A$ cannot be written with only $\land$ and $\lor$?
+ If all atoms are 1, every formula with only $\land$ and $\lor$ is 1, but $\neg A$ is 0
- If all atoms are 0, every formula with only $\land$ and $\lor$ is 1
- $\neg A$ has only one atom, but $\land$ needs two
- $\neg A$ is unsatisfiable
! The value 1 is kept by $1 \land 1$ and $1 \lor 1$. So it stays 1 in the whole formula.

# 1.4 (c) > 1.4.2.3
? $A \downarrow B$ stands for $\neg (A \lor B)$. Which formula is equivalent to $\neg A$?
+ $A \downarrow A$
- $(A \downarrow A) \downarrow A$
- $(A \downarrow A) \downarrow (A \downarrow A)$
- $A \downarrow \neg A$
! $A \downarrow A = \neg (A \lor A) \equiv \neg A$. Doing it twice gives $A$ again.

# 1.4 (c) > 1.4.2.3
? $A \downarrow B$ stands for $\neg (A \lor B)$. Which formula is equivalent to $A \lor B$?
+ $(A \downarrow B) \downarrow (A \downarrow B)$
- $(A \downarrow A) \downarrow (B \downarrow B)$
- $A \downarrow B$
- $(A \downarrow B) \downarrow A$
! $A \downarrow B$ is the negation of $A \lor B$. Combining it with itself negates it again.

# 1.4 (c) > 1.4.2.3
? $A \downarrow B$ stands for $\neg (A \lor B)$. Which formula is equivalent to $A \land B$?
+ $(A \downarrow A) \downarrow (B \downarrow B)$
- $(A \downarrow B) \downarrow (A \downarrow B)$
- $(A \downarrow B) \downarrow (B \downarrow A)$
- $A \downarrow (B \downarrow B)$
! It is $\neg (\neg A \lor \neg B)$. With $\neg$, $\land$ and $\lor$ every formula can be written with $\downarrow$ alone.

# 2.1 (a) > 2.1.2
? The rows are $FG=00,01,10,11$. Which column do $\neg (F \land G)$ and $\neg F \lor \neg G$ both have?
+ $1,1,1,0$
- $1,0,0,0$
- $0,0,0,1$
- $0,1,1,1$
! Both are false only if $F$ and $G$ are true. Equal columns prove the equivalence.

# 2.1 (a) > 2.1.1.2
? The rows are $FG=00,01,10,11$. Which column do $\neg (F \lor G)$ and $\neg F \land \neg G$ both have?
+ $1,0,0,0$
- $1,1,1,0$
- $0,1,1,1$
- $0,1,1,0$
! Both are true only if $F$ and $G$ are false.

# 2.1 (b) > 1.4.1.2
? You want to show $F \Leftrightarrow G \equiv (F \Rightarrow G) \land (G \Rightarrow F)$. What does the right side become without $\Rightarrow$?
+ $(\neg F \lor G) \land (\neg G \lor F)$
- $(\neg F \lor G) \lor (\neg G \lor F)$
- $(F \lor \neg G) \land (G \lor F)$
- $(\neg F \land G) \lor (\neg G \land F)$
! $F \Rightarrow G$ is defined as $\neg F \lor G$. The $\land$ in the middle stays.

# 2.1 (b) > 2.1.1.1
? You multiply out $(\neg F \lor G) \land (\neg G \lor F)$ with the distributive law. What do you get?
+ $(\neg F \land \neg G) \lor (\neg F \land F) \lor (G \land \neg G) \lor (G \land F)$
- $(\neg F \land \neg G) \lor (G \land F)$ in one step
- $(\neg F \lor \neg G) \land (\neg F \lor F) \land (G \lor \neg G) \land (G \lor F)$
- $(\neg F \land G) \lor (\neg G \land F)$
! Each part of the left bracket is joined with each part of the right one by $\land$. The two short parts drop out only in the next step.

# 2.1 (b) > 2.1.1.3
? Why may $\neg F \land F$ and $G \land \neg G$ be left out of $(\neg F \land \neg G) \lor (\neg F \land F) \lor (G \land \neg G) \lor (G \land F)$?
+ They are unsatisfiable, and $H \lor 0 \equiv H$
- They are tautologies, and $H \lor 1 \equiv H$
- They are equivalent to each other
- Because of De Morgan's rule
! What is left is $(F \land G) \lor (\neg F \land \neg G)$. That is the definition of $F \Leftrightarrow G$.

# 2.1 (c) > 1.4.1.2
? What is $\neg ((F \land G) \Rightarrow H)$ equivalent to?
+ $F \land G \land \neg H$
- $\neg F \lor \neg G \lor H$
- $(F \land G) \Rightarrow \neg H$
- $\neg F \land \neg G \land H$
! It is $\neg (\neg (F \land G) \lor H)$. De Morgan and the double negation give $F \land G \land \neg H$.

# 2.1 (c) > 2.1.3
? $(F \Leftrightarrow G) \land \neg (G \Rightarrow H)$ becomes $((F \land G) \lor (\neg F \land \neg G)) \land G \land \neg H$. What happens to $\neg F \land \neg G$?
+ With $G$ it is always false, so it drops out
- With $G$ it is always true, so it drops out
- It absorbs $F \land G$
- It becomes $F \lor G$
! It contains $\neg G \land G$. What is left is $F \land G \land \neg H$, and that is $\neg ((F \land G) \Rightarrow H)$.

# 2.2 (a) > 2.2.1.2
? Is $\Rightarrow$ commutative?
+ No, $A=1$, $B=0$ shows it
- No, $A=1$, $B=1$ shows it
- No, $A=0$, $B=0$ shows it
- Yes, both orders always have the same value
! For $A=1$, $B=0$ is $A \Rightarrow B$ false, but $B \Rightarrow A$ true.

# 2.2 (b) > 2.2.1.2
? Is $\Leftrightarrow$ commutative (abelian)?
+ Yes, it is true exactly if both sides have the same value, in every order
- Yes, because it contains only $\land$
- No, $A=1$, $B=0$ shows it
- No, because $\Rightarrow$ is not commutative
! $A \Leftrightarrow B = (A \land B) \lor (\neg A \land \neg B)$. In this form $A$ and $B$ can be swapped, because $\land$ is commutative.

# 2.2 (c) > 2.2.2
? Is $\Rightarrow$ associative?
+ No, $A=0$, $B=0$, $C=0$ shows it
- No, $A=1$, $B=0$, $C=0$ shows it
- No, $A=1$, $B=1$, $C=0$ shows it
- Yes, both bracketings always have the same value
! For $A=B=C=0$ is $(A \Rightarrow B) \Rightarrow C$ false, but $A \Rightarrow (B \Rightarrow C)$ true. For the two valuations with $A=1$ both sides are equal.

# 2.2 (d) > 2.2.3
? Is $\Leftrightarrow$ associative?
+ Yes, both bracketings are true exactly for an odd number of ones
- Yes, both bracketings are true exactly if all three values are equal
- No, $A=0$, $B=0$, $C=0$ shows it
- No, $A=1$, $B=0$, $C=0$ shows it
! For $A=B=C=0$ both bracketings are false, and for $A=1$, $B=C=0$ both are true.

# 2.3 (a) > 2.3.3
? $F$ and $F \Rightarrow G$ are tautologies. Is $G$ always a tautology?
+ Yes, in every row $F$ is 1 and $F \Rightarrow G$ is 1, so $G$ is 1
- No, $F=A \lor \neg A$ and $G=A$ show it
- No, $G$ is only satisfiable
- Only if $F$ and $G$ have the same atoms
! If $G$ were 0 in one row, $1 \Rightarrow 0$ would be false there. With $G=A$ the formula $F \Rightarrow G$ is no tautology.

# 2.3 (b) > 2.3.2.2
? $F$ is satisfiable and $F \Rightarrow G$ is satisfiable. Which example shows that $G$ can be unsatisfiable?
+ $F=A$, $G=A \land \neg A$
- $F=A$, $G=B$
- $F=A \lor \neg A$, $G=A \land \neg A$
- $F=A \land \neg A$, $G=A \land \neg A$
! $A \Rightarrow (A \land \neg A)$ is true for $A=0$. If $F$ is a tautology, $F \Rightarrow G$ is unsatisfiable. $A \land \neg A$ is not allowed as $F$.

# 2.3 (c) > 2.3.3
? $F$ is satisfiable and $F \Rightarrow G$ is a tautology. Is $G$ always satisfiable?
+ Yes, a valuation that satisfies $F$ also satisfies $G$
- Yes, every valuation satisfies $G$
- No, $F=A$ and $G=A \land \neg A$ show it
- No, because $F$ can be false
! In a row with $F=1$ the implication is 1 only if $G=1$. For $G=A \land \neg A$ the formula $A \Rightarrow G$ is no tautology.

# 2.3 (d) > 2.3.4
? $F$ is satisfiable and $F \Rightarrow G$ is a tautology. Which example shows that $G$ need not be a tautology?
+ $F=A$, $G=A$
- $F=A$, $G=B$
- $F=A$, $G=A \lor \neg A$
- $F=A \land \neg A$, $G=A$
! $A \Rightarrow A$ is a tautology and $A$ is satisfiable, but $A$ is no tautology. In the three wrong examples one condition is missing, or $G$ is a tautology.

# 2.4 (a) > 2.4.2
? Any two of the three formulas shall be jointly satisfiable, but not all three. Which formulas fit?
+ $A$, $B$, $\neg (A \land B)$
- $A$, $\neg A$, $B$
- $A$, $B$, $A \lor B$
- $A$, $B$, $\neg A \land \neg B$
! $A$ and $B$ together make $\neg (A \land B)$ false. $A$ and $\neg A$ are already a pair that does not fit, and $A$ and $\neg A \land \neg B$ too.

# 2.4 (a) > 2.4.1.2
? $F_{1}=A$, $F_{2}=B$, $F_{3}=\neg (A \land B)$. Which valuation satisfies $F_{1} \land F_{3}$?
+ $A=1$, $B=0$
- $A=1$, $B=1$
- $A=0$, $B=1$
- $A=0$, $B=0$
! $F_{2} \land F_{3}$ works with $A=0$, $B=1$, and $F_{1} \land F_{2}$ with $A=B=1$. So every pair is satisfiable.

# 2.4 (b) > 2.4.2
? Any three of the four formulas shall be jointly satisfiable, but not all four. Which formulas fit?
+ $A$, $B$, $C$, $\neg (A \land B \land C)$
- $A$, $B$, $C$, $\neg (A \land B)$
- $A$, $B$, $C$, $A \lor B \lor C$
- $A$, $B$, $C$, $\neg A \land \neg B \land \neg C$
! Without $C$ the valuation $A=B=1$, $C=0$ works, and in the same way for the cases without $A$ or $B$. $A$, $B$ and $\neg (A \land B)$ are already three that do not fit.

# 3.1 > 3.1.3.2
? What do you get from $F=\neg (A \lor \neg (B \land \neg (C \lor D)))$ if you move all negations inwards?
+ $\neg A \land B \land \neg C \land \neg D$
- $\neg A \land \neg B \land C \land D$
- $\neg A \lor (B \land \neg C \land \neg D)$
- $\neg A \land B \land (\neg C \lor \neg D)$
! De Morgan gives $\neg A \land (B \land \neg (C \lor D))$, and $\neg (C \lor D)$ becomes $\neg C \land \neg D$.

# 3.1 > 3.1.2.1
? $F$ is equivalent to $\neg A \land B \land \neg C \land \neg D$. Which normal form is this?
+ Both: a CNF with four clauses and a DNF with one
- Only a CNF
- Only a DNF
- None, because $\lor$ is missing
! Each literal alone is a clause of the CNF. All four together are one $\land$-clause of the DNF.

# 3.1 > 3.1.3.1
? What is the DNF of $G=\neg (A \Rightarrow B) \lor (\neg C \land D \land \neg E)$?
+ $(A \land \neg B) \lor (\neg C \land D \land \neg E)$
- $(\neg A \lor B) \lor (\neg C \land D \land \neg E)$
- $(\neg A \land B) \lor (\neg C \land D \land \neg E)$
- $(A \lor \neg B) \land (\neg C \lor D \lor \neg E)$
! $\neg (A \Rightarrow B) \equiv A \land \neg B$. Then the DNF is finished.

# 3.1 > 3.1.3.1
? You bring $G \equiv (A \land \neg B) \lor (\neg C \land D \land \neg E)$ into CNF with the distributive law. How many clauses do you get?
= 6
! Each of the 2 literals on the left is joined with each of the 3 on the right: $(A \lor \neg C)$, $(A \lor D)$, $(A \lor \neg E)$, $(\neg B \lor \neg C)$, $(\neg B \lor D)$, $(\neg B \lor \neg E)$.

# 3.1 > 1.1.2.2
? $F$ contains the atoms $A$, $B$, $C$, $D$, and $G$ contains also $E$. How many rows do their truth tables have?
+ $F$: 16, $G$: 32
- $F$: 8, $G$: 10
- $F$: 16, $G$: 25
- $F$: 4, $G$: 5
! With $n$ atoms there are $2^{n}$ rows.

# 3.2 > 3.2.2.2
? $F=\neg A \land (\neg B \lor \neg D) \land (\neg C \lor \neg E \lor B) \land (\neg D \lor C) \land D \land (\neg C \lor \neg D \lor E)$. In which order are the atoms marked?
+ $D$, $C$, $E$, $B$
- $D$, $B$, $C$, $E$
- $A$, $D$, $C$, $E$
- $D$, $C$, $B$, $E$
! $D$ is a fact. $D \Rightarrow C$ gives $C$, $C \land D \Rightarrow E$ gives $E$, and only then $C \land E \Rightarrow B$ gives $B$.

# 3.2 > 3.2.2.1
? $B$, $C$, $D$, $E$ are marked in $F=\neg A \land (\neg B \lor \neg D) \land (\neg C \lor \neg E \lor B) \land (\neg D \lor C) \land D \land (\neg C \lor \neg D \lor E)$. Is $F$ satisfiable?
+ No, $\neg B \lor \neg D$ forbids $B$ and $D$ together
- No, $\neg A$ forbids it
- Yes, with $A=0$ and $B=C=D=E=1$
- Yes, with all atoms 0
! $\neg B \lor \neg D$ is the rule $B \land D \Rightarrow 0$. Both atoms are marked, so $F$ is unsatisfiable.

# 3.2 > 3.2.2.2
? $G=(A \land B \Rightarrow C) \land (B \land D \land E \Rightarrow C) \land (1 \Rightarrow A) \land (A \Rightarrow B) \land (D \land C \Rightarrow E) \land (1 \Rightarrow E) \land (D \Rightarrow 0)$. Which atoms are marked at the end?
+ $A$, $B$, $C$, $E$
- $A$, $B$, $C$, $D$, $E$
- $A$, $E$
- $A$, $B$, $E$
! $A$ and $E$ are facts. $A \Rightarrow B$ gives $B$, and $A \land B \Rightarrow C$ gives $C$. No rule leads to $D$.

# 3.2 > 3.2.3.3
? In $G$ the atoms $A$, $B$, $C$, $E$ are marked, and $D \Rightarrow 0$ is a clause of $G$. How many valuations satisfy $G$?
= 1
! The marked atoms must be 1, and $D \Rightarrow 0$ makes $D=0$. So only $A=B=C=E=1$, $D=0$ is left.

# 3.2 > 3.2.2.3
? $H=(\neg A_{1} \lor \neg A_{2} \lor \neg A_{3} \lor A_{4}) \land (\neg A_{1} \lor \neg A_{3} \lor A_{6}) \land \neg A_{6} \land A_{4} \land (\neg A_{4} \lor \neg A_{5} \lor A_{1}) \land (\neg A_{1} \lor \neg A_{2} \lor A_{3}) \land (\neg A_{5} \lor \neg A_{1} \lor A_{2}) \land (A_{5} \lor \neg A_{4})$. In which order are the atoms marked?
+ $A_{4}$, $A_{5}$, $A_{1}$, $A_{2}$, $A_{3}$, $A_{6}$
- $A_{4}$, $A_{1}$, $A_{5}$, $A_{2}$, $A_{3}$, $A_{6}$
- $A_{1}$, $A_{2}$, $A_{3}$, $A_{4}$, $A_{5}$, $A_{6}$
- $A_{4}$, $A_{5}$, $A_{1}$, $A_{3}$, $A_{2}$, $A_{6}$
! $A_{4}$ is a fact. Then $A_{4} \Rightarrow A_{5}$, $A_{4} \land A_{5} \Rightarrow A_{1}$, $A_{5} \land A_{1} \Rightarrow A_{2}$, $A_{1} \land A_{2} \Rightarrow A_{3}$ and $A_{1} \land A_{3} \Rightarrow A_{6}$.

# 3.2 > 3.2.2.1
? In $H$ all atoms $A_{1}, \ldots, A_{6}$ get marked, and $\neg A_{6}$ is a clause of $H$. What follows?
+ $H$ is unsatisfiable
- $H$ is satisfied if all atoms are 1
- $H$ is satisfied by $A_{6}=0$ and ones for the rest
- $H$ has exactly one satisfying valuation
! $A_{6}$ must be 1 because of the rules, but $\neg A_{6}$ wants 0.

# 3.3 (a) > 3.3.1.2
? $A$, $B$, $C$, $D$: Arielle, Belle, Cinderella, Diana come to the party. Arielle says: "If Cinderella and Diana come, I will not come." Which Horn clause is it?
+ $\neg A \lor \neg C \lor \neg D$
- $A \lor \neg C \lor \neg D$
- $\neg A \lor C \lor D$
- $\neg A \lor (C \land D)$
! $(C \land D) \Rightarrow \neg A$ says that the three never come together. All three literals are negative.

# 3.3 (a) > 3.3.2
? $B$: Belle comes. $C$: Cinderella comes. Belle says: "If Cinderella comes, I will come too." Which Horn clause is it?
+ $\neg C \lor B$
- $\neg B \lor C$
- $\neg C \lor \neg B$
- $C \lor B$
! It is the rule $C \Rightarrow B$. The condition gets the negation.

# 3.3 (a) > 3.3.1.1
? $C$: Cinderella comes. $D$: Diana comes. Diana says: "Cinderella and I will both come." How does this enter the Horn formula?
+ As two facts: $C \land D$
- As one clause: $C \lor D$
- As a rule: $\neg C \lor D$
- It is not possible, because it has two positive literals
! $C$ and $D$ are two clauses with one positive literal each.

# 3.3 (a) > 3.3.3.2
? $F=(\neg C \lor \neg D \lor \neg A) \land (\neg C \lor B) \land (\neg A \lor \neg C) \land C \land D$. Which valuations satisfy $F$?
+ Only $A=0$, $B=C=D=1$
- Only $A=B=C=D=1$
- $C=D=1$, $B=1$ and $A$ as you like
- None
! $C$ and $D$ are facts, and $C \Rightarrow B$ gives $B$. With $C=1$ the clause $\neg A \lor \neg C$ forces $A=0$.

# 3.3 (b) > 3.3.1.1
? $B$, $C$, $E$: Belle, Cinderella, Eliza come. Cinderella says: "If Belle and Eliza come, I will come too." Which Horn clause is it?
+ $\neg B \lor \neg E \lor C$
- $\neg C \lor (B \land E)$
- $B \lor E \lor \neg C$
- $\neg B \lor \neg E \lor \neg C$
! The rule is $(B \land E) \Rightarrow C$. The clause has one positive literal.

# 3.3 (b) > 3.3.3.1
? The rules are $E$, $E \Rightarrow B$, $(B \land E) \Rightarrow C$, $(C \land E) \Rightarrow D$ and $(C \land D) \Rightarrow \neg A$. In which order are the atoms marked?
+ $E$, $B$, $C$, $D$
- $E$, $C$, $B$, $D$
- $E$, $B$, $D$, $C$
- $E$, $B$, $C$, $D$, $A$
! Eliza comes anyway. $(C \land D) \Rightarrow \neg A$ is the rule $(A \land C \land D) \Rightarrow 0$, so it never marks an atom.

# 3.3 (b) > 3.3.3.2
? $G=(\neg C \lor \neg D \lor \neg A) \land (\neg E \lor B) \land (\neg B \lor \neg E \lor C) \land (\neg C \lor \neg E \lor D) \land E$. Which valuations satisfy $G$?
+ Only $A=0$, $B=C=D=E=1$
- $B=C=D=E=1$ and $A$ as you like
- All with $E=1$ and $A=0$
- None
! $B$, $C$, $D$, $E$ are marked, so they are 1. The clause of Arielle then forces $A=0$.

# 3.4 (a) > 3.4.1.2
? Every clause of a Horn formula contains at least one $\neg$. Which valuation certainly satisfies the formula?
+ All atoms 0
- All atoms 1
- Only the positive literals 1
- There need not be one
! With all atoms 0 every negated literal is true. So every clause contains a true literal.

# 3.4 (b) > 3.4.2.2
? Which formula has no equivalent Horn formula?
+ $A \lor B$
- $A \Rightarrow B$
- $\neg A \lor \neg B$
- $A \land B$
! $\neg A \lor B$, $\neg A \lor \neg B$ and the two facts $A$, $B$ are Horn clauses. $A \lor B$ has two positive literals.

# 3.4 (b) > 3.4.2.1
? How do you prove that $A \lor B$ has no equivalent Horn formula?
+ $10$ and $01$ are models, but their intersection $00$ is not
- $11$ is a model, but $00$ is not
- $A \lor B$ is no tautology
- $A \lor B$ is already a CNF
! For a Horn formula the intersection of two models is a model again. Only looking at the form is not enough, because there could be an equivalent formula of another form.

# 3.4 (c) > 3.4.1.1
? $F$ is in DNF. When is $F$ satisfiable?
+ If at least one $\land$-clause contains no atom together with its negation
- If no $\land$-clause contains an atom together with its negation
- If every $\land$-clause contains a positive literal
- If at least one atom occurs only once
! One true $\land$-clause is enough. It can be made true exactly if it does not contain $A$ and $\neg A$.

# 3.4 (c) > 3.4.4.2
? $F$ is in DNF and has $n$ symbols. You go through $F$ once and write the sign of each atom of the current $\land$-clause into a table. What is the run time?
+ $O(n)$
- $O(\log n)$
- $O(n^{3})$
- $O(2^{n})$
! Each symbol is read once, and one look into the table shows a contradiction. The table needs at most $O(n)$ memory. So DNFSAT is in P.

# 4.1 (a) > 4.1.1.1
? You want to prove that $\neg G$ follows from $\neg (F \land G)$ and $F$. What must you show?
+ Every valuation that satisfies $\neg (F \land G)$ and $F$ also satisfies $\neg G$
- One valuation satisfies all three formulas
- Every valuation satisfies $\neg (F \land G)$ and $F$
- Every valuation that satisfies $\neg G$ also satisfies $F$
! This is the definition of "follows". So the proof starts with one arbitrary valuation that satisfies both premises.

# 4.1 (a) > 4.1.3.1
? A valuation satisfies $\neg (F \land G)$ and $F$. Why is $G=0$?
+ $F \land G$ is 0 and $F$ is 1, so $G$ must be 0
- $F \land G$ is 0, so $F$ and $G$ are both 0
- $F$ is 1, so $G$ is 0 in every case
- $\neg (F \land G)$ means $\neg F \land \neg G$
! With $G=1$ the formula $F \land G$ would be 1. So $\neg G$ is true.

# 4.1 (b) > 4.1.2
? $L$ is a literal. A valuation satisfies $F \lor L$ and $G \lor \neg L$. What do you get in the two cases?
+ $L=1$ gives $G=1$, and $L=0$ gives $F=1$
- $L=1$ gives $F=1$, and $L=0$ gives $G=1$
- Both cases give $F=1$ and $G=1$
- $L=1$ gives $G=1$, and $L=0$ gives nothing
! For $L=1$ is $\neg L$ false, so $G$ must be true. For $L=0$ the formula $F \lor L$ needs $F$.

# 4.1 (b) > 4.1.2
? $G=1$ holds if $L=1$, and $F=1$ holds if $L=0$. Why does $F \lor G$ follow?
+ One of the two cases always holds, and $F \lor G$ is true in both
- $F$ and $G$ are true at the same time
- $L$ can be left out, because it is a literal
- $F \lor G$ is a tautology
! $L$ has the value 1 or 0, there is no other case. This is why a resolution step is correct.

# 4.2 (a) > 4.2.2.3
? In a tree $T$ every vertex has only finitely many neighbours, and $T$ has no infinite path. How do you show that $T$ is finite?
+ If $T$ were infinite, König's lemma would give an infinite path
- If $T$ were infinite, a vertex would have infinitely many neighbours
- Every tree without an infinite path is finite
- Every tree with finitely many neighbours is finite
! This is a contradiction, so $T$ has only finitely many vertices. Without the condition on the neighbours the claim is wrong.

# 4.2 (a) > 4.2.3.2
? A vertex of a tree has infinitely many descendants, but only finitely many children. Why does one child have infinitely many descendants?
+ Finitely many finite numbers have a finite sum
- Every child has infinitely many descendants
- The vertex has infinitely many children after all
- The leftmost child always has the most descendants
! If every child had only finitely many, the vertex would have only finitely many too. Going on like this gives the infinite path.

# 4.2 (b) > 4.2.4.2
? You look for an infinite tree with paths of every length from the root, but without an infinite path. Which tree fits?
+ For every $n$ a path of length $n$ starts at the root
- A root with infinitely many leaves
- One path that never ends
- Every vertex has exactly two children
! The root has infinitely many children, so König's lemma does not apply. With only leaves there is no path of length 2.

# 4.2 (b) > 4.2.4.2
? Why has this tree no infinite path?
@ infinite_children
+ Each path goes down only one branch, and branch $n$ ends after finitely many steps
- The tree has only finitely many vertices
- There is a longest path
- Every vertex has only finitely many children
! There are paths of every length, so there is no longest one. But each single path ends.

# 4.3 > 4.3.2.2
? $M$ contains $A_{2} \Rightarrow A_{1}$, $A_{3} \Rightarrow A_{2}$, $A_{4} \Rightarrow A_{3}$ and so on. A valuation satisfies $M$, and $A_{4}=1$. What is certain?
+ $A_{1}=A_{2}=A_{3}=1$
- $A_{5}=A_{6}=\ldots=1$
- All atoms are 1
- Nothing about the other atoms
! $A_{4} \Rightarrow A_{3}$ gives $A_{3}=1$, then $A_{2}=1$ and $A_{1}=1$. The atoms after $A_{4}$ may still be 0.

# 4.3 > 4.3.2.2
? $M$ contains $A_{2} \Rightarrow A_{1}$, $A_{3} \Rightarrow A_{2}$, $A_{4} \Rightarrow A_{3}$ and so on. A valuation satisfies $M$, and $A_{3}=0$. What is certain?
+ $A_{4}=A_{5}=\ldots=0$
- $A_{1}=A_{2}=0$
- $A_{1}=A_{2}=1$
- All atoms are 0
! If $A_{4}$ were 1, $A_{4} \Rightarrow A_{3}$ would be false. The same goes on for all later atoms.

# 4.3 > 4.3.4
? $M=\{A_{2} \Rightarrow A_{1}, A_{3} \Rightarrow A_{2}, A_{4} \Rightarrow A_{3}, \ldots\}$. Which valuations satisfy $M$?
+ Only ones up to some place and then only zeros, or all 1, or all 0
- Only zeros up to some place and then only ones, or all 1, or all 0
- Only the two valuations "all 1" and "all 0"
- All valuations with finitely many ones
! The value can change only from 1 to 0, and only once. $0,1,0,0,\ldots$ has finitely many ones but makes $A_{2} \Rightarrow A_{1}$ false.

# 4.3 > 4.3.2.3
? A valuation satisfies $M=\{A_{2} \Rightarrow A_{1}, A_{3} \Rightarrow A_{2}, \ldots\}$ and is not 1 everywhere. How do you show that it has the form "ones, then zeros"?
+ Take the smallest $k$ with $A_{k}=0$: before it are ones, and after it all atoms must be 0
- Take the largest $k$ with $A_{k}=1$: it always exists
- Take $k=1$: $A_{1}$ is always 1
- Check the formulas one by one until the end
! There is no end, and with all atoms 0 there is no $A_{k}=1$. A smallest $k$ with $A_{k}=0$ always exists here.

# 4.4 > 4.4.2.1
? The four trees go on forever at the dots. Of which trees is $T_{1}$ a subtree?
@ four_trees
+ Of $T_{2}$, $T_{3}$ and $T_{4}$
- Only of $T_{3}$ and $T_{4}$
- Only of $T_{2}$
- Of none
! Delete the two extra leaves on the left of $T_{2}$, everything on the left of one vertex of $T_{3}$, and the lower leaves of $T_{4}$.

# 4.4 > 4.4.2.1
? The four trees go on forever at the dots. Of which trees is $T_{2}$ a subtree?
@ four_trees
+ Only of $T_{4}$
- Only of $T_{3}$
- Of $T_{3}$ and $T_{4}$
- Of none
! Start at the second vertex of the middle line of $T_{4}$. It has 4 neighbours like the vertex of $T_{2}$ with three leaves. On the right delete the lower leaves.

# 4.4 > 4.4.3.1
? Why is $T_{2}$ no subtree of $T_{3}$?
@ four_trees
+ $T_{2}$ has a vertex with 4 neighbours, and in $T_{3}$ every vertex has at most 3
- $T_{2}$ has more leaves than $T_{3}$
- $T_{3}$ is infinite in two directions
- $T_{2}$ has fewer vertices
! A vertex keeps its neighbours in a subtree, and deleting never adds one.

# 4.4 > 4.4.3.3
? Why is $T_{3}$ no subtree of $T_{4}$?
@ four_trees
+ $T_{3}$ goes on forever in two directions, $T_{4}$ only in one
- $T_{3}$ has a vertex with 4 neighbours
- $T_{4}$ has too many leaves
- It is a subtree of $T_{4}$
! In $T_{4}$ all infinite paths go to the right, so two of them always meet. $T_{3}$ is no subtree of $T_{1}$ and $T_{2}$ for the same reason.

# 4.4 > 4.4.3.2
? Why is $T_{4}$ a subtree of none of the three other trees?
@ four_trees
+ $T_{4}$ has infinitely many vertices with 4 neighbours, the others have at most one
- $T_{4}$ has a vertex with 5 neighbours
- $T_{4}$ goes on forever in two directions
- $T_{4}$ has no leaves
! Only $T_{2}$ has a vertex with 4 neighbours at all, and it has just one.

# 5.1 > 5.1.1.1
? $F=(C \Rightarrow (A \lor B)) \land (B \Rightarrow A) \land \neg A$. What is $\operatorname{Res}^{0}(F)$?
+ $\{\neg C,A,B\}$, $\{\neg B,A\}$, $\{\neg A\}$
- $\{C,A,B\}$, $\{B,A\}$, $\{\neg A\}$
- $\{\neg C,A\}$, $\{\neg C,B\}$, $\{\neg B,A\}$, $\{\neg A\}$
- $\{\neg C,A,B\}$, $\{\neg A,B\}$, $\{\neg A\}$
! $\operatorname{Res}^{0}(F)$ are the clauses of the CNF. The condition of an implication gets the negation.

# 5.1 > 5.1.3.1
? $\operatorname{Res}^{0}(F)$ is $\{\neg C,A,B\}$, $\{\neg B,A\}$, $\{\neg A\}$. Which clauses are new in $\operatorname{Res}^{1}(F)$?
+ $\{\neg C,A\}$, $\{\neg C,B\}$, $\{\neg B\}$
- $\{\neg C,A\}$, $\{\neg C,B\}$
- $\{\neg C\}$, $\{\neg B\}$
- $\{\neg C,B\}$, $\{\neg B\}$, $\{A\}$
! The first two clauses give $\{\neg C,A\}$. With $\{\neg A\}$ you get $\{\neg C,B\}$ and $\{\neg B\}$.

# 5.1 > 5.1.3.1
? $\operatorname{Res}^{1}(F)$ is $\{\neg C,A,B\}$, $\{\neg B,A\}$, $\{\neg A\}$, $\{\neg C,A\}$, $\{\neg C,B\}$, $\{\neg B\}$. Which clause is new in $\operatorname{Res}^{2}(F)$?
+ $\{\neg C\}$
- $\{C\}$
- The empty clause
- $\{\neg A,\neg B\}$
! It comes from $\{\neg C,A\}$ and $\{\neg A\}$, and also from $\{\neg C,B\}$ and $\{\neg B\}$. All other resolvents are already there.

# 5.1 > 5.1.4
? $\operatorname{Res}^{2}(F)$ gets no new clauses any more, and the empty clause is not in it. What follows for $F=(C \Rightarrow (A \lor B)) \land (B \Rightarrow A) \land \neg A$?
+ $F$ is satisfiable, with $A=B=C=0$
- $F$ is unsatisfiable
- $F$ is a tautology
- $F$ is satisfiable, with $A=0$, $B=C=1$
! $\{\neg A\}$, $\{\neg B\}$ and $\{\neg C\}$ show the only satisfying valuation.

# 5.1 > 3.1.3.1
? $G=(C \Rightarrow (A \lor B)) \land \neg (B \land (C \Rightarrow A)) \land B \land (B \Rightarrow A)$. Which clauses does $\neg (B \land (C \Rightarrow A))$ give?
+ $\{\neg B,C\}$ and $\{\neg B,\neg A\}$
- $\{\neg B\}$ and $\{C,\neg A\}$
- $\{\neg B,\neg C,A\}$
- $\{\neg B,C,\neg A\}$
! It is $\neg B \lor (C \land \neg A)$, because $\neg (C \Rightarrow A) \equiv C \land \neg A$. Distributing gives two clauses.

# 5.1 > 5.1.5
? The clauses of $G$ are $\{\neg C,A,B\}$, $\{\neg B,C\}$, $\{\neg B,\neg A\}$, $\{B\}$, $\{\neg B,A\}$. Is $G$ satisfiable?
+ No, $\{B\}$ gives $\{A\}$ and $\{\neg A\}$, and these give the empty clause
- No, because $\{B\}$ and $\{\neg B,C\}$ give the empty clause
- Yes, with $A=B=C=1$
- Yes, with $B=1$, $C=1$ and $A=0$
! $\{B\}$ and $\{\neg B,A\}$ give $\{A\}$. $\{B\}$ and $\{\neg B,\neg A\}$ give $\{\neg A\}$.

# 5.2 (a) > 5.2.2.1
? You show with resolution that $F=(\neg B \land \neg C \land D) \lor (\neg B \land \neg D) \lor (C \land D) \lor B$ is a tautology. Which clauses do you start with?
+ $\{B,C,\neg D\}$, $\{B,D\}$, $\{\neg C,\neg D\}$, $\{\neg B\}$
- $\{\neg B,\neg C,D\}$, $\{\neg B,\neg D\}$, $\{C,D\}$, $\{B\}$
- $\{B,C,\neg D\}$, $\{B,D\}$, $\{\neg C,\neg D\}$, $\{B\}$
- $\{B\}$, $\{C\}$, $\{\neg D\}$, $\{D\}$
! You need the clauses of $\neg F$. De Morgan turns each $\land$-clause of the DNF into one clause with the opposite signs.

# 5.2 (a) > 5.2.4
? The clauses of $\neg F$ are $\{B,C,\neg D\}$, $\{B,D\}$, $\{\neg C,\neg D\}$, $\{\neg B\}$. Which clauses do you get with $\{\neg B\}$?
+ $\{C,\neg D\}$ and $\{D\}$
- $\{C\}$ and $\{\neg C\}$
- $\{C,\neg D\}$ and $\{\neg C,\neg D\}$
- $\{B,C\}$ and $\{D\}$
! $\{\neg B\}$ removes $B$ from the two clauses with $B$.

# 5.2 (a) > 5.2.1.2
? From the clauses of $\neg F$ you have $\{D\}$, $\{C,\neg D\}$ and $\{\neg C,\neg D\}$. How does the proof end?
+ $\{D\}$ gives $\{C\}$ and $\{\neg C\}$, then the empty clause, so $F$ is a tautology
- $\{D\}$ gives $\{C\}$ and $\{\neg C\}$, so $F$ is unsatisfiable
- There are no new clauses, so $F$ is a tautology
- $\{D\}$ gives the empty clause in one step, so $F$ is satisfiable
! The empty clause shows that $\neg F$ is unsatisfiable. Then $F$ is true for every valuation.

# 5.2 (b) > 5.2.1.3
? You show with resolution that $A \Rightarrow D$ follows from $A \Rightarrow B$, $B \Rightarrow C$ and $C \Rightarrow D$. Which clauses do you start with?
+ $\{\neg A,B\}$, $\{\neg B,C\}$, $\{\neg C,D\}$, $\{A\}$, $\{\neg D\}$
- $\{\neg A,B\}$, $\{\neg B,C\}$, $\{\neg C,D\}$, $\{\neg A,D\}$
- $\{\neg A,B\}$, $\{\neg B,C\}$, $\{\neg C,D\}$, $\{\neg A\}$, $\{D\}$
- $\{A,\neg B\}$, $\{B,\neg C\}$, $\{C,\neg D\}$, $\{A\}$, $\{\neg D\}$
! The conclusion is negated: $\neg (A \Rightarrow D) \equiv A \land \neg D$.

# 5.2 (b) > 5.2.3
? The clauses are $\{\neg A,B\}$, $\{\neg B,C\}$, $\{\neg C,D\}$, $\{A\}$, $\{\neg D\}$. With how many resolution steps do you reach the empty clause?
= 4
! $\{A\}$ gives $\{B\}$, then $\{C\}$, then $\{D\}$, and with $\{\neg D\}$ the empty clause. All five clauses are needed.

# 5.3 (a) > 5.3.4
? Every clause of a CNF contains at least one negative literal. Why is the CNF satisfiable?
+ All atoms 0 make one literal in each clause true
- All atoms 1 make one literal in each clause true
- Every clause is a tautology
- Two clauses never have a resolvent
! A negative literal $\neg A$ is true for $A=0$. So no clause is left false.

# 5.3 (a) > 5.3.4
? Is a CNF also always satisfiable if every clause contains at least one positive literal?
+ Yes, set all atoms to 1
- Yes, set all atoms to 0
- No, $\{A\}$ and $\{\neg A\}$ show it
- No, only if every clause has exactly one literal
! Every positive literal is then true. The clause $\{\neg A\}$ has no positive literal, so it is no counterexample.

# 5.3 (b) > 5.3.2
? All clauses have at most two literals. Why do the resolvents also have at most two?
+ Each of the two clauses loses one literal, so at most $1+1$ are left
- A resolvent always has exactly one literal
- Longer resolvents are deleted
- Two clauses always share a literal
! For example, $\{A,B\}$ and $\{\neg B,C\}$ give $\{A,C\}$.

# 5.3 (b) > 5.3.3.1
? There are $n$ atoms, so $2n$ literals. How many clauses with exactly two different literals are there?
+ $n(2n-1)$
- $2n$
- $2^{2n}$
- $n^{2}(n-1)$
! There are $\binom{2n}{2}=\frac{2n(2n-1)}{2}$ pairs. With the $2n$ clauses of one literal and the empty clause the number is still of the size $n^{2}$.

# 5.3 (b) > 5.1.3.2
? All clauses have at most two literals. Why does the resolution algorithm need at most $O(n^{2})$ steps?
+ Each step gives a new clause, and there are only $O(n^{2})$ possible clauses
- Each step removes one atom
- Each step halves the number of clauses
- There are only $n$ clauses at the start
! After that no new resolvent is possible, and the algorithm stops. So 2SAT can be decided efficiently.

# 5.4 (a) > 5.4.1.2
? Is the calculus still correct if you may shorten $\{A,\neg A,B\}$ to $\{B\}$?
+ No, for $B=0$ the long clause is true, but $\{B\}$ is false
- No, for $B=1$ the long clause is true, but $\{B\}$ is false
- Yes, $A$ and $\neg A$ cancel each other
- Yes, both clauses are true for the same valuations
! $\{A,\neg A,B\}$ is always true. In the same way $\{A,\neg A\}$ would become the empty clause, although it is a tautology.

# 5.4 (b) > 5.4.2
? A rule may resolve two literals at once, so $\{A,B,C\}$ and $\{\neg A,\neg B,C\}$ give $\{C\}$. Which valuation shows that this is wrong?
+ $A=1$, $B=0$, $C=0$
- $A=1$, $B=1$, $C=0$
- $A=0$, $B=0$, $C=0$
- $A=1$, $B=0$, $C=1$
! Both clauses are true because of $A$ and $\neg B$, but $\{C\}$ is false. If $A$ and $B$ are equal and $C=0$, one of the two clauses is already false.

# 5.4 (c) > 5.4.1.2
? A rule may resolve $A$ and $\neg A$ at once, so $\{A,\neg A,B\}$ and $\{A,\neg A,C\}$ give $\{B,C\}$. Is it correct?
+ No, for $B=C=0$ both clauses are true, but $\{B,C\}$ is false
- No, for $B=C=1$ both clauses are true, but $\{B,C\}$ is false
- Yes, because $A$ and $\neg A$ disappear from both clauses
- Yes, because $\{B,C\}$ is always true
! Both clauses contain $A$ and $\neg A$, so they are always true. Nothing about $B$ and $C$ follows from them.

# 5.4 (d) > 3.4.3
? May you leave out clauses like $\{A,\neg A,B\}$ without changing the result?
+ Yes, they are always true, so the same valuations satisfy the rest
- Yes, they are always false
- No, then the empty clause can no longer be found
- No, only if $B$ occurs in no other clause
! In a CNF a true clause changes nothing: $1 \land F \equiv F$.

# 6.1 (a) > 6.1.4
? A device has the buttons $A$, $B$, $C$, $D$. "If $D$ is pressed, $A$ or $B$ must be pressed too." "Pressing neither $A$ nor $B$ leads to disaster." Which formula describes the two rules?
+ $(D \Rightarrow (A \lor B)) \land (A \lor B)$
- $(D \Rightarrow (A \land B)) \land (A \lor B)$
- $((A \lor B) \Rightarrow D) \land (A \lor B)$
- $(D \Rightarrow (A \lor B)) \land \neg (A \lor B)$
! "Neither" must not happen: $\neg (\neg A \land \neg B) \equiv A \lor B$.

# 6.1 (a) > 6.1.3.1
? You start the tableau with $(A \Rightarrow B) \land (C \Rightarrow D) \land (D \Rightarrow (A \lor B)) \land (A \lor B)$. One finished path contains $\neg A$, $B$, $\neg C$, $\neg D$. What follows?
+ The path is open, so the formula is satisfiable and the universe can be saved
- The path is closed, so the formula is unsatisfiable
- The formula is a tautology
- Nothing, all paths must be open
! There is no atom together with its negation on the path. One open path is enough.

# 6.1 (b) > 6.1.4
? $(A \Rightarrow B) \land (C \Rightarrow D) \land (D \Rightarrow (A \lor B)) \land (A \lor B)$ must hold. Which button can be pressed alone?
+ $B$
- $A$
- $C$
- $D$
! $A$ also needs $B$. $C$ also needs $D$, and $D$ also needs $A$ or $B$. The open path with $\neg A$, $B$, $\neg C$, $\neg D$ shows the correct button.

# 6.2 (a) > 6.2.1.3
? You prove the modus tollens with a tableau: from $F \Rightarrow G$ and $\neg G$ follows $\neg F$. Which formulas stand at the root?
+ $F \Rightarrow G$, $\neg G$ and $F$
- $F \Rightarrow G$, $\neg G$ and $\neg F$
- $F \Rightarrow G$, $G$ and $F$
- $\neg (F \Rightarrow G)$, $G$ and $\neg F$
! The premises stay, and the conclusion is negated: $\neg \neg F$ is $F$.

# 6.2 (a) > 6.2.3
? The root of a tableau has $F \Rightarrow G$, $\neg G$ and $F$. Now you split $F \Rightarrow G$. What happens?
+ Both paths close: $\neg F$ against $F$, and $G$ against $\neg G$
- Only the path with $\neg F$ closes
- Only the path with $G$ closes
- There is only one path, and it stays open
! $F \Rightarrow G$ splits into $\neg F$ and $G$. All paths are closed, so the modus tollens is proved.

# 6.2 (b) > 6.1.2.3
? You show with a tableau that $F=((A \Rightarrow B) \land A) \Rightarrow B$ is a tautology. What stands on the path after the first steps?
+ $A \Rightarrow B$, $A$ and $\neg B$
- $A \Rightarrow B$, $A$ and $B$
- $\neg (A \Rightarrow B)$, $\neg A$ and $B$
- $\neg (A \Rightarrow B)$ and $\neg A$ on two paths
! You start with $\neg F$. A negated implication gives the left side and the negated right side on one path.

# 6.2 (b) > 6.2.1.2
? The path has $A \Rightarrow B$, $A$ and $\neg B$. After splitting $A \Rightarrow B$, how many paths of the tableau for $\neg F$ are open?
= 0
! $\neg A$ contradicts $A$, and $B$ contradicts $\neg B$. So $\neg F$ is unsatisfiable, and $F$ is a tautology.

# 6.2 (c) > 6.2.2.2
? The finished tableau for $F$ has no closed path. Is $F$ a tautology?
+ Not always: $F=A$ has one open path and is no tautology
- Yes, every open path satisfies $F$, so all valuations do
- Yes, because no contradiction was found
- No, then $F$ is always unsatisfiable
! An open path shows only that $F$ is satisfiable. For a tautology you need the tableau of $\neg F$.

# 6.2 (d) > 6.2.1.2
? The tableau for $\neg F$ has only closed paths. Is $F$ a tautology?
+ Yes, $\neg F$ is unsatisfiable, so $F$ is always true
- No, $F$ is only satisfiable
- No, $F$ is unsatisfiable
- That depends on the number of paths
! If one valuation made $F$ false, it would satisfy $\neg F$, and one path would be open.

# 6.3 (a) > 6.3.4
? $R$ is Euclidean if $xRy$ and $xRz$ imply $yRz$. $R$ is an equivalence relation with $xRy$ and $xRz$. How do you get $yRz$?
+ Symmetry gives $yRx$, and transitivity with $xRz$ gives $yRz$
- Reflexivity gives $yRy$, and symmetry gives $yRz$
- Transitivity with $xRy$ and $xRz$ gives $yRz$ at once
- Symmetry gives $zRx$, and reflexivity gives $yRz$
! For transitivity the end of the one arrow must be the start of the next one. So $xRy$ must be turned round.

# 6.3 (a) > 6.3.2.3
? $R$ is Euclidean if $xRy$ and $xRz$ imply $yRz$. $R$ is reflexive and Euclidean, and $xRy$. How do you get $yRx$?
+ Use $xRy$ and $xRx$, that is $z=x$
- Use $xRy$ and $yRy$, that is $z=y$
- Use $yRy$ and $xRx$
- It does not follow, symmetry must be given too
! $z$ may be the same point as $x$. So $R$ is symmetric.

# 6.3 (a) > 6.3.2.2
? $R$ is Euclidean if $xRy$ and $xRz$ imply $yRz$. $R$ is symmetric and Euclidean, with $xRy$ and $yRz$. How do you get $xRz$?
+ Symmetry gives $yRx$, and $yRx$ with $yRz$ gives $xRz$
- Symmetry gives $zRy$, and $xRy$ with $zRy$ gives $xRz$
- $xRy$ and $yRz$ give $xRz$ directly from Euclidean
- It does not follow, transitivity must be given too
! Both arrows must start at the same point, here at $y$. So a reflexive and Euclidean relation is an equivalence relation.

# 6.3 (b) > 6.3.3.2
? "$R$ is symmetric and transitive. Let $xRy$. Then $yRx$, and so $xRx$. So $R$ is reflexive." Where is the mistake?
+ There need not be a $y$ with $xRy$ for every $x$
- $yRx$ does not follow from $xRy$
- $xRx$ does not follow from $xRy$ and $yRx$
- Transitivity needs three different points
! $xRx$ is shown only for points with a partner. Reflexive means $xRx$ for all points.

# 6.3 (b) > 6.3.3.3
? Which relation on $\{1,2\}$ is symmetric and transitive, but not reflexive?
+ $\{(1,1)\}$
- $\{(1,1),(2,2)\}$
- $\{(1,2)\}$
- $\{(1,2),(2,1)\}$
! The point 2 has no partner, so $(2,2)$ is missing. $\{(1,2),(2,1)\}$ is not transitive, because $(1,1)$ is missing.

# 6.4 1. > 6.4.1.1
? Is $R=\emptyset$ on $\mathbb{Z}$ an equivalence relation?
+ No, it is not reflexive
- No, it is not symmetric
- No, it is not transitive
- Yes, with infinitely many classes
! $(0,0)$ is not in $R$. Symmetric and transitive are fulfilled, because there is no pair.

# 6.4 2. > 6.4.2.1
? $R=\mathbb{Z} \times \mathbb{Z}$ contains all pairs of integers. Is it an equivalence relation?
+ Yes, with the single class $\mathbb{Z}$
- Yes, each number is its own class
- No, it is not reflexive
- No, it is not transitive
! All pairs are there, so no pair can be missing. Every number is related to every number.

# 6.4 3. > 6.3.1.3
? $R$ contains $(a,b)$ exactly if $a \le b$, on $\mathbb{Z}$. Is it an equivalence relation?
+ No, $1 \le 2$, but not $2 \le 1$
- No, $1 \le 1$ is false
- No, it is not transitive
- Yes, because it is reflexive and transitive
! It is reflexive and transitive, but not symmetric.

# 6.4 4. > 6.4.1.2
? $R$ contains $(a,b)$ exactly if $|a-b| \le 2$, on $\mathbb{Z}$. Is it an equivalence relation?
+ No, 0 is related to 2 and 2 to 4, but 0 is not related to 4
- No, 0 is not related to 0
- No, 0 is related to 2, but 2 is not related to 0
- Yes, with classes of three numbers
! It is reflexive and symmetric, but not transitive.

# 6.4 5. > 6.4.3
? $R$ contains $(a,b)$ exactly if $a-b=4k$ for some integer $k$, on $\mathbb{Z}$. What are the equivalence classes?
+ The numbers with remainder 0, 1, 2 and 3 when divided by 4
- The multiples of 4 and all other numbers
- The even and the odd numbers
- It is no equivalence relation
! $a-a=4 \cdot 0$, $b-a=4(-k)$ and $4k+4m=4(k+m)$ show the three properties. There are four classes.

# 6.4 6. > 6.4.1.1
? $R$ contains $(a,b)$ exactly if the greatest common divisor of $a$ and $b$ is 2, on $\mathbb{Z}$. Is it an equivalence relation?
+ No, 1 is not related to 1
- No, 2 is related to 4, but 4 is not related to 2
- No, 2 is not related to 2
- Yes, the even numbers form one class
! The greatest common divisor of 1 and 1 is 1. It is not transitive either: 4 and 2, 2 and 4 are related, but 4 and 4 are not.

# 7.1 > 7.1.2.1
? How many partial formulas does $F=\exists x \, P(x) \land \forall y \, Q(a,y)$ have?
= 5
! They are $P(x)$, $\exists x \, P(x)$, $Q(a,y)$, $\forall y \, Q(a,y)$ and $F$. The terms $x$, $a$ and $y$ are no formulas.

# 7.1 > 7.1.2.1
? How many partial formulas does $G=\forall x \exists y \, (P(x) \lor Q(x,f(y))) \lor P(a)$ have?
= 7
! They are $P(x)$, $Q(x,f(y))$, their disjunction, that with $\exists y$, that with $\forall x \exists y$, $P(a)$ and $G$.

# 7.1 > 7.1.2.2
? Which terms occur in $G=\forall x \exists y \, (P(x) \lor Q(x,f(y))) \lor P(a)$?
+ $x$, $y$, $f(y)$, $a$
- $x$, $y$, $a$
- $x$, $f(y)$, $a$, $P(a)$
- $x$, $y$, $f$, $a$
! $y$ stands inside $f(y)$ and is a term too. $f$ alone is only a function symbol, and $P(a)$ is a formula.

# 7.1 > 7.1.2.3
? What are the matrices of $F=\exists x \, P(x) \land \forall y \, Q(a,y)$ and $G=\forall x \exists y \, (P(x) \lor Q(x,f(y))) \lor P(a)$?
+ $P(x) \land Q(a,y)$ and $(P(x) \lor Q(x,f(y))) \lor P(a)$
- $P(x)$ and $P(x) \lor Q(x,f(y))$
- $\exists x \, P(x)$ and $P(a)$
- $P(a) \land Q(a,a)$ and $P(a) \lor Q(a,f(a))$
! The matrix is the formula without its quantifiers. Everything else stays.

# 7.1 > 7.1.4
? The universe is $\{1,2\}$ and $a=1$. Which structure is a model of $F=\exists x \, P(x) \land \forall y \, Q(a,y)$?
+ $P$ holds for 2, and $Q$ for $(1,1)$ and $(1,2)$
- $P$ holds for 2, and $Q$ for $(1,1)$ and $(2,2)$
- $P$ holds for nothing, and $Q$ for all pairs
- $P$ holds for 1 and 2, and $Q$ for $(1,2)$ and $(2,2)$
! One element with $P$ is enough. But $Q(1,y)$ must hold for $y=1$ and $y=2$.

# 7.1 > 7.1.4
? Which structure is no model of $G=\forall x \exists y \, (P(x) \lor Q(x,f(y))) \lor P(a)$?
+ $P$ and $Q$ hold for nothing
- $P$ holds only for $a$, and $Q$ for nothing
- $P$ holds for nothing, and $Q$ for all pairs
- $P$ holds for everything, and $Q$ for nothing
! If $P(a)$ is true, $G$ is already true. $Q$ for all pairs makes the left part true, for every $f$.

# 7.2 (a) > 7.2.4
? $F=\forall x \exists y \, P(x,y) \land \exists x \, \neg P(x,x)$. The universe is $\mathbb{N}$, and $P(m,n)$ means $m \le n$. Is it a model?
+ No, $m \le m$ always holds
- No, there is no larger number for every $m$
- Yes, for each $m$ choose $n=m$
- Yes, because $1 \le 2$, but not $2 \le 1$
! The left part is true with $n=m$. But $\exists x \, \neg P(x,x)$ is false.

# 7.2 (b) > 7.2.3
? $F=\forall x \exists y \, P(x,y) \land \exists x \, \neg P(x,x)$. The universe is $\{0,1,\ldots,9\}$, and $P(m,n)$ means $m<n$. Is it a model?
+ No, there is no $n$ with $9<n$
- No, $m<m$ is always false
- Yes, each number has a larger one
- Yes, because $0<n$ for some $n$
! The universe ends at 9. The right part is true, but the left part fails for $x=9$.

# 7.2 (c) > 7.2.4
? $F=\forall x \exists y \, P(x,y) \land \exists x \, \neg P(x,x)$. The universe is the set of all differentiable functions from $\mathbb{R}$ to $\mathbb{R}$, and $P(f,g)$ means $f=g'$. Is it a model?
+ Yes, each $f$ has an antiderivative $g$, and $f(x)=x$ is not its own derivative
- No, not every $f$ is the derivative of some $g$
- No, each function is its own derivative
- Yes, because $e^{x}$ is its own derivative
! Differentiable functions are continuous, so they have an antiderivative. The function $e^{x}$ shows nothing here, because one $f$ with $f \ne f'$ is needed.

# 7.2 (d) > 7.2.4
? $F=\forall x \exists y \, P(x,y) \land \exists x \, \neg P(x,x)$. The universe is the set of all subsets of $\mathbb{N}$, and $P(A,B)$ means $A \subseteq B$. Is it a model?
+ No, $A \subseteq A$ holds for every set
- No, there is no larger set than $\mathbb{N}$
- Yes, for each $A$ choose $B=\mathbb{N}$
- Yes, because $\{1\} \subseteq \mathbb{N}$, but not the other way round
! The left part is true, for example with $B=\mathbb{N}$. But $\exists x \, \neg P(x,x)$ is false.

# 7.3 (a) > 7.3.1.2
? The universe is $\{1,2\}$. Which $P$ shows that $\exists x \forall y \, P(x,y)$ and $\forall y \exists x \, P(x,y)$ are not equivalent?
+ $P$ holds only for $(1,1)$ and $(2,2)$
- $P$ holds only for $(1,1)$ and $(1,2)$
- $P$ holds for all pairs
- $P$ holds for no pair
! For each $y$ choose $x=y$. But no single $x$ fits both $y$. In the three wrong structures both formulas have the same value.

# 7.3 (b) > 7.3.3
? The universe is $\{1,2\}$. Which choice shows that $(\exists x \, F) \land (\exists x \, G)$ and $\exists x \, (F \land G)$ are not equivalent?
+ $F$ holds only for 1, $G$ only for 2
- $F$ and $G$ hold only for 1
- $F$ holds for 1 and 2, $G$ only for 2
- $F$ holds for nothing, $G$ for 1 and 2
! Then there is an $x$ with $F$ and an $x$ with $G$, but no $x$ with both.

# 7.4 (a) > 7.4.3.2
? Which formula is satisfiable only if the universe has at least three elements?
+ $\exists x \, (P(x) \land Q(x)) \land \exists x \, (P(x) \land \neg Q(x)) \land \exists x \, \neg P(x)$
- $\exists x \exists y \exists z \, (P(x) \land P(y) \land P(z))$
- $\exists x \, P(x) \land \exists x \, Q(x) \land \exists x \, R(x)$
- $\exists x \, P(x) \land \exists x \, \neg P(x)$
! Three different names do not mean three different objects. The formulas with only positive parts have a model with one element, and $P$ with $\neg P$ needs only two.

# 7.4 (a) > 7.4.3.1
? Why do two elements not suffice for $\exists x \, (P(x) \land Q(x)) \land \exists x \, (P(x) \land \neg Q(x)) \land \exists x \, \neg P(x)$?
+ The three objects differ in $P$ or in $Q$, so no two of them can be equal
- The formula has three quantifiers, so it needs three objects
- The formula is unsatisfiable
- $P$ and $Q$ can never hold for the same object
! One object cannot have $Q$ and $\neg Q$, or $P$ and $\neg P$. With three elements there is a model.

# 7.4 (b) > 7.4.2.3
? Which formula has only models with at most two elements?
+ $\forall x \forall y \forall z \, (x=y \lor x=z \lor y=z)$
- $\exists x \exists y \, x \ne y$
- $\exists x \exists y \exists z \, (x=y \lor x=z \lor y=z)$
- $\forall x \exists y \exists z \, (x=y \lor x=z)$
! It says: among any three elements two are equal. $x \ne y$ says "at least two". The two formulas with $\exists z$ are true in every universe.

# 8.1 > 8.1.1.2
? $F=\neg \forall x \exists y \, (P(x) \lor \neg Q(y)) \lor \exists z \exists x \, R(x,z)$. What does the part with $\neg$ become?
+ $\exists x \forall y \, (\neg P(x) \land Q(y))$
- $\exists x \forall y \, (\neg P(x) \lor Q(y))$
- $\forall x \exists y \, (\neg P(x) \land Q(y))$
- $\exists x \exists y \, (\neg P(x) \land Q(y))$
! The negation changes each quantifier, and De Morgan changes $\lor$ into $\land$.

# 8.1 > 7.3.2.1
? You have $\exists x \forall y \, (\neg P(x) \land Q(y)) \lor \exists x \exists z \, R(x,z)$. Which rule puts one $\exists x$ in front of everything?
+ $\exists x \, H_{1} \lor \exists x \, H_{2} \equiv \exists x \, (H_{1} \lor H_{2})$
- $\exists x \, H_{1} \land \exists x \, H_{2} \equiv \exists x \, (H_{1} \land H_{2})$
- $\forall x \, H_{1} \lor \forall x \, H_{2} \equiv \forall x \, (H_{1} \lor H_{2})$
- $\exists x \, H \equiv \forall x \, H$
! $\exists$ goes together with $\lor$, and $\forall$ with $\land$. Before that $\exists z \exists x$ was exchanged to $\exists x \exists z$.

# 8.1 > 8.1.1.3
? $\exists x \, (\forall y \, (\neg P(x) \land Q(y)) \lor \exists z \, R(x,z))$. Why may $\exists z$ and $\forall y$ move in front of the bracket?
+ $z$ does not occur in $\neg P(x) \land Q(y)$, and $y$ does not occur in $R(x,z)$
- $\exists$ and $\forall$ may always be exchanged
- $x$ is bound in both parts
- $\lor$ may be replaced by $\land$
! This gives $\exists z \exists x \forall y \, ((\neg P(x) \land Q(y)) \lor R(x,z))$, after exchanging the two $\exists$.

# 8.1 > 8.1.3
? $\exists z \exists x \forall y \, ((\neg P(x) \land Q(y)) \lor R(x,z))$ is almost $G$. What does the distributive law give inside?
+ $(\neg P(x) \lor R(x,z)) \land (Q(y) \lor R(x,z))$
- $(\neg P(x) \land R(x,z)) \lor (Q(y) \land R(x,z))$
- $(\neg P(x) \lor Q(y)) \land R(x,z)$
- $\neg P(x) \land (Q(y) \lor R(x,z))$
! That is exactly the matrix of $G=\exists z \exists x \forall y \, ((\neg P(x) \lor R(x,z)) \land (Q(y) \lor R(x,z)))$. So $F \equiv G$.

# 8.2 > 8.2.3.2
? $F=\exists x \forall y \, Q(x,y) \Rightarrow \exists y \, P(y)$. What do you get without $\Rightarrow$ and with the negation inside?
+ $\forall x \exists y \, \neg Q(x,y) \lor \exists y \, P(y)$
- $\exists x \forall y \, \neg Q(x,y) \lor \exists y \, P(y)$
- $\forall x \exists y \, \neg Q(x,y) \land \exists y \, P(y)$
- $\exists x \forall y \, (\neg Q(x,y) \lor P(y))$
! The quantifiers $\exists x \forall y$ belong only to the left side. Because the left side is negated, they change.

# 8.2 > 8.2.3.1
? $F \equiv \forall x \exists y \, \neg Q(x,y) \lor \exists z \, P(z)$. You put $\exists z$ in front first. What is the normal form?
+ $\forall x \, (\neg Q(x,f(x)) \lor P(a))$
- $\forall x \, (\neg Q(x,a) \lor P(b))$
- $\forall x \, (\neg Q(x,f(x)) \lor P(f(x)))$
- $\forall x \forall y \, (\neg Q(x,y) \lor P(a))$
! In $\exists z \forall x \exists y$ no $\forall$ stands before $z$, so $z$ becomes the constant $a$. $y$ stands behind $\forall x$ and becomes $f(x)$.

# 8.2 > 8.2.1.4
? $G=\neg \exists x \forall y \, (P(x) \land Q(y)) \land Q(y) \land \forall x \forall y \, (R(x,y) \Rightarrow Q(x))$. What happens to the $y$ in the middle part $Q(y)$?
+ It is free: rename it, bind it with $\exists$ at the front, and it becomes a constant
- It is bound by $\forall y$ in the left part
- It is free: bind it with $\forall$ at the front
- It is dropped, because it is free
! A free variable stands for one fixed object. This keeps satisfiability.

# 8.2 > 8.2.3.1
? $G=\neg \exists x \forall y \, (P(x) \land Q(y)) \land Q(y) \land \forall x \forall y \, (R(x,y) \Rightarrow Q(x))$. What is the matrix of its normal form?
+ $(\neg P(x) \lor \neg Q(f(x))) \land Q(a) \land (\neg R(u,v) \lor Q(u))$
- $(\neg P(x) \land \neg Q(f(x))) \land Q(a) \land (\neg R(u,v) \lor Q(u))$
- $(\neg P(x) \lor \neg Q(b)) \land Q(a) \land (\neg R(u,v) \lor Q(u))$
- $(\neg P(x) \lor \neg Q(f(x))) \land Q(a) \land (R(u,v) \lor \neg Q(u))$
! $\neg \exists x \forall y$ becomes $\forall x \exists y$, so $y$ becomes $f(x)$. In front stands $\forall x \forall u \forall v$.

# 8.3 > 8.3.2.3
? A formula contains only $\land$, $\lor$, $\forall$, $\exists$, $\Rightarrow$, variables and predicate symbols. Which structure certainly satisfies it?
+ All predicates hold for everything
- All predicates hold for nothing
- A universe with infinitely many elements and any predicates
- There need not be one
! Every atomic formula is true. $\land$, $\lor$, $\Rightarrow$, $\forall$ and $\exists$ turn true parts into a true formula.

# 8.3 > 8.3.3
? All predicates hold for everything, and you prove by induction that the formula is true. How does the step for $F \Rightarrow G$ work?
+ $F$ and $G$ are true, and $1 \Rightarrow 1$ is true
- $F$ is false, so the implication is true
- $F \Rightarrow G$ is always a tautology
- $\Rightarrow$ must first be removed, which gives a negation
! By the induction hypothesis both parts are true. The steps for $\land$, $\lor$, $\forall$ and $\exists$ work in the same way.

# 8.3 > 8.3.2.2
? A formula contains only $\land$, $\lor$, $\forall$, $\exists$, $\Rightarrow$, variables and predicate symbols. Is it always valid?
+ No, $\exists x \, P(x)$ is false if $P$ holds for nothing
- No, such a formula is unsatisfiable
- Yes, because it contains no negation
- Yes, because it is always satisfiable
! Valid means true in every structure. Some of these formulas are valid, for example $P(x) \Rightarrow P(x)$, but not all.

# 8.3 > 8.3.4
? What changes if function symbols are allowed too?
+ Nothing: the formula is still satisfiable, but not always valid
- It is then always valid
- It can then be unsatisfiable
- It is satisfiable only in an infinite universe
! If all predicates hold for everything, the values of the terms do not matter.

# 8.4 > 8.1.1.3
? $x$ is not free in $\forall y \, H_{1}$, and $y$ is not free in $\exists x \, H_{2}$. What is the start of the proof for $\forall y \exists x \, (H_{1} \lor H_{2})$?
+ $\forall y \, (H_{1} \lor \exists x \, H_{2})$
- $\forall y \, (\exists x \, H_{1} \land H_{2})$
- $\exists x \forall y \, (H_{1} \lor H_{2})$
- $\forall y \, H_{1} \lor \forall y \, H_{2}$
! $x$ is not free in $H_{1}$, so $\exists x$ is needed only in front of $H_{2}$. Exchanging the quantifiers at once is what must be proved.

# 8.4 > 8.1.1.3
? You have $\forall y \, (H_{1} \lor \exists x \, H_{2})$, and $y$ is not free in $\exists x \, H_{2}$. What comes next?
+ $\forall y \, H_{1} \lor \exists x \, H_{2}$
- $\forall y \, H_{1} \land \exists x \, H_{2}$
- $\exists y \, H_{1} \lor \exists x \, H_{2}$
- $H_{1} \lor \forall y \exists x \, H_{2}$
! $\forall y$ is needed only in front of $H_{1}$.

# 8.4 > 8.4.4
? You have $\forall y \, H_{1} \lor \exists x \, H_{2}$, and $x$ is not free in $\forall y \, H_{1}$. How do you reach $\exists x \forall y \, (H_{1} \lor H_{2})$?
+ First move $\exists x$ in front, then $\forall y$
- First move $\forall y$ in front, then $\exists x$
- Rename $x$ to $y$
- Negate the formula twice
! $\exists x \, (\forall y \, H_{1} \lor H_{2})$, and then $\exists x \forall y \, (H_{1} \lor H_{2})$, because $y$ is not free in $H_{2}$. In the other order you get back to the start.

# 8.4 > 8.4.4
? Which formula stands in the middle of the proof of $\forall y \exists x \, (H_{1} \land H_{2}) \equiv \exists x \forall y \, (H_{1} \land H_{2})$?
+ $\forall y \, H_{1} \land \exists x \, H_{2}$
- $\forall y \, H_{1} \lor \exists x \, H_{2}$
- $\exists x \, H_{1} \land \forall y \, H_{2}$
- $\forall y \, H_{2} \land \exists x \, H_{1}$
! The steps are the same as for $\lor$: the rules for moving a quantifier that does not bind the other part hold for $\land$ and $\lor$.

# 9.1 > 9.1.1.1
? $F=\forall x \, (P(x) \lor Q(x)) \land \forall x \, (\neg Q(x) \lor Q(f(x)))$. Which clauses does the normal form give?
+ $\{P(x),Q(x)\}$ and $\{\neg Q(y),Q(f(y))\}$
- $\{P(x)\}$, $\{Q(x)\}$ and $\{\neg Q(y),Q(f(y))\}$
- $\{P(x),Q(x)\}$ and $\{\neg Q(a),Q(f(a))\}$
- $\{P(x),Q(x),\neg Q(x),Q(f(x))\}$
! Both quantifiers are $\forall$, so nothing is Skolemized. The variables of the two clauses get different names.

# 9.1 > 9.1.4
? Is $F=\forall x \, (P(x) \lor Q(x)) \land \forall x \, (\neg Q(x) \lor Q(f(x)))$ satisfiable?
+ Yes, for example if $P$ holds for everything and $Q$ for nothing
- Yes, for example if $P$ and $Q$ hold for nothing
- No, resolution gives the empty clause
- No, because $f$ creates infinitely many terms
! $P$ makes the left part true, and $\neg Q$ the right part. So the empty clause can never appear.

# 9.1 > 8.1.1.2
? $G=\neg \exists x \, \neg [H]$ with a long formula $H$ in the bracket. What is the start of the way to the normal form?
+ $G \equiv \forall x \, [H]$
- $G \equiv \exists x \, [H]$
- $G \equiv \forall x \, \neg [H]$
- $G \equiv \neg \forall x \, [H]$
! $\neg \exists x$ becomes $\forall x \neg$, and the double negation disappears.

# 9.1 > 9.1.1.1
? $G \equiv \forall x \, [(P(f(x)) \Rightarrow Q(x)) \land (Q(x) \Rightarrow R(f(x))) \land \forall y \, ((P(x) \lor Q(y)) \land \neg (Q(x) \land R(y)))]$. Which clauses do you get?
+ $\{\neg P(f(x)),Q(x)\}$, $\{\neg Q(x),R(f(x))\}$, $\{P(x),Q(y)\}$, $\{\neg Q(x),\neg R(y)\}$
- $\{\neg P(f(x)),Q(x)\}$, $\{\neg Q(x),R(f(x))\}$, $\{P(x),Q(y)\}$, $\{\neg Q(x)\}$, $\{\neg R(y)\}$
- $\{P(f(x)),\neg Q(x)\}$, $\{Q(x),\neg R(f(x))\}$, $\{P(x),Q(y)\}$, $\{\neg Q(x),\neg R(y)\}$
- $\{\neg P(f(x)),Q(x)\}$, $\{\neg Q(x),R(f(x))\}$, $\{P(x)\}$, $\{Q(y)\}$, $\{\neg Q(x),\neg R(y)\}$
! $\neg (Q(x) \land R(y))$ is $\neg Q(x) \lor \neg R(y)$, so it is one clause.

# 9.1 > 9.1.3.1
? $G$ has the clauses $\{\neg Q(x),R(f(x))\}$ and $\{\neg Q(u),\neg R(y)\}$. Which resolvent do you get with $[y/f(x)]$ and $[u/x]$?
+ $\{\neg Q(x)\}$
- $\{Q(x)\}$
- $\{\neg Q(x),R(f(x))\}$
- The empty clause
! $R(f(x))$ and $\neg R(f(x))$ are removed. What is left is $\neg Q(x)$ from both clauses.

# 9.1 > 9.1.4
? You have $\{\neg Q(x)\}$ and the clauses $\{P(x),Q(y)\}$ and $\{\neg P(f(x)),Q(x)\}$ of $G$. What is the result?
+ $\{P(x)\}$, then $\{Q(x)\}$, then the empty clause: $G$ is unsatisfiable
- $\{P(x)\}$ and nothing new: $G$ is satisfiable
- $\{\neg P(f(x))\}$ and nothing new: $G$ is satisfiable
- The calculus never stops, so nothing is known
! $\{\neg Q(x)\}$ with $\{P(x),Q(y)\}$ gives $\{P(x)\}$. With $\{\neg P(f(x)),Q(x)\}$ it gives $\{Q(x)\}$, and this contradicts $\{\neg Q(x)\}$.

# 9.2 > 9.2.1
? "In every pub there is someone such that, if this person drinks, everyone drinks": $F=\exists x \, (P(x) \Rightarrow \forall y \, P(y))$. How do you prove with resolution that $F$ is valid?
+ Show that $\neg F$ is unsatisfiable
- Show that $F$ is satisfiable
- Show that $F$ gives the empty clause
- Show that $\neg F$ is satisfiable
! Resolution finds only contradictions. So you negate $F$ and look for the empty clause.

# 9.2 > 9.2.2.2
? What is $\neg \exists x \, (P(x) \Rightarrow \forall y \, P(y))$ equivalent to?
+ $\forall x \exists y \, (P(x) \land \neg P(y))$
- $\forall x \forall y \, (P(x) \land \neg P(y))$
- $\exists x \exists y \, (P(x) \land \neg P(y))$
- $\forall x \exists y \, (\neg P(x) \lor P(y))$
! $\neg (P(x) \Rightarrow \forall y \, P(y))$ is $P(x) \land \neg \forall y \, P(y)$, and $\neg \forall y$ becomes $\exists y \neg$.

# 9.2 > 8.2.2.3
? Which clauses do you get from $\forall x \exists y \, (P(x) \land \neg P(y))$?
+ $\{P(x)\}$ and $\{\neg P(f(z))\}$
- $\{P(x)\}$ and $\{\neg P(a)\}$
- $\{P(x),\neg P(f(x))\}$
- $\{P(a)\}$ and $\{\neg P(f(a))\}$
! $\exists y$ stands behind $\forall x$, so $y$ becomes $f(x)$. The second clause gets its own variable.

# 9.2 > 9.2.4
? The clauses of $\neg F$ are $\{P(x)\}$ and $\{\neg P(f(z))\}$. How does the proof end?
+ $[x/f(z)]$ gives the empty clause, so $F$ is valid
- $[z/x]$ gives the empty clause, so $F$ is unsatisfiable
- $x$ and $f(z)$ cannot be unified, so $F$ is valid
- $[x/f(z)]$ gives the empty clause, so $F$ is only satisfiable
! One step is enough. $\neg F$ is unsatisfiable, so $F$ is true in every pub with at least one guest.

# 9.3 > 9.3.3
? $B(x)$: $x$ is a barber. $S(x,y)$: $x$ shaves $y$. Which clause belongs to "Each barber shaves all those who do not shave themselves"?
+ $\{\neg B(x),S(y,y),S(x,y)\}$
- $\{\neg B(x),\neg S(y,y),S(x,y)\}$
- $\{\neg B(x),S(x,x),S(x,y)\}$
- $\{B(x),S(y,y),\neg S(x,y)\}$
! The formula is $\forall x \forall y \, ((B(x) \land \neg S(y,y)) \Rightarrow S(x,y))$. The conditions change their sign.

# 9.3 > 9.3.3
? $B(x)$: $x$ is a barber. $S(x,y)$: $x$ shaves $y$. Which clause belongs to "No barber shaves someone who shaves himself"?
+ $\{\neg B(x),\neg S(y,y),\neg S(x,y)\}$
- $\{\neg B(x),S(y,y),\neg S(x,y)\}$
- $\{\neg B(x),\neg S(x,x),S(x,y)\}$
- $\{B(x),\neg S(y,y),\neg S(x,y)\}$
! The formula is $\forall x \forall y \, ((B(x) \land S(y,y)) \Rightarrow \neg S(x,y))$.

# 9.3 > 8.2.2.2
? $B(x)$: $x$ is a barber. Which clause belongs to "There is a barber"?
+ $\{B(a)\}$ with a new constant $a$
- $\{B(x)\}$ with a variable $x$
- $\{B(f(x))\}$ with a new function $f$
- $\{\neg B(a)\}$ with a new constant $a$
! $\exists x \, B(x)$ has no $\forall$ in front, so $x$ becomes a constant. $\{B(x)\}$ would say that everybody is a barber.

# 9.3 > 9.3.4
? You use $\{B(a)\}$ in the two rules for barbers and set $x=y=a$. What do you get?
+ $\{S(a,a)\}$ and $\{\neg S(a,a)\}$, so there is no barber in this town
- $\{S(a,a)\}$ twice, so the barber shaves himself
- $\{\neg S(a,a)\}$ twice, so somebody else shaves the barber
- Nothing, because $x$ and $y$ must be different
! From $\{\neg B(x),S(y,y),S(x,y)\}$ stays $S(a,a)$, and from $\{\neg B(x),\neg S(y,y),\neg S(x,y)\}$ stays $\neg S(a,a)$. Together they give the empty clause.

# 9.4 > 9.4.3.3
? $L(x,y)$: $x$ loves $y$. $a$ is "me", $b$ is "my baby". Which formula is "Everybody loves my baby"?
+ $\forall x \, L(x,b)$
- $\forall x \, L(b,x)$
- $\exists x \, L(x,b)$
- $L(a,b)$
! The person who loves stands on the left. "Everybody" also includes $b$.

# 9.4 > 9.4.3.2
? $L(x,y)$: $x$ loves $y$. $a$ is "me", $b$ is "my baby". Which formula is "My baby loves nobody but me"?
+ $\forall x \, (L(b,x) \Rightarrow x=a)$
- $\forall x \, (x=a \Rightarrow L(b,x))$
- $\forall x \, (L(x,b) \Rightarrow x=a)$
- $\neg \exists x \, L(b,x)$
! If $b$ loves somebody, it is $a$. The turned implication would say only that $b$ loves $a$.

# 9.4 > 9.4.2.1
? The clauses are $\{L(x,b)\}$, $\{\neg L(b,y),y=a\}$ and $\{\neg (a=b)\}$. How do you reach the empty clause?
+ $x=y=b$ gives $\{b=a\}$, and this contradicts $\{\neg (a=b)\}$
- $x=y=a$ gives $\{a=a\}$, and this contradicts $\{\neg (a=b)\}$
- $L(x,b)$ and $L(b,y)$ cannot be unified
- $\{\neg (a=b)\}$ alone is already false
! $L(b,b)$ stands in both clauses. So $a=b$ follows from the two sentences: I am my own baby.

# 9.4 > 9.4.4.1
? $F=\forall x \, L(x,b) \land \forall x \, (L(b,x) \Rightarrow x=a) \land \neg (a=b)$. What is the Herbrand universe of $F$?
+ $\{a,b\}$
- $\{a\}$
- All humans
- $\{a,b,L(a,b),L(b,a),\ldots\}$
! It contains all terms without variables. $F$ has the constants $a$ and $b$ and no function symbol. $L$ is a predicate and gives no terms.

# 10.1 > 10.1.1.2
? What is the normal form of $F=\forall x \, (P(x) \lor Q(x)) \land \forall x \, (\neg Q(x) \lor Q(f(x)))$?
+ $\forall x \forall y \, ((P(x) \lor Q(x)) \land (\neg Q(y) \lor Q(f(y))))$
- $\forall x \exists y \, ((P(x) \lor Q(x)) \land (\neg Q(y) \lor Q(f(y))))$
- $\forall x \, ((P(x) \lor Q(x)) \land (\neg Q(a) \lor Q(f(a))))$
- $\forall x \forall y \, ((P(x) \land Q(x)) \lor (\neg Q(y) \land Q(f(y))))$
! One $x$ is renamed, then both $\forall$ go to the front. There is no $\exists$, so nothing is Skolemized.

# 10.1 > 10.1.2.2
? The clauses are $\{P(x),Q(x)\}$ and $\{\neg Q(y),Q(f(y))\}$. Which clauses do you get one after the other?
+ $\{P(x),Q(f(x))\}$, $\{P(x),Q(f(f(x)))\}$ and so on
- $\{P(x)\}$ and then the empty clause
- $\{Q(f(x))\}$, $\{Q(f(f(x)))\}$ and so on
- $\{P(f(x)),Q(x)\}$, $\{P(f(f(x))),Q(x)\}$ and so on
! With $[y/x]$ you remove $Q(x)$ and get $Q(f(x))$. This can be repeated without an end, and $P(x)$ always stays.

# 10.1 > 10.1.2.3
? The resolution of $F$ never stops and never gives the empty clause. Is $F=\forall x \, (P(x) \lor Q(x)) \land \forall x \, (\neg Q(x) \lor Q(f(x)))$ satisfiable?
+ Yes, a structure in which $Q$ holds for everything shows it
- Yes, because the calculus stops after two steps
- No, because the calculus never stops
- That can never be found out
! $Q(x)$ makes the left clause true, and $Q(f(x))$ the right one. One model is enough, so you need not wait for the calculus.

# 10.2 (a) > 10.2.2.2
? The worlds are the weekends, and each one sees all later ones. $B$: Bayern wins. How do you write "Bayern will win all games from now on"?
+ $\Box B$
- $\diamond B$
- $B$
- $\neg \diamond B$
! "All later games" is $\Box$.

# 10.2 (b) > 10.2.2.3
? The worlds are the weekends, and each one sees all later ones. $A$: Dortmund wins. How do you write "Dortmund will not win all games from now on"?
+ $\neg \Box A$
- $\Box \neg A$
- $\neg \diamond A$
- $\diamond A$
! It means "at least once Dortmund does not win", so $\neg \Box A \equiv \diamond \neg A$. $\Box \neg A$ would mean that Dortmund never wins.

# 10.2 (c) > 10.2.2.4
? $B$: Bayern wins. $C$: Leipzig wins. How do you write "Whenever Bayern does not win, Leipzig will not win"?
+ $\Box (\neg B \Rightarrow \neg C)$
- $\Box (B \Rightarrow C)$
- $\Box \neg B \Rightarrow \Box \neg C$
- $\diamond (\neg B \land \neg C)$
! "Whenever" is one rule for every weekend, so $\Box$ stands in front of the whole implication.

# 10.2 (d) > 10.2.2.4
? $B$: Bayern wins. $A$: Dortmund wins. How do you write "Whenever Bayern wins, Dortmund will win too"?
+ $\Box (B \Rightarrow A)$
- $\Box (A \Rightarrow B)$
- $\Box B \land \Box A$
- $B \Rightarrow \Box A$
! The condition stands on the left of $\Rightarrow$.

# 10.2 > 10.2.3
? $F=\Box B \land \neg \Box A \land \Box (\neg B \Rightarrow \neg C) \land \Box (B \Rightarrow A)$. Is $F$ satisfiable? Is it valid?
+ Neither: $\Box B$ and $\Box (B \Rightarrow A)$ give $\Box A$
- Satisfiable, but not valid
- Satisfiable and valid
- Not satisfiable, but valid
! Bayern always wins, and then Dortmund always wins too. This contradicts $\neg \Box A$. A formula that is never true is not valid either.

# 10.2 > 10.3.1.3
? A season has 34 games. Why does the frame $\{1,2,\ldots,34\}$ with $<$ cause a problem?
+ World 34 sees no other world, so there every $\Box$ is true and every $\diamond$ is false
- World 1 sees no other world
- 34 worlds are too many for a frame
- $<$ is not transitive on this set
! After the end of the season "all later games" means nothing. There $\Box A$ is true, even if Dortmund never wins.

# 10.3 (a) > 10.3.2.2
? The worlds are 0 to 5, and each world sees all larger ones. $A$ holds at the odd numbers. What are the values of $\diamond \Box A$ at 0 and at 3?
@ worlds_odd
+ At 0: 1, at 3: 1
- At 0: 0, at 3: 1
- At 0: 1, at 3: 0
- At 0: 0, at 3: 0
! $\Box A$ is true at 4, because 4 sees only 5, and at 5, because 5 sees nothing. Both 0 and 3 see world 4.

# 10.3 (b) > 10.3.2.2
? The worlds are 0 to 5, and each world sees all larger ones. $A$ holds at the odd numbers. What are the values of $\Box \diamond A$ at 0 and at 3?
@ worlds_odd
+ At 0: 0, at 3: 0
- At 0: 1, at 3: 0
- At 0: 0, at 3: 1
- At 0: 1, at 3: 1
! World 5 sees no world, so $\diamond A$ is false there. Both 0 and 3 see world 5.

# 10.3 (c) > 10.3.1.3
? The worlds are 0 to 5, and each world sees all larger ones. $B$ holds at the numbers below 4. What are the values of $\diamond \Box B$ at 0 and at 3?
@ worlds_below
+ At 0: 1, at 3: 1
- At 0: 1, at 3: 0
- At 0: 0, at 3: 1
- At 0: 0, at 3: 0
! $\Box B$ is true only at 5, because 5 sees no world. Both 0 and 3 see world 5.

# 10.3 (d) > 10.3.3
? The worlds are 0 to 5, and each world sees all larger ones. $A$ holds at the odd numbers, $B$ at the numbers below 4. What are the values of $\Box (B \Rightarrow A)$ at 0 and at 3?
@ worlds_ab
+ At 0: 0, at 3: 1
- At 0: 1, at 3: 1
- At 0: 1, at 3: 0
- At 0: 0, at 3: 0
! World 0 sees world 2 with $B$ but without $A$. World 3 sees only 4 and 5, and there $B$ is false.

# 10.4 (a) > 10.3.1.3
? Is $\Box F \Rightarrow \diamond F$ a tautology?
+ No, a world without a successor makes it false
- No, a world that sees only itself makes it false
- No, a world with two successors makes it false
- Yes, "always" implies "at some time"
! Without a successor $\Box F$ is true and $\diamond F$ is false. If there is a successor, the formula is true.

# 10.4 (b) > 10.4.2.1
? Is $\diamond F \Rightarrow F$ a tautology?
+ No, $w \to u$ with $F$ only at $u$ makes it false at $w$
- No, $w \to u$ with $F$ only at $w$ makes it false at $w$
- No, a world without a successor makes it false
- Yes, what is possible is true
! $\diamond F$ is true at $w$ because of $u$, but $F$ is false at $w$. In the two wrong structures $\diamond F$ is already false.

# 10.4 (c) > 10.4.2.2
? Is $\Box F \Rightarrow \Box \Box F$ a tautology?
+ No, $w \to u \to v$ with $F$ only at $u$ makes it false at $w$
- No, $w \to u \to v$ with $F$ only at $v$ makes it false at $w$
- No, $w \to u$ with $F$ at $u$ makes it false at $w$
- Yes, two boxes say the same as one
! $w$ sees only $u$, so $\Box F$ is true at $w$. But $v$ has no $F$, so $\Box F$ is false at $u$.

# 10.4 (d) > 10.4.2.2
? Is $\diamond F \Rightarrow \diamond \diamond F$ a tautology?
+ No, $w \to u$ with $F$ at $u$ and no other edge makes it false at $w$
- No, $w \to w$ with $F$ at $w$ makes it false at $w$
- No, a world without a successor makes it false
- Yes, one step can always be made into two
! $\diamond \diamond F$ needs two steps, but $u$ has no successor. Without a successor of $w$ the left side is false, so the formula is true.

# 11.1 (a) > 11.1.1.2
? What is the modal rank of $F_{1}=\Box (A \Rightarrow \Box \diamond \Box B)$?
= 4
! $\Box \diamond \Box B$ has rank 3, and the $\Box$ in front adds 1. $A$ has rank 0.

# 11.1 (b) > 11.1.2.1
? What is the modal rank of $F_{2}=\Box A \Rightarrow \Box \diamond (\Box \diamond A \land \neg B)$?
= 4
! The left side has rank 1. On the right $\Box \diamond A$ has rank 2, and $\Box \diamond$ in front makes it 4. The larger number counts.

# 11.1 (c) > 11.1.2.3
? What is the modal rank of $F_{3}=\Box \neg \diamond (A \lor \neg \diamond \Box (A \lor \Box \diamond \neg B))$?
= 6
! From the inside: $\Box \diamond \neg B$ is 2, then $\Box$ 3, $\diamond$ 4, $\diamond$ 5 and $\Box$ 6. $\neg$ and $\lor$ change nothing.

# 11.1 (d) > 11.1.3
? What is the modal rank of $F_{4}=\Box \diamond \Box (\neg B \land \diamond (\diamond \neg \Box B \lor \neg \diamond A) \land \Box \diamond A)$?
= 6
! $\diamond \neg \Box B$ has rank 2, so $\diamond (\ldots)$ has rank 3. $\Box \diamond A$ has only rank 2. The three operators in front make it 6.

# 11.2 (a) > 11.2.2.2
? The tableau starts at $w$ with $F_{1}=\diamond (A \land \neg B) \land \Box (\diamond B \land \diamond \neg A)$. What stands at the new world $u$ after the first $\diamond$?
+ $A$, $\neg B$, $\diamond B$ and $\diamond \neg A$
- Only $A$ and $\neg B$
- $A$, $\neg B$, $B$ and $\neg A$
- $A$, $\neg B$ and $\Box (\diamond B \land \diamond \neg A)$
! The $\Box$ at $w$ gives its formula to every successor of $w$. $\diamond B$ and $\diamond \neg A$ need new worlds.

# 11.2 (a) > 11.2.3.1
? At $u$ stand $A$, $\neg B$, $\diamond B$ and $\diamond \neg A$. Two new worlds get $B$ and $\neg A$. Is $F_{1}=\diamond (A \land \neg B) \land \Box (\diamond B \land \diamond \neg A)$ satisfiable?
+ Yes, $\neg B$ and $B$ stand at different worlds, so the path is open
- No, $\neg B$ and $B$ contradict each other
- No, $A$ and $\neg A$ contradict each other
- No, $u$ may have only one successor
! A path closes only if a formula and its negation stand at the same world. The four worlds are a model.

# 11.2 (b) > 11.2.3.1
? The tableau starts with $F_{2}=\diamond ((A \land B) \lor \Box \neg B) \land \Box (\neg A \lor \neg B)$. At the new world stand $(A \land B) \lor \Box \neg B$ and $\neg A \lor \neg B$. What happens on the path with $A \land B$?
+ $A$ and $B$ contradict $\neg A$ or $\neg B$, so it closes on both sides
- It stays open with $A$ and $\neg B$
- It closes only on the side with $\neg A$
- It needs another new world
! $\neg A \lor \neg B$ splits, and each side has a contradiction with $A$ or $B$ at the same world.

# 11.2 (b) > 10.3.1.3
? In the tableau for $F_{2}=\diamond ((A \land B) \lor \Box \neg B) \land \Box (\neg A \lor \neg B)$ the path with $\Box \neg B$ is left. What is the result?
+ It stays open, so $F_{2}$ is satisfiable
- It closes, so $F_{2}$ is unsatisfiable
- It closes, so $F_{2}$ is a tautology
- $\Box \neg B$ needs a new world with $\neg B$, and then it closes
! The new world has no successor, so $\Box \neg B$ is true there. With $A=0$ also $\neg A \lor \neg B$ is true.

# 11.3 (a) > 6.1.2.3
? You show with a tableau that $\Box (F \Rightarrow G) \Rightarrow (\diamond F \Rightarrow \diamond G)$ is a tautology. What stands at $w$ after the negation?
+ $\Box (F \Rightarrow G)$, $\diamond F$ and $\Box \neg G$
- $\Box (F \Rightarrow G)$, $\diamond F$ and $\diamond \neg G$
- $\diamond (F \land \neg G)$, $\diamond F$ and $\Box \neg G$
- $\Box (F \Rightarrow G)$, $\Box \neg F$ and $\diamond G$
! $\neg (X \Rightarrow (Y \Rightarrow Z))$ gives $X$, $Y$ and $\neg Z$. And $\neg \diamond G$ is $\Box \neg G$.

# 11.3 (a) > 11.3.3
? At $w$ stand $\Box (F \Rightarrow G)$, $\diamond F$ and $\Box \neg G$. What happens at the new world?
+ $F$, $F \Rightarrow G$ and $\neg G$ stand there, and both paths close
- Only $F$ stands there, and the path stays open
- $F$ and $G$ stand there, and the path stays open
- $F$ and $\neg F$ stand there at once
! $F \Rightarrow G$ splits into $\neg F$ and $G$. The one contradicts $F$, the other $\neg G$. So the rule is proved.

# 11.3 (b) > 11.3.2.1
? $X=\diamond (F \lor G)$ and $Y=\diamond F \lor \diamond G$. How do you write $X \Leftrightarrow Y$ with only $\neg$, $\land$, $\lor$, $\Box$ and $\diamond$?
+ $(\neg X \lor Y) \land (\neg Y \lor X)$
- $(X \lor Y) \land (\neg X \lor \neg Y)$
- $(X \land Y) \lor \neg X$
- $(\neg X \lor Y) \lor (\neg Y \lor X)$
! These are the two implications. $(X \lor Y) \land (\neg X \lor \neg Y)$ says that exactly one is true.

# 11.3 (b) > 11.2.2.3
? The negation of the biconditional gives two cases. One is $\diamond (F \lor G)$ and $\neg (\diamond F \lor \diamond G)$. What happens there?
+ $\Box \neg F$ and $\Box \neg G$ put $\neg F$ and $\neg G$ into the new world with $F \lor G$, so it closes
- $\diamond \neg F$ and $\diamond \neg G$ create two more worlds, so it stays open
- $\Box \neg F$ and $\Box \neg G$ stand on two paths, and one stays open
- The new world has $F$ and $G$, so it stays open
! De Morgan gives $\neg \diamond F$ and $\neg \diamond G$ on the same path. $F \lor G$ splits, and both sides close.

# 11.3 (b) > 11.3.3
? The case left over is $\diamond F \lor \diamond G$ and $\neg \diamond (F \lor G)$. What happens there?
+ Each side creates a world with $F$ or $G$, and $\neg (F \lor G)$ holds there too, so all paths close
- Only the side with $\diamond F$ closes
- $\neg \diamond (F \lor G)$ creates a new world without $F$ and $G$, so it stays open
- $F$ and $G$ stand at different worlds, so it stays open
! $\neg \diamond (F \lor G)$ is $\Box \neg (F \lor G)$, so every new world gets $\neg F$ and $\neg G$. All paths are closed, so $\diamond (F \lor G) \Leftrightarrow (\diamond F \lor \diamond G)$ is a tautology.

# 11.4 (a) > 6.1.2.3
? $F=\Box A \Rightarrow \Box (\Box A \lor B)$. You start the tableau with $\neg F$ at $w$. What stands at the new world $u$?
+ $A$, $\neg \Box A$ and $\neg B$
- $A$, $\Box A$ and $\neg B$
- $\neg A$, $\neg \Box A$ and $\neg B$
- $A$, $\neg \Box A$ and $B$
! $\neg F$ gives $\Box A$ and $\diamond \neg (\Box A \lor B)$. The $\diamond$ creates $u$ with $\neg \Box A$ and $\neg B$, and $\Box A$ adds $A$.

# 11.4 (a) > 11.4.3.1
? The open path gives the edges $w \to u$ and $u \to v$. Where must $A$ hold, so that $F=\Box A \Rightarrow \Box (\Box A \lor B)$ is false at $w$? $B$ holds nowhere.
@ worlds_transitive
+ At $u$, but not at $v$
- At $v$, but not at $u$
- At $u$ and $v$
- At no world
! $\Box A$ at $w$ needs $A$ at $u$. $\neg \Box A$ at $u$ needs a successor without $A$, and that is $v$. So $F$ is no tautology.

# 11.4 (b) > 11.4.4.1
? The frame is transitive. In the tableau for $\neg F$ there are $w \to u$ and $u \to v$, with $\Box A$ at $w$ and $\neg A$ at $v$. What is new?
+ $w \to v$ is an edge too, so $A$ stands at $v$, and the path closes
- $v \to w$ is an edge too, so the path stays open
- $u \to u$ is an edge too, so $\neg A$ stands at $u$
- Nothing, the path stays open as before
! $\Box A$ at $w$ reaches every world with an edge from $w$. At $v$ now stand $A$ and $\neg A$.

# 11.4 (b) > 11.4.4.2
? Why is $F=\Box A \Rightarrow \Box (\Box A \lor B)$ true in every transitive frame?
+ $\Box A$ at $w$ also gives $\Box A$ at each successor of $w$
- $B$ holds at each successor of $w$
- Each world sees itself
- $\Box A$ is true at every world of the frame
! Every world that a successor $u$ sees is also seen by $w$, so $A$ holds there. Then $\Box A \lor B$ is true at $u$.
''';
