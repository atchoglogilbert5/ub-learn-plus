// Tasks like those on the Mathematics I exercise sheets, with other numbers: two
// or more for every Aufgabe. Who can do them can solve the sheet on paper. They
// must not repeat a sheet task itself. The format is described at parseQuestions.
const mathematik1SheetQuestions = r'''
# 1.1
? Write the truth table of $A \Rightarrow (B \land C)$. In how many of the 8 rows is it true?
= 5
! For $A = 0$ it is true in all 4 rows. For $A = 1$ it is true only when $B = C = 1$. That makes $4 + 1 = 5$.

# 1.1
? Compare $A \Rightarrow (B \lor C)$ and $(A \land \neg B) \Rightarrow C$ in a truth table. What do you find?
+ They agree in all 8 rows, so they are equivalent
- They differ in the row $A=1$, $B=0$, $C=0$
- They differ in the row $A=0$, $B=0$, $C=0$
- They differ in the row $A=1$, $B=1$, $C=0$
! Each of the two is false only for $A=1$, $B=0$, $C=0$. The same final column means equivalent.

# 1.1
? In which rows is $(A \Rightarrow B) \land (B \Rightarrow C) \land (C \Rightarrow A)$ true?
+ Exactly where $A$, $B$ and $C$ have the same value
- Only where all three are true
- In every row
- As soon as two of them have the same value
! A true statement passes its truth around the circle. So either all three are true or all three are false.

# 1.2
? $S$: it snows. $C$: it is cold. You know $S \Rightarrow C$ and $\neg C$. What follows, and why?
+ $\neg S$, by contraposition
- $S$, by a direct proof
- $\neg S$, because the converse holds
- Nothing about $S$
! $S \Rightarrow C$ is equivalent to $\neg C \Rightarrow \neg S$. With $\neg C$ this gives $\neg S$.

# 1.2
? $O$: the shop is open. $L$: the light is on. Which row shows that $O \Rightarrow L$ and $L \Rightarrow O$ are not equivalent?
+ $O=0$, $L=1$
- $O=1$, $L=1$
- $O=0$, $L=0$
- No row, they are equivalent
! For $O=0$, $L=1$ the statement $O \Rightarrow L$ is true, but $L \Rightarrow O$ is false.

# 1.3
? Is $n^{2}+5n+3$ odd for every $n \in \mathbb{N}$?
+ Yes, because $n^{2}+5n = n(n+5)$ is always even
- Yes, because $n^{2}$ is always odd
- No, it is even for $n=1$
- No, it is even for $n=2$
! One of $n$ and $n+5$ is even, so $n(n+5)$ is even. Adding 3 makes the result odd.

# 1.3
? Claim: $2n+5$ is a prime number for every $n \in \mathbb{N}$. What is the smallest counterexample $n \ge 1$?
= 2
! $n=1$ gives the prime 7. $n=2$ gives $9 = 3 \cdot 3$, which is not prime. One counterexample disproves the claim.

# 1.4
? Rule: if a card has a consonant on one side, it has an odd number on the other. You see B, E, 3 and 6. Which cards must you turn over?
+ B and 6
- B and 3
- Only B
- E and 6
! B makes the premise true. Behind 6 there could be a consonant, which would break the rule. E and 3 can never break it.

# 1.4
? Rule: whoever drinks beer is at least 18. One guest drinks beer, one drinks juice, one is 25 and one is 15. Whom must you check?
+ The beer drinker and the 15-year-old
- The beer drinker and the 25-year-old
- Only the beer drinker
- The juice drinker and the 15-year-old
! Check where the premise is true (beer) and where the conclusion is false (15). It is the same logic as with the cards.

# 1.5
? $p(a,b)$ means "key $a$ opens door $b$". How do you write "For every door there is a key that opens it"?
+ $\forall b \exists a \, p(a,b)$
- $\exists a \forall b \, p(a,b)$
- $\forall a \exists b \, p(a,b)$
- $\exists b \forall a \, p(a,b)$
! Start with "for every door" ($\forall b$), then "there is a key" ($\exists a$). With $\exists a \forall b$ one single key would open all doors.

# 1.5
? What is the negation of "No key opens all doors"?
+ There is a key that opens all doors
- Every key opens all doors
- There is a door that no key opens
- Every key fails at some door
! "No key opens all doors" is $\neg \exists a \forall b \, p(a,b)$. The negation removes the $\neg$. "Every key fails at some door" is the original statement again.

# 1.5
? $p(a,b)$ means "key $a$ opens door $b$". Which formula says "There is a key that does not open all doors"?
+ $\exists a \exists b \, \neg p(a,b)$
- $\exists a \forall b \, \neg p(a,b)$
- $\forall a \exists b \, \neg p(a,b)$
- $\exists a \forall b \, p(a,b)$
! "Not all doors" is $\neg \forall b \, p(a,b)$, which is $\exists b \, \neg p(a,b)$. One closed door is enough.

# 1.6
? Is $(A \Rightarrow B) \Rightarrow (\neg A \Rightarrow \neg B)$ a tautology?
+ No, $A=0$, $B=1$ makes it false
- No, $A=1$, $B=0$ makes it false
- No, $A=0$, $B=0$ makes it false
- Yes, it is the contrapositive
! For $A=0$, $B=1$ the premise $A \Rightarrow B$ is true, but $\neg A \Rightarrow \neg B$ is $1 \Rightarrow 0$, so false.

# 1.6
? Is $(A \Rightarrow B) \Rightarrow ((A \Rightarrow C) \Rightarrow (A \Rightarrow (B \land C)))$ a tautology?
+ Yes, $A=1$ and both premises force $B=C=1$
- Yes, because every implication is a tautology
- No, $A=1$, $B=1$, $C=0$ makes it false
- No, $A=0$, $B=0$, $C=0$ makes it false
! Look for a row that makes it false: you would need $A=1$ and $B \land C$ false, but both premises true. The premises then give $B=1$ and $C=1$, a contradiction.

# 2.1
? $M=\{1,2,3,4,5,6\}$, $A=\{1,2,3\}$, $B=\{3,4\}$. What is $(A \cap B)^{c}$?
+ $\{1,2,4,5,6\}$
- $\{5,6\}$
- $\{1,2,4\}$
- $\{3\}$
! $A \cap B = \{3\}$. The complement in $M$ is everything else. De Morgan gives the same: $A^{c} \cup B^{c} = \{4,5,6\} \cup \{1,2,5,6\}$.

# 2.1
? Take $A=\{1,2\}$, $B=\{1,3\}$, $C=\{2,3\}$. What do these sets show?
+ $A \cup B = A \cup C$ alone does not force $B = C$
- $A \cap B = A \cap C$ alone does not force $B = C$
- $A \cup B = A \cup C$ always forces $B = C$
- Both equations together do not force $B = C$
! Both unions are $\{1,2,3\}$ although $B \ne C$. The intersections $\{1\}$ and $\{2\}$ differ, so the example says nothing about both equations together.

# 2.1
? In a proof you have $x \in (A \cap B) \cup C$ and $x \notin C$. What follows?
+ $x \in A$ and $x \in B$
- $x \in A$ or $x \in B$, but perhaps not both
- $x \notin A$
- Nothing about $A$ and $B$
! $x$ lies in $A \cap B$ or in $C$. The case $C$ is excluded, so $x \in A \cap B$. Such case splits prove the distributive laws.

# 2.2
? Negate without $\neg$: $\forall x \in \mathbb{R}\colon x^{2} > 3$
+ $\exists x \in \mathbb{R}\colon x^{2} \le 3$
- $\exists x \in \mathbb{R}\colon x^{2} < 3$
- $\forall x \in \mathbb{R}\colon x^{2} \le 3$
- $\exists x \in \mathbb{R}\colon x^{2} > 3$
! $\forall$ becomes $\exists$, and the opposite of $>$ is $\le$, not $<$.

# 2.2
? Negate without $\neg$: $\exists x \in \mathbb{R} \, \forall y \in \mathbb{R}\colon x > 2 \Rightarrow y \le x$
+ $\forall x \in \mathbb{R} \, \exists y \in \mathbb{R}\colon x > 2 \land y > x$
- $\forall x \in \mathbb{R} \, \exists y \in \mathbb{R}\colon x > 2 \Rightarrow y > x$
- $\forall x \in \mathbb{R} \, \exists y \in \mathbb{R}\colon x \le 2 \land y > x$
- $\exists x \in \mathbb{R} \, \forall y \in \mathbb{R}\colon x > 2 \land y > x$
! Swap both quantifiers. The negation of $P \Rightarrow Q$ is $P \land \neg Q$: the premise stays, the conclusion is negated.

# 2.2
? Negate without $\neg$ and $\ne$: $\exists x \in \mathbb{Z}\colon x^{2} = 5$
+ $\forall x \in \mathbb{Z}\colon x^{2} < 5 \lor x^{2} > 5$
- $\forall x \in \mathbb{Z}\colon x^{2} < 5 \land x^{2} > 5$
- $\exists x \in \mathbb{Z}\colon x^{2} < 5 \lor x^{2} > 5$
- $\forall x \in \mathbb{Z}\colon x^{2} < 5$
! "Not equal" means smaller or larger. It must be OR, because no number is both.

# 2.3
? Write with sets only: $\forall x\colon x \in A \Rightarrow (x \in B \lor x \in C)$
+ $A \subseteq B \cup C$
- $A \subseteq B \cap C$
- $A \cap B \subseteq C$
- $B \cup C \subseteq A$
! "For all $x$: in $A$ implies in ..." is always a subset relation. The OR on the right is a union.

# 2.3
? Write with sets only: $\exists x\colon x \in A \land x \in B \land x \notin C$
+ $(A \cap B) \setminus C \ne \emptyset$
- $(A \cap B) \setminus C = \emptyset$
- $A \cap B \cap C \ne \emptyset$
- $(A \cup B) \setminus C \ne \emptyset$
! "There is an $x$" means that a set is not empty. AND gives the intersection, and $x \notin C$ takes $C$ away.

# 2.4
? $A=\{1,2\}$ and $B=\{2,3\}$. Which set lies in $P(A \cup B)$ but not in $P(A) \cup P(B)$?
+ $\{1,3\}$
- $\{2\}$
- $\{2,3\}$
- $\emptyset$
! $\{1,3\}$ is a subset of $\{1,2,3\}$, but neither of $A$ nor of $B$.

# 2.4
? $A=\{1,2\}$ and $B=\{2\}$. How many elements does $P(A) \setminus P(B)$ have?
= 2
! $P(A)=\{\emptyset,\{1\},\{2\},\{1,2\}\}$ and $P(B)=\{\emptyset,\{2\}\}$. What is left is $\{1\}$ and $\{1,2\}$. Note that $\emptyset$ is gone.

# 2.5
? What is true of $f\colon \mathbb{Z} \to \mathbb{Z}$, $f(n) = 3n$?
+ It is injective but not surjective
- It is surjective but not injective
- It is bijective
- It is neither injective nor surjective
! From $3n=3m$ follows $n=m$. But no integer $n$ gives $3n=1$, so 1 is not reached.

# 2.5
? Which two inputs show that $f\colon \mathbb{R} \to \mathbb{R}$, $f(x)=x^{2}-4x$ is not injective?
+ 1 and 3
- 1 and $-1$
- 2 and $-2$
- 0 and 2
! $f(1)=1-4=-3$ and $f(3)=9-12=-3$. Two different inputs have the same image.

# 2.5
? Which value is never reached by $f\colon \mathbb{R} \to \mathbb{R}$, $f(x)=x^{2}-4x$?
+ $-5$
- $-4$
- $0$
- $100$
! $x^{2}-4x=(x-2)^{2}-4$ is never below $-4$. So $f$ is not surjective.

# 2.5
? Which formula says that $f\colon A \to B$ is surjective?
+ $\forall b \in B \, \exists a \in A\colon f(a)=b$
- $\exists a \in A \, \forall b \in B\colon f(a)=b$
- $\forall a \in A \, \exists b \in B\colon f(a)=b$
- $\forall a,c \in A\colon f(a)=f(c) \Rightarrow a=c$
! Every target value needs an input. $\forall a \exists b$ holds for every function, and the formula with $a=c$ says injective.

# 2.6
? $f\colon \{1\} \to \{1,2\}$ with $f(1)=1$, and $g\colon \{1,2\} \to \{1\}$ with $g(1)=g(2)=1$. What do they show?
+ $g \circ f$ can be injective although $g$ is not
- $g \circ f$ can be injective although $f$ is not
- $g \circ f$ can be surjective although $g$ is not
- $g \circ f$ is injective only if $g$ is
! $g \circ f$ has a single input, so it is injective. $g$ sends 1 and 2 to the same value.

# 2.6
? $f$ and $g$ are injective, and $g(f(x)) = g(f(y))$. What is the next step of the proof?
+ $f(x)=f(y)$, because $g$ is injective
- $f(x)=f(y)$, because $f$ is injective
- $x=y$, because $g$ is injective
- $g(x)=g(y)$, because $f$ is injective
! Undo the outer map first: $g$ injective gives $f(x)=f(y)$. Then $f$ injective gives $x=y$.

# 2.6
? $f\colon A \to B$ and $g\colon B \to C$ are surjective, and $c \in C$. How do you find an $a \in A$ with $g(f(a))=c$?
+ First choose $b$ with $g(b)=c$, then $a$ with $f(a)=b$
- First choose $a$ with $f(a)=c$, then $b$ with $g(b)=a$
- Choose any $a \in A$
- Choose $a$ with $f(a)=g(c)$
! Go backwards from $c$: through $g$ into $B$, then through $f$ into $A$.

# 3.1
? $R=\{(1,1),(2,2),(3,3),(1,2),(2,3)\}$ on $\{1,2,3\}$. Which properties does it have?
+ Only reflexive
- Reflexive and transitive
- Reflexive and symmetric
- Only transitive
! All $(x,x)$ are there. $(2,1)$ is missing, so it is not symmetric. $(1,2)$ and $(2,3)$ are there but $(1,3)$ is not, so it is not transitive.

# 3.1
? Why is $R=\{(1,2),(2,1)\}$ on $\{1,2\}$ not transitive?
+ $(1,1)$ is missing
- $(2,1)$ is the reverse of $(1,2)$
- It has only two pairs
- It is transitive
! From $(1,2)$ and $(2,1)$ transitivity demands $(1,1)$. Always test chains that return to the start as well.

# 3.1
? $R=\{(1,3)\}$ on $\{1,2,3\}$. Which properties does it have?
+ Only transitive
- None of reflexive, symmetric, transitive
- Only symmetric
- Reflexive and transitive
! There is no pair that continues $(1,3)$, so nothing can violate transitivity. $(3,1)$ and $(1,1)$ are missing.

# 3.2
? On $\mathbb{Z}$ let $aRb$ when 5 divides $a-b$. What is the class $[2]$?
+ $\{\ldots,-8,-3,2,7,12,\ldots\}$
- $\{2,7,12,17,\ldots\}$
- $\{\ldots,-7,-2,2,7,\ldots\}$
- $\{\ldots,-5,0,5,10,\ldots\}$
! $[2]=\{2+5k : k \in \mathbb{Z}\}$. Negative $k$ count too, and $-3 = 2-5$.

# 3.2
? 7 divides $a-b$ and 7 divides $b-c$. Which line completes the proof of transitivity?
+ $a-c=(a-b)+(b-c)$
- $a-c=(a-b)-(b-c)$
- $a-c=(a-b)(b-c)$
- $b-a=-(a-b)$
! The sum of two multiples of 7 is a multiple of 7. The line $b-a=-(a-b)$ proves symmetry.

# 3.3
? You prove $2+5+8+\ldots+(3n-1)=n(3n+1)/2$ by induction. What do you add to both sides in the step from $n$ to $n+1$?
+ $3n+2$
- $3n-1$
- $3n+1$
- $3$
! The next term is $3(n+1)-1=3n+2$.

# 3.3
? You prove $4+8+\ldots+4n=2n(n+1)$. What must $2n(n+1)+4(n+1)$ become at the end of the induction step?
+ $2(n+1)(n+2)$
- $2n(n+2)$
- $2(n+1)^{2}$
- $4(n+1)(n+2)$
! Put $n+1$ into the claim: $2(n+1)((n+1)+1)$. Factoring out $2(n+1)$ gives exactly $2(n+1)(n+2)$.

# 3.4
? On the integers without 0 let $aRb$ when $a$ divides $b$. Why is $R$ not antisymmetric there?
+ 2 divides $-2$ and $-2$ divides 2, but $2 \ne -2$
- 2 divides 4, but 4 does not divide 2
- 2 and 3 do not divide each other
- 1 divides every number
! Antisymmetric fails when two different numbers are related both ways. With positive numbers only, this cannot happen.

# 3.4
? On the subsets of $\{1,2,3\}$ let $XRY$ when $X \subseteq Y$. What is $R$?
+ An order relation, but no equivalence relation
- An equivalence relation, but no order relation
- Both
- Neither
! $\subseteq$ is reflexive, antisymmetric and transitive. It is not symmetric: $\{1\} \subseteq \{1,2\}$, but not the other way round.

# 3.4
? $a$ divides $b$ and $b$ divides $c$, with $b=ka$ and $c=lb$. Which line shows that $a$ divides $c$?
+ $c=(lk)a$
- $c=(l+k)a$
- $a=(lk)c$
- $c=(k-l)a$
! Put $b=ka$ into $c=lb$: $c=l(ka)=(lk)a$, and $lk$ is a whole number.

# 3.5
? Let $(x_{1},y_{1})S(x_{2},y_{2})$ when $x_{1} \ge x_{2}$ and $y_{1} \ge y_{2}$. Which two points are not comparable?
+ $(1,4)$ and $(2,3)$
- $(1,4)$ and $(1,3)$
- $(2,3)$ and $(0,0)$
- $(5,5)$ and $(4,5)$
! $1 < 2$ but $4 > 3$, so neither point is at least as large in both coordinates.

# 3.5
? Which argument shows that the coordinatewise $\le$ on $\mathbb{R}^{2}$ is antisymmetric?
+ $x_{1} \le x_{2}$ and $x_{2} \le x_{1}$ give $x_{1}=x_{2}$, and the same for $y$
- $x_{1} \le x_{1}$ and $y_{1} \le y_{1}$
- $x_{1} \le x_{2} \le x_{3}$ gives $x_{1} \le x_{3}$, and the same for $y$
- $(1,5)$ and $(3,2)$ are not comparable
! Assume both directions and conclude that the points are equal. $x_{1} \le x_{1}$ is reflexivity, the chain with $x_{3}$ is transitivity.

# 3.6
? You prove $4^{n} \ge 3n+1$. In the step you have $4^{n+1}=4 \cdot 4^{n} \ge 4(3n+1)$. What is left to show?
+ $4(3n+1) \ge 3(n+1)+1$
- $4(3n+1) \ge 3n+1$
- $4^{n} \ge 3n+1$
- $4^{n+1} \ge 3n+1$
! The claim for $n+1$ has $3(n+1)+1=3n+4$ on the right, and $12n+4 \ge 3n+4$ is true.

# 3.6
? $2^{n} \ge 3n$ is false for some small $n \ge 1$. At which $n$ can the induction start?
= 4
! $2 < 3$, $4 < 6$ and $8 < 9$, but $16 \ge 12$. The base case must be a true one.

# 4.1
? $a_{0}=2$ and $a_{n+1}=5a_{n}$. What is the explicit formula?
+ $a_{n}=2 \cdot 5^{n}$
- $a_{n}=5 \cdot 2^{n}$
- $a_{n}=2+5n$
- $a_{n}=10^{n}$
! Each step multiplies by 5, and it starts at 2. Check: $a_{1}=10=2 \cdot 5^{1}$.

# 4.1
? $b_{0}=1$ and $b_{n+1}=2b_{n}+3$. What is the explicit formula?
+ $b_{n}=4 \cdot 2^{n}-3$
- $b_{n}=2^{n}+3$
- $b_{n}=2^{n}+3n$
- $b_{n}=4 \cdot 2^{n}+3$
! The values are 1, 5, 13, 29. Adding 3 gives 4, 8, 16, 32, so $b_{n}+3=4 \cdot 2^{n}$. The formula $2^{n}+3n$ fits only 1 and 5.

# 4.1
? $b_{0}=0$ and $b_{n+1}=4b_{n}+3$. What is $b_{3}$?
= 63
! $b_{1}=3$, $b_{2}=15$, $b_{3}=63$. The explicit formula is $b_{n}=4^{n}-1$.

# 4.2
? Which map $\mathbb{N} \to \{5,10,15,\ldots\}$ is a bijection?
+ $n \mapsto 5n$
- $n \mapsto n+5$
- $n \mapsto n^{5}$
- $n \mapsto 5$
! Every multiple of 5 is hit exactly once. So the multiples of 5 are countably infinite.

# 4.2
? $X$ and $Y$ are countably infinite. Which set is not countable?
+ The set of all maps $X \to \{0,1\}$
- $X \times Y$
- $X \cup Y$
- The set of all finite subsets of $X$
! A map $X \to \{0,1\}$ is the same as a subset of $X$, so there are as many as in $P(X)$. By Cantor that is too many.

# 4.2
? List $\mathbb{Z}$ as $0, 1, -1, 2, -2, \ldots$ with 0 at position 1. At which position is $-3$?
= 7
! The list is 0, 1, $-1$, 2, $-2$, 3, $-3$. Every integer gets one position, so $\mathbb{Z}$ is countable.

# 4.3
? $a_{0}=0$, $a_{1}=1$ and $a_{n+2}=a_{n+1}+2a_{n}$. What is $a_{5}$?
= 11
! The values are 0, 1, 1, 3, 5, 11.

# 4.3
? You look for a closed form of $a_{n+2}=a_{n+1}+6a_{n}$ with $a_{n}=x^{n}$. Which equation must $x$ satisfy?
+ $x^{2}=x+6$
- $x^{2}=6x+1$
- $x^{2}+x+6=0$
- $x=6x^{2}+1$
! Put in $x^{n+2}=x^{n+1}+6x^{n}$ and divide by $x^{n}$. The solutions are 3 and $-2$. In the Fibonacci case the same step gives the equation of $\varphi$ and $\psi$.

# 4.3
? An induction uses $F_{n+2}=F_{n+1}+F_{n}$ in its step. Which base cases must you check?
+ $n=0$ and $n=1$
- Only $n=0$
- Only $n=1$
- None, the recursion is given
! The step uses the two values before, so two starting values must be checked.

# 4.4
? $f\colon \{1,2,3\} \to P(\{1,2,3\})$ has $f(1)=\{1,2\}$, $f(2)=\{3\}$, $f(3)=\emptyset$. Which set does Cantor's diagonal argument produce?
+ $\{2,3\}$
- $\{1\}$
- $\{1,2,3\}$
- $\emptyset$
! Take all $x$ with $x \notin f(x)$. $1 \in f(1)$, but $2 \notin \{3\}$ and $3 \notin \emptyset$. The set $\{2,3\}$ is not a value of $f$.

# 4.4
? The injective map $f(1)=a$, $f(2)=c$ from $\{1,2\}$ to $\{a,b,c\}$ sends each subset $X$ to the set $f(X)$ of its images. Which subset is not reached?
+ $\{a,b\}$
- $\{a,c\}$
- $\{c\}$
- $\emptyset$
! The images are $\emptyset$, $\{a\}$, $\{c\}$ and $\{a,c\}$. Four different subsets give four different images, so $P(\{1,2\})$ fits into $P(\{a,b,c\})$.

# 4.4
? Someone claims that no set is larger than $\mathbb{R}$. Which set disproves it?
+ $P(\mathbb{R})$
- $\mathbb{R} \times \mathbb{R}$
- $\mathbb{R} \cup \mathbb{N}$
- $P(\mathbb{N})$
! By Cantor every set is smaller than its power set. The same argument works for any candidate, so there is no largest cardinality.

# 4.5
? Give a finite subset $T$ of $\mathbb{N}=\{1,2,3,\ldots\}$ the number that is the sum of all $2^{n-1}$ with $n \in T$. Which number belongs to $\{1,3,4\}$?
= 13
! $2^{0}+2^{2}+2^{3}=1+4+8=13$. Every number has exactly one binary form, so the finite subsets are countable.

# 4.5
? Which set of functions is countable?
+ All $f\colon \mathbb{N} \to \{0,1,2\}$ with $f(n)=0$ for almost all $n$
- All $f\colon \mathbb{N} \to \{0,1\}$
- All $f\colon \mathbb{N} \to \{0,1\}$ with $f(1)=0$
- All $f\colon \mathbb{N} \to \{0,1\}$ with $f(n)=0$ for infinitely many $n$
! Almost all zero means that finitely many values describe $f$. Fixing one value, or having infinitely many zeros, still leaves uncountably many functions.

# 4.6
? "Any $n \ge 2$ points lie on one line." Step: leave out one point, then a different one. Both groups lie on a line, and the groups overlap, so it is the same line. Where does this fail?
+ From 2 to 3 points, the groups share only one point
- From 3 to 4 points
- In the base case with 2 points
- Nowhere, the claim is true
! Two lines through one common point can be different. As with the horses, the overlap is too small in the smallest step.

# 4.6
? In the horse argument the two groups of $n$ horses share $n-1$ horses. For which $n \ge 1$ do they share none?
= 1
! For $n=1$ the overlap has $1-1=0$ horses. The step from 1 to 2 horses breaks, and with it the whole induction.

# 5.1
? Is $(\mathbb{Z},\min)$ a group?
+ No, there is no neutral element
- No, $\min$ is not associative
- No, there is a neutral element but no inverses
- Yes, with neutral element 0
! A neutral $e$ needs $\min(e,a)=a$ for all $a$, so $e$ would be at least as large as every integer. That does not exist.

# 5.1
? What is true of $(P(A),\cup)$ for $A=\{1,2\}$?
+ The neutral element is $\emptyset$, but it is no group
- The neutral element is $\emptyset$, and it is a group
- The neutral element is $A$, but it is no group
- There is no neutral element
! $X \cup \emptyset = X$. But $\{1\} \cup X$ always contains 1, so $\{1\}$ has no inverse.

# 5.1
? Which of these is a group?
+ The positive rational numbers with $\cdot$
- $\mathbb{Q}$ with $\cdot$
- $\mathbb{N}$ with $\cdot$
- $\mathbb{N}_{0}$ with $+$
! The neutral element is 1, and $\frac{a}{b}$ has the inverse $\frac{b}{a}$. In $\mathbb{Q}$ the 0 has no inverse, in $\mathbb{N}$ the 2 has none, and in $\mathbb{N}_{0}$ the 1 has none.

# 5.2
? 40 students. At least how many must have their birthday in the same month?
= 4
! With at most 3 per month there would be at most $3 \cdot 12 = 36$ students. 40 is more, so some month has at least 4.

# 5.2
? How many people do you need to be sure that 4 of them have their birthday in the same month?
= 37
! $3 \cdot 12 = 36$ people could still be spread evenly with 3 per month. One more forces a fourth.

# 5.2
? An ice cream shop has 8 flavours. How many cups with 3 scoops are there, if order does not matter and flavours may repeat?
= 120
! With repetition and without order: $C(8+3-1,3)=C(10,3)=120$.

# 5.2
? 8 flavours, 3 scoops, no order. How many cups have at most two scoops of the same flavour?
= 112
! All cups are $C(10,3)=120$. Take away the 8 cups with three scoops of one flavour.

# 5.3
? Is $\{-1,1\}$ a subgroup of $(\mathbb{Q} \setminus \{0\},\cdot)$?
+ Yes, it contains 1, all products and all inverses
- No, 0 is missing
- No, it is not closed
- No, $-1$ has no inverse in it
! $(-1)(-1)=1$, so $-1$ is its own inverse, and every product is 1 or $-1$. The neutral element here is 1, not 0.

# 5.3
? Are the odd integers a subgroup of $(\mathbb{Z},+)$?
+ No, $1+1=2$ is not odd
- No, $-1$ is not odd
- Yes, every odd number has an odd inverse
- Yes, sums of odd numbers are odd
! They are not closed, and the neutral element 0 is missing too. The inverses alone are not enough.

# 5.3
? Is $\{z \in \mathbb{C} : |z|=1\}$ a subgroup of $(\mathbb{C} \setminus \{0\},\cdot)$?
+ Yes, $|zw|=|z||w|=1$ and $|z^{-1}|=1$
- No, $1+1$ does not lie in it
- No, 0 is missing
- No, $i$ has no inverse in it
! The operation is multiplication, so sums do not matter. The inverse of $i$ is $-i$, which also has modulus 1.

# 5.4
? What is $(3\mathbb{Z},+,\cdot)$?
+ A ring without a multiplicative neutral element
- A ring with multiplicative neutral element 3
- A field
- No ring, because products leave $3\mathbb{Z}$
! Sums, negatives and products of multiples of 3 are multiples of 3. But 1 is not in $3\mathbb{Z}$, and $3 \cdot 3 = 9 \ne 3$.

# 5.4
? What are the additive and the multiplicative inverse of $-\frac{2}{5}$ in $\mathbb{Q}$?
+ $\frac{2}{5}$ and $-\frac{5}{2}$
- $-\frac{5}{2}$ and $\frac{2}{5}$
- $\frac{2}{5}$ and $\frac{5}{2}$
- $-\frac{2}{5}$ and $\frac{5}{2}$
! $-\frac{2}{5}+\frac{2}{5}=0$, and $-\frac{2}{5} \cdot (-\frac{5}{2})=1$.

# 5.4
? In $(\mathbb{N}_{0},\min,+)$ the operation $\min$ plays the role of addition. Why is it not a ring?
+ $\min$ has no neutral element in $\mathbb{N}_{0}$
- $\min$ is not associative
- $\min$ is not commutative
- $+$ is not associative
! A neutral $e$ would need $\min(e,a)=a$ for every $a$, so it would be the largest number. Check the axioms one by one: the addition must be an abelian group.

# 5.5
? In an ordered field $a < 0$ and $b < 0$. What do you know about $ab$?
+ $ab > 0$
- $ab < 0$
- $ab = 0$
- Nothing, it depends on the field
! $-a > 0$ and $-b > 0$, and the product of positive elements is positive: $(-a)(-b)=ab>0$.

# 5.5
? You prove $a^{2} \ge 0$ in an ordered field. What do you use in the case $a < 0$?
+ $a^{2}=(-a)(-a)$ with $-a>0$
- $a^{2}=-(a \cdot a)$
- $a^{2} > a$
- $a^{2}=2a$
! The product of two positive elements is positive. The cases $a>0$ and $a=0$ are direct.

# 5.5
? In an ordered field $0 < a < b$. What follows?
+ $\frac{1}{b} < \frac{1}{a}$
- $\frac{1}{a} < \frac{1}{b}$
- $b^{2} < a^{2}$
- $-a < -b$
! Multiply $a < b$ by the positive element $\frac{1}{ab}$. Example: $2 < 4$ and $\frac{1}{4} < \frac{1}{2}$.

# 5.6
? How many 4-digit PINs contain exactly two different digits?
= 630
! Choose the two digits: $C(10,2)=45$. Fill 4 places with them, but not all the same: $2^{4}-2=14$. $45 \cdot 14=630$.

# 5.6
? How many 4-digit PINs have at least one digit twice or more often?
= 4960
! All PINs minus those with only different digits: $10000-10 \cdot 9 \cdot 8 \cdot 7=10000-5040=4960$.

# 5.6
? How many codes of 3 different letters can you make from 26 letters?
= 15600
! $26 \cdot 25 \cdot 24=15600$. Order matters and no letter repeats.

# 5.7
? From 12 people you choose a team of 4 and another team of 3. The others have no team. How many ways are there?
= 27720
! $C(12,4) \cdot C(8,3)=495 \cdot 56=27720$. The teams have different sizes, so nothing is counted twice.

# 5.7
? 9 people form three teams of 3 without numbers. How many ways are there?
= 280
! $C(9,3) \cdot C(6,3)=84 \cdot 20=1680$ for numbered teams. Divide by $3!=6$, because the teams have no numbers.

# 6.1
? 6 different balls go into 2 identical boxes, and no box stays empty. How many ways are there?
= 31
! $S(6,2)=(2^{6}-2)/2=31$. Divide by 2 because the boxes look the same.

# 6.1
? 4 different balls go into 2 identical boxes, and a box may stay empty. How many ways are there?
= 8
! Add the cases: one box used, $S(4,1)=1$, or both used, $S(4,2)=7$.

# 6.2
? A prime $p$ divides neither $b$ nor $c$. Does $p$ divide $bc$?
+ Never
- Always
- Only if $p$ divides $b+c$
- Only if $b=c$
! If a prime divides a product, it divides one of the factors. Here it divides none of them.

# 6.2
? A prime $p$ divides neither $b$ nor $c$. Does $p$ divide $b+c$?
+ It depends: yes for $p=5$, $b=2$, $c=3$, no for $c=1$
- Always
- Never
- Only if $b=c$
! $2+3=5$ is divisible by 5, but $2+1=3$ is not. To answer "it depends", give one example for each case.

# 6.2
? When does 7 divide $14k+3l$?
+ Exactly when 7 divides $l$
- Always
- Exactly when 7 divides $k$
- Never
! 7 always divides $14k$. So it must divide $3l$, and since 7 is prime and does not divide 3, it must divide $l$.

# 6.3
? You prove $C(n,k)=C(n-1,k-1)+C(n-1,k)$ by looking at object $n$. What does $C(n-1,k-1)$ count?
+ The choices that contain object $n$
- The choices that do not contain object $n$
- All choices of $k-1$ out of $n$ objects
- The orders of the $k$ objects
! If object $n$ is in, you still need $k-1$ from the remaining $n-1$. The proof for the Stirling numbers uses the same split.

# 6.3
? $S(4,3)=6$ and $S(4,4)=1$. What is $S(5,4)$?
= 10
! $S(5,4)=S(4,3)+4 \cdot S(4,4)=6+4=10$.

# 6.4
? 60 students all take at least one of three subjects: 35 take $A$, 25 take $B$, 20 take $C$; 10 take $A$ and $B$, 8 take $A$ and $C$, 3 take all three. How many take $B$ and $C$?
= 5
! $60=35+25+20-10-8-x+3=65-x$, so $x=5$.

# 6.4
? How many of the numbers from 1 to 100 are divisible by 2, 3 or 5?
= 74
! $50+33+20-16-10-6+3=74$. Subtract the multiples of 6, 10 and 15, then add those of 30 back.

# 6.5
? 2 students sit on 2 of 3 seats. After the break both sit down again, nobody on the same seat as before. How many ways are there?
= 3
! $3 \cdot 2 - 2 \cdot 2 + 1 = 3$: all ways, minus one student back on the old seat, plus both back.

# 6.5
? 3 students sit on 3 of 5 seats. After the break all sit down again, nobody on the same seat as before. How many ways are there?
= 32
! $5 \cdot 4 \cdot 3 - 3 \cdot (4 \cdot 3) + 3 \cdot 3 - 1 = 60-36+9-1=32$.

# 6.6
? Write 37 in the binary system (base 2).
= 100101
! $37=32+4+1$. Or divide by 2: the remainders are 1, 0, 1, 0, 0, 1, read backwards.

# 6.6
? Write 50 in base 3.
= 1212
! $50=1 \cdot 27+2 \cdot 9+1 \cdot 3+2$. The remainders of dividing by 3 are 2, 1, 2, 1, read backwards.

# 6.6
? Write 68 in base 5.
= 233
! $68=2 \cdot 25+3 \cdot 5+3$.

# 7.1
? $z=2+i$. What is $z^{-1}$?
+ $\frac{2}{5}-\frac{1}{5}i$
- $\frac{2}{5}+\frac{1}{5}i$
- $2-i$
- $\frac{1}{2}+i$
! $z^{-1}$ is the conjugate divided by $|z|^{2}$: $\frac{2-i}{2^{2}+1^{2}}$.

# 7.1
? $z=1-i$. What is $z^{4}$?
= -4
! $z^{2}=1-2i+i^{2}=-2i$, and $(-2i)^{2}=4i^{2}=-4$.

# 7.1
? What does multiplication by $z=-2i$ do to a complex number?
+ It doubles the length and turns by 90° clockwise
- It doubles the length and turns by 90° counterclockwise
- It doubles the length and mirrors at the real axis
- It only turns by 180°
! $|z|=2$ is the stretch, and the argument of $-2i$ is $-\frac{\pi}{2}$.

# 7.2
? Which vectors form a basis of $\{(x,y,z) \in \mathbb{R}^{3} : 2x+y-z=0\}$?
+ $(1,0,2)$ and $(0,1,1)$
- $(1,0,-2)$ and $(0,1,1)$
- Only $(1,0,2)$
- $(1,0,0)$, $(0,1,0)$ and $(0,0,1)$
! Solve for $z=2x+y$ and put in $x=1$, $y=0$, then $x=0$, $y=1$. The dimension is 2.

# 7.2
? What is the dimension of $\{(x,y,z) \in \mathbb{R}^{3} : x=2y, \, z=0\}$?
= 1
! Only $y$ is free. A basis is $(2,1,0)$.

# 7.2
? Why is $\{(x,y,z) \in \mathbb{R}^{3} : x-y+2z=3\}$ not a subspace?
+ It does not contain $(0,0,0)$
- It contains $(3,0,0)$
- It has infinitely many elements
- Its equation has three variables
! $0-0+0=0$ is not 3. Testing the zero vector is the fastest check.

# 7.3
? What are the solutions of $z^{2}-6z+13=0$ in $\mathbb{C}$?
+ $3+2i$ and $3-2i$
- $-3+2i$ and $-3-2i$
- $3+4i$ and $3-4i$
- $2+3i$ and $2-3i$
! $z=3 \pm \sqrt{9-13}=3 \pm \sqrt{-4}=3 \pm 2i$.

# 7.3
? How does $z^{2}-4z+5$ split into linear factors over $\mathbb{C}$?
+ $(z-2-i)(z-2+i)$
- $(z+2-i)(z+2+i)$
- $(z-1)(z-5)$
- $(z-2i)(z+2i)$
! The zeros are $2+i$ and $2-i$. Each zero $w$ gives the factor $z-w$.

# 7.3
? Which number solves $z^{3}=27i$?
+ $-3i$
- $3i$
- $3$
- $-3$
! $(-3i)^{3}=-27i^{3}=-27 \cdot (-i)=27i$. For $3i$ you get $-27i$.

# 7.3
? $z^{3}=27i$ has three solutions with modulus 3. How far apart are the arguments of two neighbours?
+ $\frac{2\pi}{3}$
- $\frac{\pi}{3}$
- $\pi$
- $\frac{\pi}{6}$
! The solutions divide the full circle $2\pi$ into three equal parts. The smallest argument is $\frac{\pi}{2} : 3 = \frac{\pi}{6}$.

# 7.4
? $v_{1}=(1,0,1)$, $v_{2}=(0,1,2)$, $v_{3}=(1,1,3)$. What is the dimension of their span?
= 2
! $v_{3}=v_{1}+v_{2}$ adds nothing new, and $v_{1},v_{2}$ are independent.

# 7.4
? For which number $t$ does $(2,3,t)$ lie in the span of $(1,0,1)$ and $(0,1,2)$?
= 8
! The two entries in front force $2 \cdot (1,0,1)+3 \cdot (0,1,2)=(2,3,8)$.

# 7.4
? Which vector extends $(1,0,1)$ and $(0,1,2)$ to a basis of $\mathbb{R}^{3}$?
+ $(0,0,1)$
- $(1,1,3)$
- $(2,0,2)$
- $(0,2,4)$
! It must lie outside the span $\{(a,b,a+2b)\}$. All the wrong vectors have this form, $(0,0,1)$ does not.

# 7.5
? Are $v_{1}=(1,2,0)$, $v_{2}=(0,1,1)$, $v_{3}=(1,3,1)$ linearly independent?
+ No, $v_{1}+v_{2}-v_{3}=0$
- No, because some entries are 0
- Yes, none is a multiple of another one
- Yes, three vectors in $\mathbb{R}^{3}$ always are
! By the definition only the coefficients $0,0,0$ may give the zero vector. Here $1,1,-1$ do as well.

# 7.5
? For which number $t$ are $(2,1)$ and $(6,t)$ linearly dependent?
= 3
! $(6,t)$ must be a multiple of $(2,1)$. The factor is 3, so $t=3$.

# 7.6
? $v_{1},v_{2},v_{3}$ are independent. What about $v_{1}$, $v_{1}+v_{2}$, $v_{1}+v_{2}+v_{3}$?
+ They are independent too
- They are dependent, because $v_{1}$ appears three times
- They are dependent, because they are sums
- They are independent only in $\mathbb{R}^{3}$
! From $a v_{1}+b(v_{1}+v_{2})+c(v_{1}+v_{2}+v_{3})=0$ follows $c=0$, then $b+c=0$, then $a+b+c=0$. So all are 0.

# 7.6
? Four vectors span a space of dimension 3. What is true?
+ They are dependent, so they are no basis
- They are a basis
- They are independent
- The dimension must be 4
! Every basis of this space has exactly 3 vectors. Four vectors there are always dependent.

# 7.6
? Are $(0,0)$ and $(1,2)$ linearly dependent?
+ Yes, $(0,0)=0 \cdot (1,2)$
- Yes, $(1,2)$ is a multiple of $(0,0)$
- No, neither is a multiple of the other
- No, only one of them is the zero vector
! One vector must be a multiple of the other, but it does not work in both directions: every multiple of $(0,0)$ is $(0,0)$.

# 8.1
? What are the coordinates of $3+5x+2x^{2}$ in the basis $(1, \, 1+x, \, x^{2})$?
+ $(-2,5,2)$
- $(3,5,2)$
- $(5,-2,2)$
- $(-2,3,2)$
! From $a \cdot 1+b(1+x)+c x^{2}$ you get $b=5$, $a+b=3$ and $c=2$, so $a=-2$.

# 8.1
? What are the coordinates of $4+2x+7x^{2}$ in the basis $(1+x, \, 1-x, \, x^{2})$?
+ $(3,1,7)$
- $(1,3,7)$
- $(4,2,7)$
- $(2,4,7)$
! $a+b=4$ and $a-b=2$ give $a=3$ and $b=1$.

# 8.1
? Do $1+x$, $x+x^{2}$ and $1-x^{2}$ form a basis of the polynomials of degree at most 2?
+ No, $(1+x)-(x+x^{2})=1-x^{2}$
- No, a basis needs only two polynomials
- Yes, three polynomials always do
- Yes, none is a multiple of another one
! They are dependent. Always set up $a p_{1}+b p_{2}+c p_{3}=0$ and compare the coefficients.

# 8.2
? $f(x,y,z)=(x-y,y-z)$. Which vector spans the kernel?
+ $(1,1,1)$
- $(1,-1,1)$
- $(1,0,1)$
- $(0,0,0)$
! $x=y$ and $y=z$, so all three are equal.

# 8.2
? What is true of $f\colon \mathbb{R}^{3} \to \mathbb{R}^{2}$, $f(x,y,z)=(x-y,y-z)$?
+ It is surjective but not injective
- It is injective but not surjective
- It is bijective
- It is neither injective nor surjective
! The kernel has dimension 1, so it is not injective. The image has dimension $3-1=2$, so it is all of $\mathbb{R}^{2}$.

# 8.2
? $f\colon \mathbb{R}^{4} \to \mathbb{R}^{2}$ is linear and surjective. What is the dimension of its kernel?
= 2
! $\dim(\ker f)+\dim(\operatorname{im} f)=4$ and the image has dimension 2.

# 8.3
? $W_{1}=\{(x,y,z,0)\}$ and $W_{2}=\{(0,y,z,w)\}$ in $\mathbb{R}^{4}$. What is the dimension of $W_{1} \cap W_{2}$?
= 2
! The common vectors are $(0,y,z,0)$. Then $\dim(W_{1}+W_{2})=3+3-2=4$.

# 8.3
? $\dim W_{1}=3$, $\dim W_{2}=2$ and $\dim(W_{1}+W_{2})=4$. What is $\dim(W_{1} \cap W_{2})$, and is the sum direct?
+ 1, not direct
- 1, direct
- 0, direct
- 5, not direct
! $4=3+2-x$ gives $x=1$. A sum is direct only if the intersection is $\{0\}$.

# 8.3
? Which vectors extend $(1,1,0,0)$ and $(0,1,0,0)$ to a basis of $\mathbb{R}^{4}$?
+ $(0,0,1,0)$ and $(0,0,0,1)$
- $(1,0,0,0)$ and $(0,0,1,0)$
- $(0,0,1,0)$ and $(0,0,2,0)$
- Only $(0,0,1,1)$
! The given vectors already span all $(x,y,0,0)$, including $(1,0,0,0)$. Two directions are missing.

# 8.4
? Is $g(x,y)=(x,y-3)$ linear?
+ No, $g(0,0)=(0,-3)$
- No, $g$ is not injective
- Yes, it contains no products
- Yes, $g(0,0)=(0,0)$
! A linear map sends the zero vector to the zero vector. This is the fastest test.

# 8.4
? What do you calculate to show that $f(x,y)=(3x,-y)$ is linear?
+ $f(u+v)=f(u)+f(v)$ and $f(cu)=c f(u)$ for all $u,v,c$
- Only $f(0,0)=(0,0)$
- That $f(u)=f(v)$ implies $u=v$
- $f(1,0)$ and $f(0,1)$ only
! $f(0,0)=(0,0)$ is necessary but not sufficient: $(x,y) \mapsto (x^{2},y)$ has it too and is not linear.

# 8.5
? Write $(5,4)$ as $a \cdot (1,2)+b \cdot (1,0)$. What are $a$ and $b$?
+ $a=2$, $b=3$
- $a=3$, $b=2$
- $a=4$, $b=1$
- $a=5$, $b=4$
! The lower entry gives $2a=4$, the upper one $a+b=5$.

# 8.5
? $h$ is linear with $h(1,1)=(2,0)$ and $h(1,-1)=(0,2)$. What is $h(3,1)$?
+ $(4,2)$
- $(2,4)$
- $(6,2)$
- $(3,1)$
! $(3,1)=2 \cdot (1,1)+1 \cdot (1,-1)$, so $h(3,1)=2 \cdot (2,0)+(0,2)$.

# 8.5
? $h$ is linear with $h(1,1)=(2,0)$ and $h(1,-1)=(0,2)$. What is the formula for $h(x,y)$?
+ $(x+y, \, x-y)$
- $(x-y, \, x+y)$
- $(2x, \, 2y)$
- $(2x+y, \, 2x-y)$
! $(x,y)=\frac{x+y}{2}(1,1)+\frac{x-y}{2}(1,-1)$. Apply $h$ to both parts.

# 8.6
? What is the standard matrix of $f(x,y)=(x-y,2x,3y)$?
+ $\begin{pmatrix}1&-1\\2&0\\0&3\end{pmatrix}$
- $\begin{pmatrix}1&2&0\\-1&0&3\end{pmatrix}$
- $\begin{pmatrix}1&-1\\0&2\\3&0\end{pmatrix}$
- $\begin{pmatrix}1&1\\2&0\\0&3\end{pmatrix}$
! The columns are $f(1,0)=(1,2,0)$ and $f(0,1)=(-1,0,3)$.

# 8.6
? $F$ is the $3 \times 2$ matrix of $f$ and $G$ is the $2 \times 3$ matrix of $g$. What is $FG$?
+ A $3 \times 3$ matrix: first $g$, then $f$
- A $3 \times 3$ matrix: first $f$, then $g$
- A $2 \times 2$ matrix: first $g$, then $f$
- A $2 \times 2$ matrix: first $f$, then $g$
! $(3 \times 2)(2 \times 3)$ gives $3 \times 3$. In $FGx$ the matrix next to $x$ acts first.

# 8.7
? $A=\begin{pmatrix}2&0&1\\1&-1&3\end{pmatrix}$ and $v=(1,2,4)$ as a column. What is $Av$?
+ $(6,11)$
- $(6,15)$
- $(11,6)$
- $(3,11)$
! $2 \cdot 1+0 \cdot 2+1 \cdot 4=6$ and $1 \cdot 1-1 \cdot 2+3 \cdot 4=11$.

# 8.7
? $A=\begin{pmatrix}4&1&0\\2&5&7\end{pmatrix}$. What is $Ae_{2}$?
+ $(1,5)$
- $(2,5,7)$
- $(4,2)$
- $(0,7)$
! $Ae_{j}$ is always column $j$ of $A$.

# 8.8
? $A=\begin{pmatrix}1&3\\0&1\end{pmatrix}$, $B=\begin{pmatrix}1&0\\2&1\end{pmatrix}$. What is $AB$?
+ $\begin{pmatrix}7&3\\2&1\end{pmatrix}$
- $\begin{pmatrix}1&3\\2&7\end{pmatrix}$
- $\begin{pmatrix}1&0\\0&1\end{pmatrix}$
- $\begin{pmatrix}2&3\\2&2\end{pmatrix}$
! Row times column: $1 \cdot 1+3 \cdot 2=7$ and so on. $\begin{pmatrix}1&3\\2&7\end{pmatrix}$ is $BA$, so the order matters.

# 8.8
? $A=\begin{pmatrix}1&3\\0&1\end{pmatrix}$, $B=\begin{pmatrix}1&0\\2&1\end{pmatrix}$. What is the upper right entry of $2A+B$?
= 6
! $2 \cdot 3+0=6$. Sums and multiples are calculated entry by entry.

# 9.1
? $f(x,y)=(x+y,x-y,2x)$. What is the image of the basis vector $(1,2)$?
+ $(3,-1,2)$
- $(3,1,2)$
- $(-1,3,2)$
- $(3,-1,4)$
! $1+2=3$, $1-2=-1$ and $2 \cdot 1=2$. These images are the start of every representation matrix.

# 9.1
? $C=((1,0,0),(1,1,0),(1,1,1))$. What are the $C$-coordinates of $(3,2,1)$?
+ $(1,1,1)$
- $(3,2,1)$
- $(6,3,1)$
- $(1,2,3)$
! Solve from below: $c_{3}=1$, $c_{2}+c_{3}=2$, $c_{1}+c_{2}+c_{3}=3$.

# 9.1
? $f$ has the matrix $\begin{pmatrix}1&2\\0&1\\3&0\end{pmatrix}$ from $B$ to $C$, and $u$ has the $B$-coordinates $(2,1)$. What are the $C$-coordinates of $f(u)$?
+ $(4,1,6)$
- $(5,1,6)$
- $(4,1,3)$
- $(2,1,6)$
! Matrix times coordinates: $2+2=4$, $0+1=1$, $6+0=6$. Use the coordinates of $u$, not $u$ itself.

# 9.2
? $A=\begin{pmatrix}0&1\\1&0\end{pmatrix}$, $B=\begin{pmatrix}3&0\\0&2\end{pmatrix}$. What is $AB$?
+ $\begin{pmatrix}0&2\\3&0\end{pmatrix}$
- $\begin{pmatrix}0&3\\2&0\end{pmatrix}$
- $\begin{pmatrix}0&0\\0&0\end{pmatrix}$
- $\begin{pmatrix}3&1\\1&2\end{pmatrix}$
! From the left $A$ swaps the rows of $B$. $\begin{pmatrix}0&3\\2&0\end{pmatrix}$ is $BA$.

# 9.2
? $f_{A}(x)=Ax$ and $f_{B}(x)=Bx$. What is the standard matrix of $f_{B} \circ f_{A}$?
+ $BA$
- $AB$
- $A+B$
- $B^{-1}A$
! $f_{B}(f_{A}(x))=B(Ax)=(BA)x$.

# 9.3
? $f(x,y)=(4x-y,-x+4y)$ and $B=((1,1),(1,-1))$. What is the matrix of $f$ in the basis $B$?
+ $\begin{pmatrix}3&0\\0&5\end{pmatrix}$
- $\begin{pmatrix}5&0\\0&3\end{pmatrix}$
- $\begin{pmatrix}4&-1\\-1&4\end{pmatrix}$
- $\begin{pmatrix}3&5\\3&-5\end{pmatrix}$
! $f(1,1)=(3,3)=3b_{1}$ and $f(1,-1)=(5,-5)=5b_{2}$. The coordinates $(3,0)$ and $(0,5)$ are the columns.

# 9.3
? $f(b_{1})=2b_{1}-b_{2}$ and $f(b_{2})=4b_{2}$. What is the matrix of $f$ in the basis $(b_{1},b_{2})$?
+ $\begin{pmatrix}2&0\\-1&4\end{pmatrix}$
- $\begin{pmatrix}2&-1\\0&4\end{pmatrix}$
- $\begin{pmatrix}2&4\\-1&0\end{pmatrix}$
- $\begin{pmatrix}-1&0\\2&4\end{pmatrix}$
! The coordinates of the images are the columns, not the rows.

# 9.4
? $B=((1,2),(1,3))$. Which matrix changes $B$-coordinates into standard coordinates?
+ $\begin{pmatrix}1&1\\2&3\end{pmatrix}$
- $\begin{pmatrix}1&2\\1&3\end{pmatrix}$
- $\begin{pmatrix}3&-1\\-2&1\end{pmatrix}$
- $\begin{pmatrix}1&0\\0&1\end{pmatrix}$
! Write the basis vectors as columns. $\begin{pmatrix}3&-1\\-2&1\end{pmatrix}$ is the inverse and changes in the opposite direction.

# 9.4
? $B=((1,2),(1,3))$. What are the $B$-coordinates of $(4,9)$?
+ $(3,1)$
- $(1,3)$
- $(4,9)$
- $(13,35)$
! $a+b=4$ and $2a+3b=9$ give $b=1$, $a=3$. If you get $(13,35)$, you used the matrix in the wrong direction.

# 9.4
? What is the inverse of $\begin{pmatrix}1&1\\2&3\end{pmatrix}$?
+ $\begin{pmatrix}3&-1\\-2&1\end{pmatrix}$
- $\begin{pmatrix}1&-1\\-2&3\end{pmatrix}$
- $\begin{pmatrix}3&1\\2&1\end{pmatrix}$
- $\begin{pmatrix}-3&1\\2&-1\end{pmatrix}$
! Swap the diagonal, negate the two other entries and divide by $1 \cdot 3-1 \cdot 2=1$.

# 9.5
? $f\colon U \to V$ and $g\colon V \to U$ are linear with $f \circ g=\operatorname{id}_{V}$. Which preimage does $v \in V$ have under $f$?
+ $g(v)$
- $f(v)$
- $v$
- None in general
! $f(g(v))=v$. So $f$ is surjective. The same idea shows which of the two maps is surjective when $g \circ f=\operatorname{id}_{U}$.

# 9.5
? $g \circ f=\operatorname{id}_{U}$ with linear $f\colon U \to V$, $\dim U=2$ and $\dim V=3$. Can $f$ be surjective?
+ No, its image has dimension at most 2
- No, because $f$ is not injective
- Yes, always
- Yes, if $g$ is injective
! $f$ is injective here, but from a 2-dimensional space it cannot fill a 3-dimensional one.

# 9.6
? $A'=QAP$, and $Q$, $A$, $P$ are invertible. What is the inverse of $A'$?
+ $P^{-1}A^{-1}Q^{-1}$
- $Q^{-1}A^{-1}P^{-1}$
- $QA^{-1}P$
- $PA^{-1}Q$
! Inverses reverse the order: $QAP \cdot P^{-1}A^{-1}Q^{-1}=I$.

# 9.6
? $A'=QAP$ with invertible $P$ and $Q$, and $A$ has rank 3. What is the rank of $A'$?
= 3
! Invertible factors only change the bases, not the dimension of the image. That is why $A$ and $A'$ are invertible together.

# 10.1
? $f(x,y,z)=(x+2y,y+z)$. Which vector spans the kernel?
+ $(2,-1,1)$
- $(2,1,-1)$
- $(-2,1,1)$
- $(1,-1,1)$
! $y=-z$ and $x=-2y=2z$. With $z=1$ you get $(2,-1,1)$.

# 10.1
? What is the standard matrix of $f(x,y,z)=(2x-z,x+y+3z)$?
+ $\begin{pmatrix}2&0&-1\\1&1&3\end{pmatrix}$
- $\begin{pmatrix}2&-1&0\\1&1&3\end{pmatrix}$
- $\begin{pmatrix}2&1\\0&1\\-1&3\end{pmatrix}$
- $\begin{pmatrix}2&0&1\\1&1&3\end{pmatrix}$
! Three inputs give three columns. The missing $y$ in the upper line is a 0.

# 10.1
? $f$ has the standard matrix $\begin{pmatrix}1&2&0\\2&4&0\end{pmatrix}$. What is the dimension of its kernel?
= 2
! All columns are multiples of $(1,2)$, so the image has dimension 1. $3-1=2$.

# 10.2
? $A=\begin{pmatrix}0&1\\1&0\end{pmatrix}$ and $B=((1,1),(1,-1))$. What is the matrix of $x \mapsto Ax$ in the basis $B$?
+ $\begin{pmatrix}1&0\\0&-1\end{pmatrix}$
- $\begin{pmatrix}-1&0\\0&1\end{pmatrix}$
- $\begin{pmatrix}0&1\\1&0\end{pmatrix}$
- $\begin{pmatrix}1&1\\1&-1\end{pmatrix}$
! $A(1,1)=(1,1)=b_{1}$ and $A(1,-1)=(-1,1)=-b_{2}$.

# 10.2
? For the basis-change formula you need the inverse of $P=\begin{pmatrix}1&1\\1&-1\end{pmatrix}$. What is it?
+ $\frac{1}{2}\begin{pmatrix}1&1\\1&-1\end{pmatrix}$
- $\begin{pmatrix}1&1\\1&-1\end{pmatrix}$
- $\frac{1}{2}\begin{pmatrix}-1&1\\1&1\end{pmatrix}$
- $\begin{pmatrix}1&-1\\-1&-1\end{pmatrix}$
! $ad-bc=-2$. Swap the diagonal, negate the two other entries and divide by $-2$.

# 10.3
? What is the kernel of $f(x,y)=(x-2y,3x-6y)$?
+ All multiples of $(2,1)$
- All multiples of $(1,2)$
- All multiples of $(1,3)$
- Only $(0,0)$
! Both equations say $x=2y$.

# 10.3
? What is the image of $f(x,y)=(x-2y,3x-6y)$?
+ All multiples of $(1,3)$
- All multiples of $(2,1)$
- All multiples of $(3,1)$
- All of $\mathbb{R}^{2}$
! $f(x,y)=(x-2y) \cdot (1,3)$. Kernel and image both have dimension 1, and $1+1=2$.

# 10.4
? $A=\begin{pmatrix}1&0\\0&0\end{pmatrix}$, $B=\begin{pmatrix}0&1\\0&0\end{pmatrix}$. What is $(A+B)^{2}$?
+ $\begin{pmatrix}1&1\\0&0\end{pmatrix}$
- $\begin{pmatrix}1&2\\0&0\end{pmatrix}$
- $\begin{pmatrix}1&0\\0&0\end{pmatrix}$
- $\begin{pmatrix}2&2\\0&0\end{pmatrix}$
! Add first, then multiply $\begin{pmatrix}1&1\\0&0\end{pmatrix}$ by itself. The formula $A^{2}+2AB+B^{2}$ gives $\begin{pmatrix}1&2\\0&0\end{pmatrix}$, which is different.

# 10.4
? What is $(A+B)^{2}-(A^{2}+2AB+B^{2})$ for square matrices?
+ $BA-AB$
- Always 0
- $AB+BA$
- $2AB$
! $(A+B)^{2}=A^{2}+AB+BA+B^{2}$. The two results are equal exactly when $AB=BA$.

# 10.5
? $F=\begin{pmatrix}1&0\\2&1\\0&3\end{pmatrix}$ belongs to $f$ and $G=\begin{pmatrix}1&1&0\\0&1&1\end{pmatrix}$ to $g$. What is the matrix of $g \circ f$?
+ $\begin{pmatrix}3&1\\2&4\end{pmatrix}$
- $\begin{pmatrix}3&2\\1&4\end{pmatrix}$
- $\begin{pmatrix}1&3\\4&2\end{pmatrix}$
- It does not exist
! Calculate $GF$: the rows of $G$ times the columns of $F$, for example $1 \cdot 1+1 \cdot 2+0 \cdot 0=3$.

# 10.5
? What is the standard matrix of $g(x,y,z)=(2x+z,y)$?
+ $\begin{pmatrix}2&0&1\\0&1&0\end{pmatrix}$
- $\begin{pmatrix}2&1&0\\0&1&0\end{pmatrix}$
- $\begin{pmatrix}2&0\\0&1\\1&0\end{pmatrix}$
- $\begin{pmatrix}2&1\\1&0\end{pmatrix}$
! The columns are $g(1,0,0)=(2,0)$, $g(0,1,0)=(0,1)$ and $g(0,0,1)=(1,0)$.

# 10.6
? What is the dimension of the solution space of $x+y-z=0$, $2x-y+z=0$, $3x=0$?
= 1
! The equation $3x=0$ is the sum of the two before it, so only two count. $3-2=1$.

# 10.6
? Which vector spans the solutions of $x+y-z=0$, $2x-y+z=0$, $3x=0$?
+ $(0,1,1)$
- $(1,1,0)$
- $(0,1,-1)$
- $(1,0,1)$
! $3x=0$ gives $x=0$, and then $y=z$.
''';
