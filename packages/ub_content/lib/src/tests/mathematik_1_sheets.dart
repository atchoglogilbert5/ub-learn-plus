// The original Mathematics I exercise sheets as tests: every part of every Aufgabe with its own values, in the order of the
// sheet. The app shows the text of the part above its questions. The format is described at parseQuestions.
const mathematik1SheetQuestions = r'''
# 1.1 (1) > 1.1.2.2
? Which column does $\neg (\neg A)$ have for $A=0$ and $A=1$, and what does it show?
+ 0 and 1, the same as $A$, so they are equivalent
- 1 and 0, the same as $\neg A$
- 1 and 1, so it is a tautology
- 0 and 0, so it is never true
! $\neg A$ is 1 and 0, and negating again gives 0 and 1. Equal columns mean equivalent.

# 1.1 (2) > 1.1.7.4
? The rows are $AB = 00, 01, 10, 11$. Which column do $\neg (A \land B)$ and $(\neg A) \lor (\neg B)$ both have?
+ 1, 1, 1, 0
- 1, 0, 0, 0
- 0, 0, 0, 1
- 0, 1, 1, 0
! $A \land B$ is true only for $A=B=1$, so its negation is false only there. $(\neg A) \lor (\neg B)$ is also false only there.

# 1.1 (3) > 1.1.7.2
? In how many of the 8 rows is $(A \Rightarrow (B \land C)) \land (C \Rightarrow (A \land B))$ true?
= 3
! For $A=C=0$ both parts are true, whatever $B$ is: 2 rows. For $A=1$ you need $B=C=1$: 1 row. For $A=0$, $C=1$ the right part is false.

# 1.1 (3) > 1.1.7.3
? In which rows is $(A \Leftrightarrow C) \land (A \Rightarrow B)$ true?
+ For $A=C=0$ with any $B$, and for $A=B=C=1$
- Only for $A=B=C=1$
- For $A=C$, whatever $B$ is
- For $A=B$, whatever $C$ is
! $A \Leftrightarrow C$ needs the same value. For $A=C=0$ the implication is true anyway, for $A=C=1$ it needs $B=1$.

# 1.1 (3) > 1.1.5
? Why are the two statements of part (3) equivalent?
+ They are true in the same 3 rows, so their final columns are equal
- Both are true in more than one row
- Both contain $A \Rightarrow B$
- Both are tautologies
! Equivalent means the same truth value in every row. Here both are true for $ABC = 000, 010, 111$ and false in the other five.

# 1.2 (1) > 1.2.1.3
? Which formula says "If it is raining, the street is wet"?
+ $R \Rightarrow W$
- $W \Rightarrow R$
- $R \land W$
- $R \Leftrightarrow W$
! The condition after "if" stands on the left of the arrow, the consequence on the right.

# 1.2 (2) > 1.2.2.2
? Which formula says "If the street is wet, it is raining"?
+ $W \Rightarrow R$
- $R \Rightarrow W$
- $\neg R \Rightarrow W$
- $W \land R$
! "The street is wet" is now the condition, so $W$ stands on the left. This is the converse.

# 1.2 (3) > 1.2.5
? Are $R \Rightarrow W$ and $W \Rightarrow R$ equivalent? Use the truth table.
+ No, they differ for $R=0$, $W=1$ and for $R=1$, $W=0$
- No, they differ in all four rows
- Yes, both are true for $R=W=1$
- Yes, they agree in all four rows
! For $R=0$, $W=1$ only $R \Rightarrow W$ is true: the street can be wet for another reason. For $R=1$, $W=0$ only $W \Rightarrow R$ is true.

# 1.2 (4) > 1.2.4.1
? You know $R \Rightarrow W$ and $\neg W$. What follows about the rain?
+ $\neg R$: it is not raining
- $R$: it is raining
- Nothing, it can rain or not
- Only that the street was wet before
! If it were raining, the street would be wet. It is not wet, so it is not raining.

# 1.2 (4) > 1.2.3
? Which type of proof is it when you conclude $\neg R$ from $\neg W$ with the help of $R \Rightarrow W$?
+ Proof by contraposition
- Proof by induction
- Direct proof of $R$
- Counterexample
! $R \Rightarrow W$ is equivalent to $\neg W \Rightarrow \neg R$. That is the contraposition.

# 1.3 (1) > 1.3.2.2
? Is $n^{2}+3n+5$ odd for every $n \in \mathbb{N}$?
+ Yes: $n^{2}+3n=n(n+3)$ is always even, and adding 5 makes it odd
- Yes, because $n^{2}$ is always odd
- No, it is even for $n=1$
- No, it is even for all even $n$
! One of $n$ and $n+3$ is even, so the product is even. Even plus 5 is odd.

# 1.3 (1) > 1.3.2.1
? In the case that $n$ is odd, $n=2k+1$, what is $n^{2}+3n+5$?
+ $2(2k^{2}+5k+4)+1$
- $2(2k^{2}+5k+4)$
- $4k^{2}+6k+5$
- $2(2k^{2}+3k+2)+1$
! $(2k+1)^{2}+3(2k+1)+5=4k^{2}+4k+1+6k+3+5=4k^{2}+10k+9$. This has the form $2m+1$, so it is odd.

# 1.3 (2) > 1.3.3.3
? Which is the smallest natural number $n \ge 1$ for which $2n+3$ is not a prime number?
= 3
! $n=1$ gives 5 and $n=2$ gives 7, both prime. $n=3$ gives $9=3 \cdot 3$. One counterexample disproves the statement.

# 1.4 > 1.4.2
? Which of the cards $A$, $G$, 7, 4 must be turned over?
@ cards
+ $A$ and 7
- $A$ and 4
- Only $A$
- All four
! $A$ is a vowel, so there must be an even number behind it. Behind 7 there must be no vowel.

# 1.4 > 1.4.1.2
? Why do you not have to turn over the 4?
+ Whatever is behind it, the rule is not broken
- There is certainly a vowel behind it
- The rule says nothing about even numbers
- It is checked when you turn over $G$
! The rule only says something about vowels. With a consonant behind the 4 the rule is not affected, with a vowel it is fulfilled.

# 1.5 (1) > 1.5.3.3
? Which formula says "For every pot there is a lid that fits"?
+ $\forall b\, \exists a: p(a,b)$
- $\exists a\, \forall b: p(a,b)$
- $\forall a\, \exists b: p(a,b)$
- $\exists b\, \forall a: p(a,b)$
! First every pot $b$, then a lid $a$ for it. The lid may be a different one for each pot.

# 1.5 (1) > 1.5.4.2
? What is the negation of "For every pot there is a lid that fits"?
+ $\exists b\, \forall a: \neg p(a,b)$
- $\forall b\, \exists a: \neg p(a,b)$
- $\exists a\, \forall b: \neg p(a,b)$
- $\forall b\, \forall a: \neg p(a,b)$
! Both quantifiers change and the statement is negated: there is a pot that no lid fits on.

# 1.5 (2) > 1.5.4.1
? Which formula says "No lid fits on all pots"?
+ $\forall a\, \exists b: \neg p(a,b)$
- $\forall a\, \forall b: \neg p(a,b)$
- $\exists a\, \exists b: \neg p(a,b)$
- $\exists b\, \forall a: \neg p(a,b)$
! For every lid there is a pot on which it does not fit. That is the same as $\neg \exists a\, \forall b: p(a,b)$.

# 1.5 (2) > 1.5.3.3
? What is the negation of "No lid fits on all pots"?
+ $\exists a\, \forall b: p(a,b)$
- $\forall a\, \forall b: p(a,b)$
- $\forall a\, \exists b: p(a,b)$
- $\exists a\, \exists b: p(a,b)$
! There is a lid that fits on all pots. This is statement (4).

# 1.5 (3) > 1.5.3.3
? Which formula says "There is a lid that does not fit on all pots"?
+ $\exists a\, \exists b: \neg p(a,b)$
- $\exists a\, \forall b: \neg p(a,b)$
- $\forall a\, \exists b: \neg p(a,b)$
- $\neg \exists a\, \exists b: p(a,b)$
! "Not on all pots" means that one pot is missing: $\neg \forall b: p(a,b)$, which is $\exists b: \neg p(a,b)$.

# 1.5 (3) > 1.5.4.1
? What is the negation of "There is a lid that does not fit on all pots"?
+ $\forall a\, \forall b: p(a,b)$
- $\exists a\, \forall b: p(a,b)$
- $\forall a\, \exists b: p(a,b)$
- $\forall a\, \forall b: \neg p(a,b)$
! Every lid fits on every pot.

# 1.5 (4) > 1.5.3.2
? Which formula says "There is a lid that fits on all pots"?
+ $\exists a\, \forall b: p(a,b)$
- $\forall b\, \exists a: p(a,b)$
- $\forall a\, \forall b: p(a,b)$
- $\exists a\, \exists b: p(a,b)$
! One single lid $a$ is chosen before the pots. The order of the quantifiers makes the difference to (1).

# 1.5 (4) > 1.5.4.2
? What is the negation of "There is a lid that fits on all pots"?
+ $\forall a\, \exists b: \neg p(a,b)$
- $\exists a\, \forall b: \neg p(a,b)$
- $\forall a\, \forall b: \neg p(a,b)$
- $\exists b\, \forall a: \neg p(a,b)$
! No lid fits on all pots. So (2) and (4) are the negations of each other.

# 1.6 (1) > 1.6.1.2
? Is $(A \Rightarrow (B \Rightarrow C)) \Rightarrow ((A \Rightarrow B) \Rightarrow (A \Rightarrow C))$ a tautology?
+ Yes. To make it false you need $A=1$, $C=0$ and $B=1$, but then $A \Rightarrow (B \Rightarrow C)$ is false
- No, it is false for $A=1$, $B=1$, $C=0$
- No, it is false for $A=1$, $B=0$, $C=0$
- Yes, because every implication is a tautology
! The right side is false only for $A=1$, $C=0$ and $A \Rightarrow B$ true, so $B=1$. In this row the left side is false too.

# 1.6 (2) > 1.6.1.2
? Is $(\neg A \Rightarrow \neg B) \Rightarrow (B \Rightarrow A)$ a tautology?
+ Yes, the two sides are contrapositions of each other and always have the same value
- No, it is false for $A=0$, $B=1$
- No, it is false for $A=1$, $B=0$
- No, it is false for $A=0$, $B=0$
! $B \Rightarrow A$ is false only for $B=1$, $A=0$. There $\neg A \Rightarrow \neg B$ is $1 \Rightarrow 0$, so it is false too.

# 1.6 (3) > 1.6.1.2
? Is $(C \Rightarrow A) \Rightarrow ((C \Rightarrow B) \Rightarrow (C \Rightarrow (A \lor B)))$ a tautology?
+ Yes. It could be false only for $C=1$, $A=B=0$, but there $C \Rightarrow A$ is false
- No, it is false for $C=1$, $A=B=0$
- No, it is false for $C=0$, $A=B=1$
- No, it is false for $C=1$, $A=1$, $B=0$
! $C \Rightarrow (A \lor B)$ is false only for $C=1$, $A=B=0$. In this row the condition $C \Rightarrow A$ is already false.

# 1.6 (4) > 1.6.1.2
? Is $(A \Rightarrow C) \Rightarrow ((B \Rightarrow C) \Rightarrow ((A \lor B) \Rightarrow C))$ a tautology?
+ Yes. It could be false only if $A \lor B$ is true and $C=0$, but then $A \Rightarrow C$ or $B \Rightarrow C$ is false
- No, it is false for $A=1$, $B=0$, $C=0$
- No, it is false for $A=0$, $B=1$, $C=0$
- No, it is false for $A=B=C=1$
! If $A$ or $B$ is true and $C$ is false, one of the two conditions is false. So the whole statement is true in every row.

# 2.1 (1) > 2.1.2
? Put the proof of $(A \cup B)^{c} = A^{c} \cap B^{c}$ together. What follows from $x \notin A \cup B$?
+ $x \notin A$ and $x \notin B$
- $x \notin A$ or $x \notin B$
- $x \in A$ and $x \in B$
- $x \in A^{c}$ or $x \in B^{c}$
! $\neg (x \in A \lor x \in B)$ is the same as $x \notin A \land x \notin B$. That means $x \in A^{c} \cap B^{c}$. All steps also work backwards.

# 2.1 (2) > 2.1.2
? In the proof of $(A \cap B)^{c} = A^{c} \cup B^{c}$: what follows from $x \notin A \cap B$?
+ $x \notin A$ or $x \notin B$
- $x \notin A$ and $x \notin B$
- $x \in A$ or $x \in B$
- $x \in A^{c} \cap B^{c}$
! $\neg (x \in A \land x \in B)$ is the same as $x \notin A \lor x \notin B$. So $x \in A^{c} \cup B^{c}$.

# 2.1 (3) > 2.1.2
? Which logical rule proves $(A \cap B) \cup C = (A \cup C) \cap (B \cup C)$?
+ $(a \land b) \lor c$ is equivalent to $(a \lor c) \land (b \lor c)$
- $(a \land b) \lor c$ is equivalent to $(a \land c) \lor (b \land c)$
- $\neg (a \land b)$ is equivalent to $\neg a \lor \neg b$
- $(a \land b) \land c$ is equivalent to $a \land (b \land c)$
! Write $a$ for $x \in A$, $b$ for $x \in B$ and $c$ for $x \in C$. This is the distributive law.

# 2.1 (4) > 2.1.5.2
? $A \cup B = A \cup C$ and $A \cap B = A \cap C$. Let $x \in B$ and $x \in A$. How do you get $x \in C$?
+ $x \in A \cap B = A \cap C$, so $x \in C$
- $x \in A \cup B = A \cup C$, so $x \in C$
- $x \in A$, so $x \in C$
- $B = C$, so $x \in C$
! In this case $x$ lies in both sets, so you use the intersections. From $x \in A \cup C$ alone you could not exclude that $x$ lies only in $A$.

# 2.1 (4) > 2.1.5.3
? $A \cup B = A \cup C$ and $A \cap B = A \cap C$. Let $x \in B$ and $x \notin A$. How do you get $x \in C$?
+ $x \in A \cup B = A \cup C$, and $x \notin A$, so $x \in C$
- $x \in A \cap B = A \cap C$, so $x \in C$
- $x \notin A$, so $x \in C$
- This case is impossible
! Now you use the unions. The two cases together give $B \subseteq C$. If you exchange $B$ and $C$, you get $C \subseteq B$.

# 2.2 (1) > 2.2.2.2
? What is the negation of $\forall x \in \mathbb{R}: x^{2} \ge 0$?
+ $\exists x \in \mathbb{R}: x^{2} < 0$
- $\forall x \in \mathbb{R}: x^{2} < 0$
- $\exists x \in \mathbb{R}: x^{2} \le 0$
- $\exists x \in \mathbb{R}: x^{2} \ge 0$
! "For all" becomes "there is", and the opposite of $\ge$ is $<$.

# 2.2 (2) > 2.2.2.3
? What is the negation of $\exists x \in \mathbb{Z}: x^{2} = 2$ without $\neg$ and $\ne$?
+ $\forall x \in \mathbb{Z}: x^{2} < 2 \lor x^{2} > 2$
- $\forall x \in \mathbb{Z}: x^{2} < 2 \land x^{2} > 2$
- $\exists x \in \mathbb{Z}: x^{2} < 2 \lor x^{2} > 2$
- $\forall x \in \mathbb{Z}: x^{2} = 2$
! "Not equal to 2" means smaller or larger than 2.

# 2.2 (3) > 2.2.1.2
? What is the negation of $\exists x \in \mathbb{R}\, \forall y \in \mathbb{R}: x > 0 \Rightarrow y \le 1$?
+ $\forall x \in \mathbb{R}\, \exists y \in \mathbb{R}: x > 0 \land y > 1$
- $\forall x \in \mathbb{R}\, \exists y \in \mathbb{R}: x > 0 \Rightarrow y > 1$
- $\forall x \in \mathbb{R}\, \exists y \in \mathbb{R}: x \le 0 \land y > 1$
- $\exists x \in \mathbb{R}\, \forall y \in \mathbb{R}: x > 0 \land y > 1$
! An implication is false when the condition is true and the conclusion is false. So its negation is an "and".

# 2.2 (4) > 2.2.2.3
? What is the negation of $\forall x \in \mathbb{R}\, \exists y \in \mathbb{Z}: x+y = 0$ without $\neg$ and $\ne$?
+ $\exists x \in \mathbb{R}\, \forall y \in \mathbb{Z}: x+y < 0 \lor x+y > 0$
- $\exists x \in \mathbb{R}\, \exists y \in \mathbb{Z}: x+y < 0 \lor x+y > 0$
- $\forall x \in \mathbb{R}\, \forall y \in \mathbb{Z}: x+y < 0 \lor x+y > 0$
- $\exists x \in \mathbb{R}\, \forall y \in \mathbb{Z}: x+y < 0 \land x+y > 0$
! Both quantifiers change, and "not equal to 0" becomes "smaller or larger than 0". The negation is true, for example for $x=0.5$.

# 2.3 (1) > 2.3.2.1
? How do you write $\exists x: x \in A \land x \in B$ with set operations only?
+ $A \cap B \ne \emptyset$
- $A \cap B = \emptyset$
- $A \cup B \ne \emptyset$
- $A \subseteq B$
! There is an element in both sets, so the intersection is not empty.

# 2.3 (2) > 2.3.3.2
? How do you write $\forall x: x \in A \Rightarrow x \notin B$ with set operations only?
+ $A \cap B = \emptyset$
- $A \cap B \ne \emptyset$
- $A \subseteq B$
- $A \setminus B = \emptyset$
! No element of $A$ lies in $B$, so the sets have no common element. $A \subseteq B^{c}$ says the same.

# 2.3 (3) > 2.3.2.1
? How do you write $\exists x: x \in A \land x \notin B$ with set operations only?
+ $A \setminus B \ne \emptyset$
- $A \setminus B = \emptyset$
- $B \setminus A \ne \emptyset$
- $A \cap B = \emptyset$
! There is an element of $A$ outside $B$. So $A$ is not a subset of $B$.

# 2.3 (4) > 2.1.1.2
? How do you write $\forall x: (x \in A \land x \in B) \Rightarrow x \in C$ with set operations only?
+ $A \cap B \subseteq C$
- $A \cup B \subseteq C$
- $C \subseteq A \cap B$
- $A \cap B \cap C = \emptyset$
! "And" gives the intersection, and the implication for all $x$ gives the subset.

# 2.4 (1) > 2.4.3.2
? Is $P(A \cap B) = P(A) \cap P(B)$ true?
+ Yes: $X \subseteq A \cap B$ holds exactly when $X \subseteq A$ and $X \subseteq B$
- No, only $\subseteq$ holds
- No, for $A=\{1\}$, $B=\{2\}$ the right side is empty
- Yes, because $P(A)=P(B)$
! The two conditions say the same about $X$. For $A=\{1\}$, $B=\{2\}$ both sides are $\{\emptyset\}$.

# 2.4 (2) > 2.4.3.3
? Which counterexample shows that $P(A) \cup P(B) = P(A \cup B)$ is false?
+ $A=\{1\}$, $B=\{2\}$: $\{1,2\}$ lies only on the right side
- $A=\{1\}$, $B=\{2\}$: $\emptyset$ lies only on the right side
- $A=B=\{1\}$: $\{1\}$ lies only on the left side
- $A=\{1\}$, $B=\{1,2\}$: $\{1,2\}$ lies only on the right side
! $\{1,2\}$ is a subset of $A \cup B$, but neither of $A$ nor of $B$.

# 2.4 (3) > 2.4.2.2
? How do you prove $P(A) \subseteq P(B) \Rightarrow A \subseteq B$ in one step?
+ $A \in P(A) \subseteq P(B)$, so $A \subseteq B$
- $\emptyset \in P(A)$ and $\emptyset \in P(B)$, so $A \subseteq B$
- $P(A)$ has more elements than $A$
- It is false: $A=\{1\}$, $B=\{2\}$
! $A$ is a subset of itself, so it is an element of $P(A)$. Then it lies in $P(B)$, and that means $A \subseteq B$.

# 2.4 (4) > 2.4.3.4
? Why is $P(A \setminus B) = P(A) \setminus P(B)$ always false?
+ $\emptyset$ lies in $P(A \setminus B)$, but not in $P(A) \setminus P(B)$
- $A$ lies in $P(A \setminus B)$, but not in $P(A)$
- $P(A) \setminus P(B)$ is always empty
- $P(A \setminus B)$ has no elements
! The empty set is a subset of every set. It lies in $P(B)$ too, so it is removed on the right side.

# 2.5 (1) > 2.5.2.2
? Which statement defines that $f\colon X \to Y$ is injective?
+ $\forall x_{1},x_{2} \in X: f(x_{1})=f(x_{2}) \Rightarrow x_{1}=x_{2}$
- $\forall x_{1},x_{2} \in X: x_{1}=x_{2} \Rightarrow f(x_{1})=f(x_{2})$
- $\forall y \in Y\, \exists x \in X: f(x)=y$
- $\exists x_{1},x_{2} \in X: f(x_{1})=f(x_{2})$
! Equal images come only from equal inputs. The other direction holds for every function.

# 2.5 (1) > 2.5.2.3
? Which statement defines that $f\colon X \to Y$ is surjective?
+ $\forall y \in Y\, \exists x \in X: f(x)=y$
- $\exists x \in X\, \forall y \in Y: f(x)=y$
- $\forall x \in X\, \exists y \in Y: f(x)=y$
- $\exists y \in Y\, \forall x \in X: f(x)=y$
! Every target value is reached. The version with $\forall x\, \exists y$ holds for every function.

# 2.5 (1) > 2.5.2.4
? Which statement defines that $f\colon X \to Y$ is bijective?
+ For every $y \in Y$ there is exactly one $x \in X$ with $f(x)=y$
- For every $x \in X$ there is exactly one $y \in Y$ with $f(x)=y$
- For every $y \in Y$ there is at least one $x \in X$ with $f(x)=y$
- For every $y \in Y$ there is at most one $x \in X$ with $f(x)=y$
! At least one is surjective, at most one is injective. Both together give exactly one.

# 2.5 (2) > 2.5.3.1
? $f\colon \mathbb{R}\to \mathbb{R}$, $f(x)=2x+1$, and $k\colon \mathbb{R}\to \mathbb{R}$, $k(x)=x^{3}$. Which properties do they have?
+ Both are bijective
- Both are only injective
- $f$ is bijective, $k$ is only surjective
- $f$ is only injective, $k$ is bijective
! You can solve for $x$ in exactly one way: $x=\frac{y-1}{2}$ and $x=\sqrt[3]{y}$, also for negative $y$.

# 2.5 (2) > 2.5.2.2
? $g\colon \mathbb{R}\to \mathbb{R}$, $g(x)=x^{2}$. Which properties does it have?
+ Neither injective nor surjective
- Injective, but not surjective
- Surjective, but not injective
- Bijective
! $g(1)=g(-1)$, and no square is negative.

# 2.5 (2) > 2.5.2.4
? $h\colon \mathbb{Z}\to \mathbb{Z}$, $h(n)=2n$. Which properties does it have?
+ Injective, but not surjective
- Surjective, but not injective
- Bijective
- Neither injective nor surjective
! From $2n=2m$ follows $n=m$. The odd numbers are not reached.

# 2.5 (3) > 2.5.4
? Which function of the exercise is not injective, and which two inputs show it?
+ $g(x)=x^{2}$ with $-1$ and $1$
- $h(n)=2n$ with $1$ and $2$
- $k(x)=x^{3}$ with $-1$ and $1$
- $f(x)=2x+1$ with $0$ and $1$
! $g(-1)=g(1)=1$. The other three functions send different inputs to different values.

# 2.5 (4) > 2.5.5
? Which target values are not reached?
+ $-1$ by $g(x)=x^{2}$ and $1$ by $h(n)=2n$
- $0$ by $g(x)=x^{2}$ and $2$ by $h(n)=2n$
- $-1$ by $k(x)=x^{3}$ and $1$ by $h(n)=2n$
- $1$ by $f(x)=2x+1$ and $-1$ by $g(x)=x^{2}$
! $x^{2}=-1$ has no real solution, and $2n=1$ has no integer solution. $f$ and $k$ reach every real number.

# 2.6 (1) > 2.6.2.1
? $f$ and $g$ are injective, and $g(f(x))=g(f(y))$. How does the proof go on?
+ $f(x)=f(y)$, because $g$ is injective. Then $x=y$, because $f$ is injective
- $f(x)=f(y)$, because $f$ is injective. Then $x=y$, because $g$ is injective
- $x=y$, because $g$ is surjective
- $g=f$, so $x=y$
! You take away the outer function first. $g$ is the outer one.

# 2.6 (2) > 2.6.2.2
? $f$ and $g$ are surjective, and $c \in C$. How do you find $a \in A$ with $g(f(a))=c$?
+ First $b \in B$ with $g(b)=c$, then $a \in A$ with $f(a)=b$
- First $a \in A$ with $f(a)=c$, then $b=g(a)$
- Take $a=c$
- First $b \in B$ with $f(b)=c$, then $a=g(b)$
! You go backwards: first through $g$ from $C$ to $B$, then through $f$ from $B$ to $A$.

# 2.6 (3) > 2.6.3.2
? $g \circ f$ is injective. Is $f$ injective?
+ Yes: from $f(x)=f(y)$ follows $g(f(x))=g(f(y))$, so $x=y$
- No: $f$ could be constant
- Yes: because $g$ must be injective too
- No: $f(x)=x$ is a counterexample
! If $f$ sent two inputs to the same value, $g$ could not separate them again.

# 2.6 (4) > 2.6.5
? $g \circ f$ is surjective. Is $f$ surjective?
@ maps_surjective
+ No. In the drawing $g \circ f$ reaches 5, but $f$ does not reach 1 and 3
- Yes, every value of $C$ is reached, so every value of $B$ too
- No. In the drawing $g$ is not surjective
- Yes, because $f$ is injective
! The drawing shows $f(1)=2$ and $g(x)=5$. Only $g$ must be surjective.

# 3.1 > 3.1.4
? $R_{1}=\{(1,1),(2,2),(3,3),(4,4),(1,2),(2,1)\}$ on $M=\{1,2,3,4\}$. Which properties does it have?
@ relation_r1
+ Reflexive, symmetric and transitive
- Reflexive and symmetric, but not transitive
- Reflexive and transitive, but not symmetric
- Only reflexive
! All four pairs $(x,x)$ are there and $(1,2)$ has its partner $(2,1)$. The chains $(1,2),(2,1)$ and $(2,1),(1,2)$ need $(1,1)$ and $(2,2)$, which are there.

# 3.1 > 3.1.2.4
? $R_{2}=\{(1,2),(2,3),(1,3)\}$ on $M=\{1,2,3,4\}$. Which properties does it have?
@ relation_r2
+ Only transitive
- Transitive and symmetric
- Reflexive and transitive
- None of the three
! The only chain is $(1,2),(2,3)$, and $(1,3)$ is there. $(1,1)$ and $(2,1)$ are missing.

# 3.1 > 3.1.4
? $R_{3}=\{(1,2),(2,1),(3,4)\}$ on $M=\{1,2,3,4\}$. Which properties does it have?
@ relation_r3
+ None of the three
- Only symmetric
- Only transitive
- Symmetric and transitive
! $(1,1)$ is missing for reflexive and also for transitive, because of $(1,2),(2,1)$. $(4,3)$ is missing for symmetric.

# 3.1 > 3.1.3
? $R_{4}=\emptyset$ on $M=\{1,2,3,4\}$. Which properties does it have?
+ Symmetric and transitive, but not reflexive
- Reflexive, symmetric and transitive
- None of the three
- Only reflexive
! $(1,1)$ is missing, so it is not reflexive. The other two only say something about pairs that are there, and there are none.

# 3.2 (1) > 3.2.2.1
? $aRb$ holds exactly when 3 divides $a-b$. Why is $R$ reflexive?
+ $a-a=0=3 \cdot 0$
- $a-b=b-a$
- 3 divides every $a$
- $a-a=3$
! 0 is a multiple of 3, so $aRa$ holds for every integer $a$.

# 3.2 (1) > 3.2.3
? $aRb$ holds, so $a-b=3k$. Why does $bRa$ hold too?
+ $b-a=3 \cdot (-k)$
- $b-a=3k$
- $b=a$
- $b+a=3k$
! With $k$ also $-k$ is an integer. So $R$ is symmetric.

# 3.2 (1) > 3.2.3
? $aRb$ and $bRc$ hold, so $a-b=3k$ and $b-c=3l$. How do you show $aRc$?
+ $a-c=(a-b)+(b-c)=3(k+l)$
- $a-c=(a-b)-(b-c)=3(k-l)$
- $a-c=(a-b)(b-c)=9kl$
- $a-c=3$
! In the sum $b$ disappears. So $R$ is transitive, and all three properties together make it an equivalence relation.

# 3.2 (2) > 3.2.4.2
? What is $[0]$?
+ $\{\ldots,-6,-3,0,3,6,\ldots\}$
- $\{0\}$
- $\{0,1,2\}$
- $\{0,3,6,\ldots\}$
! $aR0$ means that 3 divides $a-0=a$. So $[0]$ contains all multiples of 3, the negative ones too.

# 3.2 (3) > 3.2.5
? How many different equivalence classes are there?
= 3
! They are $[0]$, $[1]$ and $[2]$, one for each remainder after dividing by 3. $[3]$ is $[0]$ again.

# 3.3 (1) > 3.3.1.2
? What does the base case $n=1$ look like for $1+2+\ldots +n=\frac{n(n+1)}{2}$?
+ $1=\frac{1 \cdot 2}{2}$
- $1+2=\frac{2 \cdot 3}{2}$
- $0=\frac{0 \cdot 1}{2}$
- $1=\frac{1+1}{2} \cdot 2$
! For $n=1$ the left side is only 1, and the right side is $\frac{2}{2}=1$.

# 3.3 (1) > 3.3.2.3
? $1+2+\ldots +n=\frac{n(n+1)}{2}$ holds for one $n$. What does the step to $n+1$ look like?
+ $\frac{n(n+1)}{2}+(n+1)=\frac{(n+1)(n+2)}{2}$
- $\frac{n(n+1)}{2}+n=\frac{(n+1)(n+2)}{2}$
- $\frac{n(n+1)}{2}+1=\frac{(n+1)(n+2)}{2}$
- $\frac{(n+1)(n+2)}{2}+(n+1)=\frac{n(n+1)}{2}$
! The new number in the sum is $n+1$. Then you factor it out: $(n+1)(\frac{n}{2}+1)$.

# 3.3 (2) > 3.3.2.2
? Which number comes to $1+3+5+\ldots +(2n-1)$ in the step from $n$ to $n+1$?
+ $2n+1$
- $2n-1$
- $2n+2$
- $n+1$
! Put $n+1$ into $2n-1$: $2(n+1)-1=2n+1$.

# 3.3 (2) > 3.3.2.4
? How does the induction step for $1+3+5+\ldots +(2n-1)=n^{2}$ end?
+ $n^{2}+2n+1=(n+1)^{2}$
- $n^{2}+2n-1=(n+1)^{2}$
- $n^{2}+1=(n+1)^{2}$
- $n^{2}+2n+1=n^{2}$
! By the hypothesis the old sum is $n^{2}$. With the new number $2n+1$ this is the binomial formula.

# 3.4 (1) > 3.4.1.1
? Why is "$a$ divides $b$" reflexive on $\mathbb{N}$?
+ $a=1 \cdot a$
- $a=a \cdot 0$
- $a-a=0$
- 1 divides every number
! $a$ divides $b$ means $b=ka$ with a natural number $k$. For $b=a$ you take $k=1$.

# 3.4 (1) > 3.4.1.1
? $a$ divides $b$ and $b$ divides $c$: $b=ka$ and $c=lb$. Why does $a$ divide $c$?
+ $c=(lk)a$
- $c=(l+k)a$
- $c=a$
- $c=\frac{l}{k}a$
! Put $b=ka$ into $c=lb$. So the relation is transitive.

# 3.4 (2) > 3.4.1.2
? Is "$a$ divides $b$" symmetric on $\mathbb{N}$?
+ No, 1 divides 2, but 2 does not divide 1
- Yes, because $a$ divides $a$
- No, 2 divides 4 and 4 divides 2
- Yes, from $b=ka$ follows $a=kb$
! One counterexample is enough.

# 3.4 (3) > 3.4.1.4
? Is "$a$ divides $b$" antisymmetric on $\mathbb{N}=\{1,2,3,\ldots\}$?
+ Yes: from $b=ka$ and $a=lb$ follows $kl=1$, so $k=l=1$ and $a=b$
- No: 1 divides 2, but 2 does not divide 1
- Yes: because it is not symmetric
- No: 2 divides 2
! Two natural numbers with the product 1 are both 1. Not symmetric is not the same as antisymmetric.

# 3.4 (4) > 3.4.3
? Is "$a$ divides $b$" on $\mathbb{N}$ an equivalence relation or an order relation?
+ An order relation: reflexive, antisymmetric and transitive
- An equivalence relation: reflexive, symmetric and transitive
- Both
- Neither
! It is not symmetric, so it is no equivalence relation. The three properties of an order relation are shown in (1) and (3).

# 3.5 (1) > 3.4.2.1
? Which three properties must you show for $x \le y$ on $\mathbb{R}$?
+ Reflexive, antisymmetric and transitive
- Reflexive, symmetric and transitive
- Injective, surjective and transitive
- Symmetric, antisymmetric and transitive
! $x \le x$ always holds. From $x \le y$ and $y \le x$ follows $x=y$. From $x \le y$ and $y \le z$ follows $x \le z$.

# 3.5 (2) > 3.5.2.3
? $(x_{1},y_{1})S(x_{2},y_{2})$ means $x_{1} \le x_{2}$ and $y_{1} \le y_{2}$. How do you show that $S$ is antisymmetric?
+ From both directions follows $x_{1}=x_{2}$ and $y_{1}=y_{2}$, so the pairs are equal
- From both directions follows only $x_{1}=x_{2}$
- $x_{1} \le x_{2}$ or $y_{1} \le y_{2}$ always holds
- $x_{1} \le x_{1}$ and $y_{1} \le y_{1}$
! You use (1) for each component. Reflexive and transitive work in the same way.

# 3.5 (3) > 3.5.3.2
? Which example shows that not all elements of $\mathbb{R}^{2}$ are comparable with respect to $S$?
+ $(0,1)$ and $(1,0)$
- $(0,0)$ and $(1,1)$
- $(1,2)$ and $(1,3)$
- $(2,2)$ and $(2,2)$
! $0 \le 1$, but $1 \le 0$ is false. In the other direction it is the same. So $S$ is not a total order.

# 3.6 > 3.6.3.1
? What are the base case and the induction hypothesis for $2^{n} \ge n+1$?
+ $2^{1}=2 \ge 2$, and $2^{n} \ge n+1$ holds for one $n$
- $2^{1}=2 \ge 1$, and $2^{n+1} \ge n+2$ holds for one $n$
- $2^{1}=2 \ge 2$, and $2^{n} \ge n+1$ holds for all $n$
- $2^{2}=4 \ge 3$, and $2^{n} \ge 2n$ holds for one $n$
! The hypothesis is the statement for one fixed $n$. The statement for $n+1$ must still be shown.

# 3.6 > 3.6.2
? How does the induction step for $2^{n} \ge n+1$ go?
+ $2^{n+1}=2 \cdot 2^{n} \ge 2(n+1)=2n+2 \ge n+2$
- $2^{n+1}=2^{n}+1 \ge n+2$
- $2^{n+1}=2 \cdot 2^{n} \ge n+1$
- $2^{n+1} \ge 2n \ge n+2$
! You replace $2^{n}$ with the hypothesis. The end $n+2$ is $(n+1)+1$.

# 3.6 > 3.6.3.1
? How does the induction step for the stronger statement $2^{n} \ge 2n$ go?
+ $2^{n+1}=2 \cdot 2^{n} \ge 2 \cdot 2n=2n+2n \ge 2n+2$, because $n \ge 1$
- $2^{n+1}=2 \cdot 2^{n} \ge 2n+1$
- $2^{n+1}=2^{n}+2 \ge 2n+2$, because $n \ge 0$
- $2^{n+1} \ge 2^{n} \ge 2n+2$
! The goal is $2(n+1)=2n+2$. For $n \ge 1$ we have $2n \ge 2$. The base case is $2^{1}=2 \ge 2$.

# 4.1 (1) > 4.1.2.1
? $a_{0}=1$, $a_{n+1}=3a_{n}$. Which explicit formula fits?
+ $a_{n}=3^{n}$
- $a_{n}=3n$
- $a_{n}=3^{n}-1$
- $a_{n}=3^{n+1}$
! The sequence is 1, 3, 9, 27, … With each step comes the factor 3, and $3^{0}=1$.

# 4.1 (1) > 4.1.2.3
? How does the induction step for $a_{n}=3^{n}$ go?
+ $a_{n+1}=3a_{n}=3 \cdot 3^{n}=3^{n+1}$
- $a_{n+1}=a_{n}+3=3^{n}+3$
- $a_{n+1}=3^{n}+3^{n}=3^{n+1}$
- $a_{n+1}=3^{n} \cdot n$
! You use the recursion, then the hypothesis $a_{n}=3^{n}$. The base case is $a_{0}=1=3^{0}$.

# 4.1 (2) > 4.1.3.4
? $b_{0}=1$, $b_{n+1}=3b_{n}+2$. Which explicit formula fits?
+ $b_{n}=2 \cdot 3^{n}-1$
- $b_{n}=3^{n}+2$
- $b_{n}=3^{n}+2n$
- $b_{n}=2 \cdot 3^{n}+1$
! The sequence is 1, 5, 17, 53. The formula gives $2-1$, $6-1$, $18-1$, $54-1$.

# 4.1 (2) > 4.1.1.2
? $b_{0}=1$, $b_{n+1}=3b_{n}+2$. What is $b_{3}$?
= 53
! $b_{1}=5$, $b_{2}=17$ and $b_{3}=3 \cdot 17+2=53$.

# 4.1 (3) > 4.1.3.4
? $b_{n+1}=3b_{n}+2$ with any starting value $b_{0}$. Which formula holds?
+ $b_{n}=(b_{0}+1) \cdot 3^{n}-1$
- $b_{n}=b_{0} \cdot 3^{n}+2$
- $b_{n}=3^{n}+b_{0}$
- $b_{n}=(b_{0}+2) \cdot 3^{n}$
! $b_{n}+1$ gets the factor 3 in every step: $b_{n+1}+1=3b_{n}+3=3(b_{n}+1)$. For $b_{0}=1$ you get (2).

# 4.1 (3) > 4.1.3.2
? For which starting value $b_{0}$ does $b_{n+1}=3b_{n}+2$ always stay the same?
= -1
! $b=3b+2$ gives $b=-1$. In the formula the factor $b_{0}+1$ is then 0.

# 4.2 > 4.2.1.2
? Which map is a bijection $\mathbb{N} \to 2\mathbb{N}=\{2,4,6,\ldots\}$?
+ $n \mapsto 2n$
- $n \mapsto n+2$
- $n \mapsto n^{2}$
- $n \mapsto \frac{n}{2}$
! Every even number is reached exactly once. So $2\mathbb{N}$ is as large as $\mathbb{N}$.

# 4.2 > 4.2.2.2
? $\mathbb{Z}$ is listed as $0, 1, -1, 2, -2, \ldots$ with 0 at position 1. At which position is $-3$?
@ integers
= 7
! The list is 0, 1, $-1$, 2, $-2$, 3, $-3$. Every integer gets exactly one position, so $\mathbb{Z}$ is countable.

# 4.2 > 4.2.2.3
? How do you show with the Cantor–Bernstein–Schröder theorem that $\mathbb{Q}$ is countable?
+ With an injective map $\mathbb{N} \to \mathbb{Q}$ and an injective map $\mathbb{Q} \to \mathbb{Z} \times \mathbb{N}$, where $\mathbb{Z} \times \mathbb{N}$ is countable
- With a surjective map $\mathbb{Q} \to \mathbb{N}$ alone
- By showing that $\mathbb{Q}$ is a subset of $\mathbb{R}$
- By listing all rational numbers by size
! Send a reduced fraction $\frac{p}{q}$ to $(p,q)$. Injective maps in both directions give a bijection. A list by size is impossible, because between two fractions there is always another one.

# 4.2 > 4.2.3.2
? $X$ is countably infinite. Is $X \times \{1,2,3\}$ countably infinite?
+ Yes, list $(x_{1},1),(x_{1},2),(x_{1},3),(x_{2},1),\ldots$
- No, it is three times as large as $X$
- No, only $X \times \{1\}$ is countable
- Yes, because it is finite
! For each element of $X$ come three pairs. Every pair gets a position in the list.

# 4.2 > 4.2.4
? $X$ and $Y$ are countably infinite. Is $X \cup Y$ countably infinite?
+ Yes, take $x_{1},y_{1},x_{2},y_{2},\ldots$ and leave out repetitions
- Only if $X$ and $Y$ have no common elements
- No, the list of $X$ never ends, so $Y$ cannot follow
- No, the union is uncountable
! You take turns between the two lists. Common elements are simply counted once.

# 4.2 > 4.2.2.2
? $X$ is countably infinite. Is $P(X)$ countably infinite?
+ No, $\operatorname{card}(X) < \operatorname{card}(P(X))$, so $P(X)$ is uncountable
- Yes, every subset can be listed
- Yes, because $X$ is countable
- No, $P(X)$ is finite
! This is Cantor's theorem (Aufgabe 4). Only the set of all finite subsets would be countable.

# 4.3 (1) > 4.3.1
? What are the first six terms $F_{0}$ to $F_{5}$?
+ 0, 1, 1, 2, 3, 5
- 1, 1, 2, 3, 5, 8
- 0, 1, 2, 3, 5, 8
- 0, 1, 1, 2, 4, 6
! Each term is the sum of the two before it, and it starts with 0 and 1.

# 4.3 (2) > 4.3.3.1
? The induction for $F_{n}=\frac{\varphi^{n}-\psi^{n}}{\sqrt{5}}$ needs which base cases?
+ $n=0$ and $n=1$, because the recursion goes back two steps
- Only $n=0$
- Only $n=1$
- $n=0$, $n=1$ and $n=2$, because $F_{2}$ is the sum
! $\frac{1-1}{\sqrt{5}}=0$ and $\frac{\varphi-\psi}{\sqrt{5}}=\frac{\sqrt{5}}{\sqrt{5}}=1$.

# 4.3 (2) > 4.3.4
? In the induction step stands $\varphi^{n+1}+\varphi^{n}$. Why is this $\varphi^{n+2}$?
+ $\varphi^{n}(\varphi+1)=\varphi^{n} \cdot \varphi^{2}$
- $\varphi^{n+1}+\varphi^{n}=\varphi^{2n+1}$
- Because $\varphi=1$
- $\varphi^{n}(\varphi-1)=\varphi^{n} \cdot \varphi^{2}$
! $\varphi+1=\varphi^{2}$. For $\psi$ it is the same, so $F_{n+2}=F_{n+1}+F_{n}$ fits the formula.

# 4.3 (3) > 4.3.2.2
? Which equation do $\varphi$ and $\psi$ both satisfy?
+ $x^{2}=x+1$
- $x^{2}=x-1$
- $x^{2}=5$
- $x^{2}+x=1$
! The solutions of $x^{2}-x-1=0$ are $\frac{1 \pm \sqrt{5}}{2}$. The powers of both numbers therefore follow the same recursion as $F_{n}$.

# 4.4 (1) > 4.4.2.1
? $\operatorname{card}(A) \le \operatorname{card}(B)$ gives an injective map $f\colon A \to B$. Which map shows $\operatorname{card}(P(A)) \le \operatorname{card}(P(B))$?
+ $X \mapsto f(X)=\{f(x) : x \in X\}$
- $X \mapsto B \setminus X$
- $x \mapsto \{f(x)\}$
- $X \mapsto B$
! It sends subsets of $A$ to subsets of $B$. The map $x \mapsto \{f(x)\}$ starts in $A$, not in $P(A)$.

# 4.4 (1) > 4.4.2.1
? Why is the map $X \mapsto f(X)$ on the subsets injective if $f$ is injective?
+ If $x$ lies in $X$ but not in $Y$, then $f(x)$ lies in $f(X)$ but not in $f(Y)$
- Because $f(X)$ always has more elements than $X$
- Because every subset of $B$ is reached
- Because $f(X)=X$
! If $f(x)$ were in $f(Y)$, there would be $y \in Y$ with $f(y)=f(x)$, so $y=x$. That is a contradiction to $x \notin Y$.

# 4.4 (2) > 4.4.3.2
? Which map shows $\operatorname{card}(A) \le \operatorname{card}(P(A))$?
+ $a \mapsto \{a\}$
- $a \mapsto A$
- $a \mapsto \emptyset$
- $a \mapsto A \setminus A$
! Different elements give different sets with one element, so the map is injective.

# 4.4 (2) > 4.4.3.3
? Suppose $f\colon A \to P(A)$ is surjective. Which set leads to the contradiction?
+ $D=\{a \in A : a \notin f(a)\}$
- $D=\{a \in A : a \in f(a)\}$
- $D=f(A)$
- $D=A$
! If $D=f(d)$, then $d \in D$ holds exactly when $d \notin f(d)=D$. That is impossible.

# 4.4 (3) > 4.4.5
? Why is there no largest cardinality?
+ For every set $M$, $P(M)$ has a larger one
- For every set $M$, $M \cup \{1\}$ has a larger one
- Because $\mathbb{R}$ is uncountable
- Because every set is finite
! With (2), $\operatorname{card}(M) < \operatorname{card}(P(M))$ holds for every $M$. For infinite sets one more element is not enough.

# 4.5 (1) > 4.5.1.2
? Which finite subset of $\mathbb{N}$ belongs to $f \in M$?
+ $\{n \in \mathbb{N} : f(n)=1\}$
- $\{n \in \mathbb{N} : f(n)=0\}$
- $\{f(1),f(2),\ldots\}$
- $\{0,1\}$
! $f(n)=0$ holds for almost all $n$, so only finitely many places have the value 1. This gives a bijection between $M$ and the finite subsets.

# 4.5 (2) > 4.5.2.1
? Which map shows that $M$ is countably infinite?
+ $f \mapsto \sum_{n} f(n) \cdot 2^{n-1}$, the number with these binary digits
- $f \mapsto f(1)$
- $f \mapsto \sum_{n} f(n)$
- $f \mapsto$ the largest $n$ with $f(n)=1$
! The sum is finite, because almost all values are 0. Every number in $\mathbb{N}_{0}$ has exactly one binary form, so it is a bijection.

# 4.5 (3) > 4.5.3.2
? Is the set of all maps $\mathbb{N} \to \{0,1\}$ countable too?
+ No, it corresponds to $P(\mathbb{N})$, which is uncountable
- Yes, each map has only the values 0 and 1
- Yes, because $M$ is a part of it
- No, because it is finite
! For every list $f_{1},f_{2},\ldots$ the map $g(n)=1-f_{n}(n)$ is missing. That is Cantor's diagonal argument.

# 4.6 > 4.6.2.2
? For which step does the proof about the horses fail?
+ From $n=1$ to $n+1=2$
- For the base case $n=1$
- From $n=2$ to $n+1=3$
- For very large $n$ only
! One horse always has one colour, so the base case is right. From 2 horses on, the argument would work.

# 4.6 > 4.6.2.3
? What exactly is the mistake?
+ The common set has $n-1=0$ horses for $n=1$, so nothing connects $F_{1}$ and $F_{2}$
- The induction hypothesis must not be used twice
- The base case should have been $n=0$
- You must not leave out a horse
! $F_{1}=F_{2}$ needs a horse that belongs to both groups. With two horses there is none.

# 5.1 (1) > 5.1.1.4
? Is $(\mathbb{N},+)$ with $\mathbb{N}=\{1,2,3,\ldots\}$ a group?
+ No, there is no neutral element, and so no inverses
- Yes, the neutral element is 0
- Yes, addition is associative
- No, $1+1$ does not lie in $\mathbb{N}$
! 0 would be neutral, but it is not in $\mathbb{N}$. Even with 0 the inverses would be missing.

# 5.1 (2) > 5.1.5
? Is $(\mathbb{Q}\setminus \{0\},\cdot)$ a group?
+ Yes, the neutral element is 1, and the inverse of $\frac{p}{q}$ is $\frac{q}{p}$
- Yes, the neutral element is 0
- No, 2 has no inverse
- No, the product could be 0
! A product of two numbers that are not 0 is not 0. Multiplication is associative.

# 5.1 (3) > 5.1.1.5
? Is $(\mathbb{Z}\setminus \{0\},\cdot)$ a group?
+ No, the neutral element is 1, but 2 has no inverse
- Yes, the neutral element is 1
- No, there is no neutral element
- No, multiplication is not associative
! $\frac{1}{2}$ is not an integer. Only 1 and $-1$ have inverses.

# 5.1 (4) > 5.1.2.2
? Is $(\mathbb{R},\max)$ a group?
+ No, there is no neutral element, because there is no smallest real number
- No, max is not associative
- Yes, the neutral element is 0
- Yes, the neutral element is $-1$
! $\max(e,x)=x$ for all $x$ would need a real number $e$ with $e \le x$ for all $x$. There is no smallest real number.

# 5.1 (5) > 5.1.2.2
? Is $(\mathbb{N},\max)$ with $\mathbb{N}=\{1,2,3,\ldots\}$ a group?
+ No, 1 is neutral, but 2 has no inverse
- No, there is no neutral element
- Yes, 1 is neutral and every number is its own inverse
- No, max is not associative
! $\max(2,x)=1$ has no solution, because the maximum is at least 2.

# 5.1 (6) > 5.1.2.3
? Which element of $(P(A),\cap)$ is neutral?
+ $A$
- $\emptyset$
- Every one-element set
- There is none
! $X \cap A = X$ for every $X \subseteq A$.

# 5.1 (6) > 5.1.3
? Is $(P(A),\cap)$ a group if $A \ne \emptyset$?
+ No, $\emptyset$ has no inverse, because $\emptyset \cap X = \emptyset \ne A$
- Yes, every set is its own inverse
- No, $\cap$ is not associative
- Yes, the inverse of $X$ is $A \setminus X$
! $X \cap (A \setminus X)=\emptyset$, but the neutral element is $A$. Only for $A=\emptyset$ it is a group with one element.

# 5.2 (1) > 5.2.1.2
? Why do at least two of 28 students have their birthday in the same month?
+ There are only 12 months, and $28 > 12$
- Because $28 = 2 \cdot 14$
- Because a month has at least 28 days
- It is only very probable
! That is the pigeonhole principle: the months are the boxes. There are even at least 3 in one month, because $28 > 2 \cdot 12$.

# 5.2 (2) > 5.2.1.3
? How many students guarantee at least three birthdays in the same month?
= 25
! 24 students can be spread with exactly 2 in every month. The next one makes a third.

# 5.2 (3) > 5.2.1.1
? Do at least two of the 28 students have their birthday on the same day of the week?
+ Yes, there are only 7 days, so there are even at least 4 on one day
- Yes, but 3 on the same day are not certain
- No, 28 is a multiple of 7
- Only if nobody was born on a Sunday
! $28 > 7$. With at most 3 on each day there could be only 21 students.

# 5.2 (4) > 5.2.2.3
? 12 flavours, three scoops, the order does not matter, and flavours may repeat. How many possibilities are there?
= 364
! Combinations with repetition: $C(12+3-1,3)=C(14,3)=\frac{14 \cdot 13 \cdot 12}{6}=364$.

# 5.2 (5) > 5.2.2.2
? How many possibilities have three different flavours out of 12?
= 220
! $C(12,3)=\frac{12 \cdot 11 \cdot 10}{6}=220$.

# 5.2 (6) > 5.2.3
? How many possibilities have at most two scoops of the same flavour?
= 352
! Only the 12 cones with three equal scoops are excluded: $364-12=352$.

# 5.3 (1) > 5.3.2.3
? Is $2\mathbb{Z} \subseteq \mathbb{Z}$ a subgroup with addition?
+ Yes: $0 \in 2\mathbb{Z}$, sums of even numbers are even, and $-2k=2(-k)$ is even
- No, 1 is missing
- No, the inverse of 2 is $\frac{1}{2}$
- Yes, because $2\mathbb{Z}$ is infinite
! The neutral element of addition is 0, not 1. The inverse of 2 is $-2$.

# 5.3 (2) > 5.3.4
? Is $\mathbb{N} \subseteq \mathbb{Z}$ a subgroup with addition?
+ No, the inverse $-1$ of 1 is not in $\mathbb{N}$
- Yes, sums of natural numbers are natural numbers
- No, sums can lie outside $\mathbb{N}$
- Yes, because $\mathbb{N}$ is a subset of $\mathbb{Z}$
! It is closed under addition, but the inverses are missing.

# 5.3 (3) > 5.3.2.3
? Is $\mathbb{Q}\setminus \{0\} \subseteq \mathbb{R}\setminus \{0\}$ a subgroup with multiplication?
+ Yes: 1 lies in it, and products and inverses of fractions that are not 0 are such fractions
- No, 0 is missing
- No, $\sqrt{2}$ is missing
- No, $1+(-1)=0$ does not lie in it
! The operation is multiplication, so sums do not matter. A subgroup does not have to contain everything.

# 5.3 (4) > 5.3.3.3
? The set in (4) is a part of $\mathbb{C}$. Take $\{z \in \mathbb{C} : |z|=1\}$. Is it a subgroup of $(\mathbb{C} \setminus \{0\},\cdot)$?
+ Yes, $|zw|=|z||w|=1$ and $|z^{-1}|=1$
- No, $1+1$ does not lie in it
- No, 0 is missing
- No, $i$ has no inverse in it
! The operation is multiplication, so sums do not matter. The inverse of $i$ is $-i$, which also has modulus 1.

# 5.4 (1) > 5.4.7.2
? What is $(\mathbb{Z},+,\cdot)$?
+ A ring with 1, but not a field, because 2 has no multiplicative inverse
- A field
- Not a ring, because 2 has no additive inverse
- A ring without a multiplicative neutral element
! The additive neutral element is 0, the multiplicative one is 1, and the additive inverse of $a$ is $-a$.

# 5.4 (2) > 5.4.7.2
? What is $(\mathbb{Q},+,\cdot)$?
+ A field: every $a \ne 0$ has the inverse $\frac{1}{a}$
- A ring, but not a field, because 0 has no inverse
- Not a ring
- A ring without a multiplicative neutral element
! In a field only the elements except 0 need a multiplicative inverse. The neutral elements are 0 and 1, and the additive inverse of $a$ is $-a$.

# 5.4 (3) > 5.4.5
? What is $(2\mathbb{Z},+,\cdot)$?
+ A ring without a multiplicative neutral element
- A field
- A ring with the multiplicative neutral element 2
- Not a ring, because $2 \cdot 2$ is not in it
! $2 \cdot 2 = 4 \ne 2$, so 2 is not neutral, and 1 is not even. 0 is the additive neutral element and $-a$ the additive inverse.

# 5.4 (4) > 5.4.4
? Why is $(\mathbb{N}_{0},\max,+)$ not a ring? Here max is the "addition".
+ 0 is neutral for max, but 1 has no inverse: $\max(1,x)=0$ has no solution
- max has no neutral element
- $+$ is not associative
- max is not commutative
! The maximum with 1 is at least 1. A ring needs an additive inverse for every element.

# 5.4 (5) > 5.4.4
? Why is $(P(A),\cup,\cap)$ with $A \ne \emptyset$ not a ring?
+ $\emptyset$ is neutral for $\cup$, but $A$ has no inverse: $A \cup X = \emptyset$ has no solution
- $\cup$ has no neutral element
- $\cap$ has no neutral element
- The distributive law does not hold
! A union with $A$ is never empty. The neutral element for $\cap$ is $A$, and the distributive law does hold.

# 5.5 (1) > 5.5.3.2
? How do you prove $1>0$ in an ordered field $K$?
+ $1 \ne 0$ and $1=1 \cdot 1$ is a square, so it is positive
- 1 is the smallest natural number
- $1-0=1$
- $1>0$ is an axiom of every field
! Or by contradiction: if $1<0$, then $-1>0$, and $(-1)(-1)=1$ would be positive.

# 5.5 (2) > 5.5.3.1
? You prove $a^{2} \ge 0$ for all $a \in K$. What do you use in the case $a<0$?
+ $a^{2}=(-a)(-a)$ with $-a>0$
- $a^{2}=-(a \cdot a)$
- $a^{2}>a$
- $a^{2}=2a$
! The product of two positive elements is positive. The cases $a>0$ and $a=0$ are direct.

# 5.5 (3) > 5.5.1.2
? You have $a>0$ and $b>0$ in $K$. How do you get $ab>0$?
+ Multiply $0<a$ by the positive $b$: $0 \cdot b<ab$
- Add $b$ to $0<a$: $b<a+b$
- Divide $a$ by $b$
- Use $ab=(-a)b$
! Multiplying by a positive element keeps the order, and $0 \cdot b=0$.

# 5.6 (1) > 5.6.2
? How many six-digit PINs with the digits 0 to 9 are there?
= 1000000
! 10 possibilities for each of the 6 places: $10^{6}$.

# 5.6 (2) > 5.6.3
? How many six-digit PINs contain only different digits?
= 151200
! $10 \cdot 9 \cdot 8 \cdot 7 \cdot 6 \cdot 5=151200$.

# 5.6 (3) > 5.6.4.1
? How many six-digit PINs contain exactly two different digits?
= 2790
! $C(10,2)=45$ pairs of digits. With one pair there are $2^{6}=64$ PINs, minus the 2 with only one digit: $45 \cdot 62=2790$.

# 5.7 (1) > 5.2.2.2
? How many ways are there to choose a team of four out of 15 people?
= 1365
! $C(15,4)=\frac{15 \cdot 14 \cdot 13 \cdot 12}{24}=1365$.

# 5.7 (2) > 5.7.2.1
? How many ways are there to choose a team of four and a team of three out of 15 people?
+ $C(15,4) \cdot C(11,3)=225225$
- $C(15,4) + C(15,3)=1820$
- $C(15,4) \cdot C(15,3)=621075$
- $C(15,7)=6435$
! After the team of four only 11 people are left. The two choices belong together, so you multiply.

# 5.7 (3) > 5.7.3.2
? How many ways are there to divide all 15 people into three teams of five without numbers?
+ $\frac{15!}{5!\,5!\,5!\,3!}=126126$
- $\frac{15!}{5!\,5!\,5!}=756756$
- $C(15,5)=3003$
- $3 \cdot C(15,5)=9009$
! $C(15,5) \cdot C(10,5) \cdot C(5,5)=756756$ counts every division $3!=6$ times, because the teams have no numbers.

# 6.1 (1) > 6.1.2.3
? Which calculation gives $S(5,3)$?
+ $\frac{1}{6}(3^{5}-3 \cdot 2^{5}+3 \cdot 1^{5})$
- $\frac{1}{6}(3^{5}+3 \cdot 2^{5}+3 \cdot 1^{5})$
- $\frac{1}{3}(3^{5}-2^{5}+1^{5})$
- $\frac{1}{5!}(5^{3}-4^{3}+3^{3})$
! The signs change, and $C(3,2)=C(3,1)=3$. In front stands $\frac{1}{3!}$.

# 6.1 (1) > 6.1.3.2
? Five different balls, three identical boxes, no box empty. How many distributions are there?
= 25
! $S(5,3)=\frac{1}{6}(243-96+3)=\frac{150}{6}=25$.

# 6.1 (2) > 6.1.3.3
? Five different balls, three identical boxes, and boxes may stay empty. How many distributions are there?
= 41
! One, two or three boxes are used: $S(5,1)+S(5,2)+S(5,3)=1+15+25=41$.

# 6.2 (1) > 6.2.3.1
? $p$ divides $a$ and $c$, but not $b$. Does $p$ divide $b+c$?
+ Never
- Always
- Exactly when $p$ divides $a$
- Only if $b=c$
! If $p$ divided $b+c$, it would also divide $(b+c)-c=b$. That is a contradiction.

# 6.2 (2) > 6.2.1.1
? $p$ divides $a$ and $c$, but not $b$. Does $p$ divide $kbc$?
+ Always, because $p$ divides $c$
- Only if $p$ divides $k$
- Never, because $p$ does not divide $b$
- Only if $p$ divides $kb$
! $c=pm$, so $kbc=p \cdot (kbm)$. One factor that is divisible is enough.

# 6.2 (3) > 6.2.1.1
? $p$ divides $a$ and $c$, but not $b$. Does $p$ divide $a+bc$?
+ Always, because $p$ divides $a$ and $bc$
- Never, because $p$ does not divide $b$
- Only if $p$ divides $a+b$
- Only if $b=1$
! Both parts of the sum are multiples of $p$.

# 6.2 (4) > 6.2.1.1
? $p$ divides $a$ and $c$, but not $b$. Does $p$ divide $ka+lc$?
+ Always, for all $k$ and $l$
- Only if $p$ divides $k$ and $l$
- Only if $k=l$
- Never
! $ka$ and $lc$ are both multiples of $p$, so their sum is one too.

# 6.2 (5) > 6.2.3.2
? $p$ divides $a$ and $c$, but not $b$. When does $p$ divide $ka+lb$?
+ Exactly when $p$ divides $l$
- Always
- Never
- Exactly when $p$ divides $k$
! $ka$ is always divisible, so $lb$ must be too. $p$ is prime and does not divide $b$, so it must divide $l$.

# 6.2 (6) > 6.2.3.3
? $p$ divides $a$ and $c$, but not $b$. When does $p$ divide $kb+lb$?
+ Exactly when $p$ divides $k+l$
- Only when $p$ divides $k$ and $l$
- Never
- Always
! $kb+lb=(k+l)b$. For $k=1$ and $l=p-1$ it works although $p$ divides neither of them.

# 6.3 > 6.3.2.2
? For the proof of $S(n,k)=S(n-1,k-1)+kS(n-1,k)$ you look at the element $n$. Which two cases are there?
+ $n$ is alone in its set, or $n$ is together with others
- $n$ is even, or $n$ is odd
- $n=k$, or $n>k$
- $n$ is in the set with 1, or not
! Exactly one of the two cases holds for each partition, so you add the numbers.

# 6.3 > 6.3.4.1
? In the proof $\{n\}$ is a set of its own. How many partitions into $k$ sets are there in this case?
+ $S(n-1,k-1)$
- $S(n-1,k)$
- $k \cdot S(n-1,k-1)$
- $S(n,k-1)$
! The other $n-1$ elements form the other $k-1$ sets.

# 6.3 > 6.3.3.2
? In the proof $n$ is together with other elements. Where does the factor $k$ in $kS(n-1,k)$ come from?
+ The other $n-1$ elements form $k$ sets, and $n$ can go into each of them
- There are $k$ elements
- The $k$ sets can be put in any order
- $n$ can be exchanged with $k$ other elements
! $S(n-1,k)$ counts the partitions without $n$. For each of them there are $k$ places for $n$.

# 6.4 > 6.4.2.1
? $x$ students take chemistry and physics. Which equation do you get with inclusion–exclusion?
+ $100=80+10+30-5-10-x+2$
- $100=80+10+30-5-10-x-2$
- $100=80+10+30-5-10-x$
- $100=80+10+30+5+10+x-2$
! Add the single subjects, subtract the pairs, and add those with all three subjects.

# 6.4 > 6.4.4.1
? How many students take chemistry and physics?
= 7
! $100=107-x$, so $x=7$.

# 6.5 > 6.5.3.1
? $m$ students, $n$ seats. $j$ chosen students sit on their old seats again. In how many ways can the other $m-j$ sit down?
+ $\frac{(n-j)!}{(n-m)!}$
- $\frac{n!}{(n-m)!}$
- $(m-j)!$
- $C(n,j)$
! $n-j$ seats are free for $m-j$ students: $(n-j)(n-j-1) \ldots (n-m+1)$.

# 6.5 > 6.5.5
? Which formula counts the arrangements in which nobody sits on the same seat as before?
+ $\sum_{j=0}^{m}(-1)^{j}C(m,j)\frac{(n-j)!}{(n-m)!}$
- $\sum_{j=0}^{m}C(m,j)\frac{(n-j)!}{(n-m)!}$
- $\sum_{j=0}^{m}(-1)^{j}C(n,j)(n-j)!$
- $\frac{n!}{(n-m)!}-m$
! From all arrangements you subtract those with one old seat, add those with two, and so on.

# 6.5 > 6.5.4
? Test the formula: how many arrangements are there for $m=2$ students and $n=3$ seats?
@ seats_3
= 3
! $\frac{3!}{1!}-2 \cdot \frac{2!}{1!}+\frac{1!}{1!}=6-4+1=3$.

# 6.6 (1) > 6.6.3.1
? How do you write 42 in the binary system?
= 101010
! $42=32+8+2$. Dividing by 2 gives the remainders 0, 1, 0, 1, 0, 1, read from below.

# 6.6 (2) > 6.6.3.2
? How do you write 42 in the ternary system?
= 1120
! $42=1 \cdot 27+1 \cdot 9+2 \cdot 3+0 \cdot 1$.

# 6.6 (3) > 6.6.3.2
? How do you write 42 in the base-5 system?
= 132
! $42=1 \cdot 25+3 \cdot 5+2 \cdot 1$.

# 7.1 (1) > 7.1.1.4
? $z=1+i$. What are the conjugate and the modulus?
@ complex_z
+ $1-i$ and $\sqrt{2}$
- $-1-i$ and $\sqrt{2}$
- $1-i$ and 2
- $-1+i$ and 1
! The conjugate changes the sign of the imaginary part. $|z|=\sqrt{1^{2}+1^{2}}$.

# 7.1 (1) > 7.1.1.5
? $z=1+i$. What is $z^{-1}$?
+ $\frac{1}{2}-\frac{1}{2}i$
- $1-i$
- $\frac{1}{2}+\frac{1}{2}i$
- $-1-i$
! $z^{-1}=\frac{\overline{z}}{|z|^{2}}=\frac{1-i}{2}$.

# 7.1 (1) > 7.1.2.4
? $z=1+i$. What is $z^{4}$?
= -4
! $z^{2}=1+2i-1=2i$ and $z^{4}=(2i)^{2}=-4$.

# 7.1 (2) > 7.1.2.2
? What are the polar coordinates of $z=1+i$?
@ complex_z
+ $r=\sqrt{2}$, $\varphi=\frac{\pi}{4}$
- $r=2$, $\varphi=\frac{\pi}{4}$
- $r=\sqrt{2}$, $\varphi=\frac{\pi}{2}$
- $r=1$, $\varphi=\frac{\pi}{4}$
! $r=|z|=\sqrt{2}$, and real and imaginary part are equal and positive, so the angle is 45°.

# 7.1 (2) > 7.1.2.3
? What does multiplying a nonzero complex number by $z=1+i$ do?
+ It turns the number by 45° and stretches it by $\sqrt{2}$
- It turns the number by 90° and stretches it by 2
- It moves the number by 1 to the right and 1 up
- It mirrors the number at the real axis
! Moduli are multiplied and angles are added. Moving by $1+i$ would be an addition.

# 7.1 (3) > 7.1.3.2
? What are the solutions of $w^{2}-2w+2=0$ in $\mathbb{C}$?
+ $1+i$ and $1-i$
- $-1+i$ and $-1-i$
- $1+2i$ and $1-2i$
- $2+i$ and $2-i$
! $(w-1)^{2}=-1$, so $w-1=\pm i$.

# 7.1 (3) > 7.1.3.2
? How do you split $w^{2}-2w+2$ into linear factors?
+ $(w-1-i)(w-1+i)$
- $(w+1+i)(w+1-i)$
- $(w-1)(w-2)$
- $(w-i)(w+i)$
! Every solution $w_{0}$ gives the factor $w-w_{0}$.

# 7.2 (1) > 7.2.2.1
? Is $U=\{(x,y,z) : x-2y+z=0\}$ a subspace of $\mathbb{R}^{3}$?
+ Yes, it contains $(0,0,0)$, and sums and multiples fulfil the equation again
- No, $(1,1,1)$ does not lie in it
- No, because of the factor $-2$
- Only if $y=0$
! The equation is linear with 0 on the right side. $(1,1,1)$ does lie in it: $1-2+1=0$.

# 7.2 (1) > 7.2.2.3
? Which of $V=\{x+y=0,\ z=0\}$ and $W=\{x+y+z=1\}$ is a subspace of $\mathbb{R}^{3}$?
+ Only $V$, because $(0,0,0)$ does not lie in $W$
- Only $W$, because $V$ has two conditions
- Both
- Neither of them
! $0+0+0=0 \ne 1$. $V$ is given by two linear equations with 0 on the right side.

# 7.2 (2) > 7.2.4
? Which is a basis of $U=\{x-2y+z=0\}$?
+ $(2,1,0),(-1,0,1)$
- $(1,-2,1)$
- $(2,1,0),(1,0,1)$
- $(1,0,0),(0,1,0),(0,0,1)$
! $x=2y-z$, so $(x,y,z)=y(2,1,0)+z(-1,0,1)$. The dimension is 2.

# 7.2 (2) > 7.2.4
? Which is a basis of $V=\{x+y=0,\ z=0\}$, and what is its dimension?
+ $(1,-1,0)$, dimension 1
- $(1,1,0)$, dimension 1
- $(1,-1,0),(0,0,1)$, dimension 2
- $(1,0,0),(0,1,0)$, dimension 2
! $y=-x$ and $z=0$, so $(x,y,z)=x(1,-1,0)$.

# 7.3 (1) > 7.3.1.2
? What are the solutions of $z^{2}+4=0$ in $\mathbb{C}$?
+ $2i$ and $-2i$
- $2$ and $-2$
- $4i$ and $-4i$
- There are none
! $(2i)^{2}=4 \cdot (-1)=-4$, and $(-2i)^{2}$ is the same.

# 7.3 (2) > 7.1.3.1
? What are the solutions of $z^{2}-2z+5=0$?
+ $1+2i$ and $1-2i$
- $1+i$ and $1-i$
- $-1+2i$ and $-1-2i$
- $2+i$ and $2-i$
! $(z-1)^{2}=-4$, so $z-1=\pm 2i$.

# 7.3 (2) > 7.1.3.2
? How do you split $z^{2}-2z+5$ into linear factors?
+ $(z-1-2i)(z-1+2i)$
- $(z+1+2i)(z+1-2i)$
- $(z-1)(z-5)$
- $(z-2i)(z+2i)$
! Every solution $z_{0}$ gives the factor $z-z_{0}$.

# 7.3 (3) > 7.3.2.3
? $z^{3}=8i$. Which modulus do all solutions have, and what is the smallest angle?
+ $r=2$ and $\varphi=30°$
- $r=2$ and $\varphi=90°$
- $r=8$ and $\varphi=30°$
- $r=\sqrt{8}$ and $\varphi=45°$
! $8i$ has modulus 8 and angle 90°. So $r=\sqrt[3]{8}$ and $\varphi=90°:3$.

# 7.3 (3) > 7.3.2.3
? $z^{3}=8i$. Which angles do the three solutions have?
+ 30°, 150° and 270°
- 30°, 60° and 90°
- 30°, 120° and 210°
- 0°, 120° and 240°
! The solutions are $360°:3=120°$ apart.

# 7.3 (4) > 7.3.4
? What are the solutions of $z^{3}=8i$ in the form $a+ib$?
+ $\sqrt{3}+i$, $-\sqrt{3}+i$ and $-2i$
- $\sqrt{3}+i$, $\sqrt{3}-i$ and $-2i$
- $1+\sqrt{3}i$, $-1+\sqrt{3}i$ and $-2$
- $2i$, $-2i$ and $2$
! $2(\cos 30°+i\sin 30°)=\sqrt{3}+i$, with 150° the real part is negative, and with 270° only $-2i$ is left.

# 7.4 (1) > 7.2.3.2
? $v_{1}=(1,1,0)$, $v_{2}=(0,1,1)$, $v_{3}=(1,2,1)$. Are they linearly independent?
+ No, $v_{3}=v_{1}+v_{2}$
- Yes, no vector is a multiple of another
- No, $v_{3}=2v_{1}$
- Yes, three vectors in $\mathbb{R}^{3}$ are always independent
! $(1,1,0)+(0,1,1)=(1,2,1)$. That no vector is a multiple of another is not enough with three vectors.

# 7.4 (2) > 7.4.2.1
? $v_{1}=(1,1,0)$, $v_{2}=(0,1,1)$, $v_{3}=(1,2,1)$. What is a basis of their span?
+ $v_{1},v_{2}$, the dimension is 2
- $v_{1},v_{2},v_{3}$, the dimension is 3
- $v_{3}$, the dimension is 1
- $v_{1}$, the dimension is 1
! $v_{3}$ adds nothing new. $v_{1}$ and $v_{2}$ are independent.

# 7.4 (3) > 7.4.3.1
? How do you write $(2,3,1)$ with $v_{1}=(1,1,0)$ and $v_{2}=(0,1,1)$?
+ $2v_{1}+v_{2}$
- $v_{1}+2v_{2}$
- $3v_{1}-v_{2}$
- It does not lie in the span
! The first component gives the factor 2, the third one the factor 1. The middle fits: $2+1=3$.

# 7.4 (4) > 7.4.4.2
? Which vector extends $v_{1}=(1,1,0)$, $v_{2}=(0,1,1)$ to a basis of $\mathbb{R}^{3}$?
+ $(1,0,0)$
- $(1,2,1)$
- $(2,3,1)$
- $(1,0,-1)$
! The other three lie in the span: $(1,2,1)=v_{1}+v_{2}$, $(2,3,1)=2v_{1}+v_{2}$ and $(1,0,-1)=v_{1}-v_{2}$.

# 7.5 (1) > 7.5.2.1
? Are $(1,0)$ and $(2,1)$ linearly independent? Use $\alpha(1,0)+\beta(2,1)=(0,0)$.
+ Yes, $\beta=0$ and then $\alpha=0$
- No, $\alpha=2$ and $\beta=-1$ is a solution
- No, both have a component 1 or 2
- Yes, because $\alpha=\beta=0$ is one solution
! The second component gives $\beta=0$, the first one $\alpha+2\beta=0$. That 0 is one solution is always true. It must be the only one.

# 7.5 (2) > 7.5.2.1
? Are $(1,2,3)$ and $(2,4,6)$ linearly independent?
+ No, $2 \cdot (1,2,3)-(2,4,6)=(0,0,0)$
- Yes, they are different
- Yes, two vectors in $\mathbb{R}^{3}$ are always independent
- No, $(1,2,3)+(2,4,6)=(0,0,0)$
! One is a multiple of the other, so there is a solution with factors that are not 0.

# 7.5 (3) > 7.5.2.4
? Are $(1,0,1)$, $(0,1,1)$ and $(1,1,2)$ linearly independent?
+ No, $(1,0,1)+(0,1,1)-(1,1,2)=(0,0,0)$
- Yes, only $\alpha=\beta=\gamma=0$ solves the equation
- No, one of them is twice another one
- Yes, there are as many vectors as components
! The third vector is the sum of the other two.

# 7.5 (4) > 7.5.1
? Are $(1,0,0)$, $(0,1,0)$ and $(0,0,1)$ linearly independent?
+ Yes, from $(\alpha,\beta,\gamma)=(0,0,0)$ follows $\alpha=\beta=\gamma=0$
- No, their sum is $(1,1,1)$
- No, they contain too many zeros
- Only the first two are
! The linear combination is $(\alpha,\beta,\gamma)$. This is the standard basis of $\mathbb{R}^{3}$.

# 7.6 (1) > 7.6.1.2
? "$v_{1},v_{2},v_{3}$ independent $\Rightarrow v_{1},v_{2}$ independent." True or false?
+ True: from $\alpha v_{1}+\beta v_{2}=0$ follows $\alpha v_{1}+\beta v_{2}+0v_{3}=0$, so $\alpha=\beta=0$
- False: $v_{1}$ could be a multiple of $v_{2}$
- True: because two vectors are always independent
- False: $v_{1},v_{2},v_{1}+v_{2}$ is a counterexample
! Every part of an independent family is independent.

# 7.6 (2) > 7.5.4
? "$v_{1},v_{2}$ independent $\Rightarrow v_{1},v_{2},v_{1}+v_{2}$ independent." True or false?
+ False: $1v_{1}+1v_{2}-1(v_{1}+v_{2})=0$
- True: $v_{1}+v_{2}$ is not a multiple of $v_{1}$
- True: a sum is always something new
- False: $v_{1}+v_{2}=0$
! The third vector is a linear combination of the other two, so the three are always dependent.

# 7.6 (3) > 7.6.1.4
? "$v_{1},v_{2},v_{3}$ span $V$ $\Rightarrow$ they form a basis." Which counterexample fits?
+ $V=\mathbb{R}^{2}$ with $(1,0),(0,1),(1,1)$
- $V=\mathbb{R}^{3}$ with $(1,0,0),(0,1,0),(0,0,1)$
- $V=\mathbb{R}^{3}$ with $(1,0,0),(0,1,0),(1,1,0)$
- There is none, the statement is true
! They span $\mathbb{R}^{2}$, but they are dependent. The three vectors with third component 0 do not span $\mathbb{R}^{3}$.

# 7.6 (4) > 7.6.2.1
? "Every vector space has a basis." True or false?
+ True, also for infinite dimension
- False, $\{0\}$ has no basis
- False, only finite-dimensional spaces have one
- True, but only for $\mathbb{R}^{n}$
! The basis of $\{0\}$ is the empty set. For infinite dimension the proof uses Zorn's lemma.

# 7.6 (5) > 7.6.2.2
? "All bases of a finite-dimensional space have the same number of elements." True or false?
+ True, this number is the dimension
- False, a basis can always be extended
- False, $\mathbb{R}^{2}$ has a basis with three vectors
- True, because there is only one basis
! There are many bases, but all have the same size. Otherwise the dimension would not be well defined.

# 7.6 (6) > 7.5.2.1
? "If $v_{1},v_{2}$ are dependent, one is a multiple of the other." True or false?
+ True: in $\alpha v_{1}+\beta v_{2}=0$ one factor is not 0, and you can divide by it
- False: $(1,2)$ and $(2,4)$ are a counterexample
- True, and it also holds for three vectors
- False: $v_{1}=0$ is a counterexample
! If $\alpha \ne 0$, then $v_{1}=-\frac{\beta}{\alpha}v_{2}$. For $v_{1}=0$ we have $v_{1}=0 \cdot v_{2}$. With three vectors it is wrong, see (2).

# 8.1 (1) > 8.1.2.1
? $p_{1}=1+x$, $p_{2}=x+x^{2}$, $p_{3}=1+x^{2}$. Which system do you get from $\alpha p_{1}+\beta p_{2}+\gamma p_{3}=0$?
+ $\alpha+\gamma=0$, $\alpha+\beta=0$, $\beta+\gamma=0$
- $\alpha+\beta=0$, $\beta+\gamma=0$, $\alpha+\beta+\gamma=0$
- $\alpha=0$, $\alpha+\beta=0$, $\gamma=0$
- $\alpha+\beta+\gamma=0$ only
! You compare the coefficients of $1$, $x$ and $x^{2}$.

# 8.1 (1) > 8.1.4
? The system for $p_{1},p_{2},p_{3}$ has only the solution $\alpha=\beta=\gamma=0$. Why do they form a basis of $P_{2}$?
+ They are independent, and three independent vectors are enough, because $\dim P_{2}=3$
- They are independent, and $\dim P_{2}=2$
- Every independent family is a basis
- Each of them has degree at most two
! $1,x,x^{2}$ is a basis of $P_{2}$, so the dimension is 3.

# 8.1 (2) > 8.1.5
? What are the coordinates of $p=2+3x+4x^{2}$ with respect to $p_{1}=1+x$, $p_{2}=x+x^{2}$, $p_{3}=1+x^{2}$?
+ $(\frac{1}{2},\frac{5}{2},\frac{3}{2})$
- $(2,3,4)$
- $(\frac{3}{2},\frac{5}{2},\frac{1}{2})$
- $(\frac{5}{2},\frac{1}{2},\frac{3}{2})$
! $\alpha+\gamma=2$, $\alpha+\beta=3$, $\beta+\gamma=4$. Adding all gives $\alpha+\beta+\gamma=\frac{9}{2}$, and then you subtract each equation.

# 8.1 (3) > 8.1.1.3
? With the basis $1,x,x^{2}$: what are the coordinates of $p_{1}$, $p_{2}$, $p_{3}$ and $p=2+3x+4x^{2}$?
+ $(1,1,0)$, $(0,1,1)$, $(1,0,1)$, $(2,3,4)$
- $(1,1,0)$, $(1,1,0)$, $(1,1,0)$, $(2,3,4)$
- $(1,0,0)$, $(0,1,0)$, $(0,0,1)$, $(2,3,4)$
- $(1,1,0)$, $(0,1,1)$, $(1,0,1)$, $(4,3,2)$
! In this basis the coordinates are simply the coefficients in the order $1,x,x^{2}$.

# 8.2 (1) > 8.2.1
? How do you show that $f(x,y,z)=(x+y,y+z)$ is linear?
+ $f(v+w)=f(v)+f(w)$ and $f(\lambda v)=\lambda f(v)$ for all $v,w$ and $\lambda$
- $f(0,0,0)=(0,0)$ is enough
- $f(1,1,1)=(2,2)$ is enough
- $f(v \cdot w)=f(v) \cdot f(w)$
! $f(0)=0$ is necessary, but not enough. Here both components are sums of multiples of $x,y,z$.

# 8.2 (2) > 8.2.3.1
? $f\colon \mathbb{R}^{3}\to \mathbb{R}^{2}$, $f(x,y,z)=(x+y,y+z)$. Is it injective or surjective?
+ Surjective, but not injective
- Injective, but not surjective
- Both
- Neither
! $f(a,0,b)=(a,b)$ reaches everything. $f(1,-1,1)=(0,0)=f(0,0,0)$.

# 8.2 (3) > 8.2.2.1
? What is a basis of the kernel of $f(x,y,z)=(x+y,y+z)$?
+ $(1,-1,1)$
- $(1,1,1)$
- $(1,-1,0),(0,1,-1)$
- $(1,0,-1)$
! $y=-x$ and $z=-y=x$. So the kernel has dimension 1.

# 8.2 (3) > 8.2.4.1
? What are the image of $f(x,y,z)=(x+y,y+z)$ and the check of the dimensions?
+ $\operatorname{im} f=\mathbb{R}^{2}$ with the basis $(1,0),(0,1)$, and $1+2=3$
- $\operatorname{im} f$ has the basis $(1,1)$, and $2+1=3$
- $\operatorname{im} f=\mathbb{R}^{3}$, and $0+3=3$
- $\operatorname{im} f=\mathbb{R}^{2}$, and $1+2=2$
! $f(1,0,0)=(1,0)$ and $f(0,0,1)=(0,1)$ span the image.

# 8.3 (1) > 7.4.4.1
? $u_{1}=(1,0,1,0)$, $u_{2}=(0,1,1,0)$. Which vectors extend them to a basis of $\mathbb{R}^{4}$?
+ $(0,0,1,0)$ and $(0,0,0,1)$
- $(1,1,2,0)$ and $(0,0,0,1)$
- $(1,0,0,0)$ and $(0,0,1,0)$
- $(1,-1,0,0)$ and $(0,0,1,0)$
! With them you get all standard vectors: $u_{1}-(0,0,1,0)=(1,0,0,0)$ and $u_{2}-(0,0,1,0)=(0,1,0,0)$. $(1,1,2,0)=u_{1}+u_{2}$ is dependent, and without $(0,0,0,1)$ the last component is always 0.

# 8.3 (2) > 8.3.2.1
? $W_{1}=\{(x,y,0,0)\}$, $W_{2}=\{(0,y,z,0)\}$. What is a basis of $W_{1}\cap W_{2}$?
+ $(0,1,0,0)$, dimension 1
- $(0,1,1,0)$, dimension 1
- $(1,0,0,0),(0,0,1,0)$, dimension 2
- It is $\{0\}$, dimension 0
! In both spaces only the second component is free.

# 8.3 (2) > 8.3.2.2
? $W_{1}=\{(x,y,0,0)\}$, $W_{2}=\{(0,y,z,0)\}$. What is a basis of $W_{1}+W_{2}$?
+ $(1,0,0,0),(0,1,0,0),(0,0,1,0)$, dimension 3
- $(1,0,0,0),(0,0,1,0)$, dimension 2
- All four standard vectors, dimension 4
- $(1,1,1,0)$, dimension 1
! The sums are all vectors $(x,y,z,0)$.

# 8.3 (3) > 8.3.4.1
? How do you check the dimension formula for $W_{1}$ and $W_{2}$?
+ $\dim(W_{1}+W_{2})=2+2-1=3$
- $\dim(W_{1}+W_{2})=2+2=4$
- $\dim(W_{1}+W_{2})=2+2+1=5$
- $\dim(W_{1}+W_{2})=2 \cdot 2-2=2$
! $\dim W_{1}+\dim W_{2}-\dim(W_{1}\cap W_{2})$. The common dimension would be counted twice.

# 8.3 (4) > 8.3.3
? Is the sum $W_{1}+W_{2}$ direct?
+ No, $W_{1}\cap W_{2}$ contains $(0,1,0,0)$
- Yes, $W_{1} \ne W_{2}$
- Yes, the dimension formula holds
- No, $W_{1}+W_{2} \ne \mathbb{R}^{4}$
! A sum is direct only if the intersection is $\{0\}$. Then every vector could be split in only one way.

# 8.4 (1) > 8.4.2.1
? $f(x,y)=(2x,2y)$, $g(x,y)=(x+1,y)$. What are $f(1,2)$ and $g(1,2)$?
+ $(2,4)$ and $(2,2)$
- $(2,4)$ and $(2,3)$
- $(2,2)$ and $(2,4)$
- $(3,4)$ and $(1,2)$
! $f$ doubles both components, $g$ adds 1 only to the first one.

# 8.4 (2) > 8.2.1
? How do you show that $f(x,y)=(2x,2y)$ is linear?
+ $2(v+w)=2v+2w$ and $2(\lambda v)=\lambda(2v)$
- $f(1,2)=(2,4)$
- $f(0,0)=(0,0)$
- $f(v+w)=f(v) \cdot f(w)$
! $f(v)=2v$. You need both rules for all vectors. One example or the zero vector is not enough.

# 8.4 (3) > 8.4.1.1
? Is $g(x,y)=(x+1,y)$ linear?
+ No, $g(0,0)=(1,0) \ne (0,0)$
- Yes, $g(0,0)=(0,0)$
- Yes, it only moves the plane
- No, $g(1,2)=(2,2)$
! Every linear map sends the zero vector to the zero vector.

# 8.5 (1) > 8.5.2.1
? $u_{1}=(1,1)$, $u_{2}=(1,-1)$. How do you write $(x,y)$ as a linear combination?
+ $\frac{x+y}{2}u_{1}+\frac{x-y}{2}u_{2}$
- $xu_{1}+yu_{2}$
- $\frac{x-y}{2}u_{1}+\frac{x+y}{2}u_{2}$
- $(x+y)u_{1}+(x-y)u_{2}$
! $\alpha+\beta=x$ and $\alpha-\beta=y$. Add and subtract the equations.

# 8.5 (2) > 8.5.1.1
? $h(u_{1})=(1,0)$ and $h(u_{2})=(0,1)$. What is $h(x,y)$?
+ $(\frac{x+y}{2},\frac{x-y}{2})$
- $(x+y,x-y)$
- $(x,y)$
- $(\frac{x-y}{2},\frac{x+y}{2})$
! $h$ is linear, so $h(x,y)=\frac{x+y}{2}(1,0)+\frac{x-y}{2}(0,1)$.

# 8.5 (3) > 8.5.4.2
? What is the inverse map $h^{-1}(a,b)$?
+ $(a+b,a-b)$
- $(\frac{a+b}{2},\frac{a-b}{2})$
- $(a-b,a+b)$
- $(a,b)$
! $h^{-1}(1,0)=u_{1}$ and $h^{-1}(0,1)=u_{2}$, so $h^{-1}(a,b)=au_{1}+bu_{2}$. Because it exists and $h$ is linear, $h$ is an isomorphism.

# 8.5 (4) > 8.5.3.2
? What are the images of $(1,0)$ and $(0,1)$ under $h$, and why do they form a basis?
+ $(\frac{1}{2},\frac{1}{2})$ and $(\frac{1}{2},-\frac{1}{2})$; an isomorphism sends a basis to a basis
- $(1,1)$ and $(1,-1)$; they are perpendicular
- $(1,0)$ and $(0,1)$; it is the standard basis
- $(\frac{1}{2},\frac{1}{2})$ and $(\frac{1}{2},\frac{1}{2})$; $h$ is linear
! Put $(1,0)$ and $(0,1)$ into the formula. $h$ is injective, so independent vectors stay independent.

# 8.6 (1) > 8.6.1.4
? $f(x,y)=(x+y,x,y)$. What are the rows of the standard matrix $F$?
+ $(1,1),(1,0),(0,1)$
- $(1,1,0),(1,0,1)$
- $(1,0),(0,1),(1,1)$
- $(1,1),(0,1),(1,0)$
! The columns are $f(1,0)=(1,1,0)$ and $f(0,1)=(1,0,1)$, so $F$ has 3 rows and 2 columns.

# 8.6 (1) > 8.6.1.4
? $g(a,b,c)=(a+b,b+c)$. What are the rows of the standard matrix $G$?
+ $(1,1,0),(0,1,1)$
- $(1,0),(1,1),(0,1)$
- $(1,0,1),(0,1,1)$
- $(0,1,1),(1,1,0)$
! Each row has the coefficients of $a,b,c$ of one component. $G$ has 2 rows and 3 columns.

# 8.6 (2) > 8.6.2.1
? What is $GF$, and which size does it have?
+ The rows are $(2,1),(1,1)$, size $2 \times 2$
- The rows are $(1,1),(1,2)$, size $2 \times 2$
- The rows are $(2,1,0),(1,1,1)$, size $2 \times 3$
- The rows are $(1,2,1),(1,1,0),(0,1,1)$, size $3 \times 3$
! $(2 \times 3) \cdot (3 \times 2)$ gives $2 \times 2$. For example top left: $1 \cdot 1+1 \cdot 1+0 \cdot 0=2$.

# 8.6 (3) > 8.6.3.1
? What is $(g\circ f)(x,y)$ when you calculate it directly?
+ $(2x+y,x+y)$, the same as with $GF$
- $(x+2y,x+y)$, not the same as with $GF$
- $(x+y,2x+y)$
- $(2x+y,x)$
! $g(x+y,x,y)=((x+y)+x,x+y)$. $GF$ has the rows $(2,1),(1,1)$, which is the same map.

# 8.6 (4) > 8.6.3.2
? What is $FG$, and which composition does it represent?
+ The rows are $(1,2,1),(1,1,0),(0,1,1)$, and it is $f\circ g$
- The rows are $(1,2,1),(1,1,0),(0,1,1)$, and it is $g\circ f$
- The rows are $(2,1),(1,1)$, and it is $f\circ g$
- $FG$ is not defined
! $(3 \times 2) \cdot (2 \times 3)$ gives $3 \times 3$. The matrix on the right acts first, so it is $f\circ g\colon \mathbb{R}^{3}\to \mathbb{R}^{3}$.

# 8.7 (1) > 8.7.1.1
? $A$ has the rows $(1,2,-1)$ and $(0,3,1)$, $v=(2,-1,3)$. What is $Av$?
+ $(-3,0)$
- $(3,0)$
- $(-3,6)$
- $(2,-2,-3)$
! $1 \cdot 2+2 \cdot (-1)-1 \cdot 3=-3$ and $0 \cdot 2+3 \cdot (-1)+1 \cdot 3=0$.

# 8.7 (2) > 8.7.2.1
? $A$ has the rows $(1,2,-1)$ and $(0,3,1)$. What are $Ae_{1}$ and $Ae_{2}$, and what do you notice?
+ $(1,0)$ and $(2,3)$: the first two columns of $A$
- $(1,2,-1)$ and $(0,3,1)$: the rows of $A$
- $(1,0)$ and $(0,1)$: the standard vectors
- $(1,2)$ and $(0,3)$: a part of the rows
! $Ae_{j}$ picks out column number $j$.

# 8.8 (1) > 8.8.1.2
? $A$ has the rows $(1,2),(0,1)$, $B$ has the rows $(2,0),(1,1)$. What are $A+B$ and $2A$?
+ Rows $(3,2),(1,2)$ and rows $(2,4),(0,2)$
- Rows $(3,2),(1,2)$ and rows $(2,2),(0,2)$
- Rows $(3,2),(1,1)$ and rows $(2,4),(0,2)$
- Rows $(2,0),(0,1)$ and rows $(2,4),(0,2)$
! You add entry by entry and multiply every entry by 2.

# 8.8 (2) > 8.6.2.1
? $A$ has the rows $(1,2),(0,1)$, $B$ has the rows $(2,0),(1,1)$. What is $AB$?
+ Rows $(4,2),(1,1)$
- Rows $(2,4),(1,3)$
- Rows $(2,0),(0,1)$
- Rows $(4,1),(2,1)$
! Row times column: $1 \cdot 2+2 \cdot 1=4$, $1 \cdot 0+2 \cdot 1=2$, $0 \cdot 2+1 \cdot 1=1$, $0 \cdot 0+1 \cdot 1=1$.

# 8.8 (2) > 8.6.2.1
? $A$ has the rows $(1,2),(0,1)$, $B$ has the rows $(2,0),(1,1)$. What is $BA$?
+ Rows $(2,4),(1,3)$
- Rows $(4,2),(1,1)$
- Rows $(2,0),(0,1)$
- Rows $(2,1),(4,3)$
! $2 \cdot 1+0 \cdot 0=2$, $2 \cdot 2+0 \cdot 1=4$, $1 \cdot 1+1 \cdot 0=1$, $1 \cdot 2+1 \cdot 1=3$.

# 8.8 (3) > 8.8.2.2
? What does the comparison of $AB$ and $BA$ show?
+ Matrix multiplication is not commutative, because $AB \ne BA$
- $AB \ne BA$ for all matrices
- Matrix multiplication is not associative
- One of the two calculations is wrong
! One example is enough to show that the rule does not always hold. For some matrices $AB=BA$ is still true.

# 9.1 (1) > 9.1.2
? $f(x,y)=(x+2y,2x-y,x+y)$. What are $f(1,1)$ and $f(1,-1)$?
+ $(3,1,2)$ and $(-1,3,0)$
- $(3,1,2)$ and $(3,3,0)$
- $(3,3,2)$ and $(-1,1,0)$
- $(1,2,1)$ and $(2,-1,1)$
! For $(1,-1)$: $1-2=-1$, $2+1=3$, $1-1=0$.

# 9.1 (2) > 8.1.5
? $C=((1,0,1),(0,1,1),(1,1,0))$. What are the coordinates of $f(1,1)=(3,1,2)$ in $C$?
+ $(2,0,1)$
- $(3,1,2)$
- $(1,0,2)$
- $(2,1,0)$
! $\alpha+\gamma=3$, $\beta+\gamma=1$, $\alpha+\beta=2$. This gives $\alpha=2$, $\beta=0$, $\gamma=1$, and it is the first column of the matrix.

# 9.1 (2) > 9.1.1.2
? What are the rows of the representation matrix of $f$ with respect to $B$ and $C$?
+ $(2,-2),(0,2),(1,1)$
- $(3,-1),(1,3),(2,0)$
- $(2,0,1),(-2,2,1)$
- $(-2,2),(2,0),(1,1)$
! The columns are the coordinates of the images in $C$: $(2,0,1)$ and $(-2,2,1)$. The rows $(3,-1),(1,3),(2,0)$ would belong to the standard basis.

# 9.1 (3) > 9.1.3
? $u=(3,1)$. What are its coordinates in $B=((1,1),(1,-1))$?
+ $(2,1)$
- $(3,1)$
- $(1,2)$
- $(4,2)$
! $2(1,1)+1(1,-1)=(3,1)$. The matrix needs these coordinates as its input.

# 9.1 (3) > 8.1.3.1
? What are the coordinates of $f(u)$ in $C$ for $u=(3,1)$?
+ $(2,2,3)$
- $(5,5,4)$
- $(4,0,2)$
- $(6,2,4)$
! The matrix with the rows $(2,-2),(0,2),(1,1)$ times $(2,1)$. The check: $2(1,0,1)+2(0,1,1)+3(1,1,0)=(5,5,4)=f(3,1)$.

# 9.2 (1) > 8.6.2.1
? $A$ has the rows $(1,2),(0,1)$, $B$ has the rows $(2,0),(1,1)$. What are $AB$ and $BA$?
+ Rows $(4,2),(1,1)$ and rows $(2,4),(1,3)$
- Rows $(2,4),(1,3)$ and rows $(4,2),(1,1)$
- Both have the rows $(4,2),(1,1)$
- Both have the rows $(2,0),(0,1)$
! Always row of the left matrix times column of the right matrix.

# 9.2 (2) > 8.6.3.1
? $f_{A}(x)=Ax$, $f_{B}(x)=Bx$. What is the standard representation matrix of $f_{A}\circ f_{B}$?
+ $AB$ with the rows $(4,2),(1,1)$
- $BA$ with the rows $(2,4),(1,3)$
- $A+B$ with the rows $(3,2),(1,2)$
- $B$, because $f_{B}$ acts first
! $f_{A}(f_{B}(x))=A(Bx)=(AB)x$. The map that acts first stands on the right.

# 9.3 (1) > 9.3.2.1
? $f(x,y)=(x+2y,2x+y)$. What are the images of $b_{1}=(1,1)$ and $b_{2}=(1,-1)$?
+ $(3,3)$ and $(-1,1)$
- $(3,3)$ and $(1,-1)$
- $(1,2)$ and $(2,1)$
- $(3,3)$ and $(3,1)$
! $f(1,-1)=(1-2,2-1)=(-1,1)$.

# 9.3 (2) > 9.1.2
? How do you write the images $(3,3)$ and $(-1,1)$ with $b_{1}=(1,1)$ and $b_{2}=(1,-1)$?
+ $3b_{1}$ and $-b_{2}$
- $3b_{1}+3b_{2}$ and $-b_{1}+b_{2}$
- $3b_{1}$ and $b_{2}$
- $b_{1}+2b_{2}$ and $2b_{1}+b_{2}$
! $3(1,1)=(3,3)$ and $-(1,-1)=(-1,1)$.

# 9.3 (2) > 9.1.1.2
? What is the representation matrix $M$ with $B$ as the basis of both sides?
+ Rows $(3,0),(0,-1)$
- Rows $(1,2),(2,1)$
- Rows $(3,-1),(3,1)$
- Rows $(3,0),(0,1)$
! The columns are the $B$-coordinates of the images: $(3,0)$ and $(0,-1)$. In this basis $f$ only stretches.

# 9.4 (1) > 9.4.4.2
? $B=((1,1),(1,-1))$. What is the change-of-basis matrix from $B$-coordinates to the standard basis $E$?
+ Rows $(1,1),(1,-1)$: the basis vectors are the columns
- Rows $(\frac{1}{2},\frac{1}{2}),(\frac{1}{2},-\frac{1}{2})$
- Rows $(1,0),(0,1)$
- Rows $(1,-1),(1,1)$
! The coordinates $(1,0)$ mean $b_{1}$ itself, so the first column is $b_{1}$, and the second one is $b_{2}$.

# 9.4 (2) > 9.4.3.2
? What is the inverse change-of-basis matrix from $E$ to $B$?
+ Rows $(\frac{1}{2},\frac{1}{2}),(\frac{1}{2},-\frac{1}{2})$
- Rows $(1,1),(1,-1)$
- Rows $(-1,-1),(-1,1)$
- Rows $(\frac{1}{2},-\frac{1}{2}),(\frac{1}{2},\frac{1}{2})$
! The determinant is $-2$, so the inverse is $-\frac{1}{2}$ times the matrix with the rows $(-1,-1),(-1,1)$.

# 9.4 (3) > 9.4.5
? What are the coordinates of $(5,1)$ with respect to $B=((1,1),(1,-1))$?
+ $(3,2)$
- $(6,4)$
- $(2,3)$
- $(5,1)$
! $\frac{5+1}{2}=3$ and $\frac{5-1}{2}=2$. The check: $3(1,1)+2(1,-1)=(5,1)$.

# 9.5 > 9.5.3.2
? $g\circ f=\operatorname{id}_{U}$. Why is $f$ injective?
+ From $f(x)=f(y)$ follows $x=g(f(x))=g(f(y))=y$
- From $g(x)=g(y)$ follows $x=y$
- Because $f$ is linear
- Because $f(g(v))=v$ for all $v \in V$
! You apply $g$ to both sides. $f\circ g=\operatorname{id}_{V}$ is not given and can be false.

# 9.5 > 9.5.2.2
? $g\circ f=\operatorname{id}_{U}$. Why is $g$ surjective?
+ Every $u \in U$ is $g(f(u))$, so it is the image of $f(u)$
- Every $v \in V$ is $f(g(v))$
- Because $g$ is linear
- Because $f$ is surjective
! For $u$ you need an input for $g$, and $f(u) \in V$ is one.

# 9.6 > 9.6.2
? How are the representation matrices $A$ and $A'$ of the same map $f$ connected?
+ $A'=TAS$ with invertible change-of-basis matrices $T$ and $S$
- $A'=A$
- $A'=A^{-1}$
- $A'=A+S$
! $S$ changes from $B'$ to $B$ on the right, $T$ changes from $C$ to $C'$ on the left.

# 9.6 > 9.6.3.2
? $A'=TAS$, and $T$, $S$ and $A$ are invertible. What is the inverse of $A'$?
+ $S^{-1}A^{-1}T^{-1}$
- $T^{-1}A^{-1}S^{-1}$
- $TA^{-1}S$
- It does not have to exist
! The order turns around. For the other direction use $A=T^{-1}A'S^{-1}$: if $A'$ is invertible, $A$ is too.

# 10.1 (1) > 8.6.1.2
? $f(x,y,z)=(x-y+z,2x+y-z)$. What are the rows of the representation matrix?
+ $(1,-1,1),(2,1,-1)$
- $(1,2),(-1,1),(1,-1)$
- $(1,1,1),(2,1,1)$
- $(2,1,-1),(1,-1,1)$
! Each row has the coefficients of one component. The matrix has 2 rows and 3 columns.

# 10.1 (2) > 7.2.4
? What is a basis of $\ker(f)$ for $f(x,y,z)=(x-y+z,2x+y-z)$?
+ $(0,1,1)$
- $(1,1,0)$
- $(0,1,-1)$
- $(1,0,-1)$
! Adding the two equations gives $3x=0$, so $x=0$ and $y=z$.

# 10.1 (3) > 8.2.4.1
? What is a basis of $\operatorname{im}(f)$ for $f(x,y,z)=(x-y+z,2x+y-z)$?
+ $(1,2),(-1,1)$
- $(-1,1),(1,-1)$
- $(1,2)$
- $(1,-1,1),(2,1,-1)$
! The columns are $(1,2)$, $(-1,1)$ and $(1,-1)$. The last two are multiples of each other, so two independent columns are left.

# 10.1 (3) > 10.1.2.2
? How do you check the dimension formula for this $f\colon \mathbb{R}^{3}\to \mathbb{R}^{2}$?
+ $1+2=3$
- $2+1=3$
- $1+2=2$
- $0+2=2$
! $\dim(\ker f)=1$ and $\dim(\operatorname{im} f)=2$. On the right stands the dimension of the domain.

# 10.2 (1) > 10.2.3
? $A$ has the rows $(2,1),(1,2)$. What are $Ab_{1}$ and $Ab_{2}$ for $b_{1}=(1,1)$, $b_{2}=(1,-1)$?
+ $3b_{1}$ and $b_{2}$
- $3b_{1}$ and $-b_{2}$
- $2b_{1}$ and $2b_{2}$
- $b_{1}$ and $3b_{2}$
! $A(1,1)=(3,3)$ and $A(1,-1)=(1,-1)$.

# 10.2 (1) > 10.2.3
? What is the representation matrix of $f$ with $B=((1,1),(1,-1))$ as the basis of both sides?
+ Rows $(3,0),(0,1)$
- Rows $(3,1),(3,-1)$
- Rows $(2,1),(1,2)$
- Rows $(1,0),(0,3)$
! The columns are the $B$-coordinates of the images $3b_{1}$ and $b_{2}$.

# 10.2 (2) > 9.4.3.2
? With which formula do you check it? $S$ has $b_{1}$ and $b_{2}$ as columns.
+ $S^{-1}AS$
- $SAS^{-1}$
- $SAS$
- $S^{-1}A$
! From the right: $S$ changes from $B$ to the standard basis, $A$ calculates there, and $S^{-1}$ changes back.

# 10.2 (2) > 10.2.4.1
? In the check, $AS$ has the rows $(3,1),(3,-1)$. What is $S^{-1}(AS)$ with $S^{-1}$ having the rows $(\frac{1}{2},\frac{1}{2}),(\frac{1}{2},-\frac{1}{2})$?
+ Rows $(3,0),(0,1)$, the same as in (1)
- Rows $(3,1),(0,0)$
- Rows $(6,0),(0,2)$
- Rows $(0,1),(3,0)$
! $\frac{3+3}{2}=3$, $\frac{1-1}{2}=0$, $\frac{3-3}{2}=0$ and $\frac{1+1}{2}=1$.

# 10.3 (1) > 7.5.3.2
? What is the kernel of $f(x,y)=(2x-y,4x-2y)$?
+ All multiples of $(1,2)$
- All multiples of $(2,1)$
- All multiples of $(2,-1)$
- Only $(0,0)$
! $2x-y=0$ gives $y=2x$. The second equation is only twice the first one.

# 10.3 (1) > 10.3.2.2
? What is the image of $f(x,y)=(2x-y,4x-2y)$?
+ All multiples of $(1,2)$
- All multiples of $(2,1)$
- $\mathbb{R}^{2}$
- All multiples of $(2,-1)$
! The second component is always twice the first one: $f(x,y)=(2x-y)(1,2)$. Here the kernel and the image are the same line.

# 10.3 (2) > 8.2.4.1
? How do you check the dimension formula for this $f\colon \mathbb{R}^{2}\to \mathbb{R}^{2}$?
+ $1+1=2$
- $0+2=2$
- $2+0=2$
- $1+2=3$
! The kernel and the image are both lines.

# 10.4 (1) > 10.4.1.1
? $A$ has the rows $(1,1),(0,2)$, $B$ has the rows $(2,0),(1,1)$. What is $(A+B)^{2}$?
+ Rows $(10,6),(6,10)$
- Rows $(9,1),(1,9)$
- Rows $(11,5),(7,9)$
- Rows $(6,2),(2,6)$
! $A+B$ has the rows $(3,1),(1,3)$. Then $3 \cdot 3+1 \cdot 1=10$ and $3 \cdot 1+1 \cdot 3=6$.

# 10.4 (1) > 10.4.4
? $A$ has the rows $(1,1),(0,2)$, $B$ has the rows $(2,0),(1,1)$. What is $A^{2}+2AB+B^{2}$?
+ Rows $(11,5),(7,9)$
- Rows $(10,6),(6,10)$
- Rows $(9,7),(5,11)$
- Rows $(8,4),(5,7)$
! $A^{2}$ has the rows $(1,3),(0,4)$, $2AB$ has $(6,2),(4,4)$ and $B^{2}$ has $(4,0),(3,1)$.

# 10.4 (2) > 10.4.1.3
? Why are $(A+B)^{2}$ and $A^{2}+2AB+B^{2}$ not equal?
+ $(A+B)^{2}=A^{2}+AB+BA+B^{2}$, and here $AB \ne BA$
- Matrices cannot be squared
- $(A+B)^{2}=A^{2}+B^{2}$
- The distributive law does not hold for matrices
! The binomial formula replaces $AB+BA$ with $2AB$. That is allowed only if $AB=BA$.

# 10.5 (1) > 8.6.1.4
? $f(x,y)=(x+y,2x-y,x)$. What are the rows of its standard matrix?
+ $(1,1),(2,-1),(1,0)$
- $(1,2,1),(1,-1,0)$
- $(1,1),(2,1),(1,0)$
- $(1,1),(2,-1),(0,1)$
! Three components give three rows, two variables give two columns.

# 10.5 (1) > 8.6.1.4
? $g(x,y,z)=(x+z,y-z)$. What are the rows of its standard matrix?
+ $(1,0,1),(0,1,-1)$
- $(1,0),(0,1),(1,-1)$
- $(1,1,0),(0,1,-1)$
- $(1,0,1),(0,1,1)$
! In $x+z$ the variable $y$ has the coefficient 0, and in $y-z$ it is $x$.

# 10.5 (2) > 8.6.2.2
? What is the representation matrix of $g\circ f$?
+ $GF$ with the rows $(2,1),(1,-1)$
- $FG$ with the rows $(2,1),(1,-1)$
- $GF$ with the rows $(2,1),(3,-1)$
- $GF$ with the rows $(1,2),(-1,1)$
! $(1,0,1)$ and $(0,1,-1)$ times the columns $(1,2,1)$ and $(1,-1,0)$. The check: $g(x+y,2x-y,x)=(2x+y,x-y)$.

# 10.6 (1) > 10.6.2.3
? $x+2y-z=0$, $2x+y+z=0$, $3x+3y=0$. What is the solution set?
+ $\{(t,-t,-t) : t \in \mathbb{R}\}$
- $\{(t,-t,t) : t \in \mathbb{R}\}$
- $\{(0,0,0)\}$
- $\{(t,t,-t) : t \in \mathbb{R}\}$
! $y=-x$ from the third equation, and then $z=x+2y=-x$. The second one fits: $2t-t-t=0$.

# 10.6 (1) > 10.6.4
? Why does this system have more than one solution although it has three equations?
+ The third equation is the sum of the other two
- Every homogeneous system has infinitely many solutions
- It has more unknowns than equations
- The equations contradict each other
! $(x+2y-z)+(2x+y+z)=3x+3y$. So only two equations really count for three unknowns.

# 10.6 (2) > 10.6.3
? What are a basis and the dimension of the solution space?
+ $(1,-1,-1)$, dimension 1
- $(1,-1,0),(0,0,1)$, dimension 2
- $(1,-1,1)$, dimension 1
- The basis is empty, dimension 0
! All solutions are multiples of $(1,-1,-1)$.
''';
