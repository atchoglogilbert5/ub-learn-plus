// Tasks like those on the Mathematics I exercise sheets: at least one for every part
// of every Aufgabe. Who can do all of them can solve the sheets on paper. The format is described at parseQuestions.
const mathematik1SheetQuestions = r'''
# 1.1 (1) > 1.1.2.2
? You fill in the column of $\neg (\neg A)$ for $A=0$ and $A=1$. What do you get, and what does it show?
+ 0 and 1, the same as the column of $A$
- 1 and 0, the same as the column of $\neg A$
- 1 and 1, so it is a tautology
- 0 and 0, so it is never true
! $\neg A$ is 1 and 0, and negating again gives 0 and 1. Equal columns mean that the statements are equivalent.

# 1.1 (2) > 1.1.7.4
? The rows are $AB = 00, 01, 10, 11$. Which column do $\neg (A \land B)$ and $(\neg A) \lor (\neg B)$ both have?
+ 1, 1, 1, 0
- 1, 0, 0, 0
- 0, 0, 0, 1
- 0, 1, 1, 0
! $A \land B$ is true only for $A=B=1$, so its negation is false only there. $(\neg A) \lor (\neg B)$ is also false only there.

# 1.1 (3) > 1.1.7.2
? Write the truth table of $A \Rightarrow (B \land C)$. In how many of the 8 rows is it true?
= 5
! For $A = 0$ it is true in all 4 rows. For $A = 1$ it is true only when $B = C = 1$. That makes $4 + 1 = 5$.

# 1.1 (3) > 1.1.7.3
? Compare $A \Rightarrow (B \lor C)$ and $(A \land \neg B) \Rightarrow C$ in a truth table. What do you find?
+ They agree in all 8 rows, so they are equivalent
- They differ in the row $A=1$, $B=0$, $C=0$
- They differ in the row $A=0$, $B=0$, $C=0$
- They differ in the row $A=1$, $B=1$, $C=0$
! Each of the two is false only for $A=1$, $B=0$, $C=0$. The same final column means equivalent.

# 1.1 (3) > 1.1.5
? In which rows is $(A \Rightarrow B) \land (B \Rightarrow C) \land (C \Rightarrow A)$ true?
+ Exactly where $A$, $B$ and $C$ have the same value
- Only where all three are true
- In every row
- As soon as two of them have the same value
! A true statement passes its truth around the circle. So either all three are true or all three are false.

# 1.1 (3) > 1.1.7.2
? In how many of the 8 rows is $(A \Rightarrow (B \land C)) \land (C \Rightarrow (A \land B))$ true?
= 3
! For $A=C=0$ both parts are true, whatever $B$ is: 2 rows. For $A=1$ you need $B=C=1$: 1 row. For $A=0$, $C=1$ the right part is false.

# 1.2 (1) > 1.2.1.3
? $S$: it snows. $C$: it is cold. How do you write "If it snows, it is cold"?
+ $S \Rightarrow C$
- $C \Rightarrow S$
- $S \land C$
- $S \Leftrightarrow C$
! The condition after "if" stands on the left of the arrow, the consequence on the right.

# 1.2 (2) > 1.2.2.2
? $O$: the shop is open. $L$: the light is on. How do you write "If the light is on, the shop is open"?
+ $L \Rightarrow O$
- $O \Rightarrow L$
- $\neg O \Rightarrow L$
- $L \land O$
! "The light is on" is now the condition, so $L$ stands on the left.

# 1.2 (3) > 1.2.5
? $O$: the shop is open. $L$: the light is on. Which row shows that $O \Rightarrow L$ and $L \Rightarrow O$ are not equivalent?
+ $O=0$, $L=1$
- $O=1$, $L=1$
- $O=0$, $L=0$
- No row, they are equivalent
! For $O=0$, $L=1$ the statement $O \Rightarrow L$ is true, but $L \Rightarrow O$ is false.

# 1.2 (4) > 1.2.4.1
? $S$: it snows. $C$: it is cold. You know $S \Rightarrow C$ and $\neg C$. What follows, and why?
+ $\neg S$, by contraposition
- $S$, by a direct proof
- $\neg S$, because the converse holds
- Nothing about $S$
! $S \Rightarrow C$ is equivalent to $\neg C \Rightarrow \neg S$. With $\neg C$ this gives $\neg S$.

# 1.2 (4) > 1.2.4.1
? You know $S \Rightarrow C$ and $C$. What follows about $S$?
+ Nothing, $S$ can be true or false
- $S$ is true
- $S$ is false
- $S$ is true, by contraposition
! For $C=1$ the implication is true with $S=0$ and with $S=1$. Only $\neg C$ would allow a conclusion, namely $\neg S$.

# 1.2 (4) > 1.2.3
? From $R \Rightarrow W$ you conclude $\neg W \Rightarrow \neg R$. What is this type of proof called?
+ Proof by contraposition
- Proof by induction
- Proof by cases
- Counterexample
! $R \Rightarrow W$ and $\neg W \Rightarrow \neg R$ are equivalent. You prove or use the second one instead of the first.

# 1.3 (1) > 1.3.2.2
? Is $n^{2}+5n+3$ odd for every $n \in \mathbb{N}$?
+ Yes, because $n^{2}+5n = n(n+5)$ is always even
- Yes, because $n^{2}$ is always odd
- No, it is even for $n=1$
- No, it is even for $n=2$
! One of $n$ and $n+5$ is even, so $n(n+5)$ is even. Adding 3 makes the result odd.

# 1.3 (1) > 1.3.2.1
? You prove that $n^{2}+3n+5$ is odd for every $n$. What is true of $n^{2}+3n$ if $n$ is odd?
+ It is even, because $n^{2}$ and $3n$ are both odd
- It is odd, because $n^{2}$ and $3n$ are both odd
- It is even, because $n^{2}$ is even
- It can be even or odd
! Odd plus odd is even. For even $n$ both parts are even, so $n^{2}+3n$ is always even. Adding 5 makes it odd.

# 1.3 (2) > 1.3.3.3
? Claim: $2n+5$ is a prime number for every $n \in \mathbb{N}$. What is the smallest counterexample $n \ge 1$?
= 2
! $n=1$ gives the prime 7. $n=2$ gives $9 = 3 \cdot 3$, which is not prime. One counterexample disproves the claim.

# 1.3 (2) > 1.3.3.3
? Claim: $2n+3$ is a prime number for every $n \in \mathbb{N}$. What is the smallest counterexample $n \ge 1$?
= 3
! $n=1$ gives 5 and $n=2$ gives 7, both are prime. $n=3$ gives $9=3 \cdot 3$. One counterexample disproves the claim.

# 1.4 > 1.4.3
? Rule: if a card has a consonant on one side, it has an odd number on the other. You see B, E, 3 and 6. Which cards must you turn over?
@ cards
+ B and 6
- B and 3
- Only B
- E and 6
! B makes the premise true. Behind 6 there could be a consonant, which would break the rule. E and 3 can never break it.

# 1.4 > 1.4.2.2
? Rule: whoever drinks beer is at least 18. One guest drinks beer, one drinks juice, one is 25 and one is 15. Whom must you check?
@ guests
+ The beer drinker and the 15-year-old
- The beer drinker and the 25-year-old
- Only the beer drinker
- The juice drinker and the 15-year-old
! Check where the premise is true (beer) and where the conclusion is false (15). It is the same logic as with the cards.

# 1.4 > 1.4.2.4
? Rule: if there is a vowel on a card, there is an even number on the other side. Why do you not need to turn over a card that shows 4?
+ The rule holds for it, whatever letter is on the back
- 4 is not a letter
- A vowel must be on the back
- It would break the rule in any case
! With an even number the implication is true for a vowel and for a consonant. Only a vowel or an odd number can break the rule.

# 1.5 (1) > 1.5.3.3
? $p(a,b)$ means "key $a$ opens door $b$". How do you write "For every door there is a key that opens it"?
+ $\forall b \exists a \, p(a,b)$
- $\exists a \forall b \, p(a,b)$
- $\forall a \exists b \, p(a,b)$
- $\exists b \forall a \, p(a,b)$
! Start with "for every door" ($\forall b$), then "there is a key" ($\exists a$). With $\exists a \forall b$ one single key would open all doors.

# 1.5 (1) > 1.5.4.2
? $p(a,b)$ means "key $a$ opens door $b$". What is the negation of "For every door there is a key that opens it"?
+ $\exists b \forall a \, \neg p(a,b)$
- $\forall b \exists a \, \neg p(a,b)$
- $\exists a \forall b \, \neg p(a,b)$
- $\forall b \forall a \, \neg p(a,b)$
! Each quantifier flips and the order stays: from $\forall b \exists a \, p(a,b)$ to $\exists b \forall a \, \neg p(a,b)$. There is a door that no key opens.

# 1.5 (2) > 1.5.4.1
? What is the negation of "No key opens all doors"?
+ There is a key that opens all doors
- Every key opens all doors
- There is a door that no key opens
- Every key fails at some door
! "No key opens all doors" is $\neg \exists a \forall b \, p(a,b)$. The negation removes the $\neg$. "Every key fails at some door" is the original statement again.

# 1.5 (2) > 1.5.3.3
? $p(a,b)$ means "key $a$ opens door $b$". Which formula says "No key opens all doors"?
+ $\forall a \exists b \, \neg p(a,b)$
- $\forall a \forall b \, \neg p(a,b)$
- $\exists a \exists b \, \neg p(a,b)$
- $\exists b \forall a \, \neg p(a,b)$
! It is $\neg \exists a \forall b \, p(a,b)$. Moving the negation inwards gives: for every key there is a door that it does not open.

# 1.5 (3) > 1.5.3.3
? $p(a,b)$ means "key $a$ opens door $b$". Which formula says "There is a key that does not open all doors"?
+ $\exists a \exists b \, \neg p(a,b)$
- $\exists a \forall b \, \neg p(a,b)$
- $\forall a \exists b \, \neg p(a,b)$
- $\exists a \forall b \, p(a,b)$
! "Not all doors" is $\neg \forall b \, p(a,b)$, which is $\exists b \, \neg p(a,b)$. One closed door is enough.

# 1.5 (3) > 1.5.4.1
? What is the negation of "There is a key that does not open all doors"?
+ Every key opens all doors
- No key opens all doors
- There is a key that opens all doors
- Every key opens at least one door
! The negation of $\exists a \exists b \, \neg p(a,b)$ is $\forall a \forall b \, p(a,b)$.

# 1.5 (4) > 1.5.3.2
? $p(a,b)$ means "key $a$ opens door $b$". Which formula says "There is a key that opens all doors"?
+ $\exists a \forall b \, p(a,b)$
- $\forall b \exists a \, p(a,b)$
- $\exists a \exists b \, p(a,b)$
- $\forall a \forall b \, p(a,b)$
! One key must work for every door, so $\exists a$ stands first. With $\forall b$ first, each door could have a different key.

# 1.5 (4) > 1.5.4.2
? What is the negation of "There is a key that opens all doors"?
+ For every key there is a door that it does not open
- There is a key that opens no door
- For every door there is a key that does not open it
- No key opens any door
! $\neg \exists a \forall b \, p(a,b)$ becomes $\forall a \exists b \, \neg p(a,b)$.

# 1.6 (1) > 1.6.1.2
? You look for a row where $(A \Rightarrow (B \Rightarrow C)) \Rightarrow ((A \Rightarrow B) \Rightarrow (A \Rightarrow C))$ is false. The right side is false only for $A=B=1$, $C=0$. What follows?
+ The left side is false there too, so it is a tautology
- The left side is true there, so it is no tautology
- The left side is true there, so it is a tautology
- You must also check the other 7 rows
! $1 \Rightarrow (1 \Rightarrow 0)$ is 0, and $0 \Rightarrow 0$ is true. An implication can only be false where its right side is false, so no other row is needed.

# 1.6 (2) > 1.6.1.2
? Is $(A \Rightarrow B) \Rightarrow (\neg A \Rightarrow \neg B)$ a tautology?
+ No, $A=0$, $B=1$ makes it false
- No, $A=1$, $B=0$ makes it false
- No, $A=0$, $B=0$ makes it false
- Yes, it is the contrapositive
! For $A=0$, $B=1$ the premise $A \Rightarrow B$ is true, but $\neg A \Rightarrow \neg B$ is $1 \Rightarrow 0$, so false.

# 1.6 (2) > 1.2.3
? Is $(\neg A \Rightarrow \neg B) \Rightarrow (B \Rightarrow A)$ a tautology?
+ Yes, both sides are equivalent by contraposition
- No, $A=0$, $B=1$ makes it false
- No, $A=1$, $B=0$ makes it false
- Yes, because the left side is always true
! For $A=0$, $B=1$ both sides are false, and in the other rows both are true. So the implication always holds.

# 1.6 (3) > 1.6.1.2
? Is $(A \Rightarrow B) \Rightarrow ((A \Rightarrow C) \Rightarrow (A \Rightarrow (B \land C)))$ a tautology?
+ Yes, $A=1$ and both premises force $B=C=1$
- Yes, because every implication is a tautology
- No, $A=1$, $B=1$, $C=0$ makes it false
- No, $A=0$, $B=0$, $C=0$ makes it false
! Look for a row that makes it false: you would need $A=1$ and $B \land C$ false, but both premises true. The premises then give $B=1$ and $C=1$, a contradiction.

# 1.6 (4) > 1.6.1.2
? $(A \Rightarrow C) \Rightarrow ((B \Rightarrow C) \Rightarrow ((A \lor B) \Rightarrow C))$: why can it never be false?
+ With $C=0$ the two premises force $A=B=0$, and then $A \lor B$ is false
- With $C=0$ the two premises force $A=B=1$
- $A \lor B$ is always true
- $C$ stands on the right side of every arrow
! It could only be false with $C=0$, $A \lor B$ true and both premises true. But $A \Rightarrow 0$ and $B \Rightarrow 0$ need $A=B=0$.

# 2.1 (1) > 2.1.2
? $M=\{1,2,3,4,5,6\}$, $A=\{1,2\}$, $B=\{2,5\}$. What is $A^{c} \cap B^{c}$?
+ $\{3,4,6\}$
- $\{1,3,4,5,6\}$
- $\{2\}$
- $\{1,2,5\}$
! $A^{c}=\{3,4,5,6\}$ and $B^{c}=\{1,3,4,6\}$ share 3, 4 and 6. This is also $(A \cup B)^{c}$.

# 2.1 (1) > 2.1.3.2
? In a proof you have $x \in (A \cup B)^{c}$. What follows?
+ $x \notin A$ and $x \notin B$
- $x \notin A$ or $x \notin B$, but perhaps not both
- $x \in A$ and $x \notin B$
- $x \notin A \cap B$, and nothing more
! If $x$ were in one of the two sets, it would be in the union. So $x \in A^{c} \cap B^{c}$.

# 2.1 (2) > 2.1.2
? $M=\{1,2,3,4,5,6\}$, $A=\{1,2,3\}$, $B=\{3,4\}$. What is $(A \cap B)^{c}$?
+ $\{1,2,4,5,6\}$
- $\{5,6\}$
- $\{1,2,4\}$
- $\{3\}$
! $A \cap B = \{3\}$. The complement in $M$ is everything else. De Morgan gives the same: $A^{c} \cup B^{c} = \{4,5,6\} \cup \{1,2,5,6\}$.

# 2.1 (2) > 2.1.3.2
? In a proof you have $x \in (A \cap B)^{c}$. What follows?
+ $x \notin A$ or $x \notin B$
- $x \notin A$ and $x \notin B$
- $x \in A$ or $x \in B$
- $x \notin A \cup B$
! $x$ is not in both sets, so it is missing in at least one. That is $x \in A^{c} \cup B^{c}$.

# 2.1 (3) > 2.1.2
? In a proof you have $x \in (A \cap B) \cup C$ and $x \notin C$. What follows?
+ $x \in A$ and $x \in B$
- $x \in A$ or $x \in B$, but perhaps not both
- $x \notin A$
- Nothing about $A$ and $B$
! $x$ lies in $A \cap B$ or in $C$. The case $C$ is excluded, so $x \in A \cap B$. Such case splits prove the distributive laws.

# 2.1 (4) > 2.1.5.2
? Take $A=\{1,2\}$, $B=\{1,3\}$, $C=\{2,3\}$. What do these sets show?
+ $A \cup B = A \cup C$ alone does not force $B = C$
- $A \cap B = A \cap C$ alone does not force $B = C$
- $A \cup B = A \cup C$ always forces $B = C$
- Both equations together do not force $B = C$
! Both unions are $\{1,2,3\}$ although $B \ne C$. The intersections $\{1\}$ and $\{2\}$ differ, so the example says nothing about both equations together.

# 2.1 (4) > 2.1.5.3
? $A \cup B = A \cup C$ and $A \cap B = A \cap C$. Take $x \in B$ with $x \notin A$. Why is $x \in C$?
+ $x$ lies in $A \cup B = A \cup C$, but not in $A$
- $x$ lies in $A \cap B = A \cap C$
- $x$ lies in $B$, and $B \subseteq C$ is given
- $x$ lies in $A^{c}$, and $A^{c}=C$
! The union gives $x \in A$ or $x \in C$, and $x \in A$ is excluded. In the case $x \in A$ you use the intersection instead.

# 2.2 (1) > 2.2.2.2
? Negate without $\neg$: $\forall x \in \mathbb{R}\colon x^{2} > 3$
+ $\exists x \in \mathbb{R}\colon x^{2} \le 3$
- $\exists x \in \mathbb{R}\colon x^{2} < 3$
- $\forall x \in \mathbb{R}\colon x^{2} \le 3$
- $\exists x \in \mathbb{R}\colon x^{2} > 3$
! $\forall$ becomes $\exists$, and the opposite of $>$ is $\le$, not $<$.

# 2.2 (2) > 2.2.2.3
? Negate without $\neg$ and $\ne$: $\exists x \in \mathbb{Z}\colon x^{2} = 5$
+ $\forall x \in \mathbb{Z}\colon x^{2} < 5 \lor x^{2} > 5$
- $\forall x \in \mathbb{Z}\colon x^{2} < 5 \land x^{2} > 5$
- $\exists x \in \mathbb{Z}\colon x^{2} < 5 \lor x^{2} > 5$
- $\forall x \in \mathbb{Z}\colon x^{2} < 5$
! "Not equal" means smaller or larger. It must be OR, because no number is both.

# 2.2 (3) > 2.2.1.3
? Negate without $\neg$: $\exists x \in \mathbb{R} \, \forall y \in \mathbb{R}\colon x > 2 \Rightarrow y \le x$
+ $\forall x \in \mathbb{R} \, \exists y \in \mathbb{R}\colon x > 2 \land y > x$
- $\forall x \in \mathbb{R} \, \exists y \in \mathbb{R}\colon x > 2 \Rightarrow y > x$
- $\forall x \in \mathbb{R} \, \exists y \in \mathbb{R}\colon x \le 2 \land y > x$
- $\exists x \in \mathbb{R} \, \forall y \in \mathbb{R}\colon x > 2 \land y > x$
! Swap both quantifiers. The negation of $P \Rightarrow Q$ is $P \land \neg Q$: the premise stays, the conclusion is negated.

# 2.2 (4) > 2.2.2.3
? Negate without $\neg$ and $\ne$: $\forall x \in \mathbb{R} \, \exists y \in \mathbb{Z}\colon x+2y=1$
+ $\exists x \in \mathbb{R} \, \forall y \in \mathbb{Z}\colon x+2y<1 \lor x+2y>1$
- $\exists x \in \mathbb{R} \, \exists y \in \mathbb{Z}\colon x+2y<1 \lor x+2y>1$
- $\forall x \in \mathbb{R} \, \exists y \in \mathbb{Z}\colon x+2y<1 \lor x+2y>1$
- $\exists x \in \mathbb{R} \, \forall y \in \mathbb{Z}\colon x+2y<1 \land x+2y>1$
! Both quantifiers flip. "Not equal" becomes "smaller or larger". Nothing can be smaller and larger at once.

# 2.3 (1) > 2.3.2.1
? Write with sets only: $\exists x\colon x \in B \land x \in C$
+ $B \cap C \ne \emptyset$
- $B \cap C = \emptyset$
- $B \cup C \ne \emptyset$
- $B \subseteq C$
! There is an element that lies in both sets, so the intersection is not empty.

# 2.3 (2) > 2.3.3.4
? Write with sets only: $\forall x\colon x \in B \Rightarrow x \notin C$
+ $B \cap C = \emptyset$
- $B \cap C \ne \emptyset$
- $B \setminus C = \emptyset$
- $C \subseteq B$
! No element of $B$ lies in $C$, so the two sets share nothing.

# 2.3 (3) > 2.3.2.1
? Write with sets only: $\exists x\colon x \in A \land x \in B \land x \notin C$
+ $(A \cap B) \setminus C \ne \emptyset$
- $(A \cap B) \setminus C = \emptyset$
- $A \cap B \cap C \ne \emptyset$
- $(A \cup B) \setminus C \ne \emptyset$
! "There is an $x$" means that a set is not empty. AND gives the intersection, and $x \notin C$ takes $C$ away.

# 2.3 (4) > 2.3.3.2
? Write with sets only: $\forall x\colon x \in A \Rightarrow (x \in B \lor x \in C)$
+ $A \subseteq B \cup C$
- $A \subseteq B \cap C$
- $A \cap B \subseteq C$
- $B \cup C \subseteq A$
! "For all $x$: in $A$ implies in ..." is always a subset relation. The OR on the right is a union.

# 2.4 (1) > 2.4.3.2
? You prove $P(A) \cap P(B) \subseteq P(A \cap B)$ and take $X \in P(A) \cap P(B)$. What is the next step?
+ $X \subseteq A$ and $X \subseteq B$, so $X \subseteq A \cap B$
- $X \in A$ and $X \in B$, so $X \in A \cap B$
- $X \subseteq A$ or $X \subseteq B$, so $X \subseteq A \cup B$
- $X = A \cap B$
! The elements of a power set are subsets. Every element of $X$ lies in $A$ and in $B$, so it lies in $A \cap B$.

# 2.4 (2) > 2.4.3.3
? $A=\{1,2\}$ and $B=\{2,3\}$. Which set lies in $P(A \cup B)$ but not in $P(A) \cup P(B)$?
+ $\{1,3\}$
- $\{2\}$
- $\{2,3\}$
- $\emptyset$
! $\{1,3\}$ is a subset of $\{1,2,3\}$, but neither of $A$ nor of $B$.

# 2.4 (3) > 2.4.2.2
? You know $P(A) \subseteq P(B)$. Which element of $P(A)$ shows directly that $A \subseteq B$?
+ $A$ itself
- $\emptyset$
- $B$ itself
- $P(A)$ itself
! $A \in P(A)$, so $A \in P(B)$, and that means $A \subseteq B$.

# 2.4 (4) > 2.4.1.3
? $A=\{1,2\}$ and $B=\{2\}$. How many elements does $P(A) \setminus P(B)$ have?
= 2
! $P(A)=\{\emptyset,\{1\},\{2\},\{1,2\}\}$ and $P(B)=\{\emptyset,\{2\}\}$. What is left is $\{1\}$ and $\{1,2\}$. Note that $\emptyset$ is gone.

# 2.4 (4) > 2.4.3.4
? Why is $P(A \setminus B) = P(A) \setminus P(B)$ false for all sets $A$ and $B$?
+ $\emptyset$ lies in the left set, but never in the right one
- The right set is always empty
- $A$ lies in the left set, but never in the right one
- The left set always has more elements
! $\emptyset$ is a subset of every set, so it lies in $P(A \setminus B)$ and in $P(B)$. The right side removes everything that lies in $P(B)$.

# 2.5 (1) > 2.5.2.3
? Which formula says that $f\colon A \to B$ is surjective?
+ $\forall b \in B \, \exists a \in A\colon f(a)=b$
- $\exists a \in A \, \forall b \in B\colon f(a)=b$
- $\forall a \in A \, \exists b \in B\colon f(a)=b$
- $\forall a,c \in A\colon f(a)=f(c) \Rightarrow a=c$
! Every target value needs an input. $\forall a \exists b$ holds for every function, and the formula with $a=c$ says injective.

# 2.5 (1) > 2.5.2.2
? Which formula says that $f\colon A \to B$ is injective?
+ $\forall x,y \in A\colon f(x)=f(y) \Rightarrow x=y$
- $\forall x,y \in A\colon x=y \Rightarrow f(x)=f(y)$
- $\forall b \in B \, \exists a \in A\colon f(a)=b$
- $\exists x,y \in A\colon f(x)=f(y) \land x=y$
! Equal images are only possible for equal inputs. The arrow in the other direction holds for every function.

# 2.5 (1) > 2.5.2.4
? For every $b \in B$ there is exactly one $a \in A$ with $f(a)=b$. What is $f$?
+ Bijective
- Injective, but perhaps not surjective
- Surjective, but perhaps not injective
- Neither injective nor surjective
! "At least one $a$" is surjective, "at most one $a$" is injective. Both together are bijective.

# 2.5 (2) > 2.5.3.1
? What is true of $f\colon \mathbb{Z} \to \mathbb{Z}$, $f(n) = 3n$?
+ It is injective but not surjective
- It is surjective but not injective
- It is bijective
- It is neither injective nor surjective
! From $3n=3m$ follows $n=m$. But no integer $n$ gives $3n=1$, so 1 is not reached.

# 2.5 (2) > 2.5.2.4
? What is true of $k\colon \mathbb{R} \to \mathbb{R}$, $k(x)=2x^{3}-1$?
+ It is bijective
- It is injective but not surjective
- It is surjective but not injective
- It is neither injective nor surjective
! For every $y$ there is exactly one solution of $2x^{3}-1=y$, namely the cube root of $\frac{y+1}{2}$.

# 2.5 (3) > 2.5.4
? Which two inputs show that $f\colon \mathbb{R} \to \mathbb{R}$, $f(x)=x^{2}-4x$ is not injective?
+ 1 and 3
- 1 and $-1$
- 2 and $-2$
- 0 and 2
! $f(1)=1-4=-3$ and $f(3)=9-12=-3$. Two different inputs have the same image.

# 2.5 (4) > 2.5.5
? Which value is never reached by $f\colon \mathbb{R} \to \mathbb{R}$, $f(x)=x^{2}-4x$?
+ $-5$
- $-4$
- $0$
- $100$
! $x^{2}-4x=(x-2)^{2}-4$ is never below $-4$. So $f$ is not surjective.

# 2.5 (4) > 2.5.5
? $h\colon \mathbb{Z} \to \mathbb{Z}$, $h(n)=4n+1$. Which value is never reached?
+ 3
- 1
- 5
- $-3$
! $4n+1=3$ needs $n=\frac{1}{2}$, which is no integer. The others belong to $n=0$, $n=1$ and $n=-1$.

# 2.6 (1) > 2.6.2.2
? $f$ and $g$ are injective, and $g(f(x)) = g(f(y))$. What is the next step of the proof?
+ $f(x)=f(y)$, because $g$ is injective
- $f(x)=f(y)$, because $f$ is injective
- $x=y$, because $g$ is injective
- $g(x)=g(y)$, because $f$ is injective
! Undo the outer map first: $g$ injective gives $f(x)=f(y)$. Then $f$ injective gives $x=y$.

# 2.6 (2) > 2.6.2.3
? $f\colon A \to B$ and $g\colon B \to C$ are surjective, and $c \in C$. How do you find an $a \in A$ with $g(f(a))=c$?
+ First choose $b$ with $g(b)=c$, then $a$ with $f(a)=b$
- First choose $a$ with $f(a)=c$, then $b$ with $g(b)=a$
- Choose any $a \in A$
- Choose $a$ with $f(a)=g(c)$
! Go backwards from $c$: through $g$ into $B$, then through $f$ into $A$.

# 2.6 (3) > 2.6.5
? $f\colon \{1\} \to \{1,2\}$ with $f(1)=1$, and $g\colon \{1,2\} \to \{1\}$ with $g(1)=g(2)=1$. What do they show?
@ maps_injective
+ $g \circ f$ can be injective although $g$ is not
- $g \circ f$ can be injective although $f$ is not
- $g \circ f$ can be surjective although $g$ is not
- $g \circ f$ is injective only if $g$ is
! $g \circ f$ has a single input, so it is injective. $g$ sends 1 and 2 to the same value.

# 2.6 (3) > 2.6.3.2
? You prove: if $g \circ f$ is injective, then $f$ is injective. You take $x,y$ with $f(x)=f(y)$. What is the next step?
+ $g(f(x))=g(f(y))$, so $x=y$
- $g$ is injective, so $x=y$
- $x=y$, so $g(f(x))=g(f(y))$
- $f$ is injective, so $x=y$
! Applying $g$ to equal values gives equal values. Then you use that $g \circ f$ is injective. That $f$ is injective must be proved, so you may not use it.

# 2.6 (4) > 2.6.5
? $f\colon \{1\} \to \{1,2,3\}$ with $f(1)=2$, and $g\colon \{1,2,3\} \to \{5\}$ with $g(x)=5$. What do they show?
@ maps_surjective
+ $g \circ f$ can be surjective although $f$ is not
- If $g \circ f$ is surjective, then $f$ is surjective
- $g \circ f$ can be surjective although $g$ is not
- $g \circ f$ is not surjective
! $g(f(1))=5$ reaches the only target value. $f$ never reaches 1 and 3. So the claim about $f$ is false.

# 3.1 > 3.1.4
? $R=\{(1,1),(2,2),(3,3),(1,2),(2,3)\}$ on $\{1,2,3\}$. Which properties does it have?
@ relation_chain
+ Only reflexive
- Reflexive and transitive
- Reflexive and symmetric
- Only transitive
! All $(x,x)$ are there. $(2,1)$ is missing, so it is not symmetric. $(1,2)$ and $(2,3)$ are there but $(1,3)$ is not, so it is not transitive.

# 3.1 > 3.1.2.4
? Why is $R=\{(1,2),(2,1)\}$ on $\{1,2\}$ not transitive?
@ relation_pair
+ $(1,1)$ is missing
- $(2,1)$ is the reverse of $(1,2)$
- It has only two pairs
- It is transitive
! From $(1,2)$ and $(2,1)$ transitivity demands $(1,1)$. Always test chains that return to the start as well.

# 3.1 > 3.1.4
? $R=\{(1,3)\}$ on $\{1,2,3\}$. Which properties does it have?
@ relation_single
+ Only transitive
- None of reflexive, symmetric, transitive
- Only symmetric
- Reflexive and transitive
! There is no pair that continues $(1,3)$, so nothing can violate transitivity. $(3,1)$ and $(1,1)$ are missing.

# 3.1 > 3.1.3
? $R=\emptyset$ on $\{1,2\}$. Which properties does it have?
@ relation_empty
+ Symmetric and transitive, but not reflexive
- Reflexive, symmetric and transitive
- None of the three
- Only reflexive
! $(1,1)$ is missing, so it is not reflexive. The other two only say something about pairs that are there, and there are none.

# 3.1 > 3.1.4
? $R=\{(1,1),(2,2),(3,3),(4,4),(3,4),(4,3)\}$ on $\{1,2,3,4\}$. Which properties does it have?
@ relation_loops
+ Reflexive, symmetric and transitive
- Reflexive and symmetric, but not transitive
- Only symmetric
- Reflexive and transitive, but not symmetric
! All four pairs $(x,x)$ are there and $(3,4)$ has its partner $(4,3)$. From $(3,4),(4,3)$ transitivity needs $(3,3)$, which is there too.

# 3.1 > 3.1.4
? $R=\{(1,4),(4,1),(2,3)\}$ on $\{1,2,3,4\}$. Which properties does it have?
@ relation_none
+ None of the three
- Only symmetric
- Only transitive
- Symmetric and transitive
! $(1,1)$ is missing for reflexive, $(3,2)$ for symmetric. $(1,4)$ and $(4,1)$ need $(1,1)$ for transitive.

# 3.2 (1) > 3.2.2.2
? 7 divides $a-b$ and 7 divides $b-c$. Which line completes the proof of transitivity?
+ $a-c=(a-b)+(b-c)$
- $a-c=(a-b)-(b-c)$
- $a-c=(a-b)(b-c)$
- $b-a=-(a-b)$
! The sum of two multiples of 7 is a multiple of 7. The line $b-a=-(a-b)$ proves symmetry.

# 3.2 (1) > 3.2.3
? On $\mathbb{Z}$ let $aRb$ when 4 divides $a-b$. Which line proves that $R$ is reflexive?
+ $a-a=0=4 \cdot 0$
- $a-b=4k$, so $b-a=4(-k)$
- $a-b=4k$ and $b-c=4l$, so $a-c=4(k+l)$
- $4-4=0$
! Reflexive means $aRa$ for every $a$. The two lines with $k$ prove symmetry and transitivity.

# 3.2 (1) > 3.2.3
? On $\mathbb{Z}$ let $aRb$ when 4 divides $a-b$. Which line proves that $R$ is symmetric?
+ $a-b=4k$ gives $b-a=4(-k)$
- $a-b=4k$ gives $a-b=4k$
- $a-a=4 \cdot 0$
- $a-b=4k$ and $b-c=4l$ give $a-c=4(k+l)$
! From $aRb$ you must get $bRa$, so 4 must divide $b-a=-(a-b)$.

# 3.2 (2) > 3.2.4.2
? On $\mathbb{Z}$ let $aRb$ when 5 divides $a-b$. What is the class $[2]$?
+ $\{\ldots,-8,-3,2,7,12,\ldots\}$
- $\{2,7,12,17,\ldots\}$
- $\{\ldots,-7,-2,2,7,\ldots\}$
- $\{\ldots,-5,0,5,10,\ldots\}$
! $[2]=\{2+5k : k \in \mathbb{Z}\}$. Negative $k$ count too, and $-3 = 2-5$.

# 3.2 (3) > 3.2.5
? On $\mathbb{Z}$ let $aRb$ when 6 divides $a-b$. How many different equivalence classes are there?
= 6
! There is one class for each remainder $0,1,2,3,4,5$.

# 3.3 (1) > 3.3.2.3
? You prove $4+8+\ldots+4n=2n(n+1)$. What must $2n(n+1)+4(n+1)$ become at the end of the induction step?
+ $2(n+1)(n+2)$
- $2n(n+2)$
- $2(n+1)^{2}$
- $4(n+1)(n+2)$
! Put $n+1$ into the claim: $2(n+1)((n+1)+1)$. Factoring out $2(n+1)$ gives exactly $2(n+1)(n+2)$.

# 3.3 (1) > 3.3.3
? You prove $1+2+\ldots+n=\frac{n(n+1)}{2}$. In the step you have $\frac{n(n+1)}{2}+(n+1)$. What must it become?
+ $\frac{(n+1)(n+2)}{2}$
- $\frac{n(n+2)}{2}$
- $\frac{(n+1)^{2}}{2}$
- $\frac{n(n+1)}{2}+1$
! It is the formula with $n+1$ in place of $n$. Factor out $n+1$: $(n+1)(\frac{n}{2}+1)=\frac{(n+1)(n+2)}{2}$.

# 3.3 (1) > 3.3.2.4
? What is $1+2+3+\ldots+60$?
= 1830
! $\frac{60 \cdot 61}{2}=1830$.

# 3.3 (2) > 3.3.2.2
? You prove $2+5+8+\ldots+(3n-1)=n(3n+1)/2$ by induction. What do you add to both sides in the step from $n$ to $n+1$?
+ $3n+2$
- $3n-1$
- $3n+1$
- $3$
! The next term is $3(n+1)-1=3n+2$.

# 3.3 (2) > 3.3.2.2
? You prove $1+3+5+\ldots+(2n-1)=n^{2}$. What do you add to both sides in the step from $n$ to $n+1$?
+ $2n+1$
- $2n-1$
- $n+1$
- $2n+2$
! The next odd number is $2(n+1)-1=2n+1$. Then $n^{2}+2n+1=(n+1)^{2}$.

# 3.3 (2) > 3.3.2.4
? What is $1+3+5+\ldots+39$?
= 400
! $39=2 \cdot 20-1$, so there are 20 terms, and the sum is $20^{2}$.

# 3.4 (1) > 3.4.2.3
? $a$ divides $b$ and $b$ divides $c$, with $b=ka$ and $c=lb$. Which line shows that $a$ divides $c$?
+ $c=(lk)a$
- $c=(l+k)a$
- $a=(lk)c$
- $c=(k-l)a$
! Put $b=ka$ into $c=lb$: $c=l(ka)=(lk)a$, and $lk$ is a whole number.

# 3.4 (1) > 3.4.2.2
? On $\mathbb{N}$ let $aRb$ when $a$ divides $b$. Which line shows that $R$ is reflexive?
+ $a=1 \cdot a$
- $b=ka$ and $c=lb$, so $c=(lk)a$
- $1$ divides every $b$
- $a \cdot a=a^{2}$
! Reflexive means that $a$ divides $a$. The factor is 1.

# 3.4 (2) > 3.4.2.4
? On $\mathbb{N}$ let $aRb$ when $a$ divides $b$. Which fact shows that $R$ is not symmetric?
+ 3 divides 12, but 12 does not divide 3
- 3 divides 3
- 3 does not divide 4, and 4 does not divide 3
- 3 divides 12, and 12 divides 24
! Symmetric would mean that $aRb$ always gives $bRa$. One pair without its reversed pair is enough.

# 3.4 (3) > 3.4.2.5
? On the integers without 0 let $aRb$ when $a$ divides $b$. Why is $R$ not antisymmetric there?
+ 2 divides $-2$ and $-2$ divides 2, but $2 \ne -2$
- 2 divides 4, but 4 does not divide 2
- 2 and 3 do not divide each other
- 1 divides every number
! Antisymmetric fails when two different numbers are related both ways. With positive numbers only, this cannot happen.

# 3.4 (3) > 3.4.2.6
? $a,b \in \mathbb{N}$, $b=ka$ and $a=lb$. How do you conclude $a=b$?
+ $a=lka$, so $lk=1$ and $k=l=1$
- $k=l$, so $a=b$
- $a+b=ka+lb$, so $a=b$
- $a$ and $b$ are both prime
! In $\mathbb{N}$ the product $lk$ is 1 only for $l=k=1$. So $R$ is antisymmetric.

# 3.4 (4) > 3.4.4
? On the subsets of $\{1,2,3\}$ let $XRY$ when $X \subseteq Y$. What is $R$?
+ An order relation, but no equivalence relation
- An equivalence relation, but no order relation
- Both
- Neither
! $\subseteq$ is reflexive, antisymmetric and transitive. It is not symmetric: $\{1\} \subseteq \{1,2\}$, but not the other way round.

# 3.4 (4) > 3.4.3.1
? On $\mathbb{N}$ let $aRb$ when $a$ divides $b$. What is $R$?
+ An order relation, because it is reflexive, antisymmetric and transitive
- An equivalence relation, because it is reflexive, symmetric and transitive
- Both an order relation and an equivalence relation
- Neither, because some numbers cannot be compared
! It is not symmetric, so it is no equivalence relation. An order relation may have elements that cannot be compared.

# 3.5 (1) > 3.5.1.1
? Which three properties must you show for an order relation?
+ Reflexive, antisymmetric, transitive
- Reflexive, symmetric, transitive
- Symmetric, antisymmetric, transitive
- Injective, surjective, transitive
! With symmetric instead of antisymmetric it would be an equivalence relation.

# 3.5 (1) > 3.5.1.2
? You have $x \le y$ and $y \le x$ for real numbers. What follows, and which property is it?
+ $x=y$, antisymmetric
- $x=y$, symmetric
- $x \le x$, reflexive
- $x \le y \le x$, transitive
! Antisymmetric means: if both directions hold, the two elements are equal.

# 3.5 (2) > 3.5.2.3
? Which argument shows that the coordinatewise $\le$ on $\mathbb{R}^{2}$ is antisymmetric?
+ $x_{1} \le x_{2}$ and $x_{2} \le x_{1}$ give $x_{1}=x_{2}$, and the same for $y$
- $x_{1} \le x_{1}$ and $y_{1} \le y_{1}$
- $x_{1} \le x_{2} \le x_{3}$ gives $x_{1} \le x_{3}$, and the same for $y$
- $(1,5)$ and $(3,2)$ are not comparable
! Assume both directions and conclude that the points are equal. $x_{1} \le x_{1}$ is reflexivity, the chain with $x_{3}$ is transitivity.

# 3.5 (2) > 3.5.4
? $S$ is the coordinatewise $\le$ on $\mathbb{R}^{2}$. $(x_{1},y_{1})S(x_{2},y_{2})$ and $(x_{2},y_{2})S(x_{3},y_{3})$. What do you write next for transitivity?
+ $x_{1} \le x_{2} \le x_{3}$ and $y_{1} \le y_{2} \le y_{3}$
- $x_{1}=x_{2}$ and $y_{1}=y_{2}$
- $x_{1} \le y_{1}$ and $x_{2} \le y_{2}$
- $x_{1} \le x_{3}$ or $y_{1} \le y_{3}$
! Both coordinates are compared separately. You get $x_{1} \le x_{3}$ and $y_{1} \le y_{3}$, so the pairs are related by $S$.

# 3.5 (3) > 3.5.3.3
? Let $(x_{1},y_{1})S(x_{2},y_{2})$ when $x_{1} \ge x_{2}$ and $y_{1} \ge y_{2}$. Which two points are not comparable?
+ $(1,4)$ and $(2,3)$
- $(1,4)$ and $(1,3)$
- $(2,3)$ and $(0,0)$
- $(5,5)$ and $(4,5)$
! $1 < 2$ but $4 > 3$, so neither point is at least as large in both coordinates.

# 3.6 > 3.6.3.1
? You prove $4^{n} \ge 3n+1$. In the step you have $4^{n+1}=4 \cdot 4^{n} \ge 4(3n+1)$. What is left to show?
+ $4(3n+1) \ge 3(n+1)+1$
- $4(3n+1) \ge 3n+1$
- $4^{n} \ge 3n+1$
- $4^{n+1} \ge 3n+1$
! The claim for $n+1$ has $3(n+1)+1=3n+4$ on the right, and $12n+4 \ge 3n+4$ is true.

# 3.6 > 3.3.1.2
? $2^{n} \ge 3n$ is false for some small $n \ge 1$. At which $n$ can the induction start?
= 4
! $2 < 3$, $4 < 6$ and $8 < 9$, but $16 \ge 12$. The base case must be a true one.

# 3.6 > 3.3.1.3
? You prove $2^{n} \ge n+1$. What is the induction hypothesis?
+ $2^{n} \ge n+1$ holds for one fixed $n$
- $2^{n} \ge n+1$ holds for all $n$
- $2^{n+1} \ge n+2$
- $2^{1} \ge 2$
! $2^{1} \ge 2$ is the base case, and $2^{n+1} \ge n+2$ must be shown in the step. If you assumed it for all $n$, there would be nothing to prove.

# 3.6 > 3.6.3.2
? You prove $2^{n} \ge n+1$. In the step you have $2^{n+1}=2 \cdot 2^{n} \ge 2(n+1)$. Why is this at least $n+2$?
+ $2(n+1)=(n+2)+n$ and $n \ge 0$
- $2(n+1)=n+2$
- $2^{n} \ge 2n$
- $n+2 \ge 2n+2$
! $2n+2$ is larger than $n+2$ by exactly $n$.

# 3.6 > 3.6.3.1
? You prove $2^{n} \ge 2n$ for $n \ge 1$. In the step you have $2^{n+1} \ge 2 \cdot 2n=4n$. What is left to show?
+ $4n \ge 2n+2$, which is true for $n \ge 1$
- $4n \ge 2n$, which is true for $n \ge 0$
- $4n = 2n+2$
- $4n \ge 2^{n}$
! The goal is $2^{n+1} \ge 2(n+1)=2n+2$. And $4n \ge 2n+2$ means $2n \ge 2$.

# 4.1 (1) > 4.1.2.1
? $a_{0}=2$ and $a_{n+1}=5a_{n}$. What is the explicit formula?
+ $a_{n}=2 \cdot 5^{n}$
- $a_{n}=5 \cdot 2^{n}$
- $a_{n}=2+5n$
- $a_{n}=10^{n}$
! Each step multiplies by 5, and it starts at 2. Check: $a_{1}=10=2 \cdot 5^{1}$.

# 4.1 (1) > 4.1.2.3
? $a_{0}=1$, $a_{n+1}=3a_{n}$. You prove $a_{n}=3^{n}$ by induction. What is the step?
+ $a_{n+1}=3a_{n}=3 \cdot 3^{n}=3^{n+1}$
- $a_{n+1}=a_{n}+3=3^{n}+3$
- $a_{n+1}=3^{n}$, because $a_{n}=3^{n}$
- $a_{1}=3 \cdot a_{0}=3$
! First you use the recursion, then the hypothesis $a_{n}=3^{n}$.

# 4.1 (2) > 4.1.3.4
? $b_{0}=1$ and $b_{n+1}=2b_{n}+3$. What is the explicit formula?
+ $b_{n}=4 \cdot 2^{n}-3$
- $b_{n}=2^{n}+3$
- $b_{n}=2^{n}+3n$
- $b_{n}=4 \cdot 2^{n}+3$
! The values are 1, 5, 13, 29. Adding 3 gives 4, 8, 16, 32, so $b_{n}+3=4 \cdot 2^{n}$. The formula $2^{n}+3n$ fits only 1 and 5.

# 4.1 (2) > 4.1.1.2
? $b_{0}=0$ and $b_{n+1}=4b_{n}+3$. What is $b_{3}$?
= 63
! $b_{1}=3$, $b_{2}=15$, $b_{3}=63$. The explicit formula is $b_{n}=4^{n}-1$.

# 4.1 (3) > 4.1.3.2
? $b_{n+1}=3b_{n}+2$. For which starting value $b_{0}$ do all terms stay the same?
= -1
! $c=3c+2$ gives $c=-1$. This value is also subtracted in the explicit formula: $b_{n}=(b_{0}+1) \cdot 3^{n}-1$.

# 4.1 (3) > 4.1.3.4
? $b_{0}=4$ and $b_{n+1}=3b_{n}+2$. What is the explicit formula?
+ $b_{n}=5 \cdot 3^{n}-1$
- $b_{n}=4 \cdot 3^{n}+2$
- $b_{n}=4 \cdot 3^{n}-1$
- $b_{n}=5 \cdot 3^{n}+2$
! $b_{n}=(b_{0}+1) \cdot 3^{n}-1$. Check: $b_{0}=5-1=4$ and $b_{1}=15-1=14=3 \cdot 4+2$.

# 4.2 > 4.2.1.2
? Which map $\mathbb{N} \to \{5,10,15,\ldots\}$ is a bijection?
+ $n \mapsto 5n$
- $n \mapsto n+5$
- $n \mapsto n^{5}$
- $n \mapsto 5$
! Every multiple of 5 is hit exactly once. So the multiples of 5 are countably infinite.

# 4.2 > 4.2.4
? $X$ and $Y$ are countably infinite. Which set is not countable?
+ The set of all maps $X \to \{0,1\}$
- $X \times Y$
- $X \cup Y$
- The set of all finite subsets of $X$
! A map $X \to \{0,1\}$ is the same as a subset of $X$, so there are as many as in $P(X)$. By Cantor that is too many.

# 4.2 > 4.2.2.2
? List $\mathbb{Z}$ as $0, 1, -1, 2, -2, \ldots$ with 0 at position 1. At which position is $-3$?
@ integers
= 7
! The list is 0, 1, $-1$, 2, $-2$, 3, $-3$. Every integer gets one position, so $\mathbb{Z}$ is countable.

# 4.2 > 4.2.3.2
? How do you show that $\mathbb{Q}$ is countable?
+ Send $x=\frac{p}{q}$ in lowest terms with $q>0$ to $(p,q)$. This is injective into $\mathbb{Z} \times \mathbb{N}$, which is countable
- Send $x$ to the next integer. This is a bijection to $\mathbb{Z}$
- List all fractions by size, beginning with the smallest
- $\mathbb{Q}$ is a subset of $\mathbb{R}$, and $\mathbb{R}$ is countable
! Different fractions in lowest terms give different pairs. Together with $\mathbb{N} \subseteq \mathbb{Q}$ and Cantor–Bernstein–Schröder there is a bijection. There is no smallest fraction to begin with.

# 4.2 > 4.2.2.3
? $X=\{x_{1},x_{2},x_{3},\ldots\}$. Which list reaches every element of $X \times \{1,2,3\}$?
+ $(x_{1},1),(x_{1},2),(x_{1},3),(x_{2},1),(x_{2},2),\ldots$
- $(x_{1},1),(x_{2},1),(x_{3},1),\ldots$, and after that all pairs with 2
- $(x_{1},1),(x_{2},2),(x_{3},3)$
- There is no such list
! Each block of three is finite, so every pair has a position. If all pairs with 1 come first, the list never reaches a pair with 2.

# 4.2 > 4.2.2.2
? $X=\{x_{1},x_{2},\ldots\}$ and $Y=\{y_{1},y_{2},\ldots\}$ are countably infinite. How do you list $X \cup Y$?
+ $x_{1},y_{1},x_{2},y_{2},\ldots$, and leave out repetitions
- First all of $X$, then all of $Y$
- $(x_{1},y_{1}),(x_{2},y_{2}),\ldots$
- It is not possible if $X$ and $Y$ share elements
! Alternating reaches every element after finitely many steps. If $X$ comes first, no element of $Y$ gets a position.

# 4.3 (1) > 4.3.1
? $a_{0}=0$, $a_{1}=1$ and $a_{n+2}=a_{n+1}+2a_{n}$. What is $a_{5}$?
= 11
! The values are 0, 1, 1, 3, 5, 11.

# 4.3 (1) > 4.3.1
? $F_{0}=0$, $F_{1}=1$, $F_{n+2}=F_{n+1}+F_{n}$. What is $F_{7}$?
= 13
! The terms are $0,1,1,2,3,5,8,13$.

# 4.3 (2) > 4.3.3.2
? An induction uses $F_{n+2}=F_{n+1}+F_{n}$ in its step. Which base cases must you check?
+ $n=0$ and $n=1$
- Only $n=0$
- Only $n=1$
- None, the recursion is given
! The step uses the two values before, so two starting values must be checked.

# 4.3 (2) > 4.3.2.1
? $\varphi^{2}=\varphi+1$. What is $\varphi^{n+1}+\varphi^{n}$?
+ $\varphi^{n+2}$
- $\varphi^{2n+1}$
- $2\varphi^{n+1}$
- $\varphi^{n+1}+1$
! $\varphi^{n+1}+\varphi^{n}=\varphi^{n}(\varphi+1)=\varphi^{n} \cdot \varphi^{2}$. This is the main step of the induction, and the same holds for $\psi$.

# 4.3 (2) > 4.3.4
? $\varphi=\frac{1+\sqrt{5}}{2}$ and $\psi=\frac{1-\sqrt{5}}{2}$. You check the base case $n=1$ of $F_{n}=\frac{\varphi^{n}-\psi^{n}}{\sqrt{5}}$. What do you use?
+ $\varphi-\psi=\sqrt{5}$
- $\varphi+\psi=1$
- $\varphi \cdot \psi=-1$
- $\varphi-\psi=1$
! $\frac{\varphi-\psi}{\sqrt{5}}=1=F_{1}$. For $n=0$ the numerator is $1-1=0$.

# 4.3 (3) > 4.3.2.2
? You look for a closed form of $a_{n+2}=a_{n+1}+6a_{n}$ with $a_{n}=x^{n}$. Which equation must $x$ satisfy?
+ $x^{2}=x+6$
- $x^{2}=6x+1$
- $x^{2}+x+6=0$
- $x=6x^{2}+1$
! Put in $x^{n+2}=x^{n+1}+6x^{n}$ and divide by $x^{n}$. The solutions are 3 and $-2$. In the Fibonacci case the same step gives the equation of $\varphi$ and $\psi$.

# 4.3 (3) > 4.3.2.3
? Which equation do $\frac{1+\sqrt{5}}{2}$ and $\frac{1-\sqrt{5}}{2}$ both satisfy?
+ $x^{2}=x+1$
- $x^{2}=x-1$
- $x^{2}=5$
- $x^{2}+x=1$
! The solutions of $x^{2}-x-1=0$ are $\frac{1 \pm \sqrt{5}}{2}$. So their powers follow the same recursion as $F_{n}$.

# 4.4 (1) > 4.4.2.1
? The injective map $f(1)=a$, $f(2)=c$ from $\{1,2\}$ to $\{a,b,c\}$ sends each subset $X$ to the set $f(X)$ of its images. Which subset is not reached?
@ image_map
+ $\{a,b\}$
- $\{a,c\}$
- $\{c\}$
- $\emptyset$
! The images are $\emptyset$, $\{a\}$, $\{c\}$ and $\{a,c\}$. Four different subsets give four different images, so $P(\{1,2\})$ fits into $P(\{a,b,c\})$.

# 4.4 (1) > 4.4.2.1
? $f\colon A \to B$ is injective. Which map shows $\operatorname{card}(P(A)) \le \operatorname{card}(P(B))$?
+ $X \mapsto \{f(x) : x \in X\}$
- $X \mapsto f$
- $x \mapsto \{f(x)\}$ for $x \in A$
- $X \mapsto B \setminus A$
! It sends each subset of $A$ to a subset of $B$. Because $f$ is injective, different subsets have different images.

# 4.4 (2) > 4.4.3.3
? $f\colon \{1,2,3\} \to P(\{1,2,3\})$ has $f(1)=\{1,2\}$, $f(2)=\{3\}$, $f(3)=\emptyset$. Which set does Cantor's diagonal argument produce?
@ cantor
+ $\{2,3\}$
- $\{1\}$
- $\{1,2,3\}$
- $\emptyset$
! Take all $x$ with $x \notin f(x)$. $1 \in f(1)$, but $2 \notin \{3\}$ and $3 \notin \emptyset$. The set $\{2,3\}$ is not a value of $f$.

# 4.4 (2) > 4.4.4
? $f\colon A \to P(A)$ and $D=\{x \in A : x \notin f(x)\}$. Suppose $D=f(d)$. What goes wrong?
+ $d \in D$ holds exactly when $d \notin D$
- $D$ is empty
- $D$ is not a subset of $A$
- $f$ is not injective
! $d \in D$ means $d \notin f(d)=D$. This is a contradiction, so no $f$ reaches $D$ and no $f$ is surjective.

# 4.4 (2) > 4.4.3.2
? Which map shows $\operatorname{card}(A) \le \operatorname{card}(P(A))$?
+ $x \mapsto \{x\}$
- $x \mapsto \emptyset$
- $x \mapsto A$
- $x \mapsto P(A)$
! It is injective: $\{x\}=\{y\}$ only for $x=y$. The diagonal argument then excludes equality.

# 4.4 (3) > 4.4.5
? Someone claims that no set is larger than $\mathbb{R}$. Which set disproves it?
+ $P(\mathbb{R})$
- $\mathbb{R} \times \mathbb{R}$
- $\mathbb{R} \cup \mathbb{N}$
- $P(\mathbb{N})$
! By Cantor every set is smaller than its power set. The same argument works for any candidate, so there is no largest cardinality.

# 4.4 (3) > 4.4.5
? Suppose $M$ were a set with the largest cardinality. What is the contradiction?
+ $P(M)$ has a larger cardinality
- $M \times M$ has a larger cardinality
- $M$ would have to be countable
- $M$ would be a subset of $\mathbb{R}$
! By Cantor's theorem $\operatorname{card}(M)<\operatorname{card}(P(M))$ holds for every set, also for infinite ones.

# 4.5 (1) > 4.5.1.2
? A function $f\colon \mathbb{N} \to \{0,1\}$ with $f(n)=0$ for almost all $n$ belongs to the finite set $\{n : f(n)=1\}$. Which function belongs to $\{2,5\}$?
+ $f(2)=f(5)=1$, and $f(n)=0$ for all other $n$
- $f(2)=f(5)=0$, and $f(n)=1$ for all other $n$
- $f(n)=1$ for all $n$ from 2 to 5, and 0 otherwise
- $f(1)=2$ and $f(2)=5$
! The set contains exactly the places where the function is 1.

# 4.5 (2) > 4.5.2.1
? Give a finite subset $T$ of $\mathbb{N}=\{1,2,3,\ldots\}$ the number that is the sum of all $2^{n-1}$ with $n \in T$. Which number belongs to $\{1,3,4\}$?
= 13
! $2^{0}+2^{2}+2^{3}=1+4+8=13$. Every number has exactly one binary form, so the finite subsets are countable.

# 4.5 (2) > 4.5.2.2
? A finite set $T \subseteq \mathbb{N}$ gets the number that is the sum of all $2^{n-1}$ with $n \in T$. Why is this a bijection to $\mathbb{N}_{0}$?
+ Every number has exactly one binary representation
- Every number is a power of 2
- Every finite set has a largest element
- Sums of powers of 2 are always even
! The elements of $T$ are the places with the digit 1. So the finite sets, and with them $M$, are countably infinite.

# 4.5 (3) > 4.5.4
? Which set of functions is countable?
+ All $f\colon \mathbb{N} \to \{0,1,2\}$ with $f(n)=0$ for almost all $n$
- All $f\colon \mathbb{N} \to \{0,1\}$
- All $f\colon \mathbb{N} \to \{0,1\}$ with $f(1)=0$
- All $f\colon \mathbb{N} \to \{0,1\}$ with $f(n)=0$ for infinitely many $n$
! Almost all zero means that finitely many values describe $f$. Fixing one value, or having infinitely many zeros, still leaves uncountably many functions.

# 4.5 (3) > 4.5.3.2
? Someone lists maps $f_{1},f_{2},f_{3},\ldots$ from $\mathbb{N}$ to $\{0,1\}$. Which map $g$ is certainly missing?
+ $g(n)=1-f_{n}(n)$
- $g(n)=f_{n}(n)$
- $g(n)=0$
- $g(n)=1-f_{1}(n)$
! $g$ differs from each $f_{n}$ at the place $n$. So no list contains all maps, and the set is not countable.

# 4.6 > 4.6.2.2
? "Any $n \ge 2$ points lie on one line." Step: leave out one point, then a different one. Both groups lie on a line, and the groups overlap, so it is the same line. Where does this fail?
+ From 2 to 3 points, the groups share only one point
- From 3 to 4 points
- In the base case with 2 points
- Nowhere, the claim is true
! Two lines through one common point can be different. As with the horses, the overlap is too small in the smallest step.

# 4.6 > 4.6.2.3
? In the horse argument the two groups of $n$ horses share $n-1$ horses. For which $n \ge 1$ do they share none?
= 1
! For $n=1$ the overlap has $1-1=0$ horses. The step from 1 to 2 horses breaks, and with it the whole induction.

# 4.6 > 4.6.3.2
? In the horse argument the step from $n$ to $n+1$ works for every $n \ge 2$. Which base case would you need?
+ $n=2$, and this one is false
- $n=1$, and this one is false
- $n=0$, and this one is true
- $n=2$, and this one is true
! From two horses of the same colour the step would lead to all others. But any two horses can have different colours.

# 5.1 (1) > 5.1.1.4
? $\mathbb{N}=\{1,2,3,\ldots\}$. Why is $(\mathbb{N},+)$ no group?
+ There is no neutral element
- The addition is not associative
- Sums can leave $\mathbb{N}$
- The addition is not commutative
! The neutral element would be 0. Even with 0 the inverses would be missing. Groups need not be commutative.

# 5.1 (2) > 5.1.5
? Which of these is a group?
+ The positive rational numbers with $\cdot$
- $\mathbb{Q}$ with $\cdot$
- $\mathbb{N}$ with $\cdot$
- $\mathbb{N}_{0}$ with $+$
! The neutral element is 1, and $\frac{a}{b}$ has the inverse $\frac{b}{a}$. In $\mathbb{Q}$ the 0 has no inverse, in $\mathbb{N}$ the 2 has none, and in $\mathbb{N}_{0}$ the 1 has none.

# 5.1 (3) > 5.1.1.5
? Which elements of $(\mathbb{Z} \setminus \{0\},\cdot)$ have an inverse?
+ Only 1 and $-1$
- Only 1
- All of them
- None of them
! The inverse of 2 would be $\frac{1}{2}$, which is no integer. So it is no group, although 1 is neutral.

# 5.1 (4) > 5.1.2.2
? Is $(\mathbb{Z},\min)$ a group?
+ No, there is no neutral element
- No, $\min$ is not associative
- No, there is a neutral element but no inverses
- Yes, with neutral element 0
! A neutral $e$ needs $\min(e,a)=a$ for all $a$, so $e$ would be at least as large as every integer. That does not exist.

# 5.1 (4) > 5.1.2.2
? Why does $(\mathbb{R},\max)$ have no neutral element?
+ It would have to be smaller than or equal to every real number
- It would have to be larger than every real number
- $\max$ is not associative
- 0 is neutral only for addition
! $\max(e,x)=x$ needs $e \le x$ for every $x$. There is no smallest real number.

# 5.1 (5) > 5.1.2.2
? $\mathbb{N}=\{1,2,3,\ldots\}$. What is the neutral element of $(\mathbb{N},\max)$?
= 1
! $\max(1,n)=n$ for every $n$. It is still no group: $\max(2,n)=1$ is impossible, so 2 has no inverse.

# 5.1 (6) > 5.1.3
? What is true of $(P(A),\cup)$ for $A=\{1,2\}$?
+ The neutral element is $\emptyset$, but it is no group
- The neutral element is $\emptyset$, and it is a group
- The neutral element is $A$, but it is no group
- There is no neutral element
! $X \cup \emptyset = X$. But $\{1\} \cup X$ always contains 1, so $\{1\}$ has no inverse.

# 5.1 (6) > 5.1.2.3
? $A$ is not empty. What is true of $(P(A),\cap)$?
+ $A$ is neutral, but $\emptyset$ has no inverse
- $\emptyset$ is neutral, but $A$ has no inverse
- It is a group with the neutral element $A$
- There is no neutral element
! $X \cap A=X$ for every $X \subseteq A$. But $\emptyset \cap X=\emptyset$ is never $A$.

# 5.2 (1) > 5.2.1.2
? 40 students. At least how many must have their birthday in the same month?
= 4
! With at most 3 per month there would be at most $3 \cdot 12 = 36$ students. 40 is more, so some month has at least 4.

# 5.2 (2) > 5.2.1.3
? How many people do you need to be sure that 4 of them have their birthday in the same month?
= 37
! $3 \cdot 12 = 36$ people could still be spread evenly with 3 per month. One more forces a fourth.

# 5.2 (3) > 5.2.1.1
? How many people do you need to be sure that two of them have their birthday on the same day of the week?
= 8
! There are 7 days. With 7 people all days could be different, with 8 at least two share one.

# 5.2 (4) > 5.2.2.3
? An ice cream shop has 8 flavours. How many cups with 3 scoops are there, if order does not matter and flavours may repeat?
= 120
! With repetition and without order: $C(8+3-1,3)=C(10,3)=120$.

# 5.2 (4) > 5.2.2.3
? An ice cream shop has 12 flavours. Which term counts the cups with 3 scoops, if order does not matter and flavours may repeat?
+ $\binom{14}{3}$
- $\binom{12}{3}$
- $12^{3}$
- $12 \cdot 11 \cdot 10$
! Combinations with repetition: $\binom{n+k-1}{k}$ with $n=12$ and $k=3$. $\binom{12}{3}$ counts only cups with three different flavours.

# 5.2 (5) > 5.2.2.2
? An ice cream shop has 9 flavours. How many cups with 3 different flavours are there, if order does not matter?
= 84
! $\binom{9}{3}=\frac{9 \cdot 8 \cdot 7}{6}=84$.

# 5.2 (6) > 5.2.3.2
? 8 flavours, 3 scoops, no order. How many cups have at most two scoops of the same flavour?
= 112
! All cups are $C(10,3)=120$. Take away the 8 cups with three scoops of one flavour.

# 5.3 (1) > 5.3.2.3
? What do you check to show that $5\mathbb{Z}$ is a subgroup of $(\mathbb{Z},+)$?
+ It contains 0, all sums and all negatives of its elements
- It contains 1, all products and all fractions of its elements
- It has fewer elements than $\mathbb{Z}$
- It contains all integers
! $0=5 \cdot 0$, $5a+5b=5(a+b)$ and $-5a=5(-a)$.

# 5.3 (2) > 5.3.4
? Are the odd integers a subgroup of $(\mathbb{Z},+)$?
+ No, $1+1=2$ is not odd
- No, $-1$ is not odd
- Yes, every odd number has an odd inverse
- Yes, sums of odd numbers are odd
! They are not closed, and the neutral element 0 is missing too. The inverses alone are not enough.

# 5.3 (2) > 5.3.3.2
? Why is $\mathbb{N}=\{1,2,3,\ldots\}$ no subgroup of $(\mathbb{Z},+)$?
+ The neutral element 0 and all inverses are missing
- $1+1$ is not in $\mathbb{N}$
- The addition is not associative in $\mathbb{N}$
- $\mathbb{N}$ is infinite
! Sums stay in $\mathbb{N}$, but the inverse of 1 is $-1$.

# 5.3 (3) > 5.3.2.4
? Is $\{-1,1\}$ a subgroup of $(\mathbb{Q} \setminus \{0\},\cdot)$?
+ Yes, it contains 1, all products and all inverses
- No, 0 is missing
- No, it is not closed
- No, $-1$ has no inverse in it
! $(-1)(-1)=1$, so $-1$ is its own inverse, and every product is 1 or $-1$. The neutral element here is 1, not 0.

# 5.3 (3) > 5.3.2.4
? Why is $\mathbb{Q} \setminus \{0\}$ a subgroup of $(\mathbb{R} \setminus \{0\},\cdot)$?
+ 1 is in it, and products and inverses of fractions other than 0 are such fractions
- 0 is in it, and sums and negatives of fractions are fractions
- Between two real numbers there is always a fraction
- Every real number is a product of fractions
! $\frac{a}{b} \cdot \frac{c}{d}=\frac{ac}{bd}$, and the inverse of $\frac{a}{b}$ is $\frac{b}{a}$.

# 5.3 (4) > 5.3.3.3
? Is $\{z \in \mathbb{C} : |z|=1\}$ a subgroup of $(\mathbb{C} \setminus \{0\},\cdot)$?
+ Yes, $|zw|=|z||w|=1$ and $|z^{-1}|=1$
- No, $1+1$ does not lie in it
- No, 0 is missing
- No, $i$ has no inverse in it
! The operation is multiplication, so sums do not matter. The inverse of $i$ is $-i$, which also has modulus 1.

# 5.4 (1) > 5.4.1
? What are the additive neutral element, the multiplicative neutral element and the additive inverse of 7 in $\mathbb{Z}$?
+ 0, 1 and $-7$
- 1, 0 and $-7$
- 0, 1 and $\frac{1}{7}$
- 0, 0 and 7
! $7+0=7$, $7 \cdot 1=7$ and $7+(-7)=0$.

# 5.4 (1) > 5.4.7.2
? Why is the ring $\mathbb{Z}$ no field?
+ 2 has no multiplicative inverse in $\mathbb{Z}$
- 2 has no additive inverse in $\mathbb{Z}$
- The multiplication is not commutative
- 0 has no multiplicative inverse
! In a field every element except 0 needs a multiplicative inverse. $\frac{1}{2}$ is no integer. That 0 has no inverse is true in every field.

# 5.4 (2) > 5.4.7.2
? What are the additive and the multiplicative inverse of $-\frac{2}{5}$ in $\mathbb{Q}$?
+ $\frac{2}{5}$ and $-\frac{5}{2}$
- $-\frac{5}{2}$ and $\frac{2}{5}$
- $\frac{2}{5}$ and $\frac{5}{2}$
- $-\frac{2}{5}$ and $\frac{5}{2}$
! $-\frac{2}{5}+\frac{2}{5}=0$, and $-\frac{2}{5} \cdot (-\frac{5}{2})=1$.

# 5.4 (3) > 5.4.5
? What is $(3\mathbb{Z},+,\cdot)$?
+ A ring without a multiplicative neutral element
- A ring with multiplicative neutral element 3
- A field
- No ring, because products leave $3\mathbb{Z}$
! Sums, negatives and products of multiples of 3 are multiples of 3. But 1 is not in $3\mathbb{Z}$, and $3 \cdot 3 = 9 \ne 3$.

# 5.4 (4) > 5.4.3
? In $(\mathbb{N}_{0},\min,+)$ the operation $\min$ plays the role of addition. Why is it not a ring?
+ $\min$ has no neutral element in $\mathbb{N}_{0}$
- $\min$ is not associative
- $\min$ is not commutative
- $+$ is not associative
! A neutral $e$ would need $\min(e,a)=a$ for every $a$, so it would be the largest number. Check the axioms one by one: the addition must be an abelian group.

# 5.4 (4) > 5.4.4
? In $(\mathbb{N}_{0},\max,+)$ the operation $\max$ plays the role of addition. Why is it no ring?
+ 0 is neutral for $\max$, but 1 has no inverse
- $\max$ has no neutral element in $\mathbb{N}_{0}$
- $\max$ is not commutative
- $+$ has no neutral element in $\mathbb{N}_{0}$
! $\max(0,n)=n$. But $\max(1,x)=0$ is impossible.

# 5.4 (5) > 5.4.4
? In $(P(A),\cup,\cap)$ with $A \ne \emptyset$ the operation $\cup$ plays the role of addition. Why is it no ring?
+ $X \cup Y=\emptyset$ is impossible for $X \ne \emptyset$, so $X$ has no additive inverse
- $\cup$ has no neutral element
- $\cap$ has no neutral element
- $\cap$ does not distribute over $\cup$
! $\emptyset$ is neutral for $\cup$ and $A$ is neutral for $\cap$. The distributive law holds, only the inverses are missing.

# 5.5 (1) > 5.5.3.2
? How do you prove $1>0$ in an ordered field?
+ $1 \ne 0$ and $1=1 \cdot 1$ is a square, so it is positive
- 1 is the smallest natural number
- $1-0=1$
- $1>0$ is an axiom of every field
! If $1<0$, then $-1>0$ and $(-1)(-1)=1$ would be positive, a contradiction.

# 5.5 (2) > 5.5.3.1
? You prove $a^{2} \ge 0$ in an ordered field. What do you use in the case $a < 0$?
+ $a^{2}=(-a)(-a)$ with $-a>0$
- $a^{2}=-(a \cdot a)$
- $a^{2} > a$
- $a^{2}=2a$
! The product of two positive elements is positive. The cases $a>0$ and $a=0$ are direct.

# 5.5 (3) > 5.5.2.3
? In an ordered field $a < 0$ and $b < 0$. What do you know about $ab$?
+ $ab > 0$
- $ab < 0$
- $ab = 0$
- Nothing, it depends on the field
! $-a > 0$ and $-b > 0$, and the product of positive elements is positive: $(-a)(-b)=ab>0$.

# 5.5 (3) > 5.5.1.2
? In an ordered field $0 < a < b$. What follows?
+ $\frac{1}{b} < \frac{1}{a}$
- $\frac{1}{a} < \frac{1}{b}$
- $b^{2} < a^{2}$
- $-a < -b$
! Multiply $a < b$ by the positive element $\frac{1}{ab}$. Example: $2 < 4$ and $\frac{1}{4} < \frac{1}{2}$.

# 5.5 (3) > 5.5.1.2
? In an ordered field you have $a>0$ and $b>0$. How do you get $ab>0$?
+ Multiply $0<a$ by the positive $b$: $0 \cdot b<ab$
- Add $b$ to $0<a$: $b<a+b$
- Divide $a$ by $b$
- Use $ab=(-a)b$
! Multiplying by a positive element keeps the order, and $0 \cdot b=0$.

# 5.6 (1) > 5.6.2
? A PIN has 7 digits from 0 to 9. How many PINs are there?
= 10000000
! There are 10 possibilities for each of the 7 places: $10^{7}$.

# 5.6 (2) > 5.6.3
? How many 4-digit PINs have at least one digit twice or more often?
= 4960
! All PINs minus those with only different digits: $10000-10 \cdot 9 \cdot 8 \cdot 7=10000-5040=4960$.

# 5.6 (2) > 5.6.3
? How many codes of 3 different letters can you make from 26 letters?
= 15600
! $26 \cdot 25 \cdot 24=15600$. Order matters and no letter repeats.

# 5.6 (2) > 5.6.3
? How many 4-digit PINs contain only different digits?
= 5040
! $10 \cdot 9 \cdot 8 \cdot 7=5040$.

# 5.6 (3) > 5.6.4.1
? How many 4-digit PINs contain exactly two different digits?
= 630
! Choose the two digits: $C(10,2)=45$. Fill 4 places with them, but not all the same: $2^{4}-2=14$. $45 \cdot 14=630$.

# 5.6 (3) > 5.6.4.1
? A code has 5 places, each with a digit from 1 to 6. How many codes contain exactly two different digits?
= 450
! Choose the two digits: $\binom{6}{2}=15$. Fill the places with them: $2^{5}=32$ ways, minus the 2 with only one digit. $15 \cdot 30=450$.

# 5.7 (1) > 5.7.1.1
? How many ways are there to choose a team of 4 from 10 people?
= 210
! $\binom{10}{4}=\frac{10 \cdot 9 \cdot 8 \cdot 7}{24}=210$.

# 5.7 (2) > 5.7.2.2
? From 12 people you choose a team of 4 and another team of 3. The others have no team. How many ways are there?
= 27720
! $C(12,4) \cdot C(8,3)=495 \cdot 56=27720$. The teams have different sizes, so nothing is counted twice.

# 5.7 (2) > 5.7.2.2
? From 10 people you choose a team of 3 and another team of 2. How many ways are there?
= 2520
! $\binom{10}{3} \cdot \binom{7}{2}=120 \cdot 21=2520$. The teams have different sizes, so nothing is counted twice.

# 5.7 (3) > 5.7.3.2
? 9 people form three teams of 3 without numbers. How many ways are there?
= 280
! $C(9,3) \cdot C(6,3)=84 \cdot 20=1680$ for numbered teams. Divide by $3!=6$, because the teams have no numbers.

# 5.7 (3) > 5.7.3.2
? 8 people form two teams of 4 without numbers. How many ways are there?
= 35
! $\binom{8}{4}=70$ counts every division twice, because the two teams can be swapped.

# 6.1 (1) > 6.1.3.2
? 6 different balls go into 2 identical boxes, and no box stays empty. How many ways are there?
= 31
! $S(6,2)=(2^{6}-2)/2=31$. Divide by 2 because the boxes look the same.

# 6.1 (1) > 6.1.2.3
? 6 different balls go into 3 identical boxes, and no box stays empty. How many ways are there?
= 90
! $S(6,3)=\frac{1}{6}(3^{6}-3 \cdot 2^{6}+3)=\frac{729-192+3}{6}=90$.

# 6.1 (2) > 6.1.3.3
? 4 different balls go into 2 identical boxes, and a box may stay empty. How many ways are there?
= 8
! Add the cases: one box used, $S(4,1)=1$, or both used, $S(4,2)=7$.

# 6.1 (2) > 6.1.3.3
? 6 different balls go into 3 identical boxes, and boxes may stay empty. You know $S(6,1)=1$, $S(6,2)=31$ and $S(6,3)=90$. How many ways are there?
= 122
! Exactly one, two or three boxes are used: $1+31+90=122$.

# 6.2 (1) > 6.2.3.1
? A prime $p$ divides neither $b$ nor $c$. Does $p$ divide $b+c$?
+ It depends: yes for $p=5$, $b=2$, $c=3$, no for $c=1$
- Always
- Never
- Only if $b=c$
! $2+3=5$ is divisible by 5, but $2+1=3$ is not. To answer "it depends", give one example for each case.

# 6.2 (1) > 6.2.1.3
? A prime $p$ divides $c$ but not $b$. Does $p$ divide $b+c$?
+ Never
- Always
- Exactly when $p$ divides $b-c$
- Only for $p=2$
! If $p$ divided $b+c$ and $c$, it would divide the difference $b$.

# 6.2 (2) > 6.2.2.3
? A prime $p$ divides neither $b$ nor $c$. Does $p$ divide $bc$?
+ Never
- Always
- Only if $p$ divides $b+c$
- Only if $b=c$
! If a prime divides a product, it divides one of the factors. Here it divides none of them.

# 6.2 (2) > 6.2.1.2
? A prime $p$ divides $c$ but not $b$. When does $p$ divide $kbc$?
+ Always
- Never
- Exactly when $p$ divides $k$
- Exactly when $p$ divides $kb$
! $c=pm$ gives $kbc=p(kbm)$. One factor that is divisible by $p$ is enough.

# 6.2 (3) > 6.2.1.2
? A prime $p$ divides $a$ and $c$, but not $b$. Does $p$ divide $a+bc$?
+ Always, because $p$ divides $a$ and $bc$
- Never, because $p$ does not divide $b$
- Only if $p$ also divides $b$
- Only if $a=c$
! $p$ divides $c$, so it divides $bc$. The sum of two multiples of $p$ is a multiple of $p$.

# 6.2 (4) > 6.2.1.2
? When does 5 divide $10k+15l$?
+ Always
- Exactly when 5 divides $k$ and $l$
- Exactly when 5 divides $k+l$
- Never
! $10k+15l=5(2k+3l)$. If $p$ divides $a$ and $c$, it divides every $ka+lc$.

# 6.2 (5) > 6.2.3.2
? When does 7 divide $14k+3l$?
+ Exactly when 7 divides $l$
- Always
- Exactly when 7 divides $k$
- Never
! 7 always divides $14k$. So it must divide $3l$, and since 7 is prime and does not divide 3, it must divide $l$.

# 6.2 (6) > 6.2.3.3
? When does 7 divide $3k+3l$?
+ Exactly when 7 divides $k+l$
- Exactly when 7 divides $k$ and $l$
- Always
- Never
! $3k+3l=3(k+l)$ and 7 does not divide 3. A prime that divides a product divides one of the factors. For $k=3$, $l=4$ it works, although 7 divides neither.

# 6.3 > 6.3.2.2
? You prove $C(n,k)=C(n-1,k-1)+C(n-1,k)$ by looking at object $n$. What does $C(n-1,k-1)$ count?
+ The choices that contain object $n$
- The choices that do not contain object $n$
- All choices of $k-1$ out of $n$ objects
- The orders of the $k$ objects
! If object $n$ is in, you still need $k-1$ from the remaining $n-1$. The proof for the Stirling numbers uses the same split.

# 6.3 > 6.3.4.1
? $S(4,3)=6$ and $S(4,4)=1$. What is $S(5,4)$?
= 10
! $S(5,4)=S(4,3)+4 \cdot S(4,4)=6+4=10$.

# 6.3 > 6.3.3.2
? You prove $S(n,k)=S(n-1,k-1)+kS(n-1,k)$ by looking at object $n$. What does $S(n-1,k-1)$ count?
+ The partitions in which object $n$ is alone in its block
- The partitions in which object $n$ is not alone
- The partitions without object $n$
- The partitions with $k-1$ blocks of the same size
! Then the other $n-1$ objects form the remaining $k-1$ blocks.

# 6.3 > 6.3.3.3
? $S(n,k)=S(n-1,k-1)+kS(n-1,k)$. Where does the factor $k$ come from?
+ Object $n$ can join each of the $k$ blocks of the others
- The $k$ blocks can be put in order
- There are $k$ objects in each block
- Object $n$ can be swapped with $k$ others
! If object $n$ is not alone, the other $n-1$ objects already form $k$ blocks. Then there are $k$ choices for object $n$.

# 6.4 > 6.4.4.1
? 60 students all take at least one of three subjects: 35 take $A$, 25 take $B$, 20 take $C$; 10 take $A$ and $B$, 8 take $A$ and $C$, 3 take all three. How many take $B$ and $C$?
= 5
! $60=35+25+20-10-8-x+3=65-x$, so $x=5$.

# 6.4 > 6.4.2.1
? How many of the numbers from 1 to 100 are divisible by 2, 3 or 5?
= 74
! $50+33+20-16-10-6+3=74$. Subtract the multiples of 6, 10 and 15, then add those of 30 back.

# 6.4 > 6.4.2.1
? Which formula gives $|A \cup B \cup C|$?
+ $|A|+|B|+|C|-|A \cap B|-|A \cap C|-|B \cap C|+|A \cap B \cap C|$
- $|A|+|B|+|C|-|A \cap B|-|A \cap C|-|B \cap C|$
- $|A|+|B|+|C|-|A \cap B \cap C|$
- $|A|+|B|+|C|+|A \cap B|+|A \cap C|+|B \cap C|-|A \cap B \cap C|$
! An element of all three sets is added 3 times and removed 3 times, so it must be added once more.

# 6.5 > 6.5.4
? 2 students sit on 2 of 3 seats. After the break both sit down again, nobody on the same seat as before. How many ways are there?
@ seats_3
= 3
! $3 \cdot 2 - 2 \cdot 2 + 1 = 3$: all ways, minus one student back on the old seat, plus both back.

# 6.5 > 6.5.3.1
? 3 students sit on 3 of 5 seats. After the break all sit down again, nobody on the same seat as before. How many ways are there?
@ seats_5
= 32
! $5 \cdot 4 \cdot 3 - 3 \cdot (4 \cdot 3) + 3 \cdot 3 - 1 = 60-36+9-1=32$.

# 6.5 > 6.5.3.1
? 3 students sit on 3 of 4 seats. After the break all sit down again, nobody on the same seat as before. How many ways are there?
@ seats_4
= 11
! All ways: $4 \cdot 3 \cdot 2=24$. Inclusion–exclusion: $24-3 \cdot (3 \cdot 2)+3 \cdot 2-1=11$.

# 6.5 > 6.5.5
? $m$ students sit on $n$ seats, and afterwards nobody may sit on the old seat. Which formula counts the ways?
+ $\sum_{k=0}^{m}(-1)^{k}\binom{m}{k}\frac{(n-k)!}{(n-m)!}$
- $\sum_{k=0}^{m}\binom{m}{k}\frac{(n-k)!}{(n-m)!}$
- $\sum_{k=0}^{m}(-1)^{k}\binom{n}{k}(m-k)!$
- $\frac{n!}{(n-m)!}-m$
! Choose $k$ students who keep their seat. The other $m-k$ sit on the $n-k$ remaining seats in $\frac{(n-k)!}{(n-m)!}$ ways. The signs alternate.

# 6.6 (1) > 6.6.3.1
? Write 37 in the binary system (base 2).
= 100101
! $37=32+4+1$. Or divide by 2: the remainders are 1, 0, 1, 0, 0, 1, read backwards.

# 6.6 (1) > 6.6.3.1
? Write 97 in the binary system (base 2).
= 1100001
! $97=64+32+1$.

# 6.6 (1) > 6.6.3.1
? You divide 42 by 2 again and again. The remainders are 0, 1, 0, 1, 0, 1 in this order. How do you get the binary number?
+ Read them from the last to the first: 101010
- Read them from the first to the last: 010101
- Add them: 3
- Sort them: 111000
! The first remainder is the last digit, the one for $2^{0}$. Check: $32+8+2=42$.

# 6.6 (2) > 6.6.3.1
? Write 50 in base 3.
= 1212
! $50=1 \cdot 27+2 \cdot 9+1 \cdot 3+2$. The remainders of dividing by 3 are 2, 1, 2, 1, read backwards.

# 6.6 (2) > 6.6.3.2
? Write 100 in base 3.
= 10201
! $100=81+2 \cdot 9+1=1 \cdot 3^{4}+0 \cdot 3^{3}+2 \cdot 3^{2}+0 \cdot 3+1$.

# 6.6 (3) > 6.6.3.1
? Write 68 in base 5.
= 233
! $68=2 \cdot 25+3 \cdot 5+3$.

# 6.6 (3) > 6.6.3.2
? Write 99 in base 5.
= 344
! $99=3 \cdot 25+4 \cdot 5+4$.

# 7.1 (1) > 7.1.1.5
? $z=2+i$. What is $z^{-1}$?
+ $\frac{2}{5}-\frac{1}{5}i$
- $\frac{2}{5}+\frac{1}{5}i$
- $2-i$
- $\frac{1}{2}+i$
! $z^{-1}$ is the conjugate divided by $|z|^{2}$: $\frac{2-i}{2^{2}+1^{2}}$.

# 7.1 (1) > 7.1.2.4
? $z=1-i$. What is $z^{4}$?
= -4
! $z^{2}=1-2i+i^{2}=-2i$, and $(-2i)^{2}=4i^{2}=-4$.

# 7.1 (1) > 7.1.1.4
? $z=3-4i$. What are the conjugate and the modulus?
@ complex_modulus
+ $3+4i$ and 5
- $-3+4i$ and 5
- $3+4i$ and 7
- $4-3i$ and 25
! The conjugate changes the sign of the imaginary part. $|z|=\sqrt{9+16}=5$.

# 7.1 (2) > 7.1.2.3
? What does multiplication by $z=-2i$ do to a complex number?
+ It doubles the length and turns by 90° clockwise
- It doubles the length and turns by 90° counterclockwise
- It doubles the length and mirrors at the real axis
- It only turns by 180°
! $|z|=2$ is the stretch, and the argument of $-2i$ is $-\frac{\pi}{2}$.

# 7.1 (2) > 7.1.2.2
? What are the polar coordinates of $z=\sqrt{3}+i$?
@ complex_polar
+ $r=2$, $\varphi=\frac{\pi}{6}$
- $r=2$, $\varphi=\frac{\pi}{3}$
- $r=4$, $\varphi=\frac{\pi}{6}$
- $r=\sqrt{2}$, $\varphi=\frac{\pi}{4}$
! $r=\sqrt{3+1}=2$, and $\cos \varphi=\frac{\sqrt{3}}{2}$, $\sin \varphi=\frac{1}{2}$ give $\varphi=\frac{\pi}{6}$.

# 7.1 (3) > 7.1.3.2
? How does $w^{2}-2w+10$ split into linear factors over $\mathbb{C}$?
+ $(w-1-3i)(w-1+3i)$
- $(w+1-3i)(w+1+3i)$
- $(w-3-i)(w-3+i)$
- $(w-1-9i)(w-1+9i)$
! $(w-1)^{2}=-9$, so $w=1 \pm 3i$. For a solution $a$ the factor is $w-a$.

# 7.2 (1) > 7.2.2.1
? Why is $\{(x,y,z) \in \mathbb{R}^{3} : x-y+2z=3\}$ not a subspace?
+ It does not contain $(0,0,0)$
- It contains $(3,0,0)$
- It has infinitely many elements
- Its equation has three variables
! $0-0+0=0$ is not 3. Testing the zero vector is the fastest check.

# 7.2 (1) > 7.2.2.3
? Which of these is a subspace of $\mathbb{R}^{3}$?
+ $\{(x,y,z) : 3x-y=0, \, z=x\}$
- $\{(x,y,z) : x \ge 0\}$
- $\{(x,y,z) : xy=0\}$
- $\{(x,y,z) : 3x-y=1\}$
! Equations of the form "sum $=0$" give subspaces. $x \ge 0$ fails for the factor $-1$, $xy=0$ fails for $(1,0,0)+(0,1,0)$, and $3x-y=1$ does not contain $(0,0,0)$.

# 7.2 (2) > 7.2.4
? Which vectors form a basis of $\{(x,y,z) \in \mathbb{R}^{3} : 2x+y-z=0\}$?
+ $(1,0,2)$ and $(0,1,1)$
- $(1,0,-2)$ and $(0,1,1)$
- Only $(1,0,2)$
- $(1,0,0)$, $(0,1,0)$ and $(0,0,1)$
! Solve for $z=2x+y$ and put in $x=1$, $y=0$, then $x=0$, $y=1$. The dimension is 2.

# 7.2 (2) > 7.2.4
? What is the dimension of $\{(x,y,z) \in \mathbb{R}^{3} : x=2y, \, z=0\}$?
= 1
! Only $y$ is free. A basis is $(2,1,0)$.

# 7.3 (1) > 7.3.1.2
? What are the solutions of $z^{2}+25=0$ in $\mathbb{C}$?
+ $5i$ and $-5i$
- $5$ and $-5$
- Only $5i$
- $25i$ and $-25i$
! $z^{2}=-25$ and $(\pm 5i)^{2}=-25$.

# 7.3 (2) > 7.3.1.3
? What are the solutions of $z^{2}-6z+13=0$ in $\mathbb{C}$?
+ $3+2i$ and $3-2i$
- $-3+2i$ and $-3-2i$
- $3+4i$ and $3-4i$
- $2+3i$ and $2-3i$
! $z=3 \pm \sqrt{9-13}=3 \pm \sqrt{-4}=3 \pm 2i$.

# 7.3 (2) > 7.3.1.4
? How does $z^{2}-4z+5$ split into linear factors over $\mathbb{C}$?
+ $(z-2-i)(z-2+i)$
- $(z+2-i)(z+2+i)$
- $(z-1)(z-5)$
- $(z-2i)(z+2i)$
! The zeros are $2+i$ and $2-i$. Each zero $w$ gives the factor $z-w$.

# 7.3 (3) > 7.3.2.3
? $z^{3}=27i$ has three solutions with modulus 3. How far apart are the arguments of two neighbours?
+ $\frac{2\pi}{3}$
- $\frac{\pi}{3}$
- $\pi$
- $\frac{\pi}{6}$
! The solutions divide the full circle $2\pi$ into three equal parts. The smallest argument is $\frac{\pi}{2} : 3 = \frac{\pi}{6}$.

# 7.3 (3) > 7.3.2.3
? $z^{3}=-8$. All solutions have the modulus 2. What are their arguments?
+ $\frac{\pi}{3}$, $\pi$ and $\frac{5\pi}{3}$
- $0$, $\frac{2\pi}{3}$ and $\frac{4\pi}{3}$
- $\frac{\pi}{6}$, $\frac{5\pi}{6}$ and $\frac{3\pi}{2}$
- $\pi$, $2\pi$ and $3\pi$
! $-8$ has the argument $\pi$. A third of it is $\frac{\pi}{3}$, and neighbours are $\frac{2\pi}{3}$ apart.

# 7.3 (4) > 7.3.4
? Which number solves $z^{3}=27i$?
+ $-3i$
- $3i$
- $3$
- $-3$
! $(-3i)^{3}=-27i^{3}=-27 \cdot (-i)=27i$. For $3i$ you get $-27i$.

# 7.3 (4) > 7.3.3
? Which number has the modulus 2 and the argument $\frac{\pi}{3}$?
+ $1+\sqrt{3}i$
- $\sqrt{3}+i$
- $2+\frac{\pi}{3}i$
- $1-\sqrt{3}i$
! $2(\cos \frac{\pi}{3}+i \sin \frac{\pi}{3})=2(\frac{1}{2}+\frac{\sqrt{3}}{2}i)$.

# 7.4 (1) > 7.4.2.1
? Are $v_{1}=(1,2,1)$, $v_{2}=(0,1,1)$, $v_{3}=(1,3,2)$ linearly independent?
+ No, $v_{3}=v_{1}+v_{2}$
- Yes, no vector is a multiple of another
- Yes, three vectors in $\mathbb{R}^{3}$ are always independent
- No, because $v_{2}$ contains a 0
! It is not enough to compare pairs. One vector may also be a sum of the two others.

# 7.4 (2) > 7.4.2.2
? $v_{1}=(1,0,1)$, $v_{2}=(0,1,2)$, $v_{3}=(1,1,3)$. What is the dimension of their span?
= 2
! $v_{3}=v_{1}+v_{2}$ adds nothing new, and $v_{1},v_{2}$ are independent.

# 7.4 (2) > 7.4.2.3
? $v_{1}=(1,2,1)$, $v_{2}=(0,1,1)$ and $v_{3}=v_{1}+v_{2}$. What is a basis of their span?
+ $(v_{1},v_{2})$
- $(v_{1},v_{2},v_{3})$
- $(v_{3})$
- $(v_{1},v_{2},(0,0,1))$
! $v_{3}$ adds nothing new, and $v_{1}$, $v_{2}$ are independent. The dimension is 2.

# 7.4 (3) > 7.4.3.1
? For which number $t$ does $(2,3,t)$ lie in the span of $(1,0,1)$ and $(0,1,2)$?
= 8
! The two entries in front force $2 \cdot (1,0,1)+3 \cdot (0,1,2)=(2,3,8)$.

# 7.4 (4) > 7.4.4.2
? Which vector extends $(1,0,1)$ and $(0,1,2)$ to a basis of $\mathbb{R}^{3}$?
+ $(0,0,1)$
- $(1,1,3)$
- $(2,0,2)$
- $(0,2,4)$
! It must lie outside the span $\{(a,b,a+2b)\}$. All the wrong vectors have this form, $(0,0,1)$ does not.

# 7.5 (1) > 7.5.2.2
? For which number $t$ are $(2,1)$ and $(6,t)$ linearly dependent?
= 3
! $(6,t)$ must be a multiple of $(2,1)$. The factor is 3, so $t=3$.

# 7.5 (1) > 7.5.4
? You test $(1,0)$ and $(2,1)$ with $a(1,0)+b(2,1)=(0,0)$. What do you get?
+ $a+2b=0$ and $b=0$, so $a=b=0$: independent
- $a+2b=0$, so $a=-2b$: dependent
- $a=0$ and $2b=1$: independent
- $a+b=0$ and $2a=0$: dependent
! Each coordinate gives one equation. Only $a=b=0$ solves both.

# 7.5 (2) > 7.5.2.2
? Are $(1,-2,3)$ and $(-2,4,-6)$ linearly independent?
+ No, $2(1,-2,3)+(-2,4,-6)=(0,0,0)$
- No, because the signs are different
- Yes, because they are two different vectors
- Yes, because $\mathbb{R}^{3}$ has dimension 3
! The vector $(-2,4,-6)$ is $-2$ times $(1,-2,3)$. So there is a combination of 0 with factors other than 0.

# 7.5 (3) > 7.5.2.5
? Are $v_{1}=(1,2,0)$, $v_{2}=(0,1,1)$, $v_{3}=(1,3,1)$ linearly independent?
+ No, $v_{1}+v_{2}-v_{3}=0$
- No, because some entries are 0
- Yes, none is a multiple of another one
- Yes, three vectors in $\mathbb{R}^{3}$ always are
! By the definition only the coefficients $0,0,0$ may give the zero vector. Here $1,1,-1$ do as well.

# 7.5 (4) > 7.5.1.2
? $a(1,0,0)+b(0,1,0)+c(0,0,1)=(0,0,0)$. What follows?
+ $a=b=c=0$, so the vectors are independent
- $a+b+c=0$, so the vectors are dependent
- $a=b=c=1$, so the vectors are independent
- Nothing, because there are three unknowns
! The left side is $(a,b,c)$. It is $(0,0,0)$ only if all three factors are 0.

# 7.6 (1) > 7.6.2.2
? $v_{1},v_{2},v_{3}$ are independent. Why are $v_{1},v_{2}$ independent too?
+ $av_{1}+bv_{2}=0$ is also $av_{1}+bv_{2}+0v_{3}=0$, so $a=b=0$
- $v_{3}$ is a combination of $v_{1}$ and $v_{2}$
- Two vectors are always independent
- They are not: leaving out a vector can make the others dependent
! A combination of 0 with two vectors is a special combination of all three. There all factors must be 0.

# 7.6 (2) > 7.5.4
? $v_{1},v_{2},v_{3}$ are independent. What about $v_{1}$, $v_{1}+v_{2}$, $v_{1}+v_{2}+v_{3}$?
+ They are independent too
- They are dependent, because $v_{1}$ appears three times
- They are dependent, because they are sums
- They are independent only in $\mathbb{R}^{3}$
! From $a v_{1}+b(v_{1}+v_{2})+c(v_{1}+v_{2}+v_{3})=0$ follows $c=0$, then $b+c=0$, then $a+b+c=0$. So all are 0.

# 7.6 (2) > 7.5.2.5
? $v_{1},v_{2}$ are independent. What about $v_{1}$, $v_{2}$, $v_{1}+v_{2}$?
+ They are dependent, because $v_{1}+v_{2}-(v_{1}+v_{2})=0$
- They are independent, because all three are different
- They are independent, because $v_{1},v_{2}$ are
- It depends on $v_{1}$ and $v_{2}$
! The factors $1,1,-1$ are not all 0 and give 0.

# 7.6 (3) > 7.6.2.4
? Four vectors span a space of dimension 3. What is true?
+ They are dependent, so they are no basis
- They are a basis
- They are independent
- The dimension must be 4
! Every basis of this space has exactly 3 vectors. Four vectors there are always dependent.

# 7.6 (4) > 7.6.3.2
? "Every vector space has a basis." Is this true?
+ Yes, even $\{0\}$, with the empty set as its basis
- No, $\{0\}$ has none
- No, only spaces of finite dimension have one
- Yes, and every space has exactly one
! For infinite dimensions the proof uses the axiom of choice (Zorn's lemma). A space can have many different bases.

# 7.6 (5) > 7.6.3.3
? One basis of $V$ has 4 elements. What is true of every other basis of $V$?
+ It has exactly 4 elements
- It has at least 4 elements
- It has at most 4 elements
- There is no other basis
! All bases of a space have the same number of elements. This number is the dimension.

# 7.6 (6) > 7.6.4
? Are $(0,0)$ and $(1,2)$ linearly dependent?
+ Yes, $(0,0)=0 \cdot (1,2)$
- Yes, $(1,2)$ is a multiple of $(0,0)$
- No, neither is a multiple of the other
- No, only one of them is the zero vector
! One vector must be a multiple of the other, but it does not work in both directions: every multiple of $(0,0)$ is $(0,0)$.

# 8.1 (1) > 8.1.4
? Do $1+x$, $x+x^{2}$ and $1-x^{2}$ form a basis of the polynomials of degree at most 2?
+ No, $(1+x)-(x+x^{2})=1-x^{2}$
- No, a basis needs only two polynomials
- Yes, three polynomials always do
- Yes, none is a multiple of another one
! They are dependent. Always set up $a p_{1}+b p_{2}+c p_{3}=0$ and compare the coefficients.

# 8.1 (1) > 8.1.2.1
? You test $1+x$, $x+x^{2}$, $1+x^{2}$ with $a(1+x)+b(x+x^{2})+c(1+x^{2})=0$. Which equations do you get?
+ $a+c=0$, $a+b=0$, $b+c=0$
- $a+b=0$, $b+c=0$, $a+b+c=0$
- $a+b+c=0$ only
- $a=0$, $b=0$, $c=1$
! Compare the factors of $1$, $x$ and $x^{2}$. The only solution is $a=b=c=0$, and three independent vectors in a space of dimension 3 are a basis.

# 8.1 (2) > 8.1.5
? What are the coordinates of $3+5x+2x^{2}$ in the basis $(1, \, 1+x, \, x^{2})$?
+ $(-2,5,2)$
- $(3,5,2)$
- $(5,-2,2)$
- $(-2,3,2)$
! From $a \cdot 1+b(1+x)+c x^{2}$ you get $b=5$, $a+b=3$ and $c=2$, so $a=-2$.

# 8.1 (2) > 8.1.5
? What are the coordinates of $4+2x+7x^{2}$ in the basis $(1+x, \, 1-x, \, x^{2})$?
+ $(3,1,7)$
- $(1,3,7)$
- $(4,2,7)$
- $(2,4,7)$
! $a+b=4$ and $a-b=2$ give $a=3$ and $b=1$.

# 8.1 (2) > 8.1.5
? What are the coordinates of $3+4x+5x^{2}$ in the basis $(1+x, \, x+x^{2}, \, 1+x^{2})$?
+ $(1,3,2)$
- $(3,4,5)$
- $(2,1,3)$
- $(1,2,3)$
! $a+c=3$, $a+b=4$, $b+c=5$ give $a=1$, $b=3$, $c=2$.

# 8.1 (3) > 8.1.1.3
? What are the coordinates of $1+x^{2}$ in the basis $(1, \, x, \, x^{2})$?
+ $(1,0,1)$
- $(1,1,0)$
- $(1,1,1)$
- $(0,1,0)$
! In this basis you can read off the coordinates. There is no $x$, so its coordinate is 0.

# 8.2 (1) > 8.2.1
? $f(x,y,z)=(x+y,y+z)$. Which calculation shows $f(cv)=cf(v)$?
+ $(cx+cy,cy+cz)=c(x+y,y+z)$
- $(x+y+c,y+z+c)=c(x+y,y+z)$
- $(x+y,y+z)=(0,0)$
- $(cx+y,y+cz)=c(x+y,y+z)$
! Replace $x,y,z$ by $cx,cy,cz$ and factor out $c$. For $f(u+v)=f(u)+f(v)$ you do the same with sums.

# 8.2 (2) > 8.2.3.1
? What is true of $f\colon \mathbb{R}^{3} \to \mathbb{R}^{2}$, $f(x,y,z)=(x-y,y-z)$?
+ It is surjective but not injective
- It is injective but not surjective
- It is bijective
- It is neither injective nor surjective
! The kernel has dimension 1, so it is not injective. The image has dimension $3-1=2$, so it is all of $\mathbb{R}^{2}$.

# 8.2 (3) > 8.2.2.2
? $f(x,y,z)=(x-y,y-z)$. Which vector spans the kernel?
+ $(1,1,1)$
- $(1,-1,1)$
- $(1,0,1)$
- $(0,0,0)$
! $x=y$ and $y=z$, so all three are equal.

# 8.2 (3) > 8.2.4.1
? $f\colon \mathbb{R}^{4} \to \mathbb{R}^{2}$ is linear and surjective. What is the dimension of its kernel?
= 2
! $\dim(\ker f)+\dim(\operatorname{im} f)=4$ and the image has dimension 2.

# 8.2 (3) > 8.2.2.2
? $f(x,y,z)=(x+y,y+z)$. Which vector spans the kernel?
+ $(1,-1,1)$
- $(1,1,1)$
- $(1,-1,-1)$
- $(1,0,1)$
! $x=-y$ and $z=-y$. For $y=-1$ this gives $(1,-1,1)$.

# 8.2 (3) > 8.2.4.1
? $f\colon \mathbb{R}^{3} \to \mathbb{R}^{2}$ has a kernel of dimension 1. What is a basis of its image?
+ $(1,0)$ and $(0,1)$
- $(1,1)$ alone
- $(1,0,0)$ and $(0,1,0)$
- It cannot be said
! The image has dimension $3-1=2$. So it is all of $\mathbb{R}^{2}$, and every basis of $\mathbb{R}^{2}$ is a basis of it.

# 8.3 (1) > 8.3.5
? Which vectors extend $(1,1,0,0)$ and $(0,1,0,0)$ to a basis of $\mathbb{R}^{4}$?
+ $(0,0,1,0)$ and $(0,0,0,1)$
- $(1,0,0,0)$ and $(0,0,1,0)$
- $(0,0,1,0)$ and $(0,0,2,0)$
- Only $(0,0,1,1)$
! The given vectors already span all $(x,y,0,0)$, including $(1,0,0,0)$. Two directions are missing.

# 8.3 (2) > 8.3.2.3
? $W_{1}=\{(x,y,z,0)\}$ and $W_{2}=\{(0,y,z,w)\}$ in $\mathbb{R}^{4}$. What is the dimension of $W_{1} \cap W_{2}$?
= 2
! The common vectors are $(0,y,z,0)$. Then $\dim(W_{1}+W_{2})=3+3-2=4$.

# 8.3 (2) > 8.3.2.2
? $W_{1}=\{(x,0,0,w)\}$ and $W_{2}=\{(0,y,0,w)\}$ in $\mathbb{R}^{4}$. What is a basis of $W_{1}+W_{2}$?
+ $(1,0,0,0)$, $(0,1,0,0)$, $(0,0,0,1)$
- $(1,0,0,0)$, $(0,1,0,0)$, $(0,0,1,0)$, $(0,0,0,1)$
- $(0,0,0,1)$
- $(1,0,0,1)$, $(0,1,0,1)$
! The sum contains all vectors with third coordinate 0. $(0,0,0,1)$ lies in both spaces, but counts only once.

# 8.3 (3); (4) > 8.3.3
? $\dim W_{1}=3$, $\dim W_{2}=2$ and $\dim(W_{1}+W_{2})=4$. What is $\dim(W_{1} \cap W_{2})$, and is the sum direct?
+ 1, not direct
- 1, direct
- 0, direct
- 5, not direct
! $4=3+2-x$ gives $x=1$. A sum is direct only if the intersection is $\{0\}$.

# 8.3 (4) > 8.3.4.1
? When is the sum $W_{1}+W_{2}$ direct?
+ Exactly when $W_{1} \cap W_{2}=\{0\}$
- Exactly when $W_{1}+W_{2}$ is the whole space
- Exactly when $\dim W_{1}=\dim W_{2}$
- Exactly when $W_{1} \cap W_{2}=\emptyset$
! Then every vector of the sum has only one way to be written as $w_{1}+w_{2}$. The intersection is never empty, because it contains 0.

# 8.4 (1) > 8.4.3.1
? $f(x,y)=(4x,4y)$ and $g(x,y)=(x+2,y)$. What are $f(1,3)$ and $g(1,3)$?
+ $(4,12)$ and $(3,3)$
- $(4,12)$ and $(3,5)$
- $(5,7)$ and $(3,3)$
- $(4,3)$ and $(2,3)$
! $f$ multiplies both coordinates by 4. $g$ adds 2 to the first coordinate only.

# 8.4 (2) > 8.4.1.1
? What do you calculate to show that $f(x,y)=(3x,-y)$ is linear?
+ $f(u+v)=f(u)+f(v)$ and $f(cu)=c f(u)$ for all $u,v,c$
- Only $f(0,0)=(0,0)$
- That $f(u)=f(v)$ implies $u=v$
- $f(1,0)$ and $f(0,1)$ only
! $f(0,0)=(0,0)$ is necessary but not sufficient: $(x,y) \mapsto (x^{2},y)$ has it too and is not linear.

# 8.4 (3) > 8.4.2.2
? Is $g(x,y)=(x,y-3)$ linear?
+ No, $g(0,0)=(0,-3)$
- No, $g$ is not injective
- Yes, it contains no products
- Yes, $g(0,0)=(0,0)$
! A linear map sends the zero vector to the zero vector. This is the fastest test.

# 8.5 (1) > 8.5.2.1
? Write $(5,4)$ as $a \cdot (1,2)+b \cdot (1,0)$. What are $a$ and $b$?
+ $a=2$, $b=3$
- $a=3$, $b=2$
- $a=4$, $b=1$
- $a=5$, $b=4$
! The lower entry gives $2a=4$, the upper one $a+b=5$.

# 8.5 (1) > 8.5.2.2
? Write $(x,y)=a(1,1)+b(1,-1)$. What are $a$ and $b$?
+ $a=\frac{x+y}{2}$, $b=\frac{x-y}{2}$
- $a=x+y$, $b=x-y$
- $a=\frac{x-y}{2}$, $b=\frac{x+y}{2}$
- $a=x$, $b=y$
! $a+b=x$ and $a-b=y$. Adding gives $2a=x+y$, subtracting gives $2b=x-y$.

# 8.5 (2) > 8.5.1.1
? $h$ is linear with $h(1,1)=(2,0)$ and $h(1,-1)=(0,2)$. What is $h(3,1)$?
+ $(4,2)$
- $(2,4)$
- $(6,2)$
- $(3,1)$
! $(3,1)=2 \cdot (1,1)+1 \cdot (1,-1)$, so $h(3,1)=2 \cdot (2,0)+(0,2)$.

# 8.5 (2) > 8.5.5
? $h$ is linear with $h(1,1)=(2,0)$ and $h(1,-1)=(0,2)$. What is the formula for $h(x,y)$?
+ $(x+y, \, x-y)$
- $(x-y, \, x+y)$
- $(2x, \, 2y)$
- $(2x+y, \, 2x-y)$
! $(x,y)=\frac{x+y}{2}(1,1)+\frac{x-y}{2}(1,-1)$. Apply $h$ to both parts.

# 8.5 (3) > 8.5.4.2
? $h(x,y)=(x+y, \, x-y)$. What is $h^{-1}(a,b)$?
+ $(\frac{a+b}{2}, \, \frac{a-b}{2})$
- $(a+b, \, a-b)$
- $(\frac{1}{a+b}, \, \frac{1}{a-b})$
- $(a-b, \, a+b)$
! Solve $x+y=a$ and $x-y=b$ for $x$ and $y$. Because there is always exactly one solution, $h$ is an isomorphism.

# 8.5 (4) > 8.5.3.2
? $h(x,y)=(x+y, \, x-y)$ is an isomorphism. What are the images of $(1,0)$ and $(0,1)$, and why do they form a basis?
+ $(1,1)$ and $(1,-1)$, because an isomorphism maps a basis to a basis
- $(1,1)$ and $(1,-1)$, because all vectors form a basis
- $(1,0)$ and $(0,-1)$, because $h$ is linear
- $(2,0)$ and $(0,2)$, because $h$ is injective
! $h(1,0)=(1,1)$ and $h(0,1)=(1,-1)$. Injective keeps them independent, surjective makes them span the space.

# 8.6 (1) > 8.6.1.4
? What is the standard matrix of $f(x,y)=(x-y,2x,3y)$?
+ $\begin{pmatrix}1&-1\\2&0\\0&3\end{pmatrix}$
- $\begin{pmatrix}1&2&0\\-1&0&3\end{pmatrix}$
- $\begin{pmatrix}1&-1\\0&2\\3&0\end{pmatrix}$
- $\begin{pmatrix}1&1\\2&0\\0&3\end{pmatrix}$
! The columns are $f(1,0)=(1,2,0)$ and $f(0,1)=(-1,0,3)$.

# 8.6 (2) > 8.6.2.1
? $F=\begin{pmatrix}1&0\\1&1\\0&2\end{pmatrix}$ and $G=\begin{pmatrix}1&1&0\\0&0&1\end{pmatrix}$. What is $GF$?
+ $\begin{pmatrix}2&1\\0&2\end{pmatrix}$
- $\begin{pmatrix}1&1\\0&2\end{pmatrix}$
- $\begin{pmatrix}2&0\\1&2\end{pmatrix}$
- $\begin{pmatrix}1&1&0\\1&1&1\\0&0&2\end{pmatrix}$
! $G$ is $2 \times 3$ and $F$ is $3 \times 2$, so $GF$ is $2 \times 2$. Row times column: $1+1=2$, $0+1=1$, $0$, $2$.

# 8.6 (3) > 8.6.3.1
? $f(x,y)=(x,x+y,2y)$ and $g(a,b,c)=(a+b,c)$. What is $g(f(x,y))$?
+ $(2x+y, \, 2y)$
- $(x+y, \, 2y)$
- $(2x+2y, \, y)$
- $(x, \, x+y, \, 2y)$
! $a+b=x+(x+y)$ and $c=2y$. The factors are the entries of the matrix $GF$.

# 8.6 (4) > 8.6.3.2
? $F$ is the $3 \times 2$ matrix of $f$ and $G$ is the $2 \times 3$ matrix of $g$. What is $FG$?
+ A $3 \times 3$ matrix: first $g$, then $f$
- A $3 \times 3$ matrix: first $f$, then $g$
- A $2 \times 2$ matrix: first $g$, then $f$
- A $2 \times 2$ matrix: first $f$, then $g$
! $(3 \times 2)(2 \times 3)$ gives $3 \times 3$. In $FGx$ the matrix next to $x$ acts first.

# 8.7 (1) > 8.7.1.2
? $A=\begin{pmatrix}2&0&1\\1&-1&3\end{pmatrix}$ and $v=(1,2,4)$ as a column. What is $Av$?
+ $(6,11)$
- $(6,15)$
- $(11,6)$
- $(3,11)$
! $2 \cdot 1+0 \cdot 2+1 \cdot 4=6$ and $1 \cdot 1-1 \cdot 2+3 \cdot 4=11$.

# 8.7 (2) > 8.7.2.1
? $A=\begin{pmatrix}4&1&0\\2&5&7\end{pmatrix}$. What is $Ae_{2}$?
+ $(1,5)$
- $(2,5,7)$
- $(4,2)$
- $(0,7)$
! $Ae_{j}$ is always column $j$ of $A$.

# 8.7 (2) > 8.7.2.1
? $A$ is a matrix and $e_{j}$ is the $j$-th standard basis vector. What is $Ae_{j}$?
+ The $j$-th column of $A$
- The $j$-th row of $A$
- The entry in row $j$ and column $j$
- $j$ times the matrix $A$
! In each row only the entry in column $j$ is multiplied by 1, all others by 0.

# 8.8 (1) > 8.8.1.2
? $A=\begin{pmatrix}1&3\\0&1\end{pmatrix}$, $B=\begin{pmatrix}1&0\\2&1\end{pmatrix}$. What is the upper right entry of $2A+B$?
= 6
! $2 \cdot 3+0=6$. Sums and multiples are calculated entry by entry.

# 8.8 (1) > 8.8.1.1
? $A=\begin{pmatrix}1&3\\0&1\end{pmatrix}$, $B=\begin{pmatrix}1&0\\2&1\end{pmatrix}$. What is $A+B$?
+ $\begin{pmatrix}2&3\\2&2\end{pmatrix}$
- $\begin{pmatrix}7&3\\2&1\end{pmatrix}$
- $\begin{pmatrix}1&0\\0&1\end{pmatrix}$
- $\begin{pmatrix}2&3\\2&1\end{pmatrix}$
! Matrices of the same size are added entry by entry.

# 8.8 (2) > 8.8.2
? $A=\begin{pmatrix}1&3\\0&1\end{pmatrix}$, $B=\begin{pmatrix}1&0\\2&1\end{pmatrix}$. What is $AB$?
+ $\begin{pmatrix}7&3\\2&1\end{pmatrix}$
- $\begin{pmatrix}1&3\\2&7\end{pmatrix}$
- $\begin{pmatrix}1&0\\0&1\end{pmatrix}$
- $\begin{pmatrix}2&3\\2&2\end{pmatrix}$
! Row times column: $1 \cdot 1+3 \cdot 2=7$ and so on. $\begin{pmatrix}1&3\\2&7\end{pmatrix}$ is $BA$, so the order matters.

# 8.8 (2) > 8.8.2
? $A=\begin{pmatrix}1&3\\0&1\end{pmatrix}$, $B=\begin{pmatrix}1&0\\2&1\end{pmatrix}$. What is $BA$?
+ $\begin{pmatrix}1&3\\2&7\end{pmatrix}$
- $\begin{pmatrix}7&3\\2&1\end{pmatrix}$
- $\begin{pmatrix}1&0\\0&1\end{pmatrix}$
- $\begin{pmatrix}1&2\\3&7\end{pmatrix}$
! Rows of $B$ times columns of $A$. The lower right entry is $2 \cdot 3+1 \cdot 1=7$.

# 8.8 (3) > 8.8.3.3
? You found one pair of matrices with $AB \ne BA$. What does it show?
+ Matrix multiplication is not commutative
- $AB \ne BA$ holds for all matrices
- One of the two products is wrong
- Matrix multiplication is not associative
! One counterexample is enough. For special pairs, for example with the identity matrix, $AB=BA$ still holds.

# 9.1 (1) > 9.1.4
? $f(x,y)=(x+y,x-y,2x)$. What is the image of the basis vector $(1,2)$?
+ $(3,-1,2)$
- $(3,1,2)$
- $(-1,3,2)$
- $(3,-1,4)$
! $1+2=3$, $1-2=-1$ and $2 \cdot 1=2$. These images are the start of every representation matrix.

# 9.1 (2) > 9.1.3
? $C=((1,0,0),(1,1,0),(1,1,1))$. What are the $C$-coordinates of $(3,2,1)$?
+ $(1,1,1)$
- $(3,2,1)$
- $(6,3,1)$
- $(1,2,3)$
! Solve from below: $c_{3}=1$, $c_{2}+c_{3}=2$, $c_{1}+c_{2}+c_{3}=3$.

# 9.1 (2) > 9.1.2.2
? $f(b_{1})$ has the $C$-coordinates $(2,0,1)$ and $f(b_{2})$ has the $C$-coordinates $(1,3,4)$. What is the matrix of $f$ with respect to $B$ and $C$?
+ $\begin{pmatrix}2&1\\0&3\\1&4\end{pmatrix}$
- $\begin{pmatrix}2&0&1\\1&3&4\end{pmatrix}$
- $\begin{pmatrix}1&2\\3&0\\4&1\end{pmatrix}$
- $\begin{pmatrix}2&1\\1&3\\0&4\end{pmatrix}$
! The coordinates of the images are the columns, in the order of the basis vectors.

# 9.1 (3) > 9.1.5
? $f$ has the matrix $\begin{pmatrix}1&2\\0&1\\3&0\end{pmatrix}$ from $B$ to $C$, and $u$ has the $B$-coordinates $(2,1)$. What are the $C$-coordinates of $f(u)$?
+ $(4,1,6)$
- $(5,1,6)$
- $(4,1,3)$
- $(2,1,6)$
! Matrix times coordinates: $2+2=4$, $0+1=1$, $6+0=6$. Use the coordinates of $u$, not $u$ itself.

# 9.1 (3) > 9.1.1
? $B=((1,1),(1,-1))$. What are the $B$-coordinates of $u=(7,3)$, which you need before you multiply?
+ $(5,2)$
- $(7,3)$
- $(10,4)$
- $(2,5)$
! $a+b=7$ and $a-b=3$ give $a=5$, $b=2$.

# 9.2 (1) > 9.2.1.1
? $A=\begin{pmatrix}0&1\\1&0\end{pmatrix}$, $B=\begin{pmatrix}3&0\\0&2\end{pmatrix}$. What is $AB$?
+ $\begin{pmatrix}0&2\\3&0\end{pmatrix}$
- $\begin{pmatrix}0&3\\2&0\end{pmatrix}$
- $\begin{pmatrix}0&0\\0&0\end{pmatrix}$
- $\begin{pmatrix}3&1\\1&2\end{pmatrix}$
! From the left $A$ swaps the rows of $B$. $\begin{pmatrix}0&3\\2&0\end{pmatrix}$ is $BA$.

# 9.2 (1) > 9.2.1.1
? $A=\begin{pmatrix}0&1\\1&0\end{pmatrix}$, $B=\begin{pmatrix}3&0\\0&2\end{pmatrix}$. What is $BA$?
+ $\begin{pmatrix}0&3\\2&0\end{pmatrix}$
- $\begin{pmatrix}0&2\\3&0\end{pmatrix}$
- $\begin{pmatrix}3&0\\0&2\end{pmatrix}$
- $\begin{pmatrix}3&1\\1&2\end{pmatrix}$
! $A$ on the right swaps the columns of $B$. $A$ on the left would swap the rows.

# 9.2 (2) > 9.2.2.3
? $f_{A}(x)=Ax$ and $f_{B}(x)=Bx$. What is the standard matrix of $f_{B} \circ f_{A}$?
+ $BA$
- $AB$
- $A+B$
- $B^{-1}A$
! $f_{B}(f_{A}(x))=B(Ax)=(BA)x$.

# 9.2 (2) > 9.2.3
? $A=\begin{pmatrix}1&2\\0&1\end{pmatrix}$ and $B=\begin{pmatrix}1&0\\3&1\end{pmatrix}$. What is the standard matrix of $f_{A} \circ f_{B}$?
+ $\begin{pmatrix}7&2\\3&1\end{pmatrix}$
- $\begin{pmatrix}1&2\\3&7\end{pmatrix}$
- $\begin{pmatrix}2&2\\3&2\end{pmatrix}$
- $\begin{pmatrix}1&0\\0&1\end{pmatrix}$
! $f_{A}(f_{B}(x))=A(Bx)=(AB)x$, so you need $AB$ and not $BA$.

# 9.3 (1) > 9.3.2.1
? $f(x,y)=(4x-y,-x+4y)$ and $B=((1,1),(1,-1))$. What are the images of the two basis vectors?
+ $(3,3)$ and $(5,-5)$
- $(3,3)$ and $(3,-3)$
- $(5,5)$ and $(3,-3)$
- $(4,-1)$ and $(-1,4)$
! $f(1,1)=(4-1,-1+4)$ and $f(1,-1)=(4+1,-1-4)$. $(4,-1)$ and $(-1,4)$ are the images of the standard basis.

# 9.3 (2) > 9.3.3.1
? $f(x,y)=(4x-y,-x+4y)$ and $B=((1,1),(1,-1))$. What is the matrix of $f$ in the basis $B$?
+ $\begin{pmatrix}3&0\\0&5\end{pmatrix}$
- $\begin{pmatrix}5&0\\0&3\end{pmatrix}$
- $\begin{pmatrix}4&-1\\-1&4\end{pmatrix}$
- $\begin{pmatrix}3&5\\3&-5\end{pmatrix}$
! $f(1,1)=(3,3)=3b_{1}$ and $f(1,-1)=(5,-5)=5b_{2}$. The coordinates $(3,0)$ and $(0,5)$ are the columns.

# 9.3 (2) > 9.3.1.2
? $f(b_{1})=2b_{1}-b_{2}$ and $f(b_{2})=4b_{2}$. What is the matrix of $f$ in the basis $(b_{1},b_{2})$?
+ $\begin{pmatrix}2&0\\-1&4\end{pmatrix}$
- $\begin{pmatrix}2&-1\\0&4\end{pmatrix}$
- $\begin{pmatrix}2&4\\-1&0\end{pmatrix}$
- $\begin{pmatrix}-1&0\\2&4\end{pmatrix}$
! The coordinates of the images are the columns, not the rows.

# 9.4 (1) > 9.4.4.2
? $B=((1,2),(1,3))$. Which matrix changes $B$-coordinates into standard coordinates?
+ $\begin{pmatrix}1&1\\2&3\end{pmatrix}$
- $\begin{pmatrix}1&2\\1&3\end{pmatrix}$
- $\begin{pmatrix}3&-1\\-2&1\end{pmatrix}$
- $\begin{pmatrix}1&0\\0&1\end{pmatrix}$
! Write the basis vectors as columns. $\begin{pmatrix}3&-1\\-2&1\end{pmatrix}$ is the inverse and changes in the opposite direction.

# 9.4 (2) > 9.4.3.2
? What is the inverse of $\begin{pmatrix}1&1\\2&3\end{pmatrix}$?
+ $\begin{pmatrix}3&-1\\-2&1\end{pmatrix}$
- $\begin{pmatrix}1&-1\\-2&3\end{pmatrix}$
- $\begin{pmatrix}3&1\\2&1\end{pmatrix}$
- $\begin{pmatrix}-3&1\\2&-1\end{pmatrix}$
! Swap the diagonal, negate the two other entries and divide by $1 \cdot 3-1 \cdot 2=1$.

# 9.4 (3) > 9.4.5.2
? $B=((1,2),(1,3))$. What are the $B$-coordinates of $(4,9)$?
+ $(3,1)$
- $(1,3)$
- $(4,9)$
- $(13,35)$
! $a+b=4$ and $2a+3b=9$ give $b=1$, $a=3$. If you get $(13,35)$, you used the matrix in the wrong direction.

# 9.4 (3) > 9.4.5.2
? $B=((1,1),(1,-1))$. What are the $B$-coordinates of $(8,2)$?
+ $(5,3)$
- $(8,2)$
- $(10,6)$
- $(3,5)$
! $a+b=8$ and $a-b=2$. Multiplying the inverse change-of-basis matrix by $(8,2)$ gives the same.

# 9.5 > 9.5.3.3
? $f\colon U \to V$ and $g\colon V \to U$ are linear with $f \circ g=\operatorname{id}_{V}$. Which preimage does $v \in V$ have under $f$?
+ $g(v)$
- $f(v)$
- $v$
- None in general
! $f(g(v))=v$. So $f$ is surjective. The same idea shows which of the two maps is surjective when $g \circ f=\operatorname{id}_{U}$.

# 9.5 > 9.5.2.3
? $g \circ f=\operatorname{id}_{U}$ with linear $f\colon U \to V$, $\dim U=2$ and $\dim V=3$. Can $f$ be surjective?
+ No, its image has dimension at most 2
- No, because $f$ is not injective
- Yes, always
- Yes, if $g$ is injective
! $f$ is injective here, but from a 2-dimensional space it cannot fill a 3-dimensional one.

# 9.5 > 9.5.3.2
? $g \circ f=\operatorname{id}_{U}$. You show that $f$ is injective and take $f(x)=f(y)$. What is the next line?
+ $x=g(f(x))=g(f(y))=y$
- $x=f(g(x))=f(g(y))=y$
- $x=y$, because $f$ is linear
- $f(x)-f(y)=0$, so $x=0$
! Apply $g$ to both sides and use $g \circ f=\operatorname{id}_{U}$. $f \circ g$ need not be the identity.

# 9.5 > 9.5.3.3
? $g \circ f=\operatorname{id}_{U}$ with $f\colon U \to V$ and $g\colon V \to U$. You show that $g$ is surjective and take $u \in U$. Which $v \in V$ has $g(v)=u$?
+ $v=f(u)$
- $v=g(u)$
- $v=u$
- $v=0$
! $g(f(u))=u$. $g(u)$ makes no sense, because $u$ lies in $U$ and not in $V$.

# 9.6 > 9.6.1.2
? $A'=QAP$, and $Q$, $A$, $P$ are invertible. What is the inverse of $A'$?
+ $P^{-1}A^{-1}Q^{-1}$
- $Q^{-1}A^{-1}P^{-1}$
- $QA^{-1}P$
- $PA^{-1}Q$
! Inverses reverse the order: $QAP \cdot P^{-1}A^{-1}Q^{-1}=I$.

# 9.6 > 9.6.4
? $A'=QAP$ with invertible $P$ and $Q$, and $A$ has rank 3. What is the rank of $A'$?
= 3
! Invertible factors only change the bases, not the dimension of the image. That is why $A$ and $A'$ are invertible together.

# 9.6 > 9.6.2.2
? Why are the change-of-basis matrices $P$ and $Q$ in $A'=QAP$ always invertible?
+ Changing back to the old basis undoes them
- They only contain the entries 0 and 1
- $A$ is invertible
- They are symmetric
! The product of a change of basis and the change back is the identity matrix. This does not depend on $A$.

# 9.6 > 9.6.3.2
? $A'=QAP$ with invertible $P$ and $Q$. You know that $A'$ is invertible. How do you see that $A$ is invertible?
+ $A=Q^{-1}A'P^{-1}$ is a product of invertible matrices
- $A=P^{-1}A'Q^{-1}$ is a product of invertible matrices
- $A=A'$
- $A=QA'P$ is a product of invertible matrices
! Multiply $A'=QAP$ by $Q^{-1}$ from the left and by $P^{-1}$ from the right. The order must be kept.

# 10.1 (1) > 10.1.1
? What is the standard matrix of $f(x,y,z)=(2x-z,x+y+3z)$?
+ $\begin{pmatrix}2&0&-1\\1&1&3\end{pmatrix}$
- $\begin{pmatrix}2&-1&0\\1&1&3\end{pmatrix}$
- $\begin{pmatrix}2&1\\0&1\\-1&3\end{pmatrix}$
- $\begin{pmatrix}2&0&1\\1&1&3\end{pmatrix}$
! Three inputs give three columns. The missing $y$ in the upper line is a 0.

# 10.1 (2) > 10.1.2.2
? $f(x,y,z)=(x+2y,y+z)$. Which vector spans the kernel?
+ $(2,-1,1)$
- $(2,1,-1)$
- $(-2,1,1)$
- $(1,-1,1)$
! $y=-z$ and $x=-2y=2z$. With $z=1$ you get $(2,-1,1)$.

# 10.1 (3) > 10.1.4
? $f$ has the standard matrix $\begin{pmatrix}1&2&0\\2&4&0\end{pmatrix}$. What is the dimension of its kernel?
= 2
! All columns are multiples of $(1,2)$, so the image has dimension 1. $3-1=2$.

# 10.1 (3) > 10.1.3.2
? What is a basis of the image of $f(x,y,z)=(x-y+z, \, 2x-2y+2z)$?
+ $(1,2)$
- $(1,0)$ and $(0,1)$
- $(1,-1,1)$
- $(2,1)$
! The columns $(1,2)$, $(-1,-2)$ and $(1,2)$ are multiples of $(1,2)$. The kernel has dimension 2, and $2+1=3$.

# 10.2 (1) > 10.2.3
? $A=\begin{pmatrix}0&1\\1&0\end{pmatrix}$ and $B=((1,1),(1,-1))$. What is the matrix of $x \mapsto Ax$ in the basis $B$?
+ $\begin{pmatrix}1&0\\0&-1\end{pmatrix}$
- $\begin{pmatrix}-1&0\\0&1\end{pmatrix}$
- $\begin{pmatrix}0&1\\1&0\end{pmatrix}$
- $\begin{pmatrix}1&1\\1&-1\end{pmatrix}$
! $A(1,1)=(1,1)=b_{1}$ and $A(1,-1)=(-1,1)=-b_{2}$.

# 10.2 (1) > 10.2.3
? $A=\begin{pmatrix}2&-1\\-1&2\end{pmatrix}$ and $B=((1,1),(1,-1))$. What is the matrix of $x \mapsto Ax$ in the basis $B$?
+ $\begin{pmatrix}1&0\\0&3\end{pmatrix}$
- $\begin{pmatrix}3&0\\0&1\end{pmatrix}$
- $\begin{pmatrix}1&3\\1&-3\end{pmatrix}$
- $\begin{pmatrix}2&-1\\-1&2\end{pmatrix}$
! $A(1,1)=(1,1)$ and $A(1,-1)=(3,-3)$. In the basis $B$ these have the coordinates $(1,0)$ and $(0,3)$.

# 10.2 (2) > 10.2.2.3
? For the basis-change formula you need the inverse of $P=\begin{pmatrix}1&1\\1&-1\end{pmatrix}$. What is it?
+ $\frac{1}{2}\begin{pmatrix}1&1\\1&-1\end{pmatrix}$
- $\begin{pmatrix}1&1\\1&-1\end{pmatrix}$
- $\frac{1}{2}\begin{pmatrix}-1&1\\1&1\end{pmatrix}$
- $\begin{pmatrix}1&-1\\-1&-1\end{pmatrix}$
! $ad-bc=-2$. Swap the diagonal, negate the two other entries and divide by $-2$.

# 10.2 (2) > 10.2.4.1
? $P$ has the vectors of $B$ as columns. Which formula gives the matrix $M$ in the basis $B$ from the standard matrix $A$?
+ $M=P^{-1}AP$
- $M=PAP^{-1}$
- $M=AP$
- $M=P^{-1}A$
! $P$ changes $B$-coordinates into standard ones, $A$ applies the map, and $P^{-1}$ changes back. The matrix that acts first stands on the right.

# 10.3 (1) > 10.3.2.2
? What is the kernel of $f(x,y)=(x-2y,3x-6y)$?
+ All multiples of $(2,1)$
- All multiples of $(1,2)$
- All multiples of $(1,3)$
- Only $(0,0)$
! Both equations say $x=2y$.

# 10.3 (1) > 10.3.2.3
? What is the image of $f(x,y)=(x-2y,3x-6y)$?
+ All multiples of $(1,3)$
- All multiples of $(2,1)$
- All multiples of $(3,1)$
- All of $\mathbb{R}^{2}$
! $f(x,y)=(x-2y) \cdot (1,3)$. Kernel and image both have dimension 1, and $1+1=2$.

# 10.3 (2) > 10.3.4
? $f(x,y)=(x-2y,3x-6y)$. How does the dimension formula look for $f$?
+ $1+1=2$
- $0+2=2$
- $2+0=2$
- $1+2=3$
! The kernel is spanned by $(2,1)$ and the image by $(1,3)$. The sum is the dimension of the domain $\mathbb{R}^{2}$.

# 10.4 (1) > 10.4.1.1
? $A=\begin{pmatrix}1&0\\0&0\end{pmatrix}$, $B=\begin{pmatrix}0&1\\0&0\end{pmatrix}$. What is $(A+B)^{2}$?
+ $\begin{pmatrix}1&1\\0&0\end{pmatrix}$
- $\begin{pmatrix}1&2\\0&0\end{pmatrix}$
- $\begin{pmatrix}1&0\\0&0\end{pmatrix}$
- $\begin{pmatrix}2&2\\0&0\end{pmatrix}$
! Add first, then multiply $\begin{pmatrix}1&1\\0&0\end{pmatrix}$ by itself. The formula $A^{2}+2AB+B^{2}$ gives $\begin{pmatrix}1&2\\0&0\end{pmatrix}$, which is different.

# 10.4 (1) > 10.4.4
? $A=\begin{pmatrix}1&0\\0&0\end{pmatrix}$, $B=\begin{pmatrix}0&1\\0&0\end{pmatrix}$. What is $A^{2}+2AB+B^{2}$?
+ $\begin{pmatrix}1&2\\0&0\end{pmatrix}$
- $\begin{pmatrix}1&1\\0&0\end{pmatrix}$
- $\begin{pmatrix}1&0\\0&0\end{pmatrix}$
- $\begin{pmatrix}1&2\\0&1\end{pmatrix}$
! $A^{2}=A$, $AB=B$ and $B^{2}=0$. So the sum is $A+2B$.

# 10.4 (2) > 10.4.1.3
? What is $(A+B)^{2}-(A^{2}+2AB+B^{2})$ for square matrices?
+ $BA-AB$
- Always 0
- $AB+BA$
- $2AB$
! $(A+B)^{2}=A^{2}+AB+BA+B^{2}$. The two results are equal exactly when $AB=BA$.

# 10.4 (2) > 10.4.2.1
? When is $(A+B)^{2}=A^{2}+2AB+B^{2}$ for square matrices?
+ Exactly when $AB=BA$
- Always
- Never
- Exactly when $A=B$
! $(A+B)^{2}=A^{2}+AB+BA+B^{2}$. You may write $2AB$ only if $BA=AB$.

# 10.5 (1) > 10.5.1.2
? What is the standard matrix of $g(x,y,z)=(2x+z,y)$?
+ $\begin{pmatrix}2&0&1\\0&1&0\end{pmatrix}$
- $\begin{pmatrix}2&1&0\\0&1&0\end{pmatrix}$
- $\begin{pmatrix}2&0\\0&1\\1&0\end{pmatrix}$
- $\begin{pmatrix}2&1\\1&0\end{pmatrix}$
! The columns are $g(1,0,0)=(2,0)$, $g(0,1,0)=(0,1)$ and $g(0,0,1)=(1,0)$.

# 10.5 (1) > 10.5.1.2
? What is the standard matrix of $f(x,y)=(x+3y, \, 2x, \, y)$?
+ $\begin{pmatrix}1&3\\2&0\\0&1\end{pmatrix}$
- $\begin{pmatrix}1&2&0\\3&0&1\end{pmatrix}$
- $\begin{pmatrix}1&3\\2&0\\1&0\end{pmatrix}$
- $\begin{pmatrix}3&1\\0&2\\1&0\end{pmatrix}$
! The columns are $f(1,0)=(1,2,0)$ and $f(0,1)=(3,0,1)$.

# 10.5 (2) > 10.5.4
? $F=\begin{pmatrix}1&0\\2&1\\0&3\end{pmatrix}$ belongs to $f$ and $G=\begin{pmatrix}1&1&0\\0&1&1\end{pmatrix}$ to $g$. What is the matrix of $g \circ f$?
+ $\begin{pmatrix}3&1\\2&4\end{pmatrix}$
- $\begin{pmatrix}3&2\\1&4\end{pmatrix}$
- $\begin{pmatrix}1&3\\4&2\end{pmatrix}$
- It does not exist
! Calculate $GF$: the rows of $G$ times the columns of $F$, for example $1 \cdot 1+1 \cdot 2+0 \cdot 0=3$.

# 10.5 (2) > 10.5.2.3
? $f\colon \mathbb{R}^{2} \to \mathbb{R}^{3}$ has the matrix $F$ and $g\colon \mathbb{R}^{3} \to \mathbb{R}^{2}$ has the matrix $G$. Which product belongs to $g \circ f$, and what size does it have?
+ $GF$, $2 \times 2$
- $FG$, $3 \times 3$
- $GF$, $3 \times 3$
- $FG$, $2 \times 2$
! $f$ acts first, so $F$ stands on the right. $(2 \times 3)$ times $(3 \times 2)$ is $2 \times 2$.

# 10.6 (1) > 10.6.2.3
? $x+2y-z=0$, $2x+y+z=0$, $3x+3y=0$. What do you notice?
+ $3x+3y=0$ is the sum of the two others, so it can be left out
- The system has no solution
- The only solution is $(0,0,0)$
- All three equations are multiples of each other
! Two equations for three unknowns remain. A homogeneous system always has the solution $(0,0,0)$, and here it has more.

# 10.6 (1) > 10.6.4
? What is the solution set of $x-y=0$, $y+2z=0$?
+ $\{t(-2,-2,1) : t \in \mathbb{R}\}$
- $\{t(2,2,1) : t \in \mathbb{R}\}$
- $\{t(1,1,2) : t \in \mathbb{R}\}$
- $\{(0,0,0)\}$
! Choose $z=t$. Then $y=-2t$ and $x=y=-2t$.

# 10.6 (2) > 10.6.3
? What is the dimension of the solution space of $x+y-z=0$, $2x-y+z=0$, $3x=0$?
= 1
! The equation $3x=0$ is the sum of the two before it, so only two count. $3-2=1$.

# 10.6 (2) > 10.6.4
? Which vector spans the solutions of $x+y-z=0$, $2x-y+z=0$, $3x=0$?
+ $(0,1,1)$
- $(1,1,0)$
- $(0,1,-1)$
- $(1,0,1)$
! $3x=0$ gives $x=0$, and then $y=z$.
''';
