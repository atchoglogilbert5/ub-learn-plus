import 'package:flutter/material.dart';

void main() => runApp(const MathsReader());

class MathsReader extends StatelessWidget {
  const MathsReader({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'UB Learn Plus',
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff38bdf8),
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xff081321),
    ),
    home: const ReadingScreen(),
  );
}

class Topic {
  final String title, body;
  const Topic(this.title, this.body);
}
class Sheet {
  final String title;
  final List<Topic> topics;
  const Sheet(this.title, this.topics);
}

class ReadingScreen extends StatefulWidget {
  const ReadingScreen({super.key});
  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  static const blue = Color(0xff38bdf8);
  final ScrollController _scroll = ScrollController();
  late final List<GlobalKey> _sheetKeys =
      List.generate(sheets.length, (_) => GlobalKey());
  double _progress = 0;
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_updateProgress);
    _scheduleUpdate();
  }

  void _updateProgress() {
    if (!mounted || !_scroll.hasClients) return;
    final p = _scroll.position;
    if (!p.hasContentDimensions) return;
    final extent = p.maxScrollExtent - p.minScrollExtent;
    final next = extent <= 0
        ? 1.0
        : ((p.pixels - p.minScrollExtent) / extent).clamp(0.0, 1.0).toDouble();
    if (next != _progress) setState(() => _progress = next);
  }

  void _scheduleUpdate() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      _updateProgress();
    });
  }

  void _jump(int index) {
    final context = _sheetKeys[index].currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(context,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      alignment: 0,
    );
  }

  @override
  void dispose() {
    _scroll.removeListener(_updateProgress);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final percent = (_progress * 100).round();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Fixed header: only the reading area below it scrolls.
            Material(
              color: const Color(0xff102238),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(children: [
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('UB LEARN PLUS',
                        style: TextStyle(color: blue, fontSize: 11,
                          fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                      const SizedBox(height: 4),
                      Text('Mathematik I', style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      const Text('Übungsblätter 1–10 · Theory',
                        style: TextStyle(color: Color(0xffa5b9d1), fontSize: 13)),
                    ],
                  )),
                  PopupMenuButton<int>(
                    tooltip: 'Jump to a sheet',
                    icon: const Icon(Icons.menu_book_rounded, color: blue),
                    onSelected: _jump,
                    itemBuilder: (_) => List.generate(sheets.length, (i) =>
                      PopupMenuItem(value: i, child: Text('Blatt ${i+1} · ${sheets[i].title}'))),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    label: 'Reading position, $percent percent',
                    child: SizedBox(
                      height: 66, width: 66,
                      child: Stack(alignment: Alignment.center, children: [
                        SizedBox.expand(child: CircularProgressIndicator(
                          value: _progress, strokeWidth: 5.5,
                          strokeCap: StrokeCap.round,
                          backgroundColor: const Color(0xff29435f),
                          valueColor: AlwaysStoppedAnimation(
                            percent == 100 ? const Color(0xff34d399) : blue),
                        )),
                        Text('$percent%', style: TextStyle(
                          color: percent == 100 ? const Color(0xff34d399) : blue,
                          fontWeight: FontWeight.w800, fontSize: 17)),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
            Expanded(
              child: NotificationListener<ScrollMetricsNotification>(
                onNotification: (_) { _scheduleUpdate(); return false; },
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < sheets.length; i++) ...[
                            Container(
                              key: _sheetKeys[i],
                              padding: const EdgeInsets.fromLTRB(18, 19, 18, 19),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                gradient: const LinearGradient(colors: [
                                  Color(0xff153958), Color(0xff102338)]),
                                border: Border.all(color: const Color(0xff28547a)),
                              ),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('ÜBUNGSBLATT ${i+1}',
                                  style: const TextStyle(color: blue, fontWeight: FontWeight.w800,
                                    letterSpacing: 1.4, fontSize: 12)),
                                const SizedBox(height: 8),
                                Text(sheets[i].title, style: const TextStyle(
                                  color: Color(0xffe6f4ff), fontSize: 25, fontWeight: FontWeight.w800)),
                              ]),
                            ),
                            for (var j = 0; j < sheets[i].topics.length; j++)
                              _TopicView(topic: sheets[i].topics[j], number: '${i+1}.${j+1}'),
                            const SizedBox(height: 28),
                          ],
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 22),
                            child: Column(children: [
                              Icon(Icons.flag_rounded, color: Color(0xff38bdf8), size: 38),
                              SizedBox(height: 12),
                              Text('End of the theory reader',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                              Text('Übungsblätter 1–10', style: TextStyle(color: Color(0xffa5b9d1))),
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicView extends StatelessWidget {
  final Topic topic;
  final String number;
  const _TopicView({required this.topic, required this.number});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 23, bottom: 4),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(number, style: const TextStyle(color: Color(0xff38bdf8),
        fontWeight: FontWeight.w700, letterSpacing: 1.0)),
      const SizedBox(height: 5),
      Text(topic.title, style: const TextStyle(fontSize: 21,
        fontWeight: FontWeight.w700, color: Color(0xffe8f4ff))),
      const SizedBox(height: 11),
      for (final paragraph in topic.body.split('\n\n'))
        Padding(padding: const EdgeInsets.only(bottom: 12),
          child: SelectableText(paragraph, style: const TextStyle(
            fontSize: 16, height: 1.65, color: Color(0xffc7d9ed)))),
      const Divider(color: Color(0xff203a52), height: 20),
    ]),
  );
}

// English theory aligned to the saved topic overview (sheets 1–8)
// and the original worksheets for sheets 9–10. No quizzes or exercises.
const List<Sheet> sheets = [
  Sheet('Logic and proofs', [
    Topic('Logical equivalence', '''A statement has exactly one truth value, true (1) or false (0). An open predicate such as x > 2 becomes a statement after x is specified or quantified. Negation ¬ reverses truth; ∧ is true only when both inputs are true; ∨ is inclusive OR and is true when at least one is true.

A ⇒ B fails only when A is true and B is false. A ⇔ B is true when both have the same truth value. To compare compound expressions, make one row for every assignment (2ⁿ rows for n variables), calculate intermediate columns from the innermost parentheses outward, then compare the final columns. Equivalence requires agreement in every row.

Double negation gives ¬¬A ≡ A. De Morgan's laws give ¬(A ∧ B) ≡ ¬A ∨ ¬B and ¬(A ∨ B) ≡ ¬A ∧ ¬B.'''),
    Topic('Implication and contraposition', '''A ⇒ B and its converse B ⇒ A are generally different. A wet road, for instance, need not imply rain. The contrapositive ¬B ⇒ ¬A, however, is equivalent to A ⇒ B. Modus ponens derives B from A and A ⇒ B; modus tollens derives ¬A from ¬B and A ⇒ B.

A truth table can distinguish a statement from its converse, while a counterexample needs only one assignment on which they differ. In a proof by contradiction, assume the negation of the desired conclusion and derive an impossibility.'''),
    Topic('Mathematical proofs', '''A universal statement requires a proof for an arbitrary element of its domain; one counterexample disproves it. An even integer is 2k and an odd integer is 2k+1 for an integer k. For consecutive integers n and n+1, exactly one is even, so their product is even.

A prime is an integer greater than 1 with no positive divisors except 1 and itself. To disprove a universal claim of primality, find a value that gives a composite number and exhibit a nontrivial factor. Numerical examples alone never establish an unrestricted universal claim.'''),
    Topic('Testing implications', '''An implication is violated precisely by A ∧ ¬B. When testing a rule of the form “if a card has property A on one face, it has property B on the other,” inspect cards showing A or ¬B. A card showing B or ¬A does not itself threaten the rule.

This is why the relevant cases are the premise being true and the conclusion being false, rather than all cards matching either positive property. It is the same idea underlying the truth table for implication.'''),
    Topic('Quantifiers and their negation', '''∀ means “for every” and ∃ means “there exists.” Domains matter: ∀x ∈ M means every member of M. With a relation p(a,b), ∀b∃a p(a,b) allows a different a for each b, whereas ∃a∀b p(a,b) requires a single a that works for all b.

To negate a quantified statement, replace ∀ with ∃ and ∃ with ∀ in order, and negate the innermost proposition. For example, ¬∀x∃y P(x,y) ≡ ∃x∀y ¬P(x,y). Distinguish “no object works for all” from “some object fails for at least one.”'''),
    Topic('Tautologies', '''A tautology is true for every truth assignment; a contradiction is always false, and a contingency has both true and false rows. Proofs may use truth tables or deduction.

In a nested implication, assume its premise and show its conclusion. From A ⇒ (B ⇒ C) and A ⇒ B, assuming A yields both B ⇒ C and B, hence C. Proof by cases handles A ∨ B by proving the conclusion separately from A and from B.'''),
  ]),
  Sheet('Sets, quantifiers and functions', [
    Topic('Set operations', '''A ⊆ M means every member of A lies in M. A ∪ B contains elements from either set; A ∩ B contains elements in both; Aᶜ = M ∖ A. To prove set equality, show x belongs to the left-hand side exactly when it belongs to the right-hand side, or prove both inclusions.

De Morgan: (A ∪ B)ᶜ = Aᶜ ∩ Bᶜ and (A ∩ B)ᶜ = Aᶜ ∪ Bᶜ. Intersection and union distribute over each other. When two unions and two intersections with a common A agree, split into cases x ∈ A and x ∉ A.'''),
    Topic('Quantifier negation', '''Negation swaps universal and existential quantifiers. Reverse inequalities correctly: ¬(x ≥ 0) means x < 0; ¬(x = 2) can be written x < 2 or x > 2 over an ordered set. Keep the order of quantifiers while switching their types.

To negate P ⇒ Q, retain P and negate Q, joining them with AND. This matters when an implication occurs inside nested quantified statements.'''),
    Topic('Set logic', '''The logical formula ∃x(x ∈ A ∧ x ∈ B) means A ∩ B is nonempty. The statement ∀x(x ∈ A ⇒ x ∉ B) means the sets are disjoint. A witness in A but outside B is equivalent to A ∖ B ≠ ∅.

A universal implication about elements of A ∩ B belonging to C means A ∩ B ⊆ C. Translate predicates by identifying exactly the set of elements satisfying them.'''),
    Topic('Power sets', '''The power set P(A) is the set of all subsets of A. Both ∅ and A are members of P(A), and a finite n-element set has precisely 2ⁿ subsets because each element can be included or excluded.

Membership and inclusion have different types: x ∈ A says x is an element; {x} ⊆ A says its singleton is a subset. P(A) ⊆ P(B) exactly when A ⊆ B. P(A ∩ B) = P(A) ∩ P(B), but the corresponding union identity need not hold.'''),
    Topic('Function properties', '''A function f:A→B assigns each input exactly one output. The domain is A, codomain B, and image f(A) is the subset actually reached. Injective means equal outputs imply equal inputs. Surjective means every codomain element has a preimage. Bijective means both.

An injectivity proof starts with f(x)=f(y) and derives x=y. To prove surjectivity, choose an arbitrary y in the codomain and show a suitable x in the domain exists. A function has an inverse on its full codomain precisely when bijective.'''),
    Topic('Function composition', '''For f:A→B and g:B→C, (g∘f)(x)=g(f(x)). Read compositions from right to left. Composition is associative but generally not commutative. Identity maps satisfy f∘id_A=f and id_B∘f=f.

Composing injective functions preserves injectivity; composing surjective functions preserves surjectivity. If both are bijective, (g∘f)⁻¹=f⁻¹∘g⁻¹. Always check that domains and codomains match.'''),
  ]),
  Sheet('Relations and induction', [
    Topic('Properties of relations', '''A binary relation on A is a subset of A×A. Reflexive means xRx; symmetric means xRy ⇒ yRx; antisymmetric means xRy and yRx ⇒ x=y; transitive means xRy and yRz ⇒ xRz.

Properties must be verified for arbitrary elements. A counterexample to any required universal condition disproves that property. Antisymmetry does not mean the relation must be asymmetric: equal elements may be related both ways.'''),
    Topic('Equivalence relations', '''An equivalence relation is reflexive, symmetric and transitive. The equivalence class [a] consists of every x satisfying xRa. Classes are nonempty, equal or disjoint, and their union is the entire set: they form a partition.

For congruence modulo m, aRb means m divides a−b. Reflexivity follows from m|0, symmetry from closure under negation, and transitivity from closure under adding multiples of m.'''),
    Topic('Mathematical induction', '''To prove P(n) for all integers n≥n₀: establish P(n₀); assume P(k) for arbitrary k≥n₀; use the hypothesis to derive P(k+1). The induction hypothesis is a temporary assumption, not the desired conclusion.

For sums, rewrite the sum up to k+1 as the sum up to k plus the new term. For divisibility, rewrite the next expression as a multiple of the previous expression plus a term whose divisibility is known.'''),
    Topic('Divisibility and order', '''For positive integers a,b, a divides b means b=ak for some integer k. Divisibility is reflexive and transitive. On positive integers it is antisymmetric because a|b and b|a imply a=b.

A partial order satisfies reflexivity, antisymmetry and transitivity. It is total only if every pair is comparable. Divisibility is generally not total: two distinct primes do not divide one another.'''),
    Topic('Product order', '''On a product A×B, a coordinatewise partial order is defined by (a,b)≤(c,d) exactly when a≤c and b≤d. Its order properties follow coordinate by coordinate from the component orders.

It need not be total: one pair can have a smaller first coordinate and a larger second coordinate. Lexicographic order instead checks the first unequal coordinate, so with total component orders it is total.'''),
    Topic('Induction for inequalities', '''Induction applies to inequalities as well as equalities. Multiplying an inequality by a positive number preserves its direction; adding equal terms also preserves it. To prove an exponential bound, express a^(k+1)=a·a^k and use the hypothesis when a>0.

After applying the hypothesis, establish explicitly that the resulting bound reaches the desired next expression. A stronger bound sometimes makes the induction step easier, but its base case must also hold.'''),
  ]),
  Sheet('Sequences and countability', [
    Topic('Recursively defined sequences', '''A sequence is a function from an integer index set to a set of values. A recursive definition provides initial values and a rule expressing later values in terms of earlier ones. An explicit formula gives the nth value directly.

To establish an explicit formula, verify the required starting values and substitute it in the recursion. To derive properties, use ordinary induction for a one-step recursion and strong induction or multiple initial cases when more than one earlier term is required.'''),
    Topic('Countability', '''A set is countably infinite if it admits a bijection with the natural numbers. At most countable includes finite sets as well. A listing is sufficient for countability when every element eventually appears; duplicates can be discarded.

The integers can be listed by alternating nonnegative and negative values. Pairs of natural numbers can be enumerated diagonally by increasing sum. Countable unions of countable sets and finite products of countable sets are countable.'''),
    Topic('Fibonacci sequence', '''With F₀=0 and F₁=1, Fibonacci numbers satisfy Fₙ₊₂=Fₙ₊₁+Fₙ. Identities involving the sequence often require using the same recurrence on both sides or proving two initial cases.

For sums, express Fₖ as Fₖ₊₂−Fₖ₊₁ and observe telescoping cancellation. When indexing differently, check initial values carefully: changing the starting convention changes formula offsets.'''),
    Topic('Cantor’s theorem', '''For every set A, its power set P(A) has strictly larger cardinality than A. The singleton map a↦{a} is injective. To exclude a surjection f:A→P(A), consider D={a∈A | a∉f(a)}.

If D=f(d), then d∈D precisely when d∉D, a contradiction. This diagonal construction works even for infinite sets and shows why no enumeration can list all subsets of the natural numbers.'''),
    Topic('Finitely supported functions', '''A function on a countable domain has finite support when it is nonzero at only finitely many inputs. Its data can be described by a finite list of input-value pairs.

If the possible nonzero values are countable, each fixed-length list belongs to a finite product of countable sets. Taking the union over all possible finite lengths remains countable. This reasoning does not apply to arbitrary functions with infinitely many nonzero values.'''),
    Topic('Common induction errors', '''The step P(k)⇒P(k+1) must work for every k from the proven base onward. A proof can fail because an overlap is empty in the first step, because the hypothesis is used beyond its valid range, or because it assumes the statement it needs to prove.

Check the first transition explicitly, distinguish the base case from the hypothesis, and verify that each algebraic transformation preserves the assumptions of the theorem.'''),
  ]),
  Sheet('Algebraic structures and counting', [
    Topic('Groups', '''A group (G,*) is a set with a closed associative operation, an identity e, and an inverse for every element. If the operation is also commutative, the group is abelian. Closure means a*b remains in G.

The neutral element and inverses are unique. In additive notation, identity is 0 and inverse is −a; in multiplicative notation, identity is 1 and inverse is a⁻¹. Always identify which operation is being used before checking the axioms.'''),
    Topic('Combinatorics', '''The addition principle applies to disjoint alternatives; the multiplication principle applies to successive choices. Ordering and repetition determine the correct formula: permutations of n distinct objects number n!, ordered samples of k distinct objects number n!/(n−k)!, and unordered samples number C(n,k)=n!/[k!(n−k)!].

If repetition is allowed and each of k positions has n choices, there are nᵏ sequences. Dividing by k! is valid only when each unordered choice is counted exactly k! times.'''),
    Topic('Subgroups', '''A subgroup H of G is a subset that forms a group with the same operation. The subgroup criterion says H is a subgroup if it is nonempty and xy⁻¹∈H for every x,y∈H; in additive notation, x−y∈H.

The criterion implies identity, inverses and closure, while associativity is inherited. A subset may be closed under the operation but lack inverse elements, so closure alone is not sufficient.'''),
    Topic('Rings', '''A ring has addition and multiplication. Under addition it forms an abelian group; multiplication is associative; and multiplication distributes over addition. A ring may have multiplicative identity and may be commutative, depending on the stated convention.

A zero divisor is a nonzero element a with ab=0 for some nonzero b. A unit is an element with a multiplicative inverse. In modular arithmetic, an element modulo n is a unit exactly when its greatest common divisor with n is 1.'''),
    Topic('Ordered fields', '''A field has commutative addition and multiplication, with multiplicative inverses for all nonzero elements, and the distributive law. An ordered field has a compatible total order: inequalities are preserved by adding the same term and by multiplication by positive terms.

Every square is nonnegative in an ordered field. Hence a field containing an element i with i²=−1 cannot admit such an order. This distinguishes ℝ from ℂ even though both are fields.'''),
    Topic('PIN counting', '''A PIN is a sequence, not an ordinary integer, so an initial zero is allowed unless the problem says otherwise. With ten digits and k positions, unrestricted PINs number 10ᵏ. Without repetition, multiply 10·9·… through k factors.

For exactly r different digits, first choose the distinct digits and then count onto assignments of the k positions to those r digits, so every chosen digit appears. Distinguish “exactly” from “at most” and use disjoint cases or inclusion–exclusion.'''),
    Topic('Team selection', '''A team normally has no internal ordering, so choose k people from n with C(n,k). If roles are distinct, assignments are ordered. Selecting disjoint teams requires reducing the available pool after the first selection.

For two labeled teams of sizes r and s, the count is C(n,r)C(n−r,s). If the teams are indistinguishable and have equal size, divide by 2! to remove the exchange symmetry. Restrictions can be handled by sorting into disjoint cases.'''),
  ]),
  Sheet('Advanced combinatorics and number theory', [
    Topic('Stirling numbers of the second kind', '''S(n,k) counts partitions of n distinct objects into k nonempty unlabeled blocks. Unlike ordinary choices, all objects must be assigned, and the blocks themselves have no names.

Boundary values include S(0,0)=1, S(n,1)=1 for n≥1, S(n,n)=1, and S(n,k)=0 when k>n. The number of onto functions to a labeled k-element set is k!S(n,k), because the blocks can be labeled in k! ways.'''),
    Topic('Prime divisibility', '''Euclid’s lemma says that if a prime p divides ab, then p divides a or p divides b. Its primality assumption matters: a composite divisor can divide a product without dividing either factor.

The fundamental theorem of arithmetic gives unique prime factorization of positive integers greater than 1. To compare divisibility, compare the nonnegative prime exponents; gcd takes their minima and lcm their maxima.'''),
    Topic('Stirling recursion', '''To partition n distinct objects into k nonempty blocks, inspect a distinguished object. If its block is a singleton, partition the remaining n−1 elements into k−1 blocks. Otherwise partition the others into k blocks and insert the distinguished object into any one of them.

The disjoint cases yield S(n,k)=S(n−1,k−1)+kS(n−1,k). Boundary values let the recurrence generate the full table.'''),
    Topic('Inclusion–exclusion', '''Simple addition overcounts overlapping events. For two finite sets, |A∪B|=|A|+|B|−|A∩B|. For three sets, subtract all pairwise intersections and add back the triple intersection.

The general rule alternates signs by intersection size. To count configurations satisfying none of several forbidden properties, subtract the union of forbidden events from the total; repeated overlaps are corrected automatically.'''),
    Topic('Derangements', '''A derangement is a permutation π of n elements with π(i)≠i for all i. A fixed point is an element left in its original position. For a chosen set of k fixed points, the remaining n−k elements can be permuted in (n−k)! ways.

Inclusion–exclusion gives Dₙ=n! Σₖ₌₀ⁿ (−1)ᵏ/k!. Equivalently, Dₙ=(n−1)(Dₙ₋₁+Dₙ₋₂), with D₀=1 and D₁=0. Distinguish no fixed points from at least one fixed point.'''),
    Topic('Positional numeral systems', '''In base b≥2, digits are integers from 0 to b−1. The digit string dₖ…d₀ represents Σ dᵢbⁱ. Leading zeros change the representation's length but not its value.

To convert a nonnegative integer to base b, repeatedly divide by b, record each remainder, and read the remainders in reverse order. To convert back, multiply each digit by its positional weight. Divisibility properties can often be inferred from powers of the base modulo a divisor.'''),
  ]),
  Sheet('Complex numbers and vector spaces', [
    Topic('Complex numbers', '''A complex number is z=a+bi with a,b∈ℝ and i²=−1. Addition is componentwise; multiplication expands with i² replaced by −1. The conjugate is z̄=a−bi, and |z|²=z z̄=a²+b².

For z≠0, z⁻¹=z̄/|z|². In polar form z=r(cos θ+i sin θ), multiplication multiplies moduli and adds arguments. Arguments are defined modulo 2π.'''),
    Topic('Vector subspaces', '''A vector space is a set with vector addition and scalar multiplication satisfying the vector-space axioms. A subset U of a vector space V is a subspace exactly when it contains zero and is closed under addition and scalar multiplication.

Equivalently, a nonempty U is a subspace if αu+βv∈U for every u,v∈U and every scalar α,β. A homogeneous linear equation defines a subspace; a nonhomogeneous equation generally does not because zero fails.'''),
    Topic('Complex equations', '''Quadratic equations over ℂ can be solved with the usual quadratic formula, allowing square roots of negative real numbers. A real-coefficient polynomial has conjugate pairs of nonreal roots.

For zⁿ=w≠0, write w=r e^(iθ). The roots have modulus r^(1/n) and arguments (θ+2πk)/n for k=0,…,n−1. These n distinct roots are evenly spaced on a circle. To express them in Cartesian form, use the cosine and sine of each argument.'''),
    Topic('Linear span', '''The span of vectors v₁,…,vₖ is the set of all linear combinations α₁v₁+…+αₖvₖ. It is the smallest subspace containing those vectors. Membership of a vector w is equivalent to the existence of coefficients with Σαᵢvᵢ=w.

Place the generators as columns in a matrix and solve Ax=w. A consistent system proves w lies in the span; an inconsistent system proves it does not.'''),
    Topic('Linear independence', '''Vectors v₁,…,vₖ are linearly independent when Σαᵢvᵢ=0 forces every coefficient to vanish. A nontrivial solution means dependence. Equivalently, in a dependent finite list at least one vector is a combination of the others.

Gaussian elimination on the matrix of columns detects independence: every column must be a pivot column. A set of more than n vectors in an n-dimensional space is necessarily dependent.'''),
    Topic('Basis and dimension', '''A basis is a linearly independent spanning set. Each vector has a unique coordinate representation in an ordered basis. Dimension is the number of vectors in any basis of a finite-dimensional space.

To find a basis from spanning vectors, discard dependent vectors; pivot columns in the original matrix provide a basis of its column span. To find a basis of a homogeneous solution space, parametrize the free variables and read off independent direction vectors.'''),
  ]),
  Sheet('Bases, dimensions and linear maps', [
    Topic('Basis changes in polynomial spaces', '''The space P₂ of polynomials of degree at most two has standard basis (1,x,x²). The coordinate vector of a+bx+cx² is (a,b,c) in that basis. Other bases give different coordinate vectors for the same polynomial.

To determine coordinates in an ordered basis B=(p₁,p₂,p₃), solve c₁p₁+c₂p₂+c₃p₃=p by comparing coefficients. A basis-change matrix has the new basis vectors expressed in the receiving coordinate system as its columns.'''),
    Topic('Dimension formula for subspaces', '''For finite-dimensional subspaces U,W of V, the dimension formula is dim(U+W)=dim U+dim W−dim(U∩W). The intersection's dimension is subtracted because common directions otherwise appear twice.

To find a basis of U+W, combine spanning lists and retain independent vectors. For U∩W, equate a linear combination of a basis of U with a combination of a basis of W and solve for common vectors.'''),
    Topic('Subspace operations', '''The intersection U∩W is always a subspace. The sum U+W={u+w | u∈U,w∈W} is the smallest subspace containing both U and W. The union U∪W is a subspace exactly when one is contained in the other.

A sum is direct, written U⊕W, when U∩W={0}. In that case the expression v=u+w in the sum is unique and the dimensions add without subtraction.'''),
    Topic('Linearity criterion', '''A map f:V→W over a field K is linear if f(αu+βv)=αf(u)+βf(v) for all vectors and scalars. Equivalently it preserves addition and scalar multiplication. Every linear map sends zero to zero.

Component formulas consisting only of homogeneous linear combinations are linear. A constant offset, product of variables, or nonlinear power can destroy linearity. One failed test suffices to disprove linearity; finitely many successful examples do not prove it.'''),
    Topic('Isomorphisms', '''An isomorphism is a bijective linear map. It preserves vector addition, scalar multiplication, linear independence, spanning and dimension. A linear inverse of an isomorphism is again linear.

Finite-dimensional vector spaces over the same field are isomorphic exactly when their dimensions agree. Given ordered bases of equal length, sending each basis vector of the domain to the corresponding codomain basis vector defines an isomorphism.'''),
    Topic('Representation matrices', '''For f:V→W and ordered bases B=(b₁,…,bₙ), C=(c₁,…,cₘ), the representation matrix has columns [f(bⱼ)]_C. Writing M for that representation matrix, its defining property is [f(v)]_C=M[v]_B.

In standard bases, substitute each standard unit vector into f and use the resulting output as a column. For a nonstandard codomain basis, solve for the coordinates of each output; placing raw standard coordinates in the matrix would be incorrect.'''),
    Topic('Matrix–vector multiplication', '''An m×n matrix maps an n-component coordinate vector to an m-component vector. The ith output entry is the dot product of the ith row with the input vector.

Equivalently, Av is a linear combination of A's columns weighted by the entries of v. This viewpoint explains why the column span equals the image of the associated linear map.'''),
    Topic('Matrix arithmetic', '''Matrices of equal shape add componentwise and may be multiplied by scalars. A product AB exists when columns of A equal rows of B, and (AB)ᵢⱼ=ΣₖAᵢₖBₖⱼ.

Matrix multiplication is associative and distributive but not generally commutative. The identity matrix is neutral for a compatible product; a square matrix is invertible when it has a two-sided inverse.'''),
  ]),
  Sheet('Representation matrices and basis changes', [
    Topic('Matrices in different domain and codomain bases', '''For a linear f:U→V, ordered bases B of U and C of V determine M_C←B(f). Compute f(bⱼ) in ordinary coordinates, express that result in C, and use those coordinate vectors as the matrix columns.

If P_B and P_C have the basis vectors as columns in standard coordinates and A represents f in standard bases, then M_C←B=P_C⁻¹ A P_B. The right factor converts domain coordinates to standard; the left factor converts output coordinates into C. For a vector u given in standard coordinates, first compute [u]_B=P_B⁻¹u, then multiply by M.'''),
    Topic('Matrix products and composition', '''For f_A(x)=Ax and f_B(x)=Bx, the composition f_A∘f_B maps x to A(Bx)=(AB)x. The rightmost map acts first. AB and BA need not be equal.

If domain and codomain coordinates differ, the intermediate basis must match: M_D←C(g) M_C←B(f) represents g∘f from B to D. Otherwise insert the necessary basis conversion.'''),
    Topic('An operator in one chosen basis', '''A linear endomorphism f:V→V acts on the same vector space at input and output. In a basis B its representation is P_B⁻¹ A P_B. One may compute it directly by taking f(b₁),f(b₂),… and expressing each in B.

The resulting matrix need not look like the standard matrix, but both encode the same linear map. When a basis vector is mapped to a scalar multiple of itself, the corresponding column has just that coefficient in its own row.'''),
    Topic('Coordinate conversion and inverse matrices', '''P_B converts B-coordinates to standard coordinates, because u=P_B[u]_B. The inverse P_B⁻¹ converts standard coordinates back to B: [u]_B=P_B⁻¹u. The columns of P_B are the basis vectors.

For a 2×2 matrix [[a,b],[c,d]], the inverse is (1/(ad−bc))[[d,−b],[−c,a]] provided ad−bc≠0. Equivalently solve P_Bc=u by Gaussian elimination.'''),
    Topic('One-sided inverse maps', '''If g∘f=id_U, then f is injective: f(x)=f(y) implies g(f(x))=g(f(y)), hence x=y. The map g is surjective: every u∈U equals g(f(u)) and thus has a preimage in V.

A left inverse forces injectivity, and a right inverse forces surjectivity. In equal finite dimensions, injectivity and surjectivity are equivalent for linear maps.'''),
    Topic('Basis independence of invertibility', '''Invertibility is a property of the linear map, not the particular bases used to describe it. If two representation matrices describe the same map, they are related by invertible coordinate-change matrices on the left and right.

Specifically, M_C′←B′ = S_C′←C M_C←B S_B←B′. A matrix product with invertible outer factors is invertible exactly when the middle matrix is invertible. This statement concerns square representation matrices for maps between equal-dimensional spaces.'''),
  ]),
  Sheet('Kernels, images and matrix applications', [
    Topic('Kernel, image and rank–nullity', '''For f:U→V linear, ker f={u∈U|f(u)=0}, and im f={f(u)|u∈U}. Both are subspaces, of U and V respectively. For a matrix A, the kernel is the solution space Ax=0. The image is the column span.

Row reduce A to parametrize its homogeneous solutions; one vector per free variable gives a kernel basis. To obtain an image basis, use the pivot columns from the ORIGINAL matrix (not from the reduced matrix). Rank–nullity states dim ker f + dim im f = dim U. The dimension on the right is the domain dimension, which may differ from the codomain dimension.'''),
    Topic('Change of basis for an endomorphism', '''Let A be the standard matrix of f:V→V, and let P have the B-basis vectors as columns. Then the matrix of f in B is P⁻¹AP. This is a similarity transformation.

Read it from right to left: convert B-coordinates into standard coordinates, apply A, then convert the result back to B. The formula can be checked directly by computing f on each basis vector, then expressing each image in B.'''),
    Topic('Rank and nullity in practice', '''Rank equals the number of pivots after Gaussian elimination and equals the dimension of the image. Nullity is the number of free variables and equals the dimension of the kernel.

If rows or columns are dependent, the rank is below the maximal possible value. A linear f is injective precisely when ker f={0}; it is surjective precisely when rank equals the codomain dimension. For an n-column matrix, rank + nullity = n.'''),
    Topic('Squares of matrix sums', '''Distributivity gives (A+B)²=A²+AB+BA+B². The scalar identity A²+2AB+B² does not generally carry over to matrices because AB may differ from BA.

For square matrices, the two expressions agree exactly when AB=BA. Always preserve the order of multiplication while expanding, and check dimensions before adding terms.'''),
    Topic('Composing maps of different dimensions', '''For f:ℝⁿ→ℝᵐ and g:ℝᵐ→ℝᵖ, their standard matrices F and G have shapes m×n and p×m. The composition g∘f has matrix GF of shape p×n.

To find these matrices, evaluate each map on standard unit vectors or read off the coefficients of its homogeneous coordinate formulas. Multiplication order follows function composition from right to left.'''),
    Topic('Homogeneous linear systems', '''A homogeneous system Ax=0 is always consistent because x=0 is a solution. Row reduction preserves its solution set. Choose a parameter for each free variable, express dependent variables in terms of them, and write x as a linear combination of parameter direction vectors.

These direction vectors give a basis of the solution space: each parameter is independently selectable and appears explicitly in its own free coordinate. Its dimension equals the number of free variables, n−rank A. Redundant equations do not change the solution space.'''),
  ]),
];
