const mathsTheory = <String, String>{
  '1.1': r'''
## Statement
A statement (Aussage) has a truth value (Wahrheitswert). Write 1 for true and 0 for false.

## Negation
Negation (Verneinung) reverses the value. Applying it twice restores the input.

## Conjunction
And (Konjunktion) requires both parts to be true.

## Disjunction
Inclusive or (Disjunktion) needs at least one true part. Both may be true.

## Implication
If A then B (Implikation) fails only when A holds and B fails.

## Biconditional
The two sides of a biconditional (Äquivalenz) must have the same value for it to be true.

## Truth table
A truth table (Wahrheitstafel) lists all input combinations. Two formulas are logically equivalent if their final columns agree on every row.

#1. List all $2^n$ rows for $n$ different statements.
#2. Add one column for each operation, starting with the innermost brackets.
#3. Compare the two final columns row by row. One mismatch disproves equivalence.
''',
  '1.2': r'''
## Converse
Take the rule “If it rains, the street is wet.” The converse (Umkehrung) swaps the condition and conclusion. A wet street can have another cause.

## Contraposition
The contrapositive (Kontraposition) swaps and negates both parts. It preserves the truth of the implication.

$$! A\Rightarrow B\quad\iff\quad\neg B\Rightarrow\neg A $$

## Modus tollens
If the consequence is absent, the condition cannot hold. This inference is called modus tollens (verneinender Schluss).

#1. Identify the condition and the promised consequence.
#2. Check that the consequence is false.
#3. Rule out the condition. Otherwise the implication would fail.
''',
  '1.3': r'''
## Universal statement
A universal statement (Allaussage) must hold for every allowed input.

## Counterexample
One allowed input with a false conclusion is a counterexample (Gegenbeispiel).

## Parity
Even numbers (gerade Zahlen) are multiples of two. Odd numbers (ungerade Zahlen) leave one over. Consecutive integers have opposite parity.

## Prime number
A prime (Primzahl) is an integer greater than one with exactly two positive divisors, one and itself.

#1. For a parity proof, factor the even part or substitute $2k$ and $2k+1$ separately.
#2. For a claim about primes, try small inputs and test the resulting numbers for a proper factor.
#3. Give a factorisation to disprove primality. A few successful trials never prove a universal claim.
''',
  '1.4': r'''
## Falsification of a conditional
A falsification (Widerlegung) needs the condition on one side and a failed consequence on the other.

#1. Mark cards showing the condition or a failed consequence.
#2. Turn over exactly those cards. Check whether each hidden side completes the forbidden pair.
''',
  '1.5': r'''
## Predicate
A predicate (Prädikat) has placeholders. Filling them turns it into a statement. Argument order decides which object plays each role.

## Universal quantifier
The universal quantifier (Allquantor) means every object in the stated set.

## Existential quantifier
The existential quantifier (Existenzquantor) means at least one object works. After a universal quantifier, that object may depend on the earlier choice.

## Quantifier negation
To deny that everyone succeeds, find one failure. To deny that anyone succeeds, show that everyone fails.

#1. Name each variable and its allowed objects.
#2. Write the quantifiers in spoken order. Put a shared choice before the objects it must serve.
#3. To negate, swap every crossed $\forall$ and $\exists$ and negate the predicate once.
''',
  '1.6': r'''
## Tautology
A tautology (Tautologie) is true for every assignment, even when some inner parts are false.

#1. Try to make the outside implication false using 1.1.
#2. Propagate the required values inwards. A consistent assignment gives a counterexample.
#3. If every possible attempt ends in a contradiction, the formula is a tautology.
''',
  '2.1': r'''
## Set
A set (Menge) collects distinct elements. Membership is written $x\in A$. The surrounding set $M$ fixes which elements are available.

## Subset
For a subset (Teilmenge), every member of the smaller set belongs to the larger one. Equality requires inclusion both ways.

## Union
The union (Vereinigung) contains elements of either set, including shared members.

## Intersection
The intersection (Schnittmenge) keeps only shared members.

## Complement
The complement (Komplement) contains the elements of the surrounding set missing from the chosen set.

## De Morgan's laws
Taking the complement of a union gives the intersection of the complements. Taking the complement of an intersection gives their union.

## Distributive law
The distributive law (Distributivgesetz) lets you apply a union to both sides of an intersection, or an intersection to both sides of a union.

#1. Pick an arbitrary element of the surrounding set.
#2. Translate membership on each side into and, or and negation.
#3. Show that both tests agree. For cancellation with a shared set, separate elements inside that set from those outside it.
''',
  '2.2': r'''
## Negation of comparisons
A negated weak inequality (Ungleichung) becomes strict in the opposite direction. Two unequal real numbers must be ordered one way or the other.

## Negation of implication
A denied implication requires a true condition together with a false conclusion.

$$! \neg(A\Rightarrow B)\iff A\land\neg B $$

#1. Move the negation through the quantifiers as in 1.5.
#2. Replace a denied implication by its failure case.
#3. Replace a denied equality with the two strict alternatives. Keep each variable's domain.
''',
  '2.3': r'''
## Empty set
The empty set (leere Menge) contains no elements. An existence claim says the corresponding set is nonempty.

## Disjoint sets
Disjoint sets (disjunkte Mengen) have an empty intersection.

## Set difference
The difference (Differenzmenge) keeps members of the first set outside the second.

#1. Collect the membership conditions into one set using 2.1.
#2. Translate existence into nonemptiness. Translate a universal implication between memberships into inclusion.
''',
  '2.4': r'''
## Power set
The power set (Potenzmenge) contains every subset, including the empty set and the original set.

#1. Replace membership in a power set by a subset condition.
#2. For an inclusion test, take an arbitrary subset and check each of its members.
#3. For a counterexample try a subset containing one element from each side.
''',
  '2.5': r'''
## Function
A function (Funktion) assigns each input in its domain (Definitionsbereich) exactly one output in the target set (Zielmenge).

## Injectivity
Injectivity (Injektivität) means different inputs have different outputs.

$$! \forall x,y\in A:\ f(x)=f(y)\Rightarrow x=y $$

## Surjectivity
Surjectivity (Surjektivität) means every target has at least one input that reaches it.

$$! \forall y\in B\ \exists x\in A:\ f(x)=y $$

## Bijectivity
A bijection (Bijektion) is both injective and surjective. Every target has exactly one preimage.

#1. Equate two outputs. Derive equal inputs or give two distinct inputs with equal outputs.
#2. Solve $f(x)=y$ for an arbitrary target. Check that the input belongs to the domain.
#3. If that fails, exhibit a missed target. Record both tests separately.
''',
  '2.6': r'''
## Composition
The composition (Verkettung) applies the inner function first. Its output must be a valid input for the outer function.

$$! (g\circ f)(x)=g(f(x)) $$

#1. For injectivity, equate the final values, then use injectivity from the outside in.
#2. For surjectivity, start at a target, choose a preimage under the outer map, then one under the inner map.
#3. To test a converse, try an outer map that fails only outside the inner map's image.
''',
  '3.1': r'''
## Binary relation
A relation (Relation) on a set is a collection of ordered pairs. Draw a pair as an arrow from its first element to its second.

## Reflexivity
Reflexivity (Reflexivität) requires a loop on every element, including isolated elements.

## Symmetry
Symmetry (Symmetrie) requires a return arrow for every arrow.

## Transitivity
Transitivity (Transitivität) requires a direct shortcut for every two-step path.

#1. List all elements and check their loops.
#2. Reverse every listed pair and look for the reverse pair.
#3. Join pairs with matching middle elements and check the shortcut. If there are no such paths, this last test passes.
''',
  '3.2': r'''
## Divisibility
A nonzero integer divides another (Teilbarkeit) if the second is an integer multiple of the first.

## Congruence
Two integers are congruent (kongruent) modulo a positive integer when their difference is divisible by it.

## Equivalence relation
An equivalence relation (Äquivalenzrelation) is reflexive, symmetric and transitive.

## Equivalence class
An equivalence class (Äquivalenzklasse) collects all elements related to one representative.

#1. Use a zero difference for loops and reverse the sign for symmetry.
#2. Add two differences for transitivity.
#3. Group integers by remainder. Choose one representative for each possible remainder.
''',
  '3.3': r'''
## Mathematical induction
Induction (vollständige Induktion) proves a claim for a starting integer and then passes it from each integer to the next.

## Initial case
The initial case (Induktionsanfang) checks the first permitted value directly.

## Induction hypothesis
The hypothesis (Induktionsannahme) temporarily assumes the statement at one arbitrary index.

## Induction step
The step (Induktionsschritt) derives the next case from that assumption.

#1. Check the first sum against its formula.
#2. Write the sum up to $k+1$ as the old sum plus its new term.
#3. Replace only the old sum using the hypothesis. Simplify until the claimed formula has $k+1$ everywhere.
''',
  '3.4': r'''
## Antisymmetry
Antisymmetry (Antisymmetrie) allows arrows in both directions only between equal elements.

## Partial order
A partial order (Halbordnung) is reflexive, antisymmetric and transitive.

#1. Write each divisibility claim as a product with a positive integer.
#2. Multiply the factors along a chain for transitivity. For a return path their product must be one.
#3. Check the criteria for an order and for an equivalence separately.
''',
  '3.5': r'''
## Componentwise order
In a componentwise order (komponentenweise Ordnung), every coordinate must pass its comparison in the same direction.

## Comparability
Two elements are comparable (vergleichbar) if either precedes the other. In a total order (Totalordnung) this works for every pair.

#1. Apply the order tests from 3.4 in each coordinate.
#2. For comparability try increasing the first coordinate and decreasing the second. Test both directions.
''',
  '3.6': r'''
## Induction for inequalities
An inequality (Ungleichung) can pass through an induction step if the previous bound is strong enough for the new target.

#1. Check small values before deciding where to start.
#2. Rewrite the next power as a positive multiple of the previous power.
#3. Substitute the bound and compare it with the new target. If necessary state the first index where both tests work.
''',
  '4.1': r'''
## Recurrence
A recurrence (Rekursion) gives the next term from earlier terms. The starting value fixes which sequence you get.

## Explicit formula
An explicit formula (explizite Formel) gives a term directly from its index.

## Geometric sequence
A geometric sequence (geometrische Folge) multiplies by a fixed factor at each step.

$$! a_n=a_0q^n $$

#1. For a rule $b_{n+1}=qb_n+c$ with $q\ne1$, solve $s=qs+c$.
#2. Subtract $s$ from every term. The shifted sequence is geometric.
#3. Use its starting value $b_0-s$, then add $s$ back. Check the starting value and recurrence.
''',
  '4.2': r'''
## Cardinality
Cardinality (Mächtigkeit) measures set size. A bijection proves equal size even for infinite sets.

## Countable infinity
A countably infinite set (abzählbar unendlich) can be listed by natural numbers without omissions or repeats. Alternate signs to list integers. List reduced fractions by increasing sum of absolute numerator and positive denominator.

## Cartesian product
The Cartesian product (kartesisches Produkt) collects ordered pairs. List each member of a finite second set beside each member of the first list. For a union, interleave the lists and skip duplicates.

## Cantor–Bernstein–Schröder theorem
Injections in both directions prove equal cardinality (Gleichmächtigkeit). The two injections need not undo each other.

#1. Try a direct pairing. Check uniqueness and coverage using 2.5.
#2. Otherwise build one injection in each direction and check both for collisions.
#3. Apply the theorem only after both maps are defined on their entire domains.
''',
  '4.3': r'''
## Fibonacci sequence
In the Fibonacci sequence (Fibonacci-Folge) each new term is the sum of the previous two, starting with zero and one.

## Characteristic equation
The characteristic equation (charakteristische Gleichung) finds powers that obey the same recurrence. Both roots can be used in a linear combination.

$$! r^2=r+1 $$

## Two-step induction
A two-step proof (Induktion mit zwei Vorgängern) needs both starting cases because the recurrence uses two earlier terms.

#1. Check the proposed expression at zero and one.
#2. Add the expressions at the two previous indices.
#3. Factor each root's power and replace one plus the root by its square.
''',
  '4.4': r'''
## Image of a subset
The image set (Bildmenge) of a subset collects the outputs of its members. An injection preserves differences between subsets.

## Diagonal argument
Cantor's diagonal argument (Diagonalargument) constructs a subset missed by a proposed list of all subsets.

$$! D=\{a\in A:a\notin f(a)\} $$

#1. Map each subset through an injection. A member distinguishing two subsets has a unique image.
#2. For a proposed surjection onto the power set, form the diagonal subset.
#3. If $D=f(d)$, membership of $d$ in $D$ contradicts its definition. Singletons give the other injection, so the power set is strictly larger.
''',
  '4.5': r'''
## Finite support
The support (Träger) of a binary sequence records the positions of its ones. Almost everywhere zero here means only finitely many ones.

#1. Encode a finite support by adding distinct powers of two indexed by its positions.
#2. Use singleton supports to prove there are infinitely many sequences.
#3. For unrestricted sequences flip digit $n$ of sequence $n$ on a proposed list. The result differs from each listed sequence.
''',
  '4.6': r'''
## Overlap in induction
An induction step built from two groups needs a shared witness (gemeinsames Element) to transfer a property between them.

#1. Identify exactly where the proof uses an overlap.
#2. Test the transition from one object to two. If the two smaller groups are disjoint, their properties cannot be compared that way.
''',
  '5.1': r'''
## Group
A group (Gruppe) combines elements by one operation. All four tests below must pass.

## Closure
Closure (Abgeschlossenheit) keeps every result inside the set.

## Associativity
Associativity (Assoziativität) lets you move brackets without changing the order.

## Neutral element
An identity (neutrales Element) leaves every element unchanged on both sides.

## Inverse element
An inverse (inverses Element) combines with its partner to give the identity in either order.

#1. Check closure and compare the two bracketings for arbitrary elements.
#2. Solve for one identity that works on both sides for everyone.
#3. Find an inverse inside the set for each element. One failure rules out a group. Still report any identity.
''',
  '5.2': r'''
## Pigeonhole principle
If each of $m$ boxes holds at most $r-1$ objects, one more forces a box to contain at least $r$ (Schubfachprinzip).

$$! m(r-1)+1 $$

## Combination without repetition
An unordered choice (Kombination ohne Wiederholung) of $k$ distinct objects from $n$ ignores their order.

$$! \binom nk=\frac{n!}{k!(n-k)!} $$

## Combination with repetition
With repetition (mit Wiederholung), separate identical marks into groups by flavour. Placing $n-1$ dividers among $k$ marks gives the count.

$$! \binom{n+k-1}{k} $$

#1. For a guarantee, fill each category to one below the threshold and add one.
#2. For scoops, decide if flavours can repeat. Choose the matching count.
#3. For at most two equal scoops out of three, remove the all-equal choices.
''',
  '5.3': r'''
## Subgroup
A subgroup (Untergruppe) is a subset that forms a group under the same operation. It inherits associativity.

#1. Check that the subset contains the identity.
#2. Take arbitrary members $a,b$ and test whether $ab^{-1}$ stays inside. For addition test $a-b$.
#3. If it fails give a specific pair. Otherwise the subgroup test proves the claim.
''',
  '5.4': r'''
## Ring
A ring (Ring) has two closed operations. Addition forms a commutative group (abelsche Gruppe). Multiplication is associative and distributes over addition. This course allows rings without a multiplicative identity.

## Distributive laws
The distributive laws (Distributivgesetze) apply on both sides.

$$! a(b+c)=ab+ac $$

$$! (a+b)c=ac+bc $$

## Additive identity
The additive identity (Nullelement) leaves all elements unchanged under the first operation.

## Additive inverse
The additive inverse (additives Inverses) cancels an element under the first operation.

## Multiplicative identity
The multiplicative identity (Einselement), if present, must work on the left and right.

## Ring test
Use the actual operations given, even when addition means maximum or union.

#1. Check both operations for closure.
#2. Apply 5.1 to the first operation. Record its identity and the inverse of each element. Check commutativity.
#3. Check associativity of the second operation and both distributive laws.
#4. Look for a two-sided multiplicative identity separately. Give a counterexample for each failed classification.

## Field
A field (Körper) is a ring with commutative multiplication, an identity distinct from zero and an inverse for every nonzero element.

## Field test
Only a ring can pass the field test (Körpertest).

#1. Check that multiplication commutes and that the two identities exist and differ.
#2. For arbitrary nonzero $a$, solve $ab=1$. Check that $b$ belongs to the set.
#3. One missing inverse rules out a field even if the ring test passed.
''',
  '5.5': r'''
## Ordered field
An ordered field (angeordneter Körper) has a total order preserved by addition and by multiplication by positive elements.

#1. Split into positive, negative and zero cases.
#2. For a negative element use its positive opposite. Show that its square is the same.
#3. Apply the nonzero case to the multiplicative identity. For two positive factors compare the first with zero and multiply by the second.
''',
  '5.6': r'''
## Product rule
For successive choices (Produktregel), multiply the number of options at each position. A PIN may start with zero.

## Ordered selection
In an ordered selection (Variation), changing positions can change the result. Without repeats each used digit removes one choice.

#1. For unrestricted positions multiply by ten each time.
#2. For distinct digits decrease the factor by one each time.
#3. For exactly two digits choose an unordered pair using 5.2. Count strings over that pair and subtract the two constant strings.
''',
  '5.7': r'''
## Unlabelled groups
Equal-sized groups without names (unbenannte Gruppen) can be exchanged without changing the division.

#1. Choose each team from the people still available.
#2. Multiply successive choices, leaving unused people aside.
#3. For $k$ interchangeable teams divide by $k!$. Different sizes already distinguish teams.
''',
  '6.1': r'''
## Partition
A partition (Partition) splits a set into nonempty, disjoint groups covering every element once.

## Stirling numbers of the second kind
The Stirling number (Stirling-Zahl zweiter Art) counts partitions of distinct objects into exactly $k$ unnamed groups.

$$! S(n,k)=\frac{1}{k!}\sum_{j=0}^k(-1)^{k-j}\binom kj j^n $$

#1. Use the number of occupied boxes as $k$.
#2. Evaluate each term, alternating its sign, add and divide by $k!$.
#3. If empty boxes are allowed, sum over all possible positive numbers of occupied boxes.
''',
  '6.2': r'''
## Prime divisor rule
A prime divisor (Primteiler) of a product divides at least one factor. For a sum, multiples of the prime contribute remainder zero.

#1. Remove terms known to be multiples of the prime when checking remainders.
#2. Factor the remaining expression. Remove factors known to be indivisible by the prime.
#3. State whether nothing remains, divisibility is impossible or a remaining coefficient must be divisible.
''',
  '6.3': r'''
## Stirling recurrence
Distinguish a new element that forms its own block from one joining a previous block (Fallunterscheidung).

$$! S(n,k)=S(n-1,k-1)+kS(n-1,k) $$

#1. Remove the new singleton and count partitions into one fewer group.
#2. Otherwise remove the new member and keep all groups. Count the choices for its return.
#3. Add these disjoint cases.
''',
  '6.4': r'''
## Inclusion–exclusion
The inclusion–exclusion principle (Siebformel) corrects repeated counting in overlapping sets.

#1. Sum the three individual counts.
#2. Subtract each pairwise overlap, including members of all three.
#3. Restore the triple overlap once. Equate the result to the given union and isolate the unknown.
''',
  '6.5': r'''
## Restricted seating
A fixed point (Fixpunkt) here means a student returns to the previous seat. Count forbidden placements by inclusion–exclusion.

#1. Choose $j$ students to stay in their previous seats.
#2. Assign the remaining $m-j$ students distinct seats among $n-j$ seats.
#3. Alternate subtraction and addition starting with all arrangements.

$$! \sum_{j=0}^{m}(-1)^j\binom mj\frac{(n-j)!}{(n-m)!} $$
''',
  '6.6': r'''
## Positional notation
In base $b$ (Stellenwertsystem), positions from the right have weights $1,b,b^2$ and so on.

## Binary system
Binary (Dualsystem) uses the digits zero and one.

## Ternary system
Ternary (Dreiersystem) uses zero through two.

## Base five
Base five (Fünfersystem) uses zero through four.

#1. Divide by the base and note the remainder.
#2. Repeat with the quotient until zero.
#3. Read the remainders backwards. Check by expanding the place values.
''',
  '7.1': r'''
## Complex number
A complex number (komplexe Zahl) has real part $a$ and imaginary part $b$ in $z=a+bi$, where $i^2=-1$.

## Complex conjugate
Conjugation (Konjugation) reflects a point in the real axis.

## Modulus
The modulus (Betrag) is the distance from zero.

$$! |z|=\sqrt{a^2+b^2} $$

## Complex reciprocal
Multiply numerator and denominator by the conjugate (konjugiert komplexe Zahl) to make the denominator real.

$$! z^{-1}=\frac{\bar z}{|z|^2}\quad(z\ne0) $$

## Polar coordinates
Polar coordinates (Polarkoordinaten) describe a nonzero number by radius and angle. Multiplication scales lengths and adds angles.

$$! z=r(\cos\theta+i\sin\theta) $$

#1. Find the modulus and angle using the signs of both components to select the quadrant.
#2. For a power raise the radius to the exponent and multiply the angle by that exponent.
#3. Use cosine and sine to recover the real and imaginary parts.

## Linear factors
A quadratic with roots $u,v$ and leading coefficient one splits into linear factors (Linearfaktoren).

#1. Complete the square by adding the square of half the linear coefficient to both sides.
#2. Take both square roots. For a negative real radicand use $i$ times the root of its absolute value.
#3. Solve for the two roots and write one factor per root.
''',
  '7.2': r'''
## Vector space
A vector space (Vektorraum) allows addition and scaling. In real coordinate space both act component by component.

## Subspace
A subspace (Untervektorraum) contains zero and stays closed under addition and scaling.

#1. Insert the zero vector. Stop if it fails.
#2. Insert a linear combination of two arbitrary members into each defining equation.
#3. Show that every constraint still holds for arbitrary real coefficients.

## Linear combination
A linear combination (Linearkombination) adds scaled vectors. The span (Erzeugnis) consists of all such sums.

## Linear independence
Linear independence (lineare Unabhängigkeit) means only all-zero coefficients give zero.

## Basis
A basis (Basis) is an independent family spanning the entire space.

## Dimension
The dimension (Dimension) counts basis vectors.

#1. Solve the defining equations for dependent coordinates.
#2. Give each free coordinate its own parameter. Collect the vector multiplying each parameter.
#3. Check that these vectors span and are independent. Count them.
''',
  '7.3': r'''
## Complex roots
An nth root (n-te Wurzel) reverses a power. A nonzero number has $n$ distinct roots spaced evenly around a circle.

#1. Use 7.1 to write the target in polar form.
#2. Take the nth root of the radius. Add $2k\pi$ to the angle before dividing by $n$, for $k=0,\ldots,n-1$.
#3. Convert each root to ordinary form and raise it to the nth power to check.
''',
  '7.4': r'''
## Span membership
Membership in the span (Spann) means at least one choice of coefficients produces the target.

#1. Place the proposed vectors in columns and the target on the right.
#2. Solve one equation per coordinate. Inconsistency rules out membership.
#3. For independence use zero as the target. Remove dependent columns while preserving the span.

## Basis extension
Basis extension (Basisergänzung) adds only directions outside the span so far.

#1. Start with the independent part.
#2. Try each standard unit vector. Keep it only when it cannot be formed from previous choices.
#3. Stop at the ambient dimension.
''',
  '7.5': r'''
Use the concepts and methods from sections 7.2, 7.4.
''',
  '7.6': r'''
## Basis theorem
The basis theorem (Basissatz) guarantees a basis for every vector space in the usual setting. In finite dimension all bases have the same size. A spanning family can contain extra vectors.

#1. To test a subfamily extend any proposed zero relation by zero coefficients.
#2. To refute an independence claim try adding a sum of existing vectors.
#3. For a dependent pair solve the nontrivial relation for a vector whose coefficient is nonzero.
''',
  '8.1': r'''
## Polynomial space
The polynomial space (Polynomraum) of degree at most two includes zero. Its standard basis is $1,x,x^2$.

## Coefficient comparison
Coefficient comparison (Koeffizientenvergleich) turns a polynomial equality into one equation per power.

#1. Order terms by power and insert zeros for missing powers.
#2. Write a combination of the proposed polynomials. Match coefficients against the target.
#3. Solve for the weights. Three independent polynomials span this three-dimensional space.
''',
  '8.2': r'''
## Linear map
A linear map (lineare Abbildung) preserves weighted sums.

$$! f(au+bv)=af(u)+bf(v) $$

## Kernel
The kernel (Kern) contains inputs mapped to zero. A linear map is injective exactly when only zero lies there.

## Image
The image (Bild) contains the outputs reached. A map is surjective exactly when its image fills the target space.

## Rank–nullity formula
The dimension formula (Dimensionsformel) splits the dimension of the input space between kernel and image.

$$! \dim\ker f+\dim\operatorname{im}f=\dim U $$

#1. Expand the weighted sum to verify linearity.
#2. Solve $f(v)=0$ and collect independent parameter vectors.
#3. Map the standard basis vectors and keep an independent spanning subset of their images.
#4. Count both bases and check their sum against the input dimension.
''',
  '8.3': r'''
## Intersection of subspaces
The intersection (Schnitt) consists of vectors meeting both sets of constraints.

## Sum of subspaces
The sum (Summe) contains all sums of one vector from each space.

## Direct sum
A direct sum (direkte Summe) gives a unique decomposition because only zero belongs to both spaces.

## Dimension of a sum
Shared directions count only once.

$$! \dim(U+V)=\dim U+\dim V-\dim(U\cap V) $$

#1. Solve both constraint sets at once for the intersection.
#2. Combine the two bases and remove dependent vectors for the sum.
#3. Check dimensions. A zero-dimensional intersection means the sum is direct.
''',
  '8.4': r'''
## Zero-vector test
Every linear map preserves the zero vector (Nullvektor). A translation by a nonzero vector fails this check.

#1. Insert zero. A nonzero output disproves linearity.
#2. If the result is zero, still check weighted sums as in 8.2.
''',
  '8.5': r'''
## Isomorphism
An isomorphism (Isomorphismus) is a bijective linear map. It carries a basis to a basis.

## Inverse map
An inverse map (Umkehrabbildung) takes an output back to its unique input.

#1. Express an arbitrary input in the given basis.
#2. Apply the same weights to the prescribed images.
#3. Solve for the input from an arbitrary output. Check both compositions and evaluate the standard unit vectors.
''',
  '8.6': r'''
## Standard matrix
The standard matrix (Standardmatrix) stores the images of the standard unit vectors as columns. Rows count output coordinates and columns count inputs.

## Matrix product
Matrix multiplication (Matrizenmultiplikation) represents composition. The inner map is on the right.

#1. Check that the inner dimensions agree.
#2. Multiply corresponding entries of a row of the left matrix and a column of the right matrix and sum.
#3. Put this value at their row and column. Repeat for all entries and compare with direct composition.
''',
  '8.7': r'''
## Matrix–vector product
A matrix–vector product (Matrix-Vektor-Produkt) combines columns with the vector entries as weights.

#1. Multiply each column by its corresponding weight.
#2. Add the columns component by component. A unit vector selects one column.
''',
  '8.8': r'''
## Matrix addition
Add matrices (Matrizenaddition) of equal shape entry by entry.

## Scalar multiplication
Scalar multiplication (Skalarmultiplikation) scales every matrix entry by the same number.

## Noncommutativity
Matrix products depend on order (Nichtkommutativität). Even if both products exist they can differ.

#1. Compute both orders using 8.6.
#2. Compare their shapes and matching entries. One mismatch disproves a general commutative law.
''',
  '9.1': r'''
## Representation matrix
A representation matrix (Darstellungsmatrix) records the images of input basis vectors as coordinates in the output basis.

#1. Apply the map to each input basis vector in order.
#2. Express each image in the output basis and put those weights in a column.
#3. Express the input in its own basis before multiplying by this matrix.
''',
  '9.2': r'''
Use the concepts and methods from sections 8.6, 8.7, 8.8.
''',
  '9.3': r'''
Use the concepts and methods from sections 7.4, 9.1.
''',
  '9.4': r'''
## Identity matrix
The identity matrix (Einheitsmatrix) leaves every vector unchanged.

$$! I=\begin{pmatrix}1&0\\0&1\end{pmatrix} $$

## Determinant
The determinant (Determinante) measures signed area scaling. A zero value means the columns collapse into fewer dimensions and the matrix cannot be inverted.

$$! \det\begin{pmatrix}a&b\\c&d\end{pmatrix}=ad-bc $$

## Inverse matrix
The inverse matrix (inverse Matrix) reverses the transformation.

$$! A^{-1}A=AA^{-1}=I $$

## Inversion of a 2×2 matrix
The four entries change places or signs before scaling (Matrixinversion).

#1. Calculate $ad-bc$. Stop if it is zero.
#2. Swap the diagonal entries.
#3. Change the signs of the other entries.
#4. Divide each entry by the determinant.

$$! \begin{pmatrix}a&b\\c&d\end{pmatrix}^{-1}=\frac{1}{ad-bc}\begin{pmatrix}d&-b\\-c&a\end{pmatrix} $$

## Change of basis
A change of basis (Basiswechsel) describes the same vector using different reference directions.

## Change-of-basis matrix
The change-of-basis matrix (Basiswechselmatrix) has the vectors of $B$ as columns in standard coordinates.

$$! P=\begin{pmatrix}\vert&\vert\\b_1&b_2\\\vert&\vert\end{pmatrix} $$

$$! u=P[u]_B $$

## Inverse change-of-basis matrix
The inverse change-of-basis matrix (inverse Basiswechselmatrix) converts standard coordinates back to coordinates in $B$.

## Coordinates of a vector in a basis
The vector coordinates (Vektorkoordinaten) tell you how much of each basis vector builds $u$. Read the weights in basis order.

$$! u=x_1b_1+x_2b_2 $$

$$! [u]_B=\begin{pmatrix}x_1\\x_2\end{pmatrix} $$

## Calculation of vector coordinates in a basis
Use the inverse to find both weights at once.

#1. Write the basis vectors as columns of $P$.
#2. Calculate $P^{-1}$.
#3. Multiply by the vector in standard coordinates.

$$! [u]_B=P^{-1}u $$

#4. Verify the result by checking that $x_1b_1+x_2b_2=u$.
''',
  '9.5': r'''
## Left inverse
A left inverse (Linksinverse) recovers the input. Its existence forces the first map to be injective.

## Right inverse
A right inverse (Rechtsinverse) provides a preimage for every target. Its existence forces the outer map to be surjective.

#1. Start with equal outputs of the first map. Apply its left inverse to both sides.
#2. For an arbitrary target of the outer map, take the first map's output as a preimage.
''',
  '9.6': r'''
## Basis independence of invertibility
Changing coordinates (Basiswechsel) on either side multiplies a representation matrix by invertible matrices. This preserves invertibility.

#1. Let $P$ convert new input coordinates to old ones and $Q$ convert new output coordinates to old ones.
#2. Compose the three conversions to obtain the new matrix.
#3. Reverse the conversions. Each direction expresses one matrix using the other and invertible factors.

$$! A'=Q^{-1}AP,\qquad A=QA'P^{-1} $$
''',
  '10.1': r'''
Use the concepts and methods from sections 8.2, 8.6.
''',
  '10.2': r'''
## Similarity
Similar matrices (ähnliche Matrizen) describe the same map with the same basis change on input and output.

$$! M=P^{-1}AP $$

#1. Use 9.1 to get columns directly in the new basis.
#2. Construct $P$ using 9.4. Compute $AP$ first, then multiply by the inverse on the left.
#3. Compare every column.
''',
  '10.3': r'''
Use the concepts and methods from sections 8.2, 8.6.
''',
  '10.4': r'''
## Square of a matrix sum
The square (Quadrat) of a matrix sum has two ordered cross terms.

$$! (A+B)^2=A^2+AB+BA+B^2 $$

#1. Expand both brackets without changing factor order.
#2. Calculate both cross terms. Replace their sum with twice the first only if they agree.
''',
  '10.5': r'''
Use the concepts and methods from sections 8.6, 9.1.
''',
  '10.6': r'''
## Homogeneous system
A homogeneous system (homogenes Gleichungssystem) has zero on every right-hand side. Its solution space (Lösungsraum) is the kernel of the coefficient matrix.

## Gaussian elimination
Gaussian elimination (Gauß-Verfahren) uses reversible row operations to reveal independent equations.

#1. Choose a nonzero pivot, swapping rows if necessary.
#2. Subtract multiples of its row to clear the entries below. Repeat in the remaining rows.
#3. Assign parameters to nonpivot variables and substitute backwards.
#4. Use one parameter at a time set to one and the others to zero for a basis. Count the parameters.
''',
};
