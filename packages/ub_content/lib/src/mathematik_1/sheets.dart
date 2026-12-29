import '../models.dart';

// English theory aligned to the saved topic overview (sheets 1–8)
// Original worksheet exercises are included after corresponding theory; no quizzes.
const List<Sheet> sheets = [
  Sheet('Logic and proofs', [
    Topic('Logical equivalence', r'''A statement has exactly one truth value, true (1) or false (0). An open predicate such as $x > 2$ becomes a statement after $x$ is specified or quantified. Negation $\neg$ reverses truth; $\land$ is true only when both inputs are true; $\lor$ is inclusive OR and is true when at least one is true.

$A \Rightarrow B$ fails only when $A$ is true and $B$ is false. $A \Leftrightarrow B$ is true when both have the same truth value. To compare compound expressions, make one row for every assignment ($2^{n}$ rows for $n$ variables), calculate intermediate columns from the innermost parentheses outward, then compare the final columns. Equivalence requires agreement in every row.

Double negation gives $\neg \neg A \equiv A$. De Morgan's laws give $\neg (A \land B) \equiv \neg A \lor \neg B$ and $\neg (A \lor B) \equiv \neg A \land \neg B$.'''),
    Topic('Implication and contraposition', r'''$A \Rightarrow B$ and its converse $B \Rightarrow A$ are generally different. A wet road, for instance, need not imply rain. The contrapositive $\neg B \Rightarrow \neg A$, however, is equivalent to $A \Rightarrow B$. Modus ponens derives $B$ from $A$ and $A \Rightarrow B$; modus tollens derives $\neg A$ from $\neg B$ and $A \Rightarrow B$.

A truth table can distinguish a statement from its converse, while a counterexample needs only one assignment on which they differ. In a proof by contradiction, assume the negation of the desired conclusion and derive an impossibility.'''),
    Topic('Mathematical proofs', r'''A universal statement requires a proof for an arbitrary element of its domain; one counterexample disproves it. An even integer is $2k$ and an odd integer is $2k+1$ for an integer $k$. For consecutive integers $n$ and $n+1$, exactly one is even, so their product is even.

A prime is an integer greater than 1 with no positive divisors except 1 and itself. To disprove a universal claim of primality, find a value that gives a composite number and exhibit a nontrivial factor. Numerical examples alone never establish an unrestricted universal claim.'''),
    Topic('Testing implications', r'''An implication is violated precisely by $A \land \neg B$. When testing a rule of the form “if a card has property $A$ on one face, it has property $B$ on the other,” inspect cards showing $A$ or $\neg B$. A card showing $B$ or $\neg A$ does not itself threaten the rule.

This is why the relevant cases are the premise being true and the conclusion being false, rather than all cards matching either positive property. It is the same idea underlying the truth table for implication.'''),
    Topic('Quantifiers and their negation', r'''$\forall$ means “for every” and $\exists$ means “there exists.” Domains matter: $\forall x \in M$ means every member of $M$. With a relation $p(a,b)$, $\forall b\exists a \, p(a,b)$ allows a different $a$ for each $b$, whereas $\exists a\forall b \, p(a,b)$ requires a single $a$ that works for all $b$.

To negate a quantified statement, replace $\forall$ with $\exists$ and $\exists$ with $\forall$ in order, and negate the innermost proposition. For example, $\neg \forall x\exists y \, P(x,y) \equiv \exists x\forall y \, \neg P(x,y)$. Distinguish “no object works for all” from “some object fails for at least one.”'''),
    Topic('Tautologies', r'''A tautology is true for every truth assignment; a contradiction is always false, and a contingency has both true and false rows. Proofs may use truth tables or deduction.

In a nested implication, assume its premise and show its conclusion. From $A \Rightarrow (B \Rightarrow C)$ and $A \Rightarrow B$, assuming $A$ yields both $B \Rightarrow C$ and $B$, hence $C$. Proof by cases handles $A \lor B$ by proving the conclusion separately from $A$ and from $B$.'''),
  ]),
  Sheet('Sets, quantifiers and functions', [
    Topic('Set operations', r'''$A \subseteq M$ means every member of $A$ lies in $M$. $A \cup B$ contains elements from either set; $A \cap B$ contains elements in both; $A^{c} = M \setminus A$. To prove set equality, show $x$ belongs to the left-hand side exactly when it belongs to the right-hand side, or prove both inclusions.

De Morgan: $(A \cup B)^{c} = A^{c} \cap B^{c}$ and $(A \cap B)^{c} = A^{c} \cup B^{c}$. Intersection and union distribute over each other. When two unions and two intersections with a common $A$ agree, split into cases $x \in A$ and $x \notin A$.'''),
    Topic('Quantifier negation', r'''Negation swaps universal and existential quantifiers. Reverse inequalities correctly: $\neg (x \ge 0)$ means $x < 0$; $\neg (x = 2)$ can be written $x < 2$ or $x > 2$ over an ordered set. Keep the order of quantifiers while switching their types.

To negate $P \Rightarrow Q$, retain $P$ and negate $Q$, joining them with AND. This matters when an implication occurs inside nested quantified statements.'''),
    Topic('Set logic', r'''The logical formula $\exists x(x \in A \land x \in B)$ means $A \cap B$ is nonempty. The statement $\forall x(x \in A \Rightarrow x \notin B)$ means the sets are disjoint. A witness in $A$ but outside $B$ is equivalent to $A \setminus B \ne \emptyset$.

A universal implication about elements of $A \cap B$ belonging to $C$ means $A \cap B \subseteq C$. Translate predicates by identifying exactly the set of elements satisfying them.'''),
    Topic('Power sets', r'''The power set $P(A)$ is the set of all subsets of $A$. Both $\emptyset$ and $A$ are members of $P(A)$, and a finite $n$-element set has precisely $2^{n}$ subsets because each element can be included or excluded.

Membership and inclusion have different types: $x \in A$ says $x$ is an element; $\{x\} \subseteq A$ says its singleton is a subset. $P(A) \subseteq P(B)$ exactly when $A \subseteq B$. $P(A \cap B) = P(A) \cap P(B)$, but the corresponding union identity need not hold.'''),
    Topic('Function properties', r'''A function $f\colon A\to B$ assigns each input exactly one output. The domain is $A$, codomain $B$, and image $f(A)$ is the subset actually reached. Injective means equal outputs imply equal inputs. Surjective means every codomain element has a preimage. Bijective means both.

An injectivity proof starts with $f(x)=f(y)$ and derives $x=y$. To prove surjectivity, choose an arbitrary $y$ in the codomain and show a suitable $x$ in the domain exists. A function has an inverse on its full codomain precisely when bijective.'''),
    Topic('Function composition', r'''For $f\colon A\to B$ and $g\colon B\to C$, $(g\circ f)(x)=g(f(x))$. Read compositions from right to left. Composition is associative but generally not commutative. Identity maps satisfy $f\circ \operatorname{id}_{A}=f$ and $\operatorname{id}_{B}\circ f=f$.

Composing injective functions preserves injectivity; composing surjective functions preserves surjectivity. If both are bijective, $(g\circ f)^{-1}=f^{-1}\circ g^{-1}$. Always check that domains and codomains match.'''),
  ]),
  Sheet('Relations and induction', [
    Topic('Properties of relations', r'''A binary relation on $A$ is a subset of $A\times A$. Reflexive means $xRx$; symmetric means $xRy \Rightarrow yRx$; antisymmetric means $xRy$ and $yRx \Rightarrow x=y$; transitive means $xRy$ and $yRz \Rightarrow xRz$.

Properties must be verified for arbitrary elements. A counterexample to any required universal condition disproves that property. Antisymmetry does not mean the relation must be asymmetric: equal elements may be related both ways.'''),
    Topic('Equivalence relations', r'''An equivalence relation is reflexive, symmetric and transitive. The equivalence class $[a]$ consists of every $x$ satisfying $xRa$. Classes are nonempty, equal or disjoint, and their union is the entire set: they form a partition.

For congruence modulo $m$, $aRb$ means $m$ divides $a-b$. Reflexivity follows from $m|0$, symmetry from closure under negation, and transitivity from closure under adding multiples of $m$.'''),
    Topic('Mathematical induction', r'''To prove $P(n)$ for all integers $n\ge n_{0}$: establish $P(n_{0})$; assume $P(k)$ for arbitrary $k\ge n_{0}$; use the hypothesis to derive $P(k+1)$. The induction hypothesis is a temporary assumption, not the desired conclusion.

For sums, rewrite the sum up to $k+1$ as the sum up to $k$ plus the new term. For divisibility, rewrite the next expression as a multiple of the previous expression plus a term whose divisibility is known.'''),
    Topic('Divisibility and order', r'''For positive integers $a,b$, $a$ divides $b$ means $b=ak$ for some integer $k$. Divisibility is reflexive and transitive. On positive integers it is antisymmetric because $a|b$ and $b|a$ imply $a=b$.

A partial order satisfies reflexivity, antisymmetry and transitivity. It is total only if every pair is comparable. Divisibility is generally not total: two distinct primes do not divide one another.'''),
    Topic('Product order', r'''On a product $A\times B$, a coordinatewise partial order is defined by $(a,b)\le (c,d)$ exactly when $a\le c$ and $b\le d$. Its order properties follow coordinate by coordinate from the component orders.

It need not be total: one pair can have a smaller first coordinate and a larger second coordinate. Lexicographic order instead checks the first unequal coordinate, so with total component orders it is total.'''),
    Topic('Induction for inequalities', r'''Induction applies to inequalities as well as equalities. Multiplying an inequality by a positive number preserves its direction; adding equal terms also preserves it. To prove an exponential bound, express $a^{k+1}=a\cdot a^{k}$ and use the hypothesis when $a>0$.

After applying the hypothesis, establish explicitly that the resulting bound reaches the desired next expression. A stronger bound sometimes makes the induction step easier, but its base case must also hold.'''),
  ]),
  Sheet('Sequences and countability', [
    Topic('Recursively defined sequences', r'''A sequence is a function from an integer index set to a set of values. A recursive definition provides initial values and a rule expressing later values in terms of earlier ones. An explicit formula gives the $n$th value directly.

To establish an explicit formula, verify the required starting values and substitute it in the recursion. To derive properties, use ordinary induction for a one-step recursion and strong induction or multiple initial cases when more than one earlier term is required.'''),
    Topic('Countability', r'''A set is countably infinite if it admits a bijection with the natural numbers. At most countable includes finite sets as well. A listing is sufficient for countability when every element eventually appears; duplicates can be discarded.

The integers can be listed by alternating nonnegative and negative values. Pairs of natural numbers can be enumerated diagonally by increasing sum. Countable unions of countable sets and finite products of countable sets are countable.'''),
    Topic('Fibonacci sequence', r'''With $F_{0}=0$ and $F_{1}=1$, Fibonacci numbers satisfy $F_{n+2}=F_{n+1}+F_{n}$. Identities involving the sequence often require using the same recurrence on both sides or proving two initial cases.

For sums, express $F_{k}$ as $F_{k+2}-F_{k+1}$ and observe telescoping cancellation. When indexing differently, check initial values carefully: changing the starting convention changes formula offsets.'''),
    Topic('Cantor’s theorem', r'''For every set $A$, its power set $P(A)$ has strictly larger cardinality than $A$. The singleton map $a\mapsto \{a\}$ is injective. To exclude a surjection $f\colon A\to P(A)$, consider $D=\{a\in A | a\notin f(a)\}$.

If $D=f(d)$, then $d\in D$ precisely when $d\notin D$, a contradiction. This diagonal construction works even for infinite sets and shows why no enumeration can list all subsets of the natural numbers.'''),
    Topic('Finitely supported functions', r'''A function on a countable domain has finite support when it is nonzero at only finitely many inputs. Its data can be described by a finite list of input-value pairs.

If the possible nonzero values are countable, each fixed-length list belongs to a finite product of countable sets. Taking the union over all possible finite lengths remains countable. This reasoning does not apply to arbitrary functions with infinitely many nonzero values.'''),
    Topic('Common induction errors', r'''The step $P(k)\Rightarrow P(k+1)$ must work for every $k$ from the proven base onward. A proof can fail because an overlap is empty in the first step, because the hypothesis is used beyond its valid range, or because it assumes the statement it needs to prove.

Check the first transition explicitly, distinguish the base case from the hypothesis, and verify that each algebraic transformation preserves the assumptions of the theorem.'''),
  ]),
  Sheet('Algebraic structures and counting', [
    Topic('Groups', r'''A group $(G,*)$ is a set with a closed associative operation, an identity $e$, and an inverse for every element. If the operation is also commutative, the group is abelian. Closure means $a*b$ remains in $G$.

The neutral element and inverses are unique. In additive notation, identity is 0 and inverse is $-a$; in multiplicative notation, identity is 1 and inverse is $a^{-1}$. Always identify which operation is being used before checking the axioms.'''),
    Topic('Combinatorics', r'''The addition principle applies to disjoint alternatives; the multiplication principle applies to successive choices. Ordering and repetition determine the correct formula: permutations of $n$ distinct objects number $n!$, ordered samples of $k$ distinct objects number $n!/(n-k)!$, and unordered samples number $C(n,k)=n!/[k!(n-k)!]$.

If repetition is allowed and each of $k$ positions has $n$ choices, there are $n^{k}$ sequences. Dividing by $k!$ is valid only when each unordered choice is counted exactly $k!$ times.'''),
    Topic('Subgroups', r'''A subgroup $H$ of $G$ is a subset that forms a group with the same operation. The subgroup criterion says $H$ is a subgroup if it is nonempty and $xy^{-1}\in H$ for every $x,y\in H$; in additive notation, $x-y\in H$.

The criterion implies identity, inverses and closure, while associativity is inherited. A subset may be closed under the operation but lack inverse elements, so closure alone is not sufficient.'''),
    Topic('Rings', r'''A ring has addition and multiplication. Under addition it forms an abelian group; multiplication is associative; and multiplication distributes over addition. A ring may have multiplicative identity and may be commutative, depending on the stated convention.

A zero divisor is a nonzero element $a$ with $ab=0$ for some nonzero $b$. A unit is an element with a multiplicative inverse. In modular arithmetic, an element modulo $n$ is a unit exactly when its greatest common divisor with $n$ is 1.'''),
    Topic('Ordered fields', r'''A field has commutative addition and multiplication, with multiplicative inverses for all nonzero elements, and the distributive law. An ordered field has a compatible total order: inequalities are preserved by adding the same term and by multiplication by positive terms.

Every square is nonnegative in an ordered field. Hence a field containing an element $i$ with $i^{2}=-1$ cannot admit such an order. This distinguishes $\mathbb{R}$ from $\mathbb{C}$ even though both are fields.'''),
    Topic('PIN counting', r'''A PIN is a sequence, not an ordinary integer, so an initial zero is allowed unless the problem says otherwise. With ten digits and $k$ positions, unrestricted PINs number $10^{k}$. Without repetition, multiply $10\cdot 9\cdot \ldots$ through $k$ factors.

For exactly $r$ different digits, first choose the distinct digits and then count onto assignments of the $k$ positions to those $r$ digits, so every chosen digit appears. Distinguish “exactly” from “at most” and use disjoint cases or inclusion–exclusion.'''),
    Topic('Team selection', r'''A team normally has no internal ordering, so choose $k$ people from $n$ with $C(n,k)$. If roles are distinct, assignments are ordered. Selecting disjoint teams requires reducing the available pool after the first selection.

For two labeled teams of sizes $r$ and $s$, the count is $C(n,r)C(n-r,s)$. If the teams are indistinguishable and have equal size, divide by 2! to remove the exchange symmetry. Restrictions can be handled by sorting into disjoint cases.'''),
  ]),
  Sheet('Advanced combinatorics and number theory', [
    Topic('Stirling numbers of the second kind', r'''$S(n,k)$ counts partitions of $n$ distinct objects into $k$ nonempty unlabeled blocks. Unlike ordinary choices, all objects must be assigned, and the blocks themselves have no names.

Boundary values include $S(0,0)=1$, $S(n,1)=1$ for $n\ge 1$, $S(n,n)=1$, and $S(n,k)=0$ when $k>n$. The number of onto functions to a labeled $k$-element set is $k!S(n,k)$, because the blocks can be labeled in $k!$ ways.'''),
    Topic('Prime divisibility', r'''Euclid’s lemma says that if a prime $p$ divides $ab$, then $p$ divides $a$ or $p$ divides $b$. Its primality assumption matters: a composite divisor can divide a product without dividing either factor.

The fundamental theorem of arithmetic gives unique prime factorization of positive integers greater than 1. To compare divisibility, compare the nonnegative prime exponents; gcd takes their minima and lcm their maxima.'''),
    Topic('Stirling recursion', r'''To partition $n$ distinct objects into $k$ nonempty blocks, inspect a distinguished object. If its block is a singleton, partition the remaining $n-1$ elements into $k-1$ blocks. Otherwise partition the others into $k$ blocks and insert the distinguished object into any one of them.

The disjoint cases yield $S(n,k)=S(n-1,k-1)+kS(n-1,k)$. Boundary values let the recurrence generate the full table.'''),
    Topic('Inclusion–exclusion', r'''Simple addition overcounts overlapping events. For two finite sets, $|A\cup B|=|A|+|B|-|A\cap B|$. For three sets, subtract all pairwise intersections and add back the triple intersection.

The general rule alternates signs by intersection size. To count configurations satisfying none of several forbidden properties, subtract the union of forbidden events from the total; repeated overlaps are corrected automatically.'''),
    Topic('Derangements', r'''A derangement is a permutation $\pi$ of $n$ elements with $\pi (i)\ne i$ for all $i$. A fixed point is an element left in its original position. For a chosen set of $k$ fixed points, the remaining $n-k$ elements can be permuted in $(n-k)!$ ways.

Inclusion–exclusion gives $D_{n}=n! \, \sum_{k=0}^{n} \, (-1)^{k}/k!$. Equivalently, $D_{n}=(n-1)(D_{n-1}+D_{n-2})$, with $D_{0}=1$ and $D_{1}=0$. Distinguish no fixed points from at least one fixed point.'''),
    Topic('Positional numeral systems', r'''In base $b\ge 2$, digits are integers from 0 to $b-1$. The digit string $d_{k}\ldots d_{0}$ represents $\sum \, d_{i}b^{i}$. Leading zeros change the representation's length but not its value.

To convert a nonnegative integer to base $b$, repeatedly divide by $b$, record each remainder, and read the remainders in reverse order. To convert back, multiply each digit by its positional weight. Divisibility properties can often be inferred from powers of the base modulo a divisor.'''),
  ]),
  Sheet('Complex numbers and vector spaces', [
    Topic('Complex numbers', r'''A complex number is $z=a+bi$ with $a,b\in \mathbb{R}$ and $i^{2}=-1$. Addition is componentwise; multiplication expands with $i^{2}$ replaced by $-1$. The conjugate is $\bar{z}=a-bi$, and $|z|^{2}=z \, \bar{z}=a^{2}+b^{2}$.

For $z\ne 0$, $z^{-1}=\bar{z}/|z|^{2}$. In polar form $z=r(\cos \theta +i \sin \theta )$, multiplication multiplies moduli and adds arguments. Arguments are defined modulo $2\pi$.'''),
    Topic('Vector subspaces', r'''A vector space is a set with vector addition and scalar multiplication satisfying the vector-space axioms. A subset $U$ of a vector space $V$ is a subspace exactly when it contains zero and is closed under addition and scalar multiplication.

Equivalently, a nonempty $U$ is a subspace if $\alpha u+\beta v\in U$ for every $u,v\in U$ and every scalar $\alpha ,\beta$. A homogeneous linear equation defines a subspace; a nonhomogeneous equation generally does not because zero fails.'''),
    Topic('Complex equations', r'''Quadratic equations over $\mathbb{C}$ can be solved with the usual quadratic formula, allowing square roots of negative real numbers. A real-coefficient polynomial has conjugate pairs of nonreal roots.

For $z^{n}=w\ne 0$, write $w=r \, e^{i\theta}$. The roots have modulus $r^{1/n}$ and arguments $(\theta +2\pi k)/n$ for $k=0,\ldots ,n-1$. These $n$ distinct roots are evenly spaced on a circle. To express them in Cartesian form, use the cosine and sine of each argument.'''),
    Topic('Linear span', r'''The span of vectors $v_{1},\ldots ,v_{k}$ is the set of all linear combinations $\alpha_{1}v_{1}+\ldots +\alpha_{k}v_{k}$. It is the smallest subspace containing those vectors. Membership of a vector $w$ is equivalent to the existence of coefficients with $\sum \alpha_{i}v_{i}=w$.

Place the generators as columns in a matrix and solve $Ax=w$. A consistent system proves $w$ lies in the span; an inconsistent system proves it does not.'''),
    Topic('Linear independence', r'''Vectors $v_{1},\ldots ,v_{k}$ are linearly independent when $\sum \alpha_{i}v_{i}=0$ forces every coefficient to vanish. A nontrivial solution means dependence. Equivalently, in a dependent finite list at least one vector is a combination of the others.

Gaussian elimination on the matrix of columns detects independence: every column must be a pivot column. A set of more than $n$ vectors in an $n$-dimensional space is necessarily dependent.'''),
    Topic('Basis and dimension', r'''A basis is a linearly independent spanning set. Each vector has a unique coordinate representation in an ordered basis. Dimension is the number of vectors in any basis of a finite-dimensional space.

To find a basis from spanning vectors, discard dependent vectors; pivot columns in the original matrix provide a basis of its column span. To find a basis of a homogeneous solution space, parametrize the free variables and read off independent direction vectors.'''),
  ]),
  Sheet('Bases, dimensions and linear maps', [
    Topic('Basis changes in polynomial spaces', r'''The space $P_{2}$ of polynomials of degree at most two has standard basis $(1,x,x^{2})$. The coordinate vector of $a+bx+cx^{2}$ is $(a,b,c)$ in that basis. Other bases give different coordinate vectors for the same polynomial.

To determine coordinates in an ordered basis $B=(p_{1},p_{2},p_{3})$, solve $c_{1}p_{1}+c_{2}p_{2}+c_{3}p_{3}=p$ by comparing coefficients. A basis-change matrix has the new basis vectors expressed in the receiving coordinate system as its columns.'''),
    Topic('Kernel, image and rank–nullity', r'''A linear map preserves addition and scalar multiplication. Its kernel is the set of input vectors mapped to zero; its image is the set of all attained output vectors. Both are subspaces. The rank is the dimension of the image; nullity is the dimension of the kernel.

To determine the kernel, solve the homogeneous system $Ax=0$. One independent direction vector per free variable gives a basis. For the image, use the original pivot columns. The map is injective exactly when $\ker f=\{0\}$ and surjective when the image equals the codomain. Rank plus nullity equals the dimension of the domain.'''),
    Topic('Subspace operations', r'''The intersection $U\cap W$ is always a subspace. The sum $U+W=\{u+w | u\in U,w\in W\}$ is the smallest subspace containing both $U$ and $W$. The union $U\cup W$ is a subspace exactly when one is contained in the other.

A sum is direct, written $U\oplus W$, when $U\cap W=\{0\}$. In that case the expression $v=u+w$ in the sum is unique and the dimensions add without subtraction.'''),
    Topic('Linearity criterion', r'''A map $f\colon V\to W$ over a field $K$ is linear if $f(\alpha u+\beta v)=\alpha f(u)+\beta f(v)$ for all vectors and scalars. Equivalently it preserves addition and scalar multiplication. Every linear map sends zero to zero.

Component formulas consisting only of homogeneous linear combinations are linear. A constant offset, product of variables, or nonlinear power can destroy linearity. One failed test suffices to disprove linearity; finitely many successful examples do not prove it.'''),
    Topic('Isomorphisms', r'''An isomorphism is a bijective linear map. It preserves vector addition, scalar multiplication, linear independence, spanning and dimension. A linear inverse of an isomorphism is again linear.

Finite-dimensional vector spaces over the same field are isomorphic exactly when their dimensions agree. Given ordered bases of equal length, sending each basis vector of the domain to the corresponding codomain basis vector defines an isomorphism.'''),
    Topic('Representation matrices', r'''For $f\colon V\to W$ and ordered bases $B=(b_{1},\ldots ,b_{n})$, $C=(c_{1},\ldots ,c_{m})$, the representation matrix has columns $[f(b_{j})]_{C}$. Writing $M$ for that representation matrix, its defining property is $[f(v)]_{C}=M[v]_{B}$.

In standard bases, substitute each standard unit vector into $f$ and use the resulting output as a column. For a nonstandard codomain basis, solve for the coordinates of each output; placing raw standard coordinates in the matrix would be incorrect.'''),
    Topic('Matrix–vector multiplication', r'''An $m\times n$ matrix maps an $n$-component coordinate vector to an $m$-component vector. The $i$th output entry is the dot product of the $i$th row with the input vector.

Equivalently, $Av$ is a linear combination of $A$'s columns weighted by the entries of $v$. This viewpoint explains why the column span equals the image of the associated linear map.'''),
    Topic('Matrix arithmetic', r'''Matrices of equal shape add componentwise and may be multiplied by scalars. A product $AB$ exists when columns of $A$ equal rows of $B$, and $(AB)_{ij}=\sum_{k}A_{ik}B_{kj}$.

Matrix multiplication is associative and distributive but not generally commutative. The identity matrix is neutral for a compatible product; a square matrix is invertible when it has a two-sided inverse.'''),
  ]),
  Sheet('Representation matrices and basis changes', [
    Topic('Matrices in different domain and codomain bases', r'''For a linear $f\colon U\to V$, ordered bases $B$ of $U$ and $C$ of $V$ determine $M_{C\leftarrow B}(f)$. Compute $f(b_{j})$ in ordinary coordinates, express that result in $C$, and use those coordinate vectors as the matrix columns.

If $P_{B}$ and $P_{C}$ have the basis vectors as columns in standard coordinates and $A$ represents $f$ in standard bases, then $M_{C\leftarrow B}=P_{C}^{-1} \, A \, P_{B}$. The right factor converts domain coordinates to standard; the left factor converts output coordinates into $C$. For a vector $u$ given in standard coordinates, first compute $[u]_{B}=P_{B}^{-1}u$, then multiply by $M$.'''),
    Topic('Matrix products and composition', r'''For $f_{A}(x)=Ax$ and $f_{B}(x)=Bx$, the composition $f_{A}\circ f_{B}$ maps $x$ to $A(Bx)=(AB)x$. The rightmost map acts first. $AB$ and $BA$ need not be equal.

If domain and codomain coordinates differ, the intermediate basis must match: $M_{D\leftarrow C}(g) \, M_{C\leftarrow B}(f)$ represents $g\circ f$ from $B$ to $D$. Otherwise insert the necessary basis conversion.'''),
    Topic('An operator in one chosen basis', r'''A linear endomorphism $f\colon V\to V$ acts on the same vector space at input and output. In a basis $B$ its representation is $P_{B}^{-1} \, A \, P_{B}$. One may compute it directly by taking $f(b_{1}),f(b_{2}),\ldots$ and expressing each in $B$.

The resulting matrix need not look like the standard matrix, but both encode the same linear map. When a basis vector is mapped to a scalar multiple of itself, the corresponding column has just that coefficient in its own row.'''),
    Topic('Coordinate conversion and inverse matrices', r'''$P_{B}$ converts $B$-coordinates to standard coordinates, because $u=P_{B}[u]_{B}$. The inverse $P_{B}^{-1}$ converts standard coordinates back to $B$: $[u]_{B}=P_{B}^{-1}u$. The columns of $P_{B}$ are the basis vectors.

For a $2\times 2$ matrix $\begin{pmatrix}a&b\\c&d\end{pmatrix}$, the inverse is $(1/(ad-bc))\begin{pmatrix}d&-b\\-c&a\end{pmatrix}$ provided $ad-bc\ne 0$. Equivalently solve $P_{B}c=u$ by Gaussian elimination.'''),
    Topic('One-sided inverse maps', r'''If $g\circ f=\operatorname{id}_{U}$, then $f$ is injective: $f(x)=f(y)$ implies $g(f(x))=g(f(y))$, hence $x=y$. The map $g$ is surjective: every $u\in U$ equals $g(f(u))$ and thus has a preimage in $V$.

A left inverse forces injectivity, and a right inverse forces surjectivity. In equal finite dimensions, injectivity and surjectivity are equivalent for linear maps.'''),
    Topic('Basis independence of invertibility', r'''Invertibility is a property of the linear map, not the particular bases used to describe it. If two representation matrices describe the same map, they are related by invertible coordinate-change matrices on the left and right.

Specifically, $M_{C'\leftarrow B'} = S_{C'\leftarrow C} \, M_{C\leftarrow B} \, S_{B\leftarrow B'}$. A matrix product with invertible outer factors is invertible exactly when the middle matrix is invertible. This statement concerns square representation matrices for maps between equal-dimensional spaces.'''),
  ]),
  Sheet('Kernels, images and matrix applications', [
    Topic('Kernel, image and rank–nullity', r'''For $f\colon U\to V$ linear, $\ker f=\{u\in U|f(u)=0\}$, and $\operatorname{im} f=\{f(u)|u\in U\}$. Both are subspaces, of $U$ and $V$ respectively. For a matrix $A$, the kernel is the solution space $Ax=0$. The image is the column span.

Row reduce $A$ to parametrize its homogeneous solutions; one vector per free variable gives a kernel basis. To obtain an image basis, use the pivot columns from the ORIGINAL matrix (not from the reduced matrix). Rank–nullity states $\dim \ker f + \dim \operatorname{im} f = \dim U$. The dimension on the right is the domain dimension, which may differ from the codomain dimension.'''),
    Topic('Change of basis for an endomorphism', r'''Let $A$ be the standard matrix of $f\colon V\to V$, and let $P$ have the $B$-basis vectors as columns. Then the matrix of $f$ in $B$ is $P^{-1}AP$. This is a similarity transformation.

Read it from right to left: convert $B$-coordinates into standard coordinates, apply $A$, then convert the result back to $B$. The formula can be checked directly by computing $f$ on each basis vector, then expressing each image in $B$.'''),
    Topic('Rank and nullity in practice', r'''Rank equals the number of pivots after Gaussian elimination and equals the dimension of the image. Nullity is the number of free variables and equals the dimension of the kernel.

If rows or columns are dependent, the rank is below the maximal possible value. A linear $f$ is injective precisely when $\ker f=\{0\}$; it is surjective precisely when rank equals the codomain dimension. For an $n$-column matrix, rank $+$ nullity $= n$.'''),
    Topic('Squares of matrix sums', r'''Distributivity gives $(A+B)^{2}=A^{2}+AB+BA+B^{2}$. The scalar identity $A^{2}+2AB+B^{2}$ does not generally carry over to matrices because $AB$ may differ from $BA$.

For square matrices, the two expressions agree exactly when $AB=BA$. Always preserve the order of multiplication while expanding, and check dimensions before adding terms.'''),
    Topic('Composing maps of different dimensions', r'''For $f\colon \mathbb{R}^{n}\to \mathbb{R}^{m}$ and $g\colon \mathbb{R}^{m}\to \mathbb{R}^{p}$, their standard matrices $F$ and $G$ have shapes $m\times n$ and $p\times m$. The composition $g\circ f$ has matrix $GF$ of shape $p\times n$.

To find these matrices, evaluate each map on standard unit vectors or read off the coefficients of its homogeneous coordinate formulas. Multiplication order follows function composition from right to left.'''),
    Topic('Homogeneous linear systems', r'''A homogeneous system $Ax=0$ is always consistent because $x=0$ is a solution. Row reduction preserves its solution set. Choose a parameter for each free variable, express dependent variables in terms of them, and write $x$ as a linear combination of parameter direction vectors.

These direction vectors give a basis of the solution space: each parameter is independently selectable and appears explicitly in its own free coordinate. Its dimension equals the number of free variables, $n-\operatorname{rank} A$. Redundant equations do not change the solution space.'''),
  ]),
];
