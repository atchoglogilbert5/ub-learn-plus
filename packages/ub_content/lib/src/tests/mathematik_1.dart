// Test questions for Mathematics I. The format is described at parseQuestions.
const mathematik1Questions = r'''
# 1.1.1
? When is $A \lor B$ false?
+ Only when $A$ and $B$ are both false
- As soon as one of them is false
- Only when $A$ and $B$ are both true
- When exactly one of them is true
! The inclusive OR is true as soon as at least one part is true.

# 1.1.p
? A compound statement uses 3 different variables. How many rows does its truth table need?
= 8
! Each variable is true or false, so there are $2^{3} = 8$ assignments.

# 1.1.2
? Which statement is equivalent to $\neg (A \land B)$?
+ $\neg A \lor \neg B$
- $\neg A \land \neg B$
- $\neg A \land B$
- $A \lor B$
! This is De Morgan's law: the negation goes to both parts and AND turns into OR.

# 1.2.2
? When is $A \Rightarrow B$ false?
+ $A$ is true and $B$ is false
- $A$ is false and $B$ is true
- $A$ and $B$ are both false
- $A$ and $B$ are both true
! An implication is only violated when its premise holds and its conclusion does not.

# 1.2.1
? Which statement is equivalent to $A \Rightarrow B$?
+ $\neg B \Rightarrow \neg A$
- $B \Rightarrow A$
- $\neg A \Rightarrow \neg B$
- $A \land \neg B$
! The contrapositive is equivalent. The converse $B \Rightarrow A$ is a different statement.

# 1.3
? What is enough to disprove a claim about all integers?
+ One counterexample
- Many examples that fit the claim
- A proof for one integer
- A proof that the converse is false
! A universal statement fails as soon as one element violates it.

# 1.3
? Why is $n(n+1)$ even for every integer $n$?
+ One of two consecutive integers is even
- The sum of two consecutive integers is even
- Both factors are even
- The product of two odd numbers is even
! Exactly one of $n$ and $n+1$ is even, and one even factor makes the product even.

# 1.4.p
? Rule: if a card shows a vowel on one side, it has an even number on the other. You see E, K, 4 and 7. Which cards must you turn over?
+ E and 7
- E and 4
- Only E
- K and 7
! Only a vowel or an odd number can reveal a violation, because the rule breaks when the premise is true and the conclusion false.

# 1.5.2
? What is the negation of $\forall x \exists y \, P(x,y)$?
+ $\exists x \forall y \, \neg P(x,y)$
- $\forall x \exists y \, \neg P(x,y)$
- $\exists y \forall x \, \neg P(x,y)$
- $\exists x \exists y \, \neg P(x,y)$
! Swap each quantifier, keep their order, and negate the innermost statement.

# 1.6
? Which formula is a tautology?
+ $A \lor \neg A$
- $A \land \neg A$
- $A \Rightarrow \neg A$
- $A \lor B$
! $A \lor \neg A$ is true for every truth value of $A$. $A \land \neg A$ is always false.

# 2.1.2
? In a set $M$, what is $(A \cup B)^{c}$?
+ $A^{c} \cap B^{c}$
- $A^{c} \cup B^{c}$
- $A \cap B$
- $M \setminus (A \cap B)$
! An element outside the union lies outside $A$ and outside $B$.

# 2.1.1
? How many elements does $\{1,2,3\} \cap \{2,3,4\}$ have?
= 2
! The common elements are 2 and 3.

# 2.2.p
? What is the negation of $P \Rightarrow Q$?
+ $P \land \neg Q$
- $\neg P \Rightarrow \neg Q$
- $P \Rightarrow \neg Q$
- $\neg P \land Q$
! Keep $P$, negate $Q$ and join them with AND.

# 2.3.1
? What does $\forall x (x \in A \Rightarrow x \notin B)$ say?
+ $A$ and $B$ are disjoint
- $A$ is a subset of $B$
- $A$ and $B$ have a common element
- $A$ is empty
! No element of $A$ lies in $B$, so the two sets share nothing.

# 2.4.1
? How many elements does the power set of a 4-element set have?
= 16
! Each element is either included or left out, which gives $2^{4} = 16$ subsets.

# 2.4.1
? Which statement holds for every set $A$?
+ $\emptyset \in P(A)$
- $\emptyset \in A$
- $A \subseteq P(A)$
- $P(A)$ is empty when $A$ is empty
! The empty set is a subset of every set, so it is a member of every power set. Even $P(\emptyset)$ has one element.

# 2.5.1
? What is true of $f\colon \mathbb{R} \to \mathbb{R}$ with $f(x) = x^{2}$?
+ It is neither injective nor surjective
- It is injective but not surjective
- It is surjective but not injective
- It is bijective
! $f(1) = f(-1)$, so it is not injective, and $-1$ has no preimage, so it is not surjective.

# 2.5.2
? How do you start a proof that $f$ is injective?
+ Assume $f(x) = f(y)$ and derive $x = y$
- Assume $x = y$ and derive $f(x) = f(y)$
- Choose any $y$ in the codomain and find a preimage
- Check that $f(x) = f(y)$ for all $x,y$
! Injective means that equal outputs force equal inputs. That equal inputs give equal outputs is true for every function.

# 2.6.1
? Let $f(x) = x + 1$ and $g(x) = 2x$. What is $(g \circ f)(3)$?
= 8
! The right map acts first: $f(3) = 4$, then $g(4) = 8$.

# 2.6.2
? For bijective $f$ and $g$, what is $(g \circ f)^{-1}$?
+ $f^{-1} \circ g^{-1}$
- $g^{-1} \circ f^{-1}$
- $f \circ g$
- $g \circ f^{-1}$
! The last map applied is undone first, so the order reverses.

# 3.1.1
? Which property does the relation $<$ on $\mathbb{Z}$ have?
+ It is transitive
- It is reflexive
- It is symmetric
- It is an equivalence relation
! From $x < y$ and $y < z$ follows $x < z$. But $x < x$ never holds.

# 3.1.1
? What does antisymmetric mean?
+ $xRy$ and $yRx$ imply $x = y$
- $xRy$ implies $yRx$
- $xRy$ implies that $yRx$ is false
- $xRx$ never holds
! Equal elements may be related both ways, but two different elements may not.

# 3.2.1
? Which three properties make an equivalence relation?
+ Reflexive, symmetric, transitive
- Reflexive, antisymmetric, transitive
- Symmetric, transitive, total
- Reflexive, symmetric, antisymmetric
! With antisymmetric in place of symmetric you get a partial order instead.

# 3.2.1
? How many equivalence classes does congruence modulo 5 have on $\mathbb{Z}$?
= 5
! There is one class for each remainder 0, 1, 2, 3 and 4.

# 3.3
? What do you show in the induction step?
+ $P(k) \Rightarrow P(k+1)$ for every $k \ge n_{0}$
- $P(k+1) \Rightarrow P(k)$ for every $k \ge n_{0}$
- $P(n_{0})$
- $P(k)$ for one chosen $k$
! The hypothesis $P(k)$ is assumed for an arbitrary $k$ and used to derive the next case.

# 3.3.p
? What is $2 + 4 + 6 + \ldots + 20$?
= 110
! The formula $n(n+1)$ gives $10 \cdot 11 = 110$ for $n = 10$.

# 3.4.2
? Why is divisibility on the positive integers not a total order?
+ 2 and 3 do not divide each other
- It is not reflexive
- It is not transitive
- 2 divides 4 but 4 does not divide 2
! In a total order every pair is comparable. Two distinct primes are not.

# 3.5.2
? Pairs are ordered coordinate by coordinate. Which pair is not comparable with $(2,3)$?
+ $(1,5)$
- $(2,4)$
- $(1,3)$
- $(3,3)$
! $(1,5)$ is smaller in the first coordinate and larger in the second.

# 3.5.2
? Which comes first in lexicographic order?
+ $(1,9)$ comes before $(2,0)$
- $(2,0)$ comes before $(1,9)$
- $(1,9)$ comes before $(1,5)$
- The pairs $(1,9)$ and $(2,0)$ are not comparable
! The first unequal coordinate decides, and $1 < 2$.

# 3.6.p
? For which smallest natural number $n_{0} \ge 1$ does $2^{n} > n^{2}$ hold for all $n \ge n_{0}$?
= 5
! It fails at $n = 2, 3, 4$ and holds from $32 > 25$ onward. A base case that is too small would be wrong here.

# 4.1
? Let $a_{1} = 2$ and $a_{n+1} = 3a_{n} - 1$. What is $a_{3}$?
= 14
! $a_{2} = 5$ and $a_{3} = 3 \cdot 5 - 1 = 14$.

# 4.1
? Let $a_{0} = 1$ and $a_{n+1} = 2a_{n}$. What is the explicit formula?
+ $a_{n} = 2^{n}$
- $a_{n} = 2n$
- $a_{n} = n^{2}$
- $a_{n} = 2^{n} + 1$
! The value starts at 1 and doubles in each step.

# 4.2.1
? Which set is not countable?
+ The set of all subsets of $\mathbb{N}$
- $\mathbb{Z}$
- $\mathbb{N} \times \mathbb{N}$
- $\mathbb{Q}$
! By Cantor's theorem $P(\mathbb{N})$ is strictly larger than $\mathbb{N}$.

# 4.2.p
? $X = \{x_{1}, x_{2}, \ldots\}$ is infinite. Which list reaches every element of $X \times \{1,2\}$?
+ $(x_{1},1), (x_{1},2), (x_{2},1), (x_{2},2), \ldots$
- First all $(x_{n},1)$, then all $(x_{n},2)$
- $(x_{1},1), (x_{2},2), (x_{3},1), (x_{4},2), \ldots$
- There is no such list
! Every pair has a finite position here. If all pairs with 1 come first, you never reach a pair with 2.

# 4.3.1
? With $F_{0} = 0$ and $F_{1} = 1$, what is $F_{7}$?
= 13
! The sequence is 0, 1, 1, 2, 3, 5, 8, 13.

# 4.3.2
? Which equation do $\varphi$ and $\psi$ satisfy?
+ $t^{2} = t + 1$
- $t^{2} = t - 1$
- $t^{2} = 2t$
- $t^{2} = t + 2$
! It is the characteristic equation of $F_{n+2} = F_{n+1} + F_{n}$.

# 4.4.1
? What does Cantor's theorem say?
+ $P(A)$ is strictly larger than $A$ for every set $A$
- $P(A)$ is strictly larger than $A$ only for finite sets
- Every infinite set is as large as its power set
- Every set is countable
! The diagonal argument works for finite and infinite sets.

# 4.4.1
? Which set shows that no $f\colon A \to P(A)$ is surjective?
+ $\{a \in A \mid a \notin f(a)\}$
- $\{a \in A \mid a \in f(a)\}$
- $\{f(a) \mid a \in A\}$
- $\{a \in A \mid f(a) = \emptyset\}$
! If this set were $f(d)$, then $d$ would be in it exactly when it is not in it.

# 4.5
? What is a function with finite support?
+ It is nonzero at only finitely many inputs
- It has only finitely many inputs
- It takes only finitely many values
- It is zero at only finitely many inputs
! Its data fit into a finite list of input and value pairs. That makes the counting argument work.

# 4.6.p
? "All horses have the same color" is proved by overlapping two groups of $k$ horses. Which step fails?
+ The step from 1 to 2 horses
- The base case with 1 horse
- The step from 2 to 3 horses
- No step fails
! With 2 horses, the two groups of 1 horse have no common horse, so nothing links their colors.

# 5.1.1
? Which is a group?
+ $(\mathbb{Z}, +)$
- $(\mathbb{N}, +)$
- $(\mathbb{Z}, \cdot)$
- $(\mathbb{Z}, -)$
! In $(\mathbb{N}, +)$ and $(\mathbb{Z}, \cdot)$ most elements have no inverse, and subtraction is not associative.

# 5.1.1
? What makes a group abelian?
+ $a * b = b * a$ for all $a,b$
- Every element is its own inverse
- It has finitely many elements
- $(a*b)*c = a*(b*c)$ for all $a,b,c$
! Commutativity is extra. Associativity holds in every group.

# 5.2.2
? How many ways are there to choose 2 out of 5 people, without order?
= 10
! $C(5,2) = 5 \cdot 4 / 2 = 10$.

# 5.2.2
? How many ways are there to arrange 4 different books in a row?
= 24
! $4! = 4 \cdot 3 \cdot 2 \cdot 1 = 24$.

# 5.3
? Why is $\mathbb{N}$ not a subgroup of $(\mathbb{Z}, +)$?
+ Most elements have no inverse in $\mathbb{N}$
- It is not closed under addition
- Addition in $\mathbb{N}$ is not associative
- It is infinite
! $\mathbb{N}$ is closed under addition, but $-1$ is missing. Closure alone is not enough.

# 5.4.2
? Which element is a unit modulo 10?
+ 3
- 2
- 5
- 6
! Units modulo $n$ are the elements with $\gcd(a,n) = 1$. Here $3 \cdot 7 = 21$ leaves remainder 1.

# 5.4.2
? Which element is a zero divisor modulo 6?
+ 3
- 1
- 5
- None, because 0 is never a product
! $3 \cdot 2 = 6$ is 0 modulo 6, although 3 and 2 are not 0.

# 5.5.2
? Why can $\mathbb{C}$ not be an ordered field?
+ Squares are never negative in an ordered field, but $i^{2} = -1$
- Not every element of $\mathbb{C}$ has an inverse
- Multiplication in $\mathbb{C}$ is not commutative
- $\mathbb{C}$ is not countable
! $\mathbb{C}$ is a field, but no order fits its multiplication.

# 5.6.p
? How many 4-digit PINs have four different digits?
= 5040
! $10 \cdot 9 \cdot 8 \cdot 7 = 5040$. A leading zero is allowed.

# 5.7.p
? 6 people are split into two unnamed teams of 3. How many ways are there?
= 10
! $C(6,3) = 20$ counts each split twice, because the teams have no names.

# 6.1.1
? What does $S(n,k)$ count?
+ Partitions of $n$ distinct objects into $k$ nonempty unlabeled blocks
- Choices of $k$ out of $n$ objects
- Functions from $n$ objects to $k$ objects
- Partitions into $k$ blocks that may be empty
! Every object is assigned, no block is empty, and the blocks have no names.

# 6.1.2
? 5 different balls go into 3 identical boxes, and boxes may stay empty. Which sum counts the ways?
+ $S(5,1) + S(5,2) + S(5,3)$
- $S(5,3)$
- $3! \cdot S(5,3)$
- $3^{5}$
! One, two or three boxes are used. $3^{5}$ would be right for boxes with names.

# 6.2.1
? When does "$m$ divides $ab$" always imply "$m$ divides $a$ or $m$ divides $b$"?
+ When $m$ is prime
- For every integer $m$
- When $m$ is even
- When $a$ and $b$ are prime
! 6 divides $2 \cdot 3$ but divides neither factor. Euclid's lemma needs a prime.

# 6.2.2
? The prime $p$ divides $a$ but not $b$. What is certain about the residue of $a + b$ modulo $p$?
+ It is not 0
- It is 0
- It is 1
- Nothing
! $a$ has the residue 0, so $a + b$ has the same residue as $b$.

# 6.3.p
? Which recursion holds for $S(n,k)$?
+ $S(n-1,k-1) + k \, S(n-1,k)$
- $S(n-1,k-1) + S(n-1,k)$
- $k \, S(n-1,k-1) + S(n-1,k)$
- $n \, S(n-1,k)$
! The last object is alone in a block, or it joins one of $k$ blocks. Without the factor $k$ it would be Pascal's rule for $C(n,k)$.

# 6.3
? What is $S(4,2)$?
= 7
! $S(3,1) + 2 \cdot S(3,2) = 1 + 2 \cdot 3 = 7$.

# 6.4
? In a group, 12 people speak English, 9 speak French and 4 speak both. How many speak at least one of the two?
= 17
! $12 + 9 - 4 = 17$. Those who speak both were counted twice.

# 6.5.p
? How many derangements do 4 objects have?
= 9
! Inclusion–exclusion gives $24 - 4 \cdot 6 + 6 \cdot 2 - 4 \cdot 1 + 1 = 9$.

# 6.6.1
? What is the binary number 1011 in the decimal system?
= 11
! $8 + 0 + 2 + 1 = 11$.

# 6.6.p
? How do you convert a number to base $b$?
+ Divide by $b$ again and again and read the remainders backwards
- Divide by $b$ again and again and read the remainders forwards
- Multiply each digit by $b$
- Subtract $b$ until 0 is left and count the steps
! The first remainder is the last digit, because it belongs to $b^{0}$.

# 7.1.1
? What is $(1 + 2i)(3 - i)$?
+ $5 + 5i$
- $1 + 5i$
- $3 - 2i$
- $5 - 5i$
! $3 - i + 6i - 2i^{2} = 3 + 5i + 2 = 5 + 5i$.

# 7.1.1
? What is $|3 + 4i|$?
= 5
! $\sqrt{3^{2} + 4^{2}} = \sqrt{25} = 5$.

# 7.1.p
? What happens to polar forms when you multiply two complex numbers?
+ The moduli multiply and the arguments add
- The moduli add and the arguments multiply
- Both the moduli and the arguments multiply
- Both the moduli and the arguments add
! Multiplication stretches and rotates.

# 7.2
? Which set is a subspace of $\mathbb{R}^{2}$?
+ $\{(x,y) \mid x + 2y = 0\}$
- $\{(x,y) \mid x + 2y = 1\}$
- $\{(x,y) \mid x \ge 0\}$
- $\{(x,y) \mid xy = 0\}$
! A homogeneous linear equation gives a subspace. The set with $x + 2y = 1$ misses zero, the one with $x \ge 0$ is not closed under $-1$, and the one with $xy = 0$ not under addition.

# 7.3.p
? How many complex solutions does $z^{6} = 1$ have?
= 6
! They are evenly spaced on the unit circle.

# 7.3.p
? Which are the solutions of $z^{2} = -9$?
+ $3i$ and $-3i$
- $3$ and $-3$
- Only $3i$
- There are none in $\mathbb{C}$
! $(3i)^{2} = 9i^{2} = -9$, and the same holds for $-3i$.

# 7.4.1
? Which vector lies in the span of $(1,2)$?
+ $(-3,-6)$
- $(2,1)$
- $(1,0)$
- $(3,5)$
! The span contains exactly the multiples of $(1,2)$.

# 7.5
? Which vectors are linearly independent?
+ $(1,1)$ and $(1,-1)$
- $(1,2)$ and $(2,4)$
- $(1,0)$, $(0,1)$ and $(1,1)$
- $(0,0)$ and $(1,0)$
! Neither is a multiple of the other. Three vectors in $\mathbb{R}^{2}$, and any list with the zero vector, are dependent.

# 7.6
? What is a basis?
+ A linearly independent spanning set
- Any set of vectors that spans the space
- Any linearly independent set
- A set that contains the zero vector
! Spanning gives every vector a representation, and independence makes it unique.

# 7.6
? What is the dimension of $\{(x,y,z) \in \mathbb{R}^{3} \mid x + y + z = 0\}$?
= 2
! $(1,-1,0)$ and $(0,1,-1)$ form a basis. The dimension is the number of basis vectors.

# 8.1
? What are the coordinates of $3 - x + 2x^{2}$ in the basis $(1,x,x^{2})$?
+ $(3,-1,2)$
- $(2,-1,3)$
- $(3,1,2)$
- $(3,0,2)$
! Read off the coefficients in the order of the basis.

# 8.1
? What is the dimension of the space of polynomials of degree at most 4?
= 5
! A basis is $1, x, x^{2}, x^{3}, x^{4}$.

# 8.2.2
? A linear map from $\mathbb{R}^{5}$ to $\mathbb{R}^{3}$ has rank 3. What is the dimension of its kernel?
= 2
! Rank plus nullity is the dimension of the domain: $5 - 3 = 2$.

# 8.2.1
? When is a linear map $f$ injective?
+ When $\ker f = \{0\}$
- When $\ker f$ is empty
- When its image is the whole codomain
- When $f(0) = 0$
! The kernel always contains 0, so it is never empty. $f(0) = 0$ holds for every linear map.

# 8.3.1
? When is $U \cup W$ a subspace?
+ Exactly when one of the two contains the other
- Always
- Exactly when $U \cap W = \{0\}$
- Never
! Otherwise the sum of a vector from each side can leave the union. The sum $U + W$ is always a subspace.

# 8.4
? Which map $\mathbb{R}^{2} \to \mathbb{R}$ is linear?
+ $(x,y) \mapsto 2x - y$
- $(x,y) \mapsto x + 1$
- $(x,y) \mapsto xy$
- $(x,y) \mapsto x^{2}$
! Offsets, products of variables and powers destroy linearity.

# 8.5.2
? When are two finite-dimensional spaces over the same field isomorphic?
+ When they have the same dimension
- When they have the same elements
- When one contains the other
- Always
! Mapping one basis to the other gives the isomorphism.

# 8.6.1
? What are the columns of the representation matrix of $f$?
+ The images of the domain basis vectors, in codomain coordinates
- The basis vectors of the codomain
- The vectors of the kernel
- The images of the codomain basis vectors
! Column $j$ is $[f(b_{j})]_{C}$.

# 8.7.1
? What is the first entry of $\begin{pmatrix}1&2\\3&4\end{pmatrix} \begin{pmatrix}5\\6\end{pmatrix}$?
= 17
! First row times vector: $1 \cdot 5 + 2 \cdot 6 = 17$.

# 8.8.1
? $A$ is a $2 \times 3$ matrix and $B$ is a $3 \times 4$ matrix. What shape does $AB$ have?
+ $2 \times 4$
- $3 \times 3$
- $4 \times 2$
- $AB$ does not exist
! The inner sizes match, and the outer sizes give the shape.

# 9.1.p
? What is the first column of $M_{C\leftarrow B}(f)$?
+ The $C$-coordinates of $f(b_{1})$
- The $B$-coordinates of $f(b_{1})$
- The $C$-coordinates of $b_{1}$
- The standard coordinates of $f(b_{1})$
! Calculate $f(b_{1})$ and then write it with the basis $C$.

# 9.4
? What do the columns of $P_{B}$ contain?
+ The basis vectors of $B$ in standard coordinates
- The standard basis in $B$-coordinates
- The images of the basis vectors of $B$
- The coordinates of the zero vector
! That is why $P_{B}[u]_{B} = u$.

# 9.2
? Which matrix belongs to "first $x \mapsto Bx$, then $x \mapsto Ax$"?
+ $AB$
- $BA$
- $A + B$
- $A^{-1}B$
! $A(Bx) = (AB)x$. The map on the right acts first.

# 9.2
? Is $AB = BA$ for square matrices of the same size?
+ Not in general
- Always
- Never
- Only if $A = B$
! Some pairs commute, such as any matrix and the identity, but most do not.

# 9.3.p
? $f(b_{1}) = 4b_{1}$. What is the first column of the matrix of $f$ in the basis $(b_{1},b_{2})$?
+ $(4,0)$
- $(0,4)$
- $(4,4)$
- $(1,4)$
! The image is 4 times the first basis vector and 0 times the second.

# 9.4.p
? What is $ad - bc$ for $\begin{pmatrix}2&1\\5&3\end{pmatrix}$?
= 1
! $2 \cdot 3 - 1 \cdot 5 = 1$, so the matrix is invertible.

# 9.4.p
? What is the inverse of $\begin{pmatrix}2&1\\5&3\end{pmatrix}$?
+ $\begin{pmatrix}3&-1\\-5&2\end{pmatrix}$
- $\begin{pmatrix}2&-1\\-5&3\end{pmatrix}$
- $\begin{pmatrix}3&1\\5&2\end{pmatrix}$
- $\begin{pmatrix}-2&1\\5&-3\end{pmatrix}$
! Swap the diagonal, negate the other two entries, and divide by $ad - bc = 1$.

# 9.5
? $g \circ f = \operatorname{id}$. What follows?
+ $f$ is injective and $g$ is surjective
- $f$ is surjective and $g$ is injective
- Both are always bijective
- $f \circ g = \operatorname{id}$
! From $f(x) = f(y)$ follows $x = y$ after applying $g$, and every $u$ equals $g(f(u))$.

# 9.5
? For linear maps between spaces of the same finite dimension, what does injective imply?
+ The map is also surjective
- The map is the identity
- The kernel has dimension 1
- Nothing more
! The kernel has dimension 0, so the rank is the full dimension.

# 9.6.1
? A linear map has an invertible matrix in one pair of bases. What about another pair of bases?
+ Its matrix is invertible there too
- Its matrix may stop being invertible
- Its matrix stays exactly the same
- Its matrix becomes the identity
! Only invertible factors are multiplied on the left and right. Invertibility belongs to the map.

# 10.1.3
? A matrix has 6 columns and rank 4. What is the dimension of its kernel?
= 2
! $6 - 4 = 2$, one for each free variable.

# 10.1.2
? Which columns form a basis of the image of $A$?
+ The pivot columns of the original matrix $A$
- The pivot columns of the reduced matrix
- All columns of $A$
- The columns without a pivot
! Row reduction shows where the pivots are but changes the column span.

# 10.2
? What is the matrix of $f$ in the basis $B$, if $A$ is its standard matrix and $P$ has the vectors of $B$ as columns?
+ $P^{-1}AP$
- $PAP^{-1}$
- $AP$
- $P^{-1}A$
! $P$ converts from $B$ to standard, $A$ acts, and $P^{-1}$ converts back.

# 10.3.2
? What is the rank of $\begin{pmatrix}1&2\\2&4\end{pmatrix}$?
= 1
! The second row is twice the first, so only one pivot is left.

# 10.3.1
? When is a linear map surjective?
+ When its rank equals the dimension of the codomain
- When its rank equals the dimension of the domain
- When its nullity is 0
- When its nullity is 1
! The image must fill the codomain. The rank equals the domain dimension for injective maps.

# 10.4
? What is $(A+B)^{2}$ for square matrices?
+ $A^{2} + AB + BA + B^{2}$
- $A^{2} + 2AB + B^{2}$
- $A^{2} + B^{2}$
- $A^{2} + 2BA + B^{2}$
! $AB$ and $BA$ may differ, so they cannot be combined.

# 10.4.p
? When is $(A+B)^{2} = A^{2} + 2AB + B^{2}$?
+ Exactly when $AB = BA$
- Always
- Exactly when $A = B$
- Never
! The expansion contains $AB + BA$, which equals $2AB$ only if the two commute.

# 10.5
? $f\colon \mathbb{R}^{2} \to \mathbb{R}^{3}$ has the matrix $F$ and $g\colon \mathbb{R}^{3} \to \mathbb{R}^{4}$ has the matrix $G$. What is the matrix of $g \circ f$?
+ $GF$, of shape $4 \times 2$
- $FG$, of shape $4 \times 2$
- $GF$, of shape $2 \times 4$
- $FG$, of shape $3 \times 3$
! $G$ is $4 \times 3$ and $F$ is $3 \times 2$, so $GF$ is $4 \times 2$.

# 10.6
? Which solution does every system $Ax = 0$ have?
+ $x = 0$
- None, it may be unsolvable
- $x = 1$
- Always infinitely many
! The zero vector always works, and it can be the only solution.

# 10.6.p
? $A$ is a $3 \times 5$ matrix of rank 2. What is the dimension of the solution space of $Ax = 0$?
= 3
! Rank 2 leaves $5 - 2 = 3$ of the 5 variables free. The number of rows does not matter here.
''';
