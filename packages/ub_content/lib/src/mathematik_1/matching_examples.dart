// For every Aufgabe: the approach, and a worked example. The example is the same task
// with the same parts in the same order, but with other values. The format is that of parseBlocks.
const Map<String, ({String approach, String problem, String solution})> matchingExamples = {
  '1.1': (approach: r'''
Write one row for every combination of truth values: 2 rows for one statement, 4 for two, 8 for three. Fill in the small parts first, then the whole formula. Two formulas are equivalent when their final columns agree in every row.
''', problem: r'''
Let $A$, $B$ and $C$ be statements. Use truth tables to show that these are equivalent:

(1) $\neg A \Rightarrow A$ and $A$

(2) $\neg (A \lor B)$ and $(\neg A) \land (\neg B)$

(3) $(A \Rightarrow (B \land C)) \land (B \Rightarrow (A \land C))$ and $(A \Leftrightarrow B) \land (A \Rightarrow C)$
''', solution: r'''
(1) One statement, so two rows. The last column equals the column of $A$.

| $A$ | $\neg A$ | $\neg A \Rightarrow A$ |
| 1 | 0 | 1 |
| 0 | 1 | 0 |

(2) Two statements, so four rows. Columns 4 and 7 agree in every row.

| $A$ | $B$ | $A\lor B$ | $\neg (A\lor B)$ | $\neg A$ | $\neg B$ | $\neg A\land \neg B$ |
| 1 | 1 | 1 | 0 | 0 | 0 | 0 |
| 1 | 0 | 1 | 0 | 0 | 1 | 0 |
| 0 | 1 | 1 | 0 | 1 | 0 | 0 |
| 0 | 0 | 0 | 1 | 1 | 1 | 1 |

(3) Three statements, so eight rows. "Left" and "Right" are the two whole formulas.

| $A$ | $B$ | $C$ | $A\Rightarrow (B\land C)$ | $B\Rightarrow (A\land C)$ | Left | $A\Leftrightarrow B$ | $A\Rightarrow C$ | Right |
| 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 |
| 1 | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 0 |
| 1 | 0 | 1 | 0 | 1 | 0 | 0 | 1 | 0 |
| 1 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 |
| 0 | 1 | 1 | 1 | 0 | 0 | 0 | 1 | 0 |
| 0 | 1 | 0 | 1 | 0 | 0 | 0 | 1 | 0 |
| 0 | 0 | 1 | 1 | 1 | 1 | 1 | 1 | 1 |
| 0 | 0 | 0 | 1 | 1 | 1 | 1 | 1 | 1 |

"Left" and "Right" agree in all eight rows, so the formulas are equivalent.
'''),
  '1.2': (approach: r'''
Find the condition (after "if") and the conclusion. The condition stands in front of the arrow. Compare an implication and its converse in a table with four rows. If the conclusion is false, use the contrapositive.
''', problem: r'''
Let $D$ be: the button is pressed, and $L$: the lamp is on.

(1) Write "If the button is pressed, the lamp is on" as a formula.

(2) Write "If the lamp is on, the button is pressed" as a formula.

(3) Are the two equivalent? Give reasons with a truth table.

(4) From $D \Rightarrow L$ and $\neg L$: what follows about the button? Give reasons. Which type of proof do you use?
''', solution: r'''
(1) The condition is $D$, the conclusion is $L$: $D \Rightarrow L$.

(2) Condition and conclusion change places: $L \Rightarrow D$. This is the converse.

(3) No. The rows $1,0$ and $0,1$ give different values.

| $D$ | $L$ | $D\Rightarrow L$ | $L\Rightarrow D$ |
| 1 | 1 | 1 | 1 |
| 1 | 0 | 0 | 1 |
| 0 | 1 | 1 | 0 |
| 0 | 0 | 1 | 1 |

(4) The button is not pressed. $D \Rightarrow L$ is equivalent to $\neg L \Rightarrow \neg D$, and $\neg L$ is given, so $\neg D$ follows. This is a proof by contraposition.
'''),
  '1.3': (approach: r'''
Calculate the first few values to see whether the claim can be true. Prove a true claim for an arbitrary $n$, for example by factoring and looking at even and odd factors. One counterexample is enough against a false claim.
''', problem: r'''
Prove or disprove:

(1) For every $n \in \mathbb{N}$, $n^{2}+7n+3$ is odd.

(2) For every $n \in \mathbb{N}$, $4n+3$ is a prime number.
''', solution: r'''
(1) True. Factor the first two terms.

$$ n^2+7n+3=n(n+7)+3 $$

If $n$ is even, the product $n(n+7)$ has an even factor. If $n$ is odd, $n+7$ is even. So $n(n+7)$ is always even, and an even number plus 3 is odd.

(2) False. $n=1$ gives 7 and $n=2$ gives 11, both prime. But $n=3$ gives a number that is not prime.

$$ 4\cdot 3+3=15=3\cdot 5 $$
'''),
  '1.4': (approach: r'''
Write the rule as $A \Rightarrow B$. Only $A$ true with $B$ false breaks it. So turn over every card that shows $A$ true, and every card that shows $B$ false.
''', problem: r'''
Four cards show $U$, $T$, 9, 2. Every card has a letter on one side and a number on the other. Rule: if there is a vowel on a card, there is an even number on the other side. Which cards must be turned over to check the rule? Give reasons.
''', solution: r'''
Let $A$ be "vowel" and $B$ be "even number". The rule $A \Rightarrow B$ is broken only by a vowel with an odd number.

$U$: turn it over. It is a vowel, and an odd number could be on the back.

$T$: leave it. It is not a vowel, so the rule holds with any number.

9: turn it over. It is odd, and a vowel could be on the back.

2: leave it. It is even, so the rule holds with any letter.

Result: turn over exactly $U$ and 9.
'''),
  '1.5': (approach: r'''
Translate word by word from left to right: "for every" is $\forall$, "there is" is $\exists$. The order of the quantifiers matters. To negate, exchange $\forall$ and $\exists$ and negate the statement at the end.
''', problem: r'''
$p(a,b)$ means "driver $a$ can drive car $b$". Write as a formula and negate:

(1) For every car there is a driver who can drive it.

(2) No driver can drive all cars.

(3) There is a driver who cannot drive all cars.

(4) There is a driver who can drive all cars.
''', solution: r'''
(1) For every car comes first. Negation: there is a car that no driver can drive.

$$ \forall b\,\exists a\; p(a,b)\qquad\text{negated: }\exists b\,\forall a\;\neg p(a,b) $$

(2) "No driver" is "there is not a driver". Negation: some driver can drive all cars.

$$ \neg\exists a\,\forall b\; p(a,b)\equiv\forall a\,\exists b\;\neg p(a,b)\qquad\text{negated: }\exists a\,\forall b\; p(a,b) $$

(3) "Not all cars" means that at least one car is missing. Negation: every driver can drive every car.

$$ \exists a\,\exists b\;\neg p(a,b)\qquad\text{negated: }\forall a\,\forall b\; p(a,b) $$

(4) One driver for all cars. Negation: for every driver there is a car they cannot drive.

$$ \exists a\,\forall b\; p(a,b)\qquad\text{negated: }\forall a\,\exists b\;\neg p(a,b) $$

(4) is the negation of (2).
'''),
  '1.6': (approach: r'''
Try to make the whole formula false: every premise must be true and the last conclusion false. If this leads to a contradiction, the formula is a tautology. If it works, you have found a counterexample.
''', problem: r'''
Which statements are tautologies? Prove it or give counterexamples:

(1) $(A \Rightarrow B) \Rightarrow ((B \Rightarrow C) \Rightarrow (A \Rightarrow C))$

(2) $(A \Rightarrow \neg B) \Rightarrow (B \Rightarrow \neg A)$

(3) $(A \Rightarrow C) \Rightarrow ((A \land B) \Rightarrow C)$

(4) $(A \Rightarrow C) \Rightarrow ((A \lor B) \Rightarrow C)$
''', solution: r'''
(1) Tautology. To be false it needs $A \Rightarrow B$ and $B \Rightarrow C$ true, $A=1$ and $C=0$. From $A=1$ follows $B=1$, and then $C=1$. This contradicts $C=0$.

(2) Tautology. To be false it needs $A \Rightarrow \neg B$ true, $B=1$ and $\neg A$ false, so $A=1$. But $A=1$ and $B=1$ make $A \Rightarrow \neg B$ false.

(3) Tautology. To be false it needs $A \Rightarrow C$ true, $A=B=1$ and $C=0$. But $A=1$ and $C=0$ make $A \Rightarrow C$ false.

(4) Not a tautology. Take $A=0$, $B=1$, $C=0$. Then $A \Rightarrow C$ is true, but $(A \lor B) \Rightarrow C$ is $1 \Rightarrow 0$, so false.
'''),
  '2.1': (approach: r'''
Take an arbitrary $x$ and write what it means that $x$ lies in the left set. Change this with the rules of logic until it says that $x$ lies in the right set. If every step is "exactly when", the sets are equal.
''', problem: r'''
For $A$, $B$, $C \subseteq M$ show:

(1) $(A \setminus B)^{c} = A^{c} \cup B$

(2) $(A^{c} \cup B)^{c} = A \cap B^{c}$

(3) $(A \cup B) \cap C = (A \cap C) \cup (B \cap C)$

(4) From $A \cap B = A \cap C$ and $A^{c} \cap B = A^{c} \cap C$ follows $B = C$.
''', solution: r'''
(1) $x\in(A\setminus B)^{c}$ holds exactly when it is not true that $x\in A$ and $x\notin B$. By De Morgan this means $x\notin A$ or $x\in B$, so $x\in A^{c}\cup B$.

(2) $x\in(A^{c}\cup B)^{c}$ holds exactly when neither $x\in A^{c}$ nor $x\in B$. This means $x\in A$ and $x\notin B$, so $x\in A\cap B^{c}$.

(3) $x$ lies in the left set exactly when ($x\in A$ or $x\in B$) and $x\in C$. By the distributive law of logic this means ($x\in A$ and $x\in C$) or ($x\in B$ and $x\in C$). That is the right set.

(4) Let $x\in B$. If $x\in A$, then $x\in A\cap B=A\cap C$, so $x\in C$. If $x\notin A$, then $x\in A^{c}\cap B=A^{c}\cap C$, so again $x\in C$. This shows $B\subseteq C$. In the same way with $B$ and $C$ exchanged, $C\subseteq B$. Together $B=C$.
'''),
  '2.2': (approach: r'''
Go from left to right. Turn $\forall$ into $\exists$ and $\exists$ into $\forall$; the sets behind them stay. The negation of $P \Rightarrow Q$ is "$P$ and not $Q$". Write "not equal" as "smaller or larger".
''', problem: r'''
Negate without using $\neg$, $\ne$ or $\notin$:

(1) $\forall x \in \mathbb{R}$: $x^{2}+1 > 0$.

(2) $\exists x \in \mathbb{Z}$: $x^{2} = 3$.

(3) $\exists x \in \mathbb{R}$: $\forall y \in \mathbb{R}$: $x < 0 \Rightarrow y \ge 2$.

(4) $\forall x \in \mathbb{R}$: $\exists y \in \mathbb{Z}$: $x-y = 0$.
''', solution: r'''
(1) The opposite of $>$ is $\le$.

$$ \exists x\in\mathbb R:\; x^2+1\le 0 $$

(2) "Not equal to 3" is "smaller or larger than 3".

$$ \forall x\in\mathbb Z:\; x^2<3\;\lor\; x^2>3 $$

(3) Both quantifiers change. The implication becomes "condition and opposite of the conclusion".

$$ \forall x\in\mathbb R\;\exists y\in\mathbb R:\; x<0\;\land\; y<2 $$

(4) Again both quantifiers change, and $=0$ becomes "smaller or larger than 0".

$$ \exists x\in\mathbb R\;\forall y\in\mathbb Z:\; x-y<0\;\lor\; x-y>0 $$
'''),
  '2.3': (approach: r'''
Translate the connectives first: "and" is $\cap$, "or" is $\cup$, "and not" is $\setminus$. "There is an $x$ in the set" means that the set is not empty. "For all $x$ in one set: $x$ is in the other" means $\subseteq$.
''', problem: r'''
Write using only set operations and set relations, without quantifiers or logical connectives, and give reasons. All sets are subsets of $M$.

(1) $\exists x$: $x\in A \lor x\in B$.

(2) $\forall x$: $x\in A \Rightarrow x\in B$.

(3) $\exists x$: $x\notin A \land x\notin B$.

(4) $\forall x$: $x\in A \Rightarrow (x\in B \lor x\in C)$.
''', solution: r'''
(1) $A\cup B\ne\emptyset$. The $x$ lies in $A$ or in $B$, so it lies in the union, and the union has an element.

(2) $A\subseteq B$. Every element of $A$ is an element of $B$. This is the definition of a subset.

(3) $A^{c}\cap B^{c}\ne\emptyset$. The $x$ lies in both complements. By De Morgan this is the same as $(A\cup B)^{c}\ne\emptyset$.

(4) $A\subseteq B\cup C$. "In $B$ or in $C$" is the union, and every element of $A$ lies in it.
'''),
  '2.4': (approach: r'''
Replace $X\in P(A)$ by $X\subseteq A$. Prove a true statement with an arbitrary subset $X$. Look for a counterexample with very small sets such as $\{1\}$ and $\{2\}$, and also think of the empty set.
''', problem: r'''
$P(A)=\{X : X\subseteq A\}$ for $A,B\subseteq M$. Prove the true statements and give counterexamples for the false ones:

(1) $P(A)\cap P(B)\subseteq P(A\cup B)$

(2) $P(A)\setminus P(B)\subseteq P(A\setminus B)$

(3) $P(A)=P(B) \Rightarrow A=B$

(4) $P(A^{c})=P(M)\setminus P(A)$
''', solution: r'''
(1) True. Let $X\in P(A)\cap P(B)$. Then $X\subseteq A$, and $A\subseteq A\cup B$. So $X\subseteq A\cup B$, which means $X\in P(A\cup B)$.

(2) False. Take $A=\{1,2\}$ and $B=\{2\}$. The set $\{1,2\}$ is a subset of $A$ but not of $B$, so it lies on the left. But $A\setminus B=\{1\}$, and $\{1,2\}$ is not a subset of it.

(3) True. $A\subseteq A$ gives $A\in P(A)=P(B)$, so $A\subseteq B$. In the same way $B\in P(B)=P(A)$ gives $B\subseteq A$. Together $A=B$.

(4) False for all sets. The empty set is a subset of every set. It lies in $P(A^{c})$, but also in $P(A)$, so it is missing on the right. Example: $M=\{1\}$, $A=\{1\}$ gives $\{\emptyset\}$ on the left and $\{\{1\},\emptyset\}\setminus\{\{1\},\emptyset\}=\emptyset$ on the right.
'''),
  '2.5': (approach: r'''
Injective: start with $f(a)=f(b)$ and try to reach $a=b$. Surjective: solve $f(x)=y$ for $x$ and check that $x$ lies in the domain. Always look at domain and codomain: the same formula can behave differently on $\mathbb{Z}$ and $\mathbb{R}$.
''', problem: r'''
(1) Define injective, surjective and bijective with quantifiers.

(2) Examine $f\colon \mathbb{R}\to \mathbb{R}$, $f(x)=3x-2$; $g\colon \mathbb{R}\to \mathbb{R}$, $g(x)=x^{2}+1$; $h\colon \mathbb{Z}\to \mathbb{Z}$, $h(n)=3n$; $k\colon \mathbb{R}\to \mathbb{R}$, $k(x)=x^{3}+1$.

(3) For every function that is not injective, give two different inputs with the same image.

(4) For every function that is not surjective, give a target value that is not reached.
''', solution: r'''
(1) For $f\colon X\to Y$: injective means that equal images come only from equal inputs; surjective means that every target is reached; bijective means both.

$$ \forall a,b\in X:\; f(a)=f(b)\Rightarrow a=b\qquad\forall y\in Y\;\exists x\in X:\; f(x)=y $$

(2) $f$ is bijective: $3a-2=3b-2$ gives $a=b$, and $x=(y+2)/3$ is a real solution for every $y$.

$g$ is neither injective nor surjective, because of the square.

$h$ is injective, because $3a=3b$ gives $a=b$. It is not surjective, because only multiples of 3 are reached.

$k$ is bijective: $a^{3}+1=b^{3}+1$ gives $a=b$, and the cube root of $y-1$ exists for every real $y$.

(3) Only $g$: $g(1)=2=g(-1)$.

(4) $g$ does not reach 0, because $x^{2}+1\ge 1$. $h$ does not reach 1, because $3n=1$ has no solution in $\mathbb{Z}$.
'''),
  '2.6': (approach: r'''
Write down the definition of what you want to show. For "injective" start with two equal images and undo the maps from outside to inside. For "surjective" start with a target and go back step by step. For a counterexample use sets with one or two elements.
''', problem: r'''
For $f\colon A\to B$, $g\colon B\to C$ and $h\colon C\to D$:

(1) Prove that $h\circ g\circ f$ is injective if $f$, $g$ and $h$ are injective.

(2) Do the same for surjective.

(3) If $h\circ g\circ f$ is injective, then $f$ is injective: prove or disprove.

(4) If $h\circ g\circ f$ is surjective, then $f$ is surjective: prove or disprove.
''', solution: r'''
(1) Let $h(g(f(a)))=h(g(f(b)))$. Because $h$ is injective, $g(f(a))=g(f(b))$. Because $g$ is injective, $f(a)=f(b)$. Because $f$ is injective, $a=b$.

(2) Let $d\in D$. Because $h$ is surjective, there is a $c$ with $h(c)=d$. Because $g$ is surjective, there is a $b$ with $g(b)=c$. Because $f$ is surjective, there is an $a$ with $f(a)=b$. Then $h(g(f(a)))=d$.

(3) True. Let $f(a)=f(b)$. Apply $g$ and then $h$ to both sides: $h(g(f(a)))=h(g(f(b)))$. The composition is injective, so $a=b$.

(4) False. Take $A=\{1\}$, $B=\{1,2\}$, $C=D=\{1\}$, $f(1)=1$, and let $g$ and $h$ map everything to 1. The composition reaches the only element of $D$, but $f$ does not reach 2.
'''),
  '3.1': (approach: r'''
Reflexive: look for all pairs $(a,a)$ of $M$. Symmetric: look for the reversed pair of each pair. Transitive: for every $(a,b)$ and $(b,c)$ look for $(a,c)$. One missing pair is enough for "no".
''', problem: r'''
$M=\{1,2,3\}$. $R_{1}=\{(1,1),(2,2),(3,3),(2,3),(3,2)\}$; $R_{2}=\{(1,3),(3,2),(1,2)\}$; $R_{3}=\{(1,3),(3,1),(2,3)\}$; $R_{4}=\{(1,1)\}$. Examine whether each relation is reflexive, symmetric and transitive. Give reasons.
''', solution: r'''
$R_{1}$: reflexive, because $(1,1),(2,2),(3,3)$ are there. Symmetric, because $(2,3)$ and $(3,2)$ are both there. Transitive: $(2,3),(3,2)$ needs $(2,2)$, and $(3,2),(2,3)$ needs $(3,3)$; both are there.

$R_{2}$: not reflexive, $(1,1)$ is missing. Not symmetric, $(3,1)$ is missing. Transitive: the only chain is $(1,3),(3,2)$, and $(1,2)$ is there.

$R_{3}$: not reflexive, $(1,1)$ is missing. Not symmetric, $(3,2)$ is missing. Not transitive: $(1,3),(3,1)$ needs $(1,1)$.

$R_{4}$: not reflexive, $(2,2)$ is missing. Symmetric and transitive, because the only pair is $(1,1)$ and it needs nothing else.

| Relation | reflexive | symmetric | transitive |
| $R_{1}$ | yes | yes | yes |
| $R_{2}$ | no | no | yes |
| $R_{3}$ | no | no | no |
| $R_{4}$ | no | yes | yes |
'''),
  '3.2': (approach: r'''
Write "divides the difference" as an equation: $a-b=mk$ with an integer $k$. Prove the three properties with it: the difference with itself, the reversed difference, and the sum of two differences. The classes are the possible remainders.
''', problem: r'''
On $\mathbb{Z}$, $aRb$ holds exactly when 5 divides the difference $a-b$.

(1) Prove that $R$ is an equivalence relation.

(2) Describe $[0]$.

(3) How many different equivalence classes are there? List them.
''', solution: r'''
(1) Reflexive: $a-a=0=5\cdot 0$. Symmetric: if $a-b=5k$, then $b-a=5(-k)$. Transitive: if $a-b=5k$ and $b-c=5m$, add both equations.

$$ a-c=(a-b)+(b-c)=5(k+m) $$

(2) $a\in[0]$ means that 5 divides $a-0=a$. So $[0]$ is the set of all multiples of 5.

$$ [0]=\{\ldots,-10,-5,0,5,10,\ldots\} $$

(3) There are five classes, one for each remainder on division by 5: $[0]$, $[1]$, $[2]$, $[3]$, $[4]$. For example $[2]=\{\ldots,-3,2,7,12,\ldots\}$. Every integer has exactly one of these remainders.
'''),
  '3.3': (approach: r'''
Base case: insert $n=1$ on both sides. Hypothesis: the formula holds for one $n$. Step: the sum up to $n+1$ is the sum up to $n$ plus the next term. Insert the hypothesis and transform until the formula for $n+1$ appears.
''', problem: r'''
Prove by induction for all $n\in \mathbb{N}$:

(1) $2+4+\ldots +2n=n(n+1)$.

(2) $3+7+11+\ldots +(4n-1)=n(2n+1)$.
''', solution: r'''
(1) Base case $n=1$: the left side is 2, the right side is $1\cdot 2=2$. Hypothesis: the formula holds for $n$. The next term is $2(n+1)$.

$$ n(n+1)+2(n+1)=(n+1)(n+2) $$

This is the formula for $n+1$.

(2) Base case $n=1$: the left side is 3, the right side is $1\cdot 3=3$. Hypothesis: the formula holds for $n$. The next term is $4(n+1)-1=4n+3$.

$$ n(2n+1)+4n+3=2n^2+5n+3=(n+1)(2n+3) $$

Because $2(n+1)+1=2n+3$, this is the formula for $n+1$.
'''),
  '3.4': (approach: r'''
Write the relation as an equation with a natural number $k$. Reflexive and transitive are then short calculations. For "not symmetric" one pair is enough. Compare the result: equivalence needs symmetric, order needs antisymmetric.
''', problem: r'''
On $\mathbb{N}=\{1,2,3,\ldots \}$ let $aRb$ hold exactly when $a$ is a multiple of the number $b$.

(1) Show that it is reflexive and transitive.

(2) Is $R$ symmetric?

(3) Is $R$ antisymmetric?

(4) Is $R$ an equivalence relation or an order relation? Give reasons.
''', solution: r'''
(1) Reflexive: $a=1\cdot a$. Transitive: if $a=kb$ and $b=mc$, then $a$ is a multiple of $c$.

$$ a=kb=k(mc)=(km)c $$

(2) No. 6 is a multiple of 3, but 3 is not a multiple of 6.

(3) Yes. Let $a=kb$ and $b=ma$. Then $a=(km)a$, so $km=1$. With natural numbers this means $k=m=1$, so $a=b$.

(4) It is an order relation, because it is reflexive, antisymmetric and transitive. It is not an equivalence relation, because it is not symmetric.
'''),
  '3.5': (approach: r'''
Check three properties: reflexive, antisymmetric, transitive. For pairs, check each coordinate on its own. Two pairs are not comparable when one coordinate speaks for one direction and the other coordinate for the other direction.
''', problem: r'''
(1) Show that $xRy$ exactly when $x\ge y$ defines an order relation on $\mathbb{R}$.

(2) Show the same for the relation $(x_{1},y_{1})S(x_{2},y_{2})$ exactly when $x_{1}\ge x_{2}$ and $y_{1}\le y_{2}$.

(3) Are any two elements of $\mathbb{R}^{2}$ comparable with respect to $S$? Give a suitable example.
''', solution: r'''
(1) Reflexive: $x\ge x$. Antisymmetric: $x\ge y$ and $y\ge x$ give $x=y$. Transitive: $x\ge y$ and $y\ge z$ give $x\ge z$.

(2) Reflexive: $x_{1}\ge x_{1}$ and $y_{1}\le y_{1}$. Antisymmetric: $x_{1}\ge x_{2}$ and $x_{2}\ge x_{1}$ give $x_{1}=x_{2}$; in the same way $y_{1}=y_{2}$. Transitive: $x_{1}\ge x_{2}\ge x_{3}$ and $y_{1}\le y_{2}\le y_{3}$ give $x_{1}\ge x_{3}$ and $y_{1}\le y_{3}$.

(3) No. Take $(1,1)$ and $(2,2)$. $(1,1)S(2,2)$ fails because $1\ge 2$ is false. $(2,2)S(1,1)$ fails because $2\le 1$ is false.
'''),
  '3.6': (approach: r'''
Multiply the hypothesis by the base of the power, because $a^{n+1}=a\cdot a^{n}$. Then show that the result is at least as large as the right side for $n+1$. Use $n\ge 1$ for this last estimate.
''', problem: r'''
Prove by induction for $n\in \mathbb{N}$: $3^{n} \ge 2n+1$. Then try the stronger statement $3^{n} \ge 3n$. For both, write down the base case, the induction hypothesis and the induction step.
''', solution: r'''
First statement. Base case $n=1$: $3\ge 3$. Hypothesis: $3^{n}\ge 2n+1$ for one $n$. Step: multiply by 3.

$$ 3^{n+1}=3\cdot 3^n\ge 3(2n+1)=6n+3\ge 2n+3=2(n+1)+1 $$

Second statement. Base case $n=1$: $3\ge 3$. Hypothesis: $3^{n}\ge 3n$ for one $n$. Step: multiply by 3 and use $6n\ge 3$, which holds because $n\ge 1$.

$$ 3^{n+1}=3\cdot 3^n\ge 9n=3n+6n\ge 3n+3=3(n+1) $$

Both statements hold for all $n\in\mathbb{N}$.
'''),
  '4.1': (approach: r'''
Calculate the first terms and look for a power. Prove the guess by induction: insert it into the recursion. With an extra summand, find the fixed value first (the number that stays the same) and look at the distance to it.
''', problem: r'''
$a_{0}=1$, $a_{n+1}=4a_{n}$.

(1) Guess an explicit formula and prove it by induction.

(2) Look at $b_{0}=1$, $b_{n+1}=4b_{n}+3$. How does the explicit formula change?

(3) How does the formula depend on the starting value $b_{0}$? Look at a different starting value.
''', solution: r'''
(1) The terms are $1,4,16,64$. Guess: $a_{n}=4^{n}$. Base case: $4^{0}=1=a_{0}$. Step: if $a_{n}=4^{n}$, then

$$ a_{n+1}=4a_n=4\cdot 4^n=4^{n+1} $$

(2) The terms are $1,7,31,127$. The fixed value solves $c=4c+3$, so $c=-1$. The distance $b_{n}+1$ is multiplied by 4 in every step: $2,8,32,128$. So $b_{n}=2\cdot 4^{n}-1$. Induction step:

$$ b_{n+1}=4(2\cdot 4^n-1)+3=2\cdot 4^{n+1}-1 $$

(3) The distance at the start is $b_{0}+1$, so in general

$$ b_n=(b_0+1)\cdot 4^n-1 $$

For $b_{0}=0$ this gives $4^{n}-1$, so $0,3,15$. For $b_{0}=-1$ the sequence always stays at $-1$.
'''),
  '4.2': (approach: r'''
A set is countable if you can list its elements so that each one appears at some position. Give the list as a map from $\mathbb{N}$, or give injective maps in both directions and use Cantor–Bernstein–Schröder. For "not countable" use the diagonal argument.
''', problem: r'''
Use a bijection or the Cantor–Bernstein–Schröder theorem to show that $5\mathbb{N}=\{5,10,15,\ldots \}$, the set $U$ of all odd integers and $Q=\{x\in\mathbb{Q} : 0<x\le 1\}$ are countable. For countably infinite sets $X,Y,Z$ decide whether $X\times \{1,2\}$, $X\cup Y\cup Z$ and the set of all maps $X\to\{0,1\}$ are countably infinite. Give reasons.
''', solution: r'''
$5\mathbb{N}$: the map $\mathbb{N}\to 5\mathbb{N}$, $n\mapsto 5n$ is a bijection. Its inverse is $m\mapsto m/5$.

$U$: list the numbers as $1,-1,3,-3,5,-5,\ldots$. As a map: odd $n$ goes to $n$, and even $n$ goes to $-(n-1)$. Every odd integer appears exactly once.

$Q$: the map $n\mapsto 1/n$ is injective from $\mathbb{N}$ to $Q$. In the other direction write each number as a reduced fraction $p/q$ and map it to $2^{p}\cdot 3^{q}$. This is injective, because prime factorizations are unique. By Cantor–Bernstein–Schröder there is a bijection.

$X\times\{1,2\}$: countably infinite. With $X=\{x_{1},x_{2},\ldots\}$ list $(x_{1},1),(x_{1},2),(x_{2},1),(x_{2},2),\ldots$

$X\cup Y\cup Z$: countably infinite. List $x_{1},y_{1},z_{1},x_{2},y_{2},z_{2},\ldots$ and leave out repetitions. The set is infinite because it contains $X$.

All maps $X\to\{0,1\}$: not countable. For any list $f_{1},f_{2},\ldots$ the map $d(x_{n})=1-f_{n}(x_{n})$ differs from every $f_{n}$, so it is missing in the list.
'''),
  '4.3': (approach: r'''
Calculate the terms directly from the recursion. The proof needs two base cases, because the recursion looks back two steps. The important point is the equation that both numbers satisfy: it turns the sum of two powers into the next power.
''', problem: r'''
$P_{0}=0$, $P_{1}=1$, $P_{n+2}=2P_{n+1}+P_{n}$.

(1) Calculate the first six terms of the sequence.

(2) With $\alpha =1+\sqrt{2}$ and $\beta =1-\sqrt{2}$ show by induction that $P_{n}=(\alpha^{n}-\beta^{n})/(2\sqrt{2})$ for $n\in \mathbb{N}_{0}$.

(3) Why are $\alpha$ and $\beta$ helpful? Which equation do they satisfy?
''', solution: r'''
(1) $0,1,2,5,12,29$. For example $P_{5}=2\cdot 12+5=29$.

(2) Base cases: $n=0$ gives $(1-1)/(2\sqrt{2})=0$, and $n=1$ gives $(\alpha-\beta)/(2\sqrt{2})=2\sqrt{2}/(2\sqrt{2})=1$. Hypothesis: the formula holds for $n$ and $n+1$. Step: insert both into the recursion and factor out the smaller powers.

$$ P_{n+2}=\frac{\alpha^n(2\alpha+1)-\beta^n(2\beta+1)}{2\sqrt2}=\frac{\alpha^{n+2}-\beta^{n+2}}{2\sqrt2} $$

The last step uses $2\alpha+1=\alpha^{2}$ and $2\beta+1=\beta^{2}$.

(3) Both satisfy $x^{2}=2x+1$. Check: $(1+\sqrt{2})^{2}=3+2\sqrt{2}=2(1+\sqrt{2})+1$. So $\alpha^{n}$ and $\beta^{n}$ both follow the recursion of the sequence, and only the two starting values have to be adjusted.
'''),
  '4.4': (approach: r'''
"At most as large" means: there is an injective map. Build the new map from the given one. For "strictly smaller" show two things: there is an injective map, and no map is surjective. The diagonal argument builds an object that differs from every one in the list.
''', problem: r'''
For sets $A,B$:

(1) Show that equal cardinalities of $A$ and $B$ carry over to their power sets: $\operatorname{card}(A)=\operatorname{card}(B) \Rightarrow \operatorname{card}(P(A))=\operatorname{card}(P(B))$.

(2) Let $F(A)$ be the set of all maps $A\to\{0,1\}$. Use Cantor's diagonal argument to show $\operatorname{card}(A)<\operatorname{card}(F(A))$.

(3) Conclude that there are infinitely many different infinite cardinalities.
''', solution: r'''
(1) Let $f\colon A\to B$ be a bijection. Define $g\colon P(A)\to P(B)$ by $g(X)=\{f(x) : x\in X\}$. The map $Y\mapsto\{f^{-1}(y) : y\in Y\}$ undoes $g$, so $g$ is a bijection.

(2) Injective map: send $a$ to the map that is 1 at $a$ and 0 everywhere else. Different $a$ give different maps, so $\operatorname{card}(A)\le\operatorname{card}(F(A))$.

No surjective map: let $G\colon A\to F(A)$ be any map, and write $G_{a}$ for the image of $a$. Define a map $d$ that differs from each $G_{a}$ at the position $a$.

$$ d(a)=1-G_a(a) $$

If $d=G_{b}$ for some $b$, then $G_{b}(b)=d(b)=1-G_{b}(b)$, which is impossible for the values 0 and 1. So $d$ is not reached.

(3) Start with the infinite set $\mathbb{N}$ and apply (2) again and again.

$$ \operatorname{card}(\mathbb N)<\operatorname{card}(F(\mathbb N))<\operatorname{card}(F(F(\mathbb N)))<\ldots $$

Every step gives a new, larger infinite cardinality.
'''),
  '4.5': (approach: r'''
Describe each map by the finite set of its exceptions. Finite subsets of $\mathbb{N}$ can be numbered like binary numbers. For the set of all maps try the diagonal argument.
''', problem: r'''
Let $M$ be the set of all $f\colon \mathbb{N}\to \{0,1\}$ with $f(n)=1$ for almost all $n$ (only finitely many exceptions).

(1) Describe $M$ with the help of finite subsets of $\mathbb{N}$.

(2) Show that $M$ is countably infinite.

(3) Is the set of all maps $\mathbb{N}\to \{0,1,2\}$ countable too?
''', solution: r'''
(1) Assign to $f$ the set of its exceptions $S_{f}=\{n\in\mathbb{N} : f(n)=0\}$. It is finite. Each finite set $S$ belongs to exactly one $f$: 0 on $S$ and 1 elsewhere. So $M$ corresponds to the finite subsets of $\mathbb{N}$.

(2) Assign a number to each finite set by reading it as a binary number.

$$ S\mapsto\sum_{n\in S}2^{\,n-1} $$

For example $\{1,3\}\mapsto 1+4=5$, and $\emptyset\mapsto 0$. Every number in $\mathbb{N}_{0}$ has exactly one binary form, so this is a bijection to $\mathbb{N}_{0}$. So $M$ is countably infinite.

(3) No. Let $f_{1},f_{2},\ldots$ be any list of such maps. Define $d(n)=0$ if $f_{n}(n)\ne 0$, and $d(n)=1$ if $f_{n}(n)=0$. Then $d$ differs from $f_{n}$ at the position $n$, so it is not in the list.
'''),
  '4.6': (approach: r'''
Test the induction step with the smallest number it is used for. Write down the two smaller sets for this case and check whether they really have an element in common.
''', problem: r'''
Bonus: "In every group of people, all are the same age." Base case $n=1$. For $n+1$ people you first leave out one person, so that the remaining $n$ have the age $a_{1}$ by the hypothesis; then you leave out a different one, so that the remaining $n$ have the age $a_{2}$. The common set of $n-1$ people is supposed to imply $a_{1}=a_{2}$. Where exactly is the mistake?
''', solution: r'''
The base case is correct: one person is the same age as themselves.

Look at the step from $n=1$ to $n+1=2$ with Anna and Ben. Leaving out Anna gives the group $\{\text{Ben}\}$ with the age $a_{1}$. Leaving out Ben gives the group $\{\text{Anna}\}$ with the age $a_{2}$.

The common set has $n-1=0$ people. It is empty, so nobody connects the two groups, and $a_{1}=a_{2}$ does not follow.

For $n\ge 2$ the step would be correct. But the step from 1 to 2 fails, so the statement for 2 people is never reached, and everything after it is missing too.
'''),
  '5.1': (approach: r'''
Check in this order: closed, associative, neutral element, inverses. Stop at the first axiom that fails. Without a neutral element there can be no inverses. State the neutral element even if the inverses are missing.
''', problem: r'''
Examine whether these are groups:

(1) $(\mathbb{Z},+)$

(2) $(\mathbb{R}\setminus \{0\},\cdot )$

(3) $(\mathbb{N},\cdot )$

(4) $(\mathbb{Z},\min )$

(5) $(\{1,2,\ldots ,10\},\min )$

(6) $(P(A),\cup )$, $A$ finite.

Give reasons using the group axioms, and state the neutral element wherever there is one.
''', solution: r'''
(1) Group. Sums of integers are integers, addition is associative, the neutral element is 0, and the inverse of $a$ is $-a$.

(2) Group. A product of nonzero numbers is not 0, multiplication is associative, the neutral element is 1, and the inverse of $a$ is $1/a$.

(3) No group. The neutral element is 1, but 2 has no inverse, because $2b=1$ has no solution in $\mathbb{N}$.

(4) No group. A neutral element $e$ would need $\min(e,a)=a$ for all $a$, so $e\ge a$ for all integers. There is no largest integer.

(5) No group. The neutral element is 10, because $\min(10,a)=a$. But 3 has no inverse: $\min(3,b)\le 3$ is never 10.

(6) The neutral element is $\emptyset$. If $A$ is not empty, $A$ itself has no inverse, because $A\cup X=A\ne\emptyset$. So it is no group. Only for $A=\emptyset$ is it a group, with one element.
'''),
  '5.2': (approach: r'''
Pigeonhole principle: name the objects and the boxes. If there are more than $k$ times as many objects as boxes, one box has at least $k+1$. For ice cream without order use $\binom{n+k-1}{k}$ with repetition and $\binom{n}{k}$ without. "At most" is often easier as "all minus the forbidden ones".
''', problem: r'''
30 guests:

(1) Show that at least two have their birthday in the same month.

(2) How many guests guarantee at least four in the same month?

(3) At least two on the same day of the week?

Ice cream shop with 8 flavours, three scoops, order does not matter:

(4) Number of all possibilities?

(5) Three different flavours?

(6) At most two scoops of the same flavour? Give reasons.
''', solution: r'''
(1) The guests are the objects, the 12 months are the boxes. Because $30>12$, two guests share a month.

(2) With 3 guests in each month there are $3\cdot 12=36$ guests without four in one month. One more guest makes four, so 37 guests are enough, and 36 are not.

(3) Yes. There are 7 days and $30>7$ guests. Because $30>4\cdot 7$, there are even at least five on one day.

(4) Choose 3 from 8 with repetition, without order.

$$ \binom{8+3-1}{3}=\binom{10}{3}=120 $$

(5) Choose 3 different ones from 8.

$$ \binom{8}{3}=56 $$

(6) Only "three times the same flavour" is forbidden. There are 8 such choices, so $120-8=112$.
'''),
  '5.3': (approach: r'''
Subgroup test: the set is not empty, and with $a$ and $b$ it also contains $a$ combined with the inverse of $b$. If the set fails, it is usually because of a missing neutral element or a missing inverse.
''', problem: r'''
Check whether these are subgroups:

(1) $6\mathbb{Z}\subseteq \mathbb{Z}$ with addition

(2) $\mathbb{N}_{0}\subseteq \mathbb{Z}$ with addition

(3) $\{q\in\mathbb{Q} : q>0\}\subseteq \mathbb{R}\setminus \{0\}$ with multiplication

(4) $\{1,-1,i,-i\}\subseteq \mathbb{C}\setminus \{0\}$ with multiplication
''', solution: r'''
(1) Yes. $0=6\cdot 0$ lies in it, and the difference of two multiples of 6 is one again.

$$ 6r-6s=6(r-s) $$

(2) No. 0 lies in it and sums stay in it, but the inverse of 1 is $-1$, which is missing.

(3) Yes. 1 lies in it. For positive rational numbers $p$ and $q$, the quotient $p/q$ is rational and positive again.

(4) Yes. The four numbers are the powers $i^{0},i^{2},i^{1},i^{3}$. Products of powers of $i$ are powers of $i$, 1 lies in it, and the inverses are $1^{-1}=1$, $(-1)^{-1}=-1$, $i^{-1}=-i$ and $(-i)^{-1}=i$.
'''),
  '5.4': (approach: r'''
Ring: the first operation gives a commutative group, the second is associative, and the distributive laws hold. Field: additionally there is a 1, multiplication is commutative, and every element except 0 has an inverse. Always check first whether the first operation has inverses.
''', problem: r'''
Which structures are rings or fields:

(1) $(\mathbb{Z}/6\mathbb{Z},+,\cdot )$

(2) $(\mathbb{R},+,\cdot )$

(3) $(3\mathbb{Z},+,\cdot )$

(4) $(\mathbb{Z},\min ,+)$

(5) $(P(A),\cap ,\cup )$, $A$ finite.

Give reasons. For every ring, find the additive neutral element, the multiplicative neutral element (if there is one) and the additive inverses.
''', solution: r'''
(1) Ring, but no field. $[2]\cdot [3]=[0]$, so $[2]$ has no inverse. Additive neutral element $[0]$, multiplicative $[1]$, additive inverse of $[a]$ is $[6-a]$.

(2) Field, and so also a ring. Every $a\ne 0$ has the inverse $1/a$. Neutral elements 0 and 1, additive inverse $-a$.

(3) Ring without a 1. Sums, differences and products of multiples of 3 are multiples of 3. The additive neutral element is 0, the additive inverse is $-a$. A multiplicative neutral element would have to be 1, but 1 is not a multiple of 3.

(4) No ring. The first operation $\min$ has no neutral element in $\mathbb{Z}$, because there is no largest integer.

(5) No ring if $A$ is not empty. The first operation $\cap$ has the neutral element $A$, but $\emptyset$ has no inverse, because $\emptyset\cap X=\emptyset\ne A$.
'''),
  '5.5': (approach: r'''
Use only the rules of an ordered field: you may add the same number on both sides, and products of numbers $\ge 0$ are $\ge 0$. Distinguish the cases positive and negative. If $a<0$, then $-a>0$.
''', problem: r'''
Let $K$ be an ordered field. Show:

(1) $-1<0$

(2) $a^{2}+1>0$ for all $a\in K$

(3) from $a<0$ and $b<0$ follows $ab>0$.
''', solution: r'''
(1) In a field $1\ne 0$. Suppose $1<0$. Adding $-1$ gives $0<-1$, so $(-1)\cdot(-1)=1\ge 0$. This contradicts $1<0$. So $1>0$, and adding $-1$ gives $0>-1$.

(2) If $a\ge 0$, then $a^{2}=a\cdot a\ge 0$. If $a<0$, then $-a>0$ and $a^{2}=(-a)(-a)\ge 0$. In both cases $a^{2}+1\ge 1>0$.

(3) Adding $-a$ and $-b$ gives $-a>0$ and $-b>0$. So $(-a)(-b)\ge 0$.

$$ (-a)(-b)=ab $$

In a field a product is 0 only if a factor is 0. Here neither is 0, so $ab>0$.
'''),
  '5.6': (approach: r'''
Go through the positions one after the other and multiply the number of choices. With different digits there is one choice less each time. For "exactly two digits" first choose the two digits, then count the patterns and remove those that use only one digit.
''', problem: r'''
A five-digit PIN consists of 0,1,…,9.

(1) How many PINs are there?

(2) How many contain only different digits?

(3) How many contain exactly two different digits?
''', solution: r'''
(1) Ten choices for each of the five positions.

$$ 10^5=100\,000 $$

(2) One digit less is available at each position.

$$ 10\cdot 9\cdot 8\cdot 7\cdot 6=30\,240 $$

(3) Choose the two digits, then one of them for each position. The two PINs with only one digit are removed.

$$ \binom{10}{2}\cdot(2^5-2)=45\cdot 30=1350 $$
'''),
  '5.7': (approach: r'''
A team has no order, so use binomial coefficients. Choose one team after the other and multiply. If teams of the same size have no numbers, divide by the number of orders of these teams.
''', problem: r'''
12 people:

(1) How many ways are there to choose a team of three?

(2) A team of three and a team of two, the others without a team?

(3) Three teams of four without numbers from all 12 people?
''', solution: r'''
(1) Choose 3 from 12.

$$ \binom{12}{3}=220 $$

(2) Then 9 people are left for the team of two.

$$ \binom{12}{3}\binom{9}{2}=220\cdot 36=7920 $$

(3) With numbered teams there are $\binom{12}{4}\binom{8}{4}\binom{4}{4}=495\cdot 70\cdot 1=34\,650$ ways. The teams have no numbers, so $3!=6$ orders count as the same.

$$ \frac{34\,650}{3!}=5775 $$
'''),
  '6.1': (approach: r'''
Different balls in identical boxes without empty boxes: this is $S(n,k)$. Insert $n$ and $k$ and calculate each term with its sign. If boxes may stay empty, add the cases with $1,2,\ldots ,k$ used boxes.
''', problem: r'''
$S(n,k)$ counts the partitions into exactly $k$ nonempty, pairwise disjoint subsets. Given is $S(n,k)=\frac{1}{k!}\sum_{j=0}^{k}(-1)^{k-j}C(k,j)j^{n}$. For four different balls and three identical boxes:

(1) How many distributions without empty boxes are there?

(2) How many if boxes may stay empty? Calculate and give reasons using the Stirling numbers of the second kind.
''', solution: r'''
(1) No box is empty, so the balls are divided into exactly three nonempty subsets. Insert $n=4$, $k=3$. The term for $j=0$ is 0.

$$ S(4,3)=\frac{1}{6}\left(3\cdot 1^4-3\cdot 2^4+3^4\right)=\frac{3-48+81}{6}=6 $$

(2) One, two or three boxes are used. Because the boxes are identical, it does not matter which ones stay empty.

$$ S(4,2)=\frac{1}{2}\left(-2\cdot 1^4+2^4\right)=7,\qquad S(4,1)=1 $$

$$ S(4,1)+S(4,2)+S(4,3)=1+7+6=14 $$
'''),
  '6.2': (approach: r'''
Split the expression into parts. Parts with $a$ or $c$ are multiples of $p$ and can be ignored. Only the part with $b$ is left. By Euclid's lemma $p$ divides $mb$ only if $p$ divides $m$, because $p$ does not divide $b$.
''', problem: r'''
$p,a,b,c,k,l\in \mathbb{Z}$, $p$ is prime, $p$ divides $a$ and $c$, but not $b$. Decide whether it is true, false or true under conditions (state the conditions): $p$ divides

(1) $a+b$

(2) $kab$

(3) $c+ab$

(4) $ka-lc$

(5) $kb+lc$

(6) $kb-lb$
''', solution: r'''
Write $a=pr$ and $c=ps$ with integers $r,s$.

(1) False. If $p$ divided $a+b$, it would also divide $(a+b)-a=b$.

(2) True. $kab=p(krb)$.

(3) True. $c+ab=p(s+rb)$.

(4) True. $ka-lc=p(kr-ls)$.

(5) True exactly when $p$ divides $k$. The part $lc$ is a multiple of $p$, so $p$ must divide $kb$. Because $p$ does not divide $b$, it must divide $k$.

(6) True exactly when $p$ divides $k-l$, because $kb-lb=(k-l)b$ and $p$ does not divide $b$.
'''),
  '6.3': (approach: r'''
Do not calculate: count the same objects in two ways. Mark one special element $n$. Divide all objects into two groups by what happens to $n$, and count each group with the smaller numbers.
''', problem: r'''
Prove the recursion formula for binomial coefficients by counting: $\binom{n}{k}=\binom{n-1}{k-1}+\binom{n-1}{k}$.
''', solution: r'''
$\binom{n}{k}$ counts the subsets of $\{1,\ldots ,n\}$ with $k$ elements. Look at the element $n$.

Case 1: $n$ is in the subset. Then the other $k-1$ elements are chosen from $\{1,\ldots ,n-1\}$. There are $\binom{n-1}{k-1}$ ways.

Case 2: $n$ is not in the subset. Then all $k$ elements are chosen from $\{1,\ldots ,n-1\}$. There are $\binom{n-1}{k}$ ways.

Every subset belongs to exactly one case, so the numbers are added.

$$ \binom{n}{k}=\binom{n-1}{k-1}+\binom{n-1}{k} $$

Check with $n=5$, $k=2$: $\binom{4}{1}+\binom{4}{2}=4+6=10=\binom{5}{2}$.

In the sheet task the element $n$ is alone in its subset (case 1), or it joins one of $k$ existing subsets (case 2). That is where the factor $k$ comes from.
'''),
  '6.4': (approach: r'''
Write the formula for three sets. Because everyone takes at least one subject, the union is the whole group. Insert all known numbers and solve for the missing intersection. Check that it is not smaller than the number for all three.
''', problem: r'''
120 students all take at least one of the three languages: 90 English, 25 French, 40 Spanish; 12 English and French, 18 English and Spanish, 5 all three. How many take French and Spanish? Use inclusion–exclusion.
''', solution: r'''
Let $E$, $F$ and $S$ be the three groups, and $x=|F\cap S|$. Everyone takes at least one language, so the union has 120 elements.

$$ 120=90+25+40-12-18-x+5 $$

The right side is $130-x$, so $x=10$.

10 students take French and Spanish. Check: $10\ge 5$, so the 5 students with all three fit in. Exactly these two languages are taken by $10-5=5$ students.
'''),
  '6.5': (approach: r'''
Count all arrangements, then remove those where someone keeps their seat. If $j$ fixed people keep their seats, the other $m-j$ people sit on the remaining $n-j$ seats. Add and subtract over $j$ with alternating signs.
''', problem: r'''
3 students sit on 5 different seats. After the break everyone sits down again, nobody on the same seat as before. How many different seating arrangements are possible? Give the calculation using inclusion–exclusion, and then the formula for $m$ students and $n$ seats.
''', solution: r'''
Without a condition there are $5\cdot 4\cdot 3=60$ arrangements.

One fixed student keeps the seat: the other two sit on 4 seats, $4\cdot 3=12$ ways. There are $\binom{3}{1}=3$ choices for this student.

Two fixed students keep their seats: the last one sits on one of 3 seats, 3 ways. There are $\binom{3}{2}=3$ choices.

All three keep their seats: 1 way.

$$ 60-3\cdot 12+3\cdot 3-1=32 $$

In general, for $j$ fixed students the other $m-j$ sit on $n-j$ seats in $\frac{(n-j)!}{(n-m)!}$ ways.

$$ \sum_{j=0}^{m}(-1)^j\binom{m}{j}\frac{(n-j)!}{(n-m)!} $$
'''),
  '6.6': (approach: r'''
Divide by the base again and again and write down the remainders until the result is 0. Read the remainders from bottom to top. Check by multiplying the digits with the powers of the base.
''', problem: r'''
Write 58 in the

(1) binary system (base 2),

(2) ternary system (base 3),

(3) base-5 system (base 5).

Show your calculation.
''', solution: r'''
(1) Divide by 2. The results are $29,14,7,3,1,0$ with the remainders $0,1,0,1,1,1$. Read them backwards.

$$ 58=111010_2=32+16+8+2 $$

(2) Divide by 3. The results are $19,6,2,0$ with the remainders $1,1,0,2$.

$$ 58=2011_3=2\cdot 27+0\cdot 9+1\cdot 3+1 $$

(3) Divide by 5. The results are $11,2,0$ with the remainders $3,1,2$.

$$ 58=213_5=2\cdot 25+1\cdot 5+3 $$
'''),
  '7.1': (approach: r'''
Conjugate: change the sign of the imaginary part. Modulus: $\sqrt{a^{2}+b^{2}}$. Inverse: conjugate divided by the squared modulus. Fourth power: square twice. Use completing the square or the solution formula for the equation.
''', problem: r'''
$z=2+2i$.

(1) Calculate the conjugate of $z$, the modulus, $z^{-1}$ and $z^{4}$; where possible in the form $a+ib$.

(2) Polar coordinates, and the geometric effect of multiplying a nonzero complex number by $z$.

(3) Solve $w^{2}-4w+8=0$ in $\mathbb{C}$ and split the polynomial into linear factors.
''', solution: r'''
(1) $\bar{z}=2-2i$ and $|z|=\sqrt{4+4}=2\sqrt{2}$.

$$ z^{-1}=\frac{2-2i}{8}=\frac14-\frac14 i $$

$$ z^2=4+8i-4=8i,\qquad z^4=(8i)^2=-64 $$

(2) The point $(2,2)$ lies on the diagonal, so the angle is $\pi/4$.

$$ z=2\sqrt2\,\left(\cos\tfrac{\pi}{4}+i\sin\tfrac{\pi}{4}\right) $$

Multiplying by $z$ turns a number by 45 degrees counterclockwise and stretches it by the factor $2\sqrt{2}$.

(3) Complete the square: $(w-2)^{2}+4=0$, so $w-2=\pm 2i$. The solutions are $2+2i$ and $2-2i$.

$$ w^2-4w+8=(w-2-2i)(w-2+2i) $$
'''),
  '7.2': (approach: r'''
First insert the zero vector. If it is missing, the set is no subspace. Homogeneous linear equations ($=0$) always give a subspace. For a basis solve for one variable and write the vector with the free variables as factors.
''', problem: r'''
$U=\{(x,y,z)\in \mathbb{R}^{3} : x+3y-z=0\}$; $V=\{(x,y,z)\in \mathbb{R}^{3} : x-y=0, z=0\}$; $W=\{(x,y,z)\in \mathbb{R}^{3} : x-y+z=2\}$.

(1) Which of them are subspaces? Give reasons.

(2) Find a basis and the dimension of the subspaces.
''', solution: r'''
(1) $U$ is a subspace. The zero vector satisfies the equation. If two vectors satisfy it, so does their sum, because $0+0=0$, and every multiple, because $\lambda\cdot 0=0$.

$V$ is a subspace for the same reason: both equations have 0 on the right side.

$W$ is no subspace. The zero vector gives $0\ne 2$.

(2) $U$: solve $z=x+3y$. The variables $x$ and $y$ are free.

$$ (x,y,x+3y)=x(1,0,1)+y(0,1,3) $$

Basis $(1,0,1),(0,1,3)$, dimension 2.

$V$: $x=y$ and $z=0$, so all vectors are $y(1,1,0)$. Basis $(1,1,0)$, dimension 1.
'''),
  '7.3': (approach: r'''
Quadratic equations: complete the square and take the root of a negative number with $i$. For $z^{3}=w$ write $w$ in polar form, take the third root of the modulus, divide the angle by 3 and add $2\pi/3$ twice. Then insert sine and cosine.
''', problem: r'''
(1) Solve $z^{2}+9=0$ in $\mathbb{C}$.

(2) Solve $z^{2}-4z+13=0$ and split it into linear factors.

(3) Find all solutions of $z^{3}=27i$ in polar coordinates.

(4) Write them in the form $a+ib$.
''', solution: r'''
(1) $z^{2}=-9$, so $z=3i$ or $z=-3i$.

(2) Complete the square: $(z-2)^{2}=-9$, so $z=2\pm 3i$.

$$ z^2-4z+13=(z-2-3i)(z-2+3i) $$

(3) $27i$ has the modulus 27 and the angle $\pi/2$. The third root of 27 is 3, and the angles are $\frac{\pi}{6}$, $\frac{\pi}{6}+\frac{2\pi}{3}=\frac{5\pi}{6}$ and $\frac{\pi}{6}+\frac{4\pi}{3}=\frac{3\pi}{2}$.

$$ z_k=3\left(\cos\varphi_k+i\sin\varphi_k\right),\quad\varphi_k=\frac{\pi}{6}+\frac{2\pi k}{3},\; k=0,1,2 $$

(4) Insert the values of sine and cosine.

$$ z_0=\frac{3\sqrt3}{2}+\frac32 i,\quad z_1=-\frac{3\sqrt3}{2}+\frac32 i,\quad z_2=-3i $$
'''),
  '7.4': (approach: r'''
Look for a simple relation between the vectors, or solve $av_{1}+bv_{2}+cv_{3}=0$. Leave out dependent vectors to get a basis. For "lies in the span" compare the coordinates. To extend the basis, add a standard basis vector outside the span.
''', problem: r'''
$v_{1}=(1,0,1)$, $v_{2}=(0,1,1)$, $v_{3}=(1,1,2)$.

(1) Are they linearly independent?

(2) Basis and dimension of their span.

(3) Does $(2,5,7)$ lie in the span? If so, write it as a linear combination.

(4) Extend your basis to a basis of $\mathbb{R}^{3}$.
''', solution: r'''
(1) No, because $v_{1}+v_{2}=(1,1,2)=v_{3}$. So $v_{1}+v_{2}-v_{3}=0$ with coefficients that are not all 0.

(2) $v_{3}$ can be left out. $v_{1}$ and $v_{2}$ are not multiples of each other, so $(v_{1},v_{2})$ is a basis and the dimension is 2.

(3) Compare the coordinates of $av_{1}+bv_{2}=(a,b,a+b)$. The first two give $a=2$, $b=5$, and the third is right: $2+5=7$.

$$ (2,5,7)=2v_1+5v_2 $$

(4) In the span the third coordinate is always the sum of the first two. For $(0,0,1)$ this is not true, so it lies outside. The basis is $(v_{1},v_{2},(0,0,1))$.
'''),
  '7.5': (approach: r'''
Set a linear combination equal to the zero vector and write one equation for each coordinate. If only 0 solves it, the vectors are independent. If there is another solution, write it down: it shows the dependence.
''', problem: r'''
Use the definition to examine whether these are linearly independent:

(1) $(1,1),(1,3)$

(2) $(2,1,3),(6,3,9)$

(3) $(1,1,0),(0,1,2),(1,2,2)$

(4) $(1,0,0),(1,1,0),(1,1,1)$
''', solution: r'''
(1) $a(1,1)+b(1,3)=0$ gives $a+b=0$ and $a+3b=0$. Subtracting gives $2b=0$, so $b=0$ and $a=0$. Independent.

(2) $a(2,1,3)+b(6,3,9)=0$ gives $a+3b=0$ in every coordinate. A solution is $a=3$, $b=-1$. Dependent: $3(2,1,3)=(6,3,9)$.

(3) The equations are $a+c=0$, $a+b+2c=0$ and $2b+2c=0$. The first and the last give $a=-c$ and $b=-c$, and then the second is also satisfied. $c=-1$ gives $a=b=1$. Dependent: the first two vectors add up to the third.

(4) The equations are $a+b+c=0$, $b+c=0$ and $c=0$. From bottom to top: $c=0$, $b=0$, $a=0$. Independent.
'''),
  '7.6': (approach: r'''
Ask for each statement: which definition is behind it? Prove a true one with an arbitrary linear combination. For a false one, use simple vectors such as $(1,0)$ and $(0,1)$ as a counterexample.
''', problem: r'''
Decide whether it is true or false (proof or counterexample):

(1) $v_{1},v_{2},v_{3},v_{4}$ independent $\Rightarrow v_{1},v_{3}$ independent.

(2) $v_{1},v_{2}$ independent $\Rightarrow v_{1},v_{2},2v_{1}-v_{2}$ independent.

(3) $v_{1},v_{2},v_{3}$ in $V$ are independent $\Rightarrow$ they form a basis of $V$.

(4) In a finite-dimensional space every independent family can be extended to a basis.

(5) All families that span an $n$-dimensional space have exactly $n$ elements.

(6) If $v_{1},v_{2},v_{3}$ are dependent, at least one is a linear combination of the others.
''', solution: r'''
(1) True. Let $av_{1}+cv_{3}=0$. Then also $av_{1}+0v_{2}+cv_{3}+0v_{4}=0$, and the independence of all four gives $a=c=0$.

(2) False for all such vectors. $2v_{1}-v_{2}-(2v_{1}-v_{2})=0$ is a combination with coefficients $2,-1,-1$.

(3) False. $(1,0,0,0),(0,1,0,0),(0,0,1,0)$ are independent in $\mathbb{R}^{4}$, but they do not reach $(0,0,0,1)$.

(4) True. As long as the family does not span the space, add a vector outside its span. It stays independent. This ends at the latest when the number of vectors is the dimension.

(5) False. $(1,0),(0,1),(1,1)$ span $\mathbb{R}^{2}$ with three elements. Right would be: at least $n$ elements.

(6) True. There are $a,b,c$, not all 0, with $av_{1}+bv_{2}+cv_{3}=0$. If for example $a\ne 0$, divide by $a$.

$$ v_1=-\frac{b}{a}v_2-\frac{c}{a}v_3 $$
'''),
  '8.1': (approach: r'''
Compare coefficients: the constant terms, the terms with $x$ and the terms with $x^{2}$ each give one equation. For the basis the right side is 0, for the coordinates it is $p$. Three independent vectors in a three-dimensional space are a basis.
''', problem: r'''
$P_{2}$: polynomials of degree at most two, including the zero polynomial. $p_{1}=1-x$, $p_{2}=x+x^{2}$, $p_{3}=1+2x^{2}$.

(1) Show that they form a basis.

(2) Coordinates of $p=3+x+5x^{2}$ with respect to this basis.

(3) Find another basis without using $p_{1},p_{2},p_{3}$; find the coordinates of all four polynomials in it.
''', solution: r'''
(1) $ap_{1}+bp_{2}+cp_{3}=0$ gives $a+c=0$, $-a+b=0$ and $b+2c=0$. So $c=-a$ and $b=a$, and the last equation becomes $a-2a=-a=0$. All three are 0, so the polynomials are independent. The dimension of $P_{2}$ is 3, so they form a basis.

(2) Now the right sides are $3,1,5$: $a+c=3$, $-a+b=1$, $b+2c=5$. Insert $c=3-a$ and $b=1+a$ into the last one: $1+a+6-2a=5$, so $a=2$, $b=3$, $c=1$.

$$ 2(1-x)+3(x+x^2)+(1+2x^2)=3+x+5x^2 $$

The coordinates are $(2,3,1)$.

(3) The simplest basis is $(1,x,x^{2})$. The coordinates are the coefficients: $p_{1}=(1,-1,0)$, $p_{2}=(0,1,1)$, $p_{3}=(1,0,2)$ and $p=(3,1,5)$.
'''),
  '8.2': (approach: r'''
Linear: calculate $f(\lambda u+\mu v)$ and compare. Kernel: solve $f(x,y,z)=0$. Injective means that the kernel contains only 0. Image: the images of the standard basis span it. Surjective means that the image is the whole codomain.
''', problem: r'''
$f\colon \mathbb{R}^{3}\to \mathbb{R}^{2}$, $f(x,y,z)=(x-y,y+2z)$.

(1) Show that it is linear.

(2) Is it injective or surjective? Give reasons.

(3) Find a basis and the dimension of the kernel and the image, and check $\dim (\ker f)+\dim (\operatorname{im} f)=\dim \mathbb{R}^{3}$.
''', solution: r'''
(1) Take $u=(x,y,z)$, $v=(x',y',z')$ and numbers $\lambda,\mu$.

$$ f(\lambda u+\mu v)=(\lambda(x-y)+\mu(x'-y'),\;\lambda(y+2z)+\mu(y'+2z'))=\lambda f(u)+\mu f(v) $$

(2) Not injective: $f(-2,-2,1)=(0,0)=f(0,0,0)$. Surjective: for a target $(r,s)$ take $(r+s,s,0)$, because $f(r+s,s,0)=(r,s)$.

(3) Kernel: $x=y$ and $y=-2z$, so all vectors are $z(-2,-2,1)$. Basis $(-2,-2,1)$, dimension 1.

Image: $f(1,0,0)=(1,0)$ and $f(0,0,1)=(0,2)$ are independent, so they are a basis of $\mathbb{R}^{2}$, dimension 2.

$$ 1+2=3=\dim\mathbb R^3 $$
'''),
  '8.3': (approach: r'''
Extend with standard basis vectors and check independence. Intersection: the conditions of both spaces must hold. Sum: put both bases together and leave out what is superfluous. The sum is direct exactly when the intersection contains only 0.
''', problem: r'''
$u_{1}=(1,1,0,0)$, $u_{2}=(0,1,1,0)$; $W_{1}=\{(x,0,z,0): x,z\in \mathbb{R}\}$, $W_{2}=\{(0,0,z,w): z,w\in \mathbb{R}\}$.

(1) Extend $\{u_{1},u_{2}\}$ to a basis of $\mathbb{R}^{4}$.

(2) Basis and dimension of $W_{1}\cap W_{2}$ and $W_{1}+W_{2}$.

(3) Check the dimension formula.

(4) Is the sum direct? Give reasons.
''', solution: r'''
(1) Add $e_{3}$ and $e_{4}$. In $au_{1}+bu_{2}+ce_{3}+de_{4}=(a,a+b,b+c,d)=0$ the coordinates give $a=0$, then $b=0$, $c=0$ and $d=0$. Four independent vectors are a basis of $\mathbb{R}^{4}$.

(2) Intersection: from $W_{1}$ the second and fourth coordinates are 0, from $W_{2}$ the first and second. Only the third is free. Basis $e_{3}$, dimension 1.

Sum: $W_{1}$ has the basis $e_{1},e_{3}$ and $W_{2}$ the basis $e_{3},e_{4}$. Together $e_{1},e_{3},e_{4}$, dimension 3.

(3) Insert the dimensions.

$$ \dim(W_1+W_2)=2+2-1=3 $$

(4) No. The intersection contains $e_{3}\ne 0$. So a vector has several splittings, for example $e_{3}=e_{3}+0=0+e_{3}$.
'''),
  '8.4': (approach: r'''
Insert the vector for the values. Show linearity with an arbitrary combination of two vectors. A linear map always sends the zero vector to the zero vector. If it does not, it is not linear.
''', problem: r'''
$f,g\colon \mathbb{R}^{2}\to \mathbb{R}^{2}$ with $f(x,y)=(5x,5y)$, $g(x,y)=(x,y-3)$.

(1) Calculate $f(2,1)$, $g(2,1)$.

(2) Show that $f$ is linear.

(3) Is $g$ linear? Give reasons using the zero vector.
''', solution: r'''
(1) $f(2,1)=(10,5)$ and $g(2,1)=(2,-2)$.

(2) $f$ multiplies every vector by 5: $f(v)=5v$. For vectors $u,v$ and numbers $\lambda,\mu$:

$$ f(\lambda u+\mu v)=5(\lambda u+\mu v)=\lambda\cdot 5u+\mu\cdot 5v=\lambda f(u)+\mu f(v) $$

(3) No. $g(0,0)=(0,-3)$, but a linear map must send $(0,0)$ to $(0,0)$.
'''),
  '8.5': (approach: r'''
Solve $(x,y)=au_{1}+bu_{2}$ for $a$ and $b$. Because $h$ is linear, $h(x,y)=ah(u_{1})+bh(u_{2})$. The inverse sends the images back to $u_{1}$ and $u_{2}$. An isomorphism turns a basis into a basis.
''', problem: r'''
$u_{1}=(1,2)$, $u_{2}=(1,-1)$ form a basis. $h$ is linear with $h(u_{1})=(1,0)$, $h(u_{2})=(0,1)$.

(1) Write $(x,y)$ as a linear combination.

(2) Formula for $h(x,y)$.

(3) Show that it is an isomorphism and find $h^{-1}$.

(4) Find the image of the standard basis under $h$; why is it a basis too?
''', solution: r'''
(1) $a+b=x$ and $2a-b=y$. Adding gives $3a=x+y$.

$$ (x,y)=\frac{x+y}{3}\,u_1+\frac{2x-y}{3}\,u_2 $$

(2) $h(x,y)=a(1,0)+b(0,1)=(a,b)$.

$$ h(x,y)=\left(\frac{x+y}{3},\;\frac{2x-y}{3}\right) $$

(3) The map back is $(a,b)\mapsto au_{1}+bu_{2}$. It undoes $h$ in both directions, so $h$ is bijective and linear.

$$ h^{-1}(a,b)=(a+b,\;2a-b) $$

(4) $h(1,0)=(\frac{1}{3},\frac{2}{3})$ and $h(0,1)=(\frac{1}{3},-\frac{1}{3})$. An isomorphism keeps independence and span, so the image of a basis is a basis.
'''),
  '8.6': (approach: r'''
The columns of the standard matrix are the images of the standard basis vectors. $g\circ f$ means: first $f$, then $g$, so the matrix is $GF$. Each entry of the product is a row of the left matrix times a column of the right one.
''', problem: r'''
$f\colon \mathbb{R}^{2}\to \mathbb{R}^{3}$, $f(x,y)=(x-y,y,2x)$; $g\colon \mathbb{R}^{3}\to \mathbb{R}^{2}$, $g(a,b,c)=(a+c,b-c)$.

(1) Find the standard matrices $F,G$.

(2) Calculate $GF$ and state the sizes of the matrices.

(3) Find $g\circ f$ directly and compare it with $GF$.

(4) Calculate $FG$; which composition does it represent?
''', solution: r'''
(1) $f(1,0)=(1,0,2)$ and $f(0,1)=(-1,1,0)$ are the columns of $F$.

$$ F=\begin{pmatrix}1&-1\\0&1\\2&0\end{pmatrix},\qquad G=\begin{pmatrix}1&0&1\\0&1&-1\end{pmatrix} $$

(2) $G$ is a $2\times 3$ matrix, $F$ a $3\times 2$ matrix, so $GF$ is a $2\times 2$ matrix.

$$ GF=\begin{pmatrix}3&-1\\-2&1\end{pmatrix} $$

(3) Insert $f$ into $g$.

$$ g(x-y,\,y,\,2x)=(3x-y,\,-2x+y) $$

The coefficients are exactly the rows of $GF$.

(4) $FG$ is a $3\times 3$ matrix and represents $f\circ g\colon\mathbb{R}^{3}\to\mathbb{R}^{3}$.

$$ FG=\begin{pmatrix}1&-1&2\\0&1&-1\\2&0&2\end{pmatrix} $$
'''),
  '8.7': (approach: r'''
Multiply each row of $A$ with the vector: entry times entry, then add. $Ae_{j}$ picks out one column of the matrix.
''', problem: r'''
$A$ has the rows $(2,0,1)$ and $(1,-1,3)$; $v=(1,4,2)$ as a column vector.

(1) Calculate $Av$.

(2) Find $Ae_{1}$ and $Ae_{2}$; what do you notice?
''', solution: r'''
(1) First row: $2\cdot 1+0\cdot 4+1\cdot 2=4$. Second row: $1\cdot 1-1\cdot 4+3\cdot 2=3$.

$$ Av=\begin{pmatrix}4\\3\end{pmatrix} $$

(2) $Ae_{1}$ is the first column of $A$, and $Ae_{2}$ is the second column.

$$ Ae_1=\begin{pmatrix}2\\1\end{pmatrix},\qquad Ae_2=\begin{pmatrix}0\\-1\end{pmatrix} $$
'''),
  '8.8': (approach: r'''
Sum and multiple are calculated entry by entry. The product is row times column. Calculate $AB$ and $BA$ completely: one different entry already shows that the products are different.
''', problem: r'''
$A$ has the rows $(1,0),(3,1)$; $B$ has the rows $(1,2),(0,1)$.

(1) Calculate $A+B$ and $2A$.

(2) Calculate $AB$ and $BA$.

(3) Compare them; what does this show about whether matrix multiplication is commutative?
''', solution: r'''
(1) Entry by entry:

$$ A+B=\begin{pmatrix}2&2\\3&2\end{pmatrix},\qquad 2A=\begin{pmatrix}2&0\\6&2\end{pmatrix} $$

(2) Row times column, for example $3\cdot 2+1\cdot 1=7$ at the bottom right of $AB$.

$$ AB=\begin{pmatrix}1&2\\3&7\end{pmatrix},\qquad BA=\begin{pmatrix}7&2\\3&1\end{pmatrix} $$

(3) $AB\ne BA$. So matrix multiplication is not commutative. One counterexample is enough.
'''),
  '9.1': (approach: r'''
Calculate the images of the vectors in $B$. Write each image in coordinates of $C$: these are the columns of the matrix. For a vector $u$ first find its $B$-coordinates, then multiply. The result is in $C$-coordinates.
''', problem: r'''
$f\colon \mathbb{R}^{2}\to \mathbb{R}^{3}$, $f(x,y)=(x-y,2x+y,3y)$; $B=((1,0),(1,1))$; $C=((1,0,0),(1,1,0),(1,1,1))$.

(1) Calculate the images of the basis vectors in $B$.

(2) Find the representation matrix with respect to $B$ and $C$.

(3) Use this matrix to calculate the coordinates of $f(u)$ in $C$, $u=(5,2)$.
''', solution: r'''
(1) $f(1,0)=(1,2,0)$ and $f(1,1)=(0,3,3)$.

(2) $ac_{1}+bc_{2}+cc_{3}=(a+b+c,b+c,c)$. Solve from the last coordinate upwards. For $(1,2,0)$: $c=0$, $b=2$, $a=-1$. For $(0,3,3)$: $c=3$, $b=0$, $a=-3$.

$$ M=\begin{pmatrix}-1&-3\\2&0\\0&3\end{pmatrix} $$

(3) $u=(5,2)=3(1,0)+2(1,1)$, so the $B$-coordinates are $(3,2)$.

$$ M\begin{pmatrix}3\\2\end{pmatrix}=\begin{pmatrix}-9\\6\\6\end{pmatrix} $$

Check: $-9c_{1}+6c_{2}+6c_{3}=(3,12,6)=f(5,2)$.
'''),
  '9.2': (approach: r'''
Calculate both products row times column. In $f_{A}\circ f_{B}$ the map $f_{B}$ is applied first, so it stands next to the vector: $A(Bx)=(AB)x$.
''', problem: r'''
$A$ has the rows $(1,1),(0,2)$; $B$ has the rows $(1,0),(3,1)$.

(1) Calculate $AB$ and $BA$.

(2) $f_{A}(x)=Ax$, $f_{B}(x)=Bx$. What is the standard representation matrix of $f_{A}\circ f_{B}$?
''', solution: r'''
(1) For example the entry at the top left of $AB$ is $1\cdot 1+1\cdot 3=4$.

$$ AB=\begin{pmatrix}4&1\\6&2\end{pmatrix},\qquad BA=\begin{pmatrix}1&1\\3&5\end{pmatrix} $$

(2) It is $AB$, because first $B$ is applied and then $A$.

$$ (f_A\circ f_B)(x)=A(Bx)=(AB)x $$
'''),
  '9.3': (approach: r'''
Calculate the image of each basis vector. Write it again as a combination of the same basis vectors. The coefficients of the first image are the first column of $M$, those of the second image the second column.
''', problem: r'''
$f\colon \mathbb{R}^{2}\to \mathbb{R}^{2}$, $f(x,y)=(3x+y,4x+3y)$, $B=((1,2),(1,-2))$.

(1) Find the images of both basis vectors.

(2) Use them to find the representation matrix $M$ with $B$ as the basis of both the domain and the codomain.
''', solution: r'''
(1) $f(1,2)=(5,10)$ and $f(1,-2)=(1,-2)$.

(2) Write the images with the basis vectors: $(5,10)=5\,(1,2)+0\,(1,-2)$ and $(1,-2)=0\,(1,2)+1\,(1,-2)$. The coefficients are the columns.

$$ M=\begin{pmatrix}5&0\\0&1\end{pmatrix} $$

In this basis $f$ only stretches: by 5 in the direction $(1,2)$ and by 1 in the direction $(1,-2)$.
'''),
  '9.4': (approach: r'''
The matrix from $B$-coordinates to $E$ has the basis vectors of $B$ as its columns. The other direction is its inverse. Multiply the inverse by the ordinary vector to get the $B$-coordinates.
''', problem: r'''
$E$ is the standard basis and $B=((2,1),(1,1))$.

(1) Find the change-of-basis matrix from $B$-coordinates to $E$.

(2) Find the inverse change-of-basis matrix.

(3) Find the coordinates of the vector $(7,3)$ with respect to $B$.
''', solution: r'''
(1) The basis vectors are the columns.

$$ P=\begin{pmatrix}2&1\\1&1\end{pmatrix} $$

(2) The determinant is $2\cdot 1-1\cdot 1=1$. Exchange the diagonal and change the signs of the other two entries.

$$ P^{-1}=\begin{pmatrix}1&-1\\-1&2\end{pmatrix} $$

(3) Multiply.

$$ P^{-1}\begin{pmatrix}7\\3\end{pmatrix}=\begin{pmatrix}4\\-1\end{pmatrix} $$

Check: $4(2,1)-(1,1)=(7,3)$.
'''),
  '9.5': (approach: r'''
The map that is applied first is injective: start with two equal images and apply the other map. The map that is applied last is surjective: for a given target, name an input directly.
''', problem: r'''
$U,V$ are vector spaces, $f\colon U\to V$ and $g\colon V\to U$ are linear, $f\circ g=\operatorname{id}_{V}$. Show that $g$ is injective and $f$ is surjective.
''', solution: r'''
$g$ is injective. Let $g(v)=g(w)$ for $v,w\in V$. Apply $f$ to both sides and use $f\circ g=\operatorname{id}_{V}$.

$$ v=f(g(v))=f(g(w))=w $$

$f$ is surjective. Let $v\in V$ be any target. Then $g(v)\in U$ is an input that reaches it.

$$ f(g(v))=v $$

Which map is injective depends on the order: here $g$ is applied first. In the sheet task $f$ is applied first.
'''),
  '9.6': (approach: r'''
Connect both matrices with invertible change-of-basis matrices. Assume the property for one matrix and calculate it for the other. For the other direction solve the equation for the first matrix and argue in the same way.
''', problem: r'''
$f\colon V\to V$ is linear, $V$ is finite-dimensional. $B,B'$ are bases of $V$. Let $A$ and $A'$ be the corresponding representation matrices. Show that $A^{2}=A$ holds exactly when $A'^{2}=A'$ holds.
''', solution: r'''
Let $P$ be the change-of-basis matrix from $B'$-coordinates to $B$-coordinates. It is invertible, and

$$ A'=P^{-1}AP $$

First direction: let $A^{2}=A$. In the product, $PP^{-1}=I$ disappears.

$$ A'^2=P^{-1}AP\,P^{-1}AP=P^{-1}A^2P=P^{-1}AP=A' $$

Other direction: let $A'^{2}=A'$. Solving gives $A=PA'P^{-1}$, and in the same way

$$ A^2=PA'^2P^{-1}=PA'P^{-1}=A $$

In the sheet task $A'=QAP$ with invertible $Q$ and $P$. If $A$ is invertible, $A'$ has the inverse $P^{-1}A^{-1}Q^{-1}$; for the other direction solve for $A$.
'''),
  '10.1': (approach: r'''
The coefficients of the coordinates are the rows of the matrix. Kernel: set both rows equal to 0 and solve. Image: choose independent columns. At the end the two dimensions must add up to the dimension of the domain.
''', problem: r'''
$f\colon \mathbb{R}^{3}\to \mathbb{R}^{2}$, $f(x,y,z)=(x+2y-z,2x-y+z)$.

(1) Representation matrix with respect to the standard bases.

(2) Find a basis of $\ker (f)$.

(3) Find a basis of $\operatorname{im}(f)$ and check the dimension formula $\dim (\ker f)+\dim (\operatorname{im} f)=\dim \mathbb{R}^{3}$.
''', solution: r'''
(1) Read the coefficients row by row.

$$ \begin{pmatrix}1&2&-1\\2&-1&1\end{pmatrix} $$

(2) Adding both equations gives $3x+y=0$, so $y=-3x$. The first one gives $z=x+2y=-5x$. All solutions are $x(1,-3,-5)$, so $(1,-3,-5)$ is a basis. Check in the second equation: $2+3-5=0$.

(3) The first two columns $(1,2)$ and $(2,-1)$ are not multiples of each other, so they are a basis of the image $\mathbb{R}^{2}$.

$$ 1+2=3=\dim\mathbb R^3 $$
'''),
  '10.2': (approach: r'''
Multiply $A$ by each basis vector and write the result in the basis $B$: these are the columns. For the check calculate $P^{-1}AP$, where the columns of $P$ are the basis vectors.
''', problem: r'''
$f\colon \mathbb{R}^{2}\to \mathbb{R}^{2}$ with standard matrix $A$, rows $(3,1),(1,3)$; $B=((1,1),(1,-1))$.

(1) Find the representation matrix with $B$ as the basis of both the domain and the codomain.

(2) Check the result with the change-of-basis formula.
''', solution: r'''
(1) $f(1,1)=(4,4)=4\,(1,1)$ and $f(1,-1)=(2,-2)=2\,(1,-1)$.

$$ M=\begin{pmatrix}4&0\\0&2\end{pmatrix} $$

(2) $P$ has the basis vectors as columns.

$$ P=\begin{pmatrix}1&1\\1&-1\end{pmatrix},\qquad P^{-1}=\frac12\begin{pmatrix}1&1\\1&-1\end{pmatrix} $$

$$ P^{-1}AP=\frac12\begin{pmatrix}1&1\\1&-1\end{pmatrix}\begin{pmatrix}4&2\\4&-2\end{pmatrix}=\begin{pmatrix}4&0\\0&2\end{pmatrix}=M $$
'''),
  '10.3': (approach: r'''
Look whether the second coordinate is a multiple of the first. Then one equation is enough for the kernel, and the image is a line. Give one basis vector for each and add the dimensions.
''', problem: r'''
$f\colon \mathbb{R}^{2}\to \mathbb{R}^{2}$, $f(x,y)=(3x-y,6x-2y)$.

(1) Find the kernel and the image.

(2) Check the dimension formula.
''', solution: r'''
(1) Kernel: the second equation is twice the first, so only $3x-y=0$ is left. With $y=3x$ all solutions are $x(1,3)$.

$$ \ker f=\operatorname{span}((1,3)) $$

Image: $f(x,y)=(3x-y)\,(1,2)$. The factor $3x-y$ takes every real value.

$$ \operatorname{im} f=\operatorname{span}((1,2)) $$

(2) $1+1=2=\dim\mathbb{R}^{2}$.
'''),
  '10.4': (approach: r'''
Calculate every product completely; do not use the binomial formula from ordinary numbers. Multiply out $(A+B)(A+B)$ without changing the order and compare: $AB$ and $BA$ are both in it.
''', problem: r'''
$A$ has the rows $(1,2),(0,1)$; $B$ has the rows $(1,0),(1,1)$.

(1) Calculate $(A+B)^{2}$ and $A^{2}+2AB+B^{2}$.

(2) Are the two results equal? Why (not)? Give reasons.
''', solution: r'''
(1) First the sum and its square.

$$ A+B=\begin{pmatrix}2&2\\1&2\end{pmatrix},\qquad (A+B)^2=\begin{pmatrix}6&8\\4&6\end{pmatrix} $$

Then the single products.

$$ A^2=\begin{pmatrix}1&4\\0&1\end{pmatrix},\quad AB=\begin{pmatrix}3&2\\1&1\end{pmatrix},\quad B^2=\begin{pmatrix}1&0\\2&1\end{pmatrix} $$

$$ A^2+2AB+B^2=\begin{pmatrix}8&8\\4&4\end{pmatrix} $$

(2) They are not equal. Multiplying out gives $(A+B)^{2}=A^{2}+AB+BA+B^{2}$. This would be $A^{2}+2AB+B^{2}$ only if $AB=BA$. Here $BA$ is different.

$$ BA=\begin{pmatrix}1&2\\1&3\end{pmatrix}\ne AB $$
'''),
  '10.5': (approach: r'''
Write the coefficients of each coordinate as a row. $g\circ f$ means first $f$, then $g$, so multiply $G$ by $F$ in this order. Check by inserting $f(x,y)$ into $g$.
''', problem: r'''
$f\colon \mathbb{R}^{2}\to \mathbb{R}^{3}$, $f(x,y)=(x-y,x+2y,y)$; $g\colon \mathbb{R}^{3}\to \mathbb{R}^{2}$, $g(x,y,z)=(x+y,y-z)$.

(1) Find the standard representation matrices of $f,g$.

(2) Find the representation matrix of $g\circ f$ by matrix multiplication.
''', solution: r'''
(1) Row by row:

$$ F=\begin{pmatrix}1&-1\\1&2\\0&1\end{pmatrix},\qquad G=\begin{pmatrix}1&1&0\\0&1&-1\end{pmatrix} $$

(2) $G$ is a $2\times 3$ and $F$ a $3\times 2$ matrix, so the product is a $2\times 2$ matrix.

$$ GF=\begin{pmatrix}2&1\\1&1\end{pmatrix} $$

Check: $g(x-y,\,x+2y,\,y)=(2x+y,\,x+y)$.
'''),
  '10.6': (approach: r'''
Look first whether one equation is the sum or a multiple of the others; it can be left out. Solve the rest with one free variable. The number of free variables is the dimension of the solution space.
''', problem: r'''
Homogeneous system of equations: $x+3y-z=0$; $2x-y+z=0$; $3x+2y=0$.

(1) Find the solution set.

(2) Find a basis and the dimension of the solution space.
''', solution: r'''
(1) The third equation is the sum of the first two, so it gives nothing new. From $3x+2y=0$ follows $y=-\frac{3}{2} x$. The first equation gives $z=x+3y=-\frac{7}{2} x$. With $x=2t$ there are no fractions.

$$ L=\{t\,(2,-3,-7) : t\in\mathbb R\} $$

Check in the second equation: $4+3-7=0$.

(2) A basis is $(2,-3,-7)$. There is one free variable, so the dimension is 1.
'''),
};
