const logicTheory = <String, String>{
  '1.1': r'''
## Atom
An atom (Atom) is a statement with one truth value, true or false.

## Formula
A formula (Formel) joins atoms with connectives (Junktoren). Negation flips truth. And needs both inputs. Or needs at least one. An implication fails only from true to false.

## Subformula
A subformula (Teilformel) is the complete expression rooted at any node, including an atom and the whole formula.

## Valuation
A valuation (Belegung) gives each different atom one truth value throughout a formula.

## Truth table
A truth table (Wahrheitstafel) lists all valuations. Each additional atom doubles the rows.

## Tautology
A tautology (Tautologie) holds in every row.

## Satisfiability
A satisfiable formula (erfüllbare Formel) holds in at least one row. An unsatisfiable one holds in none.

## Equivalence
Equivalent formulas (äquivalente Formeln) have equal truth values in every row.

#1. Break the expression at its outer connective, repeating down to atoms.
#2. List every valuation and evaluate outwards from the atoms.
#3. Count true rows, record a witness if possible and compare final columns.
''',
  '1.2': r'''
## Truth-teller constraint
In a truth-teller puzzle (Wahrheitsrätsel), an atom represents whether a speaker is truthful. Its value must agree with the statement made.

## Biconditional
The biconditional (Äquivalenzzeichen) tests agreement. Both false also counts as agreement.

#1. Introduce one atom per person.
#2. Translate each utterance without assuming its truth. Link the speaker and utterance by a biconditional.
#3. Keep only assignments satisfying every link. Translate these back into roles.
''',
  '1.3': r'''
## Exclusive or
Exclusive or (exklusives Oder) holds for different inputs. In a chain an odd number of true inputs produces true.

## Contradiction
A contradiction (Widerspruch) cannot be satisfied. Compare a statement with its opposite using the biconditional.

## Formula size
Occurrences (Vorkommen) count repeated atoms separately. Negation has one child and a binary connective has two.

## Structural induction
Structural induction (strukturelle Induktion) proves a claim by the construction of a formula.

#1. Check a single atom.
#2. For negation the number of leaves and binary nodes stays unchanged.
#3. For two subtrees add the leaf counts, then add one joining node to the binary count. Apply the hypotheses.
''',
  '1.4': r'''
## Functional completeness
A set of connectives is functionally complete (funktional vollständig) if it can express every truth function.

#1. Keep each atom unchanged.
#2. Translate the immediate subformulas first. Replace implication with a disjunction involving a negated condition.
#3. Replace remaining forbidden operations by equivalent ones. For a negative result find a property preserved by every allowed operation but violated by the target.

$$! A\lor B\equiv\neg(\neg A\land\neg B) $$
''',
  '2.1': r'''
## Absorption
Absorption (Absorptionsgesetz) removes a redundant condition when one part already decides the result.

## De Morgan's laws
Negating a conjunction or disjunction swaps the operation and negates both parts (De Morgansche Regeln).

#1. Make a column for each inner operation.
#2. Compare the final columns using 1.1.
#3. To transform a longer expression, replace one matching subformula at a time and name the law.
''',
  '2.2': r'''
## Commutativity
Commutativity (Kommutativität) means exchanging the inputs preserves the result.

## Associativity
Associativity (Assoziativität) means moving parentheses preserves the result without moving inputs.

#1. Expand the defined operator on both sides.
#2. For swapping test all input pairs. For brackets test triples.
#3. A single different row disproves the law. Matching every row proves it.
''',
  '2.3': r'''
## Logical consequence
A conclusion follows (logische Folgerung) when every valuation satisfying the premises also satisfies it. With no common premise model the condition holds automatically.

## Countervaluation
A countervaluation (Gegenbelegung) makes all premises true and the conclusion false.

#1. Use the given conditions to constrain the truth table.
#2. Try to force a false conclusion under those conditions.
#3. If the conditions are about whole formulas, supply formulas with the required full columns, not only one row.
''',
  '2.4': r'''
## Joint satisfiability
Joint satisfiability (gemeinsame Erfüllbarkeit) requires one valuation for all formulas. Different pairs may have different witnesses.

#1. List satisfying rows for each formula.
#2. Intersect them pairwise and record a witness for each pair.
#3. Intersect all sets. An empty total intersection rules out a shared model.
''',
  '3.1': r'''
## Literal
A literal (Literal) is an atom or its negation.

## Clause
A clause (Klausel) is a disjunction of literals. One true member suffices.

## Conjunctive normal form
CNF (konjunktive Normalform) joins clauses by and. Every clause must hold.

## Disjunctive normal form
DNF (disjunktive Normalform) joins conjunctions of literals by or. One whole conjunction must hold.

#1. Remove implications and biconditionals.
#2. Push negations down to atoms and cancel double negations.
#3. For CNF distribute or over and. For DNF distribute and over or. Remove repeated literals.
''',
  '3.2': r'''
## Horn clause
A Horn clause (Hornklausel) contains at most one positive literal. Negative literals become prerequisites and the positive literal becomes the conclusion.

## Fact
A positive unit clause is a fact (Fakt) with no prerequisites.

## Goal clause
A clause with only negative literals forbids all its prerequisites being true together (Zielklausel).

## Marking algorithm
The marking algorithm (Markierungsalgorithmus) finds forced truths in a Horn formula.

#1. Mark all facts.
#2. When all prerequisites are marked, mark the conclusion. Repeat until no new mark appears.
#3. If a forbidden set is marked there is no model. Otherwise the marked atoms alone form the least model.
#4. For all models try other assignments of the unmarked atoms and recheck every clause.
''',
  '3.3': r'''
## Rule system
A rule system (Regelsystem) combines conditional statements, required facts and forbidden combinations.

#1. Give each possible event an atom.
#2. Translate each condition with its direction intact. Turn an implication into a clause by negating the premises.
#3. Count positive literals before using 3.2. Translate each surviving valuation into the original events.
''',
  '3.4': r'''
## Uniform assignment
A uniform assignment (einheitliche Belegung) sets all atoms alike. All true satisfies any CNF with a positive literal in each clause.

## Horn model intersection
The intersection (Durchschnitt) of two Horn models is a model. A rule triggered in the intersection was triggered in both originals.

## Polynomial running time
A polynomial bound (polynomielle Laufzeit) limits work by a fixed power of input length.

#1. For a Horn impossibility proof intersect the true atoms of two models and check for failure.
#2. For a CNF tautology inspect every clause for a complementary pair. A clause without one can be falsified.
#3. Pairwise comparisons within clauses need at most quadratic work in the formula length.
''',
  '4.1': r'''
## Sound inference
A sound inference rule (korrekte Schlussregel) preserves truth whenever its premises hold.

#1. Assume the premises and deny the proposed conclusion.
#2. Split on a shared literal being true or false.
#3. Show that both choices violate a premise, or exhibit a countervaluation.
''',
  '4.2': r'''
## Rooted tree
A rooted tree (Wurzelbaum) starts at one root. Path length counts edges. A child lies one edge below its parent.

## Finite branching
Finite branching (endliche Verzweigung) means each node has finitely many children. The tree itself can be infinite.

## König's lemma
An infinite finitely branching rooted tree has an infinite branch (unendlicher Ast).

#1. Check that paths of unbounded length force infinitely many nodes.
#2. At the root choose a child with infinitely many descendants. Finitely many finite subtrees would give only finitely many nodes.
#3. Repeat that choice at each new node.
''',
  '4.3': r'''
## Infinite chain of implications
An infinite formula set (unendliche Formelmenge) needs a single assignment satisfying every link. A true antecedent forces each later value in a forward chain.

#1. Separate the case with no true atom.
#2. Otherwise locate the first true index and propagate along the implications.
#3. Check the boundary and any extra conditions, then show no other pattern can occur.
''',
  '4.4': r'''
## Tree
A tree (Baum) is connected and has no cycle. Between two vertices there is exactly one simple path. A finite tree on $n$ vertices has $n-1$ edges.

## Subtree
A subtree (Teilbaum) is a connected part of a tree. A path infinite in both directions differs from a ray with a first vertex.

#1. Mark the available branching points and degrees.
#2. Trace the required paths without reusing vertices.
#3. For impossibility identify a missing degree, endpoint or infinite direction.
''',
  '5.1': r'''
## Clause set
A clause set (Klauselmenge) represents a conjunction. Repeated literals within a clause appear once.

## Resolvent
Resolution (Resolution) combines two clauses containing opposite versions of one atom. The result is the resolvent (Resolvente).

## Empty clause
The empty clause (leere Klausel) is always false. An empty set of clauses has no demands and is true.

#1. Convert the input to CNF as in 3.1.
#2. Choose a complementary pair from different clauses, remove just that pair and join the remaining literals.
#3. Repeat with new clauses. An empty clause proves inconsistency. For finite propositional saturation without it, look for a model.
''',
  '5.2': r'''
## Resolution refutation
A refutation (Widerlegung) proves a goal by ruling out every counterexample.

#1. Negate a validity claim. For entailment keep every premise and add the negated conclusion.
#2. Form the clause set and apply 5.1.
#3. Record parent clauses for each step. The empty clause closes the proof.
''',
  '5.3': r'''
## Clause coverage
A partial assignment (Teilbelegung) suffices when it makes one literal in every clause true. The same atom cannot be assigned both values.

## Resolution size
The size of a resolution derivation (Beweislänge) depends on the clauses available and the new clauses needed.

#1. Look for consistent literal choices covering every clause.
#2. If only a complementary pair is offered across clauses, try separate opposing unit clauses.
#3. For a size bound count possible distinct clauses of the allowed width, excluding repetitions.
''',
  '5.4': r'''
## Soundness of a rule variant
A proposed resolution step is sound (korrekt) if every common model of its parent clauses satisfies the proposed child.

#1. Write the proposed child precisely, including deletions.
#2. Force all its literals false. Try to make both parents true.
#3. An assignment that succeeds refutes the step. Otherwise explain why the parents cannot both hold.
''',
  '6.1': r'''
## Semantic tableau
A tableau (Baumkalkül) lists conditions that must hold together on each branch.

## Branching rule
A conjunction adds both parts to one branch. A disjunction creates alternatives (Verzweigung).

## Closed branch
A branch closes (geschlossener Ast) when it contains a literal and its opposite. A fully expanded open branch supplies a valuation.

#1. Translate the conditions and place them at the root.
#2. Expand conjunctions and push negations inwards before splitting alternatives.
#3. Close contradictions. Read the remaining choices from every complete open branch.
''',
  '6.2': r'''
## Tableau refutation
For a tableau proof (Tableaubeweis), each open branch would be a counterexample.

#1. Start with the negated claim and any premises.
#2. Use 6.1 on every branch.
#3. All branches must close for a proof. Otherwise give a valuation from a completed open branch.
''',
  '6.3': r'''
## Binary relation
A relation (Relation) lists ordered pairs as arrows.

## Reflexivity
Reflexivity (Reflexivität) requires a loop on every element.

## Symmetry
Symmetry (Symmetrie) requires a return arrow.

## Transitivity
Transitivity (Transitivität) demands a shortcut for two consecutive arrows.

## Circularity
Circularity (Zirkularität) requires a return to the start after two steps.

## Equivalence relation
An equivalence relation (Äquivalenzrelation) is reflexive, symmetric and transitive.

#1. List loops, reverse pairs and every two-step path.
#2. Test the required direction of each third arrow. To derive symmetry from circularity, use a loop as one step.
#3. For an equivalence proof derive all three conditions. Repeat closure checks after adding missing pairs.
''',
  '6.4': r'''
## Equivalence class
An equivalence class (Äquivalenzklasse) contains exactly the elements related to a representative. Distinct classes cannot overlap.

#1. Check 6.3 before listing classes.
#2. Fix a representative and solve the relation for all possible partners.
#3. Choose new representatives only outside known classes. Verify coverage and disjointness.
''',
  '7.1': r'''
## Term
A term (Term) names an object using a variable, constant or function applied to terms.

## Predicate
A predicate (Prädikat) applied to terms produces a truth-valued atomic formula.

## Interpretation
An interpretation (Interpretation) gives a nonempty universe and meanings for constants, functions and predicates.

## Matrix
The matrix (Matrix) is the quantifier-free part of a formula in prefix form. For a syntactic matrix obtained by deleting quantifiers retain the remaining connectives and parentheses.

#1. List terms from the inside out, including function arguments.
#2. List complete predicate applications and then each larger subformula including quantified parts.
#3. Remove the specified quantifiers for the matrix. Evaluate functions before predicates.
''',
  '7.2': r'''
## Universal quantifier
The universal quantifier (Allquantor) requires success at every element. One failure suffices to refute it.

## Existential quantifier
The existential quantifier (Existenzquantor) needs a single witness.

## Model
A structure satisfying a sentence is its model (Modell).

#1. Evaluate atomic relations in the given universe.
#2. For each outer choice test the inner quantifier by finding a witness or checking all elements.
#3. Combine the results in the stated order. Report a failing element or the required witnesses.
''',
  '7.3': r'''
## Scope
Scope (Geltungsbereich) tells which occurrences of a variable a quantifier binds. An occurrence outside its binder is free (frei).

## Witness dependence
A witness (Zeuge) may depend on earlier universal choices. A witness chosen first must serve every later choice.

#1. Write down which variables each witness may use.
#2. Build a two-element relation where different inputs need different witnesses.
#3. Check both formulas completely on the same structure. Opposite results disprove equivalence.
''',
  '7.4': r'''
## Domain size
A lower bound on universe size (Mindestgröße) requires distinct witnesses. Pairwise inequalities need one comparison per unordered pair.

$$! \binom n2=\frac{n(n-1)}2 $$

## Distinction without equality
Incompatible predicate descriptions (Prädikatsmuster) cannot hold of the same object.

#1. Choose enough distinct truth patterns for the requested size.
#2. Require a witness for each pattern and bind every variable.
#3. Prove no object can satisfy two patterns and give a structure realizing all of them.
''',
  '8.1': r'''
## Quantifier duality
Quantifier negation (Quantorennegation) exchanges universal and existential quantifiers and negates the body.

$$! \neg\exists x\,P(x)\equiv\forall x\,\neg P(x) $$

#1. Push the negation through one quantifier at a time.
#2. Apply De Morgan's laws from 2.1 and cancel double negations.
#3. Compare binding and parentheses after every line.
''',
  '8.2': r'''
## Prenex form
Prenex normal form (Pränexnormalform) puts all quantifiers before the matrix. Rename bound variables apart first.

## Skolem constant
An existential choice with no preceding universal variable can be replaced by a fresh constant (Skolemkonstante).

## Skolem function
A Skolem function (Skolemfunktion) supplies a witness from earlier universal inputs. The change preserves satisfiability, not necessarily logical equivalence.

#1. Remove implication and push negation inward. Rename each binder uniquely.
#2. Move quantifiers to the front without capturing free variables.
#3. Replace each existential variable throughout its scope with a fresh constant or function of preceding universal variables.
#4. Remove the existential binders and convert the matrix to CNF.
''',
  '8.3': r'''
## Positive formula
A positive formula (positive Formel) here builds on atoms using only and, or and the two quantifiers. Uniform predicate interpretations make structural proofs possible.

#1. Choose a one-element domain. Interpret every predicate as empty and every function by the only possible output.
#2. Prove by structural induction that each permitted construction preserves falsity here.
#3. Repeat with all predicates full for satisfiability. Check whether function terms change the argument.
''',
  '8.4': r'''
## Bound-variable renaming
Renaming (Umbenennung) changes one binder and only its bound occurrences to a fresh name.

## Quantifier movement
A quantifier may cross an independent part under the matching law only when it binds no free occurrence there (Nebenbedingung).

#1. Mark all free occurrences and rename conflicting binders.
#2. Replace implications by disjunctions. Apply 8.1 for any negated quantifier.
#3. Move one quantifier at a time, checking independence before each move.
''',
  '9.1': r'''
## Substitution
A substitution (Substitution) consistently replaces variables by terms.

## Unification
Unification (Unifikation) finds a substitution making two expressions identical. An occurs check (Vorkommenstest) rejects a variable inside its own proposed replacement.

## First-order resolution
Predicate resolution (Prädikatenresolution) combines complementary literals after unifying their arguments.

#1. Prepare clauses using 8.2 and give different clauses fresh variable names.
#2. Match predicate names and arities. Equate corresponding arguments and decompose equal function symbols.
#3. Substitute consistently throughout both clauses. Reject clashes and cyclic terms.
#4. Remove the matched pair, combine the rest and continue. An empty clause proves inconsistency.
''',
  '9.2': r'''
## Countermodel
A countermodel (Gegenmodell) is a structure where the claim fails. One suffices to disprove validity.

#1. Negate the claim and simplify quantifiers using 8.1.
#2. Try a small nonempty domain. Specify every predicate and function used.
#3. Verify every quantified condition. If refuting by resolution instead, derive the empty clause from the negation.
''',
  '9.3': r'''
## Self-reference
A reflexive occurrence (Selbstbezug) repeats a variable in two argument places. In a universal rule the variable may also denote the rule's own subject.

#1. Choose one argument order and translate each rule consistently.
#2. Substitute the subject for the object in a universal rule.
#3. Compare the positive and negative requirements for that same pair. Use 9.1 to derive any contradiction.
''',
  '9.4': r'''
## Identity
Equality (Identität) means two terms name the same object. Different constants can denote that object.

## Herbrand universe
The Herbrand universe (Herbrand-Universum) contains all ground terms built from constants and functions. Add a fresh constant if none exists.

#1. Translate the premises and add the negation of the claimed equality.
#2. Resolve the predicate literals and substitute equal terms where permitted. A term cannot differ from itself.
#3. Enumerate ground terms by increasing depth. Without positive-arity functions the constants suffice.
''',
  '10.1': r'''
Use the concepts and methods from sections 8.2, 9.1, 9.2.
''',
  '10.2': r'''
## Kripke frame
A frame (Kripke-Rahmen) specifies worlds and an accessibility relation. A model adds the atoms true at each world.

## Necessity
Box (Notwendigkeit) requires its body at every reachable successor.

## Possibility
Diamond (Möglichkeit) requires at least one reachable witness.

#1. Identify whether later means the next time or every strictly later time according to the given relation.
#2. Translate always with box and sometime with diamond over those successors.
#3. Nest operators in spoken order. Keep the current world separate unless it has a self-loop.
''',
  '10.3': r'''
## World evaluation
A truth set (Wahrheitsmenge) collects exactly the worlds satisfying a formula. At a world with no successors every box is true and every diamond false.

#1. List successors for each world, including loops.
#2. Mark worlds for the innermost formula first.
#3. For a diamond keep worlds with a marked successor. For a box keep worlds whose successors are all marked. Repeat outwards.
''',
  '10.4': r'''
## Frame validity
A formula is valid on a frame (Rahmengültigkeit) if it holds at every world under every valuation.

## Reflexive frame
In a reflexive frame (reflexiver Rahmen), each world sees itself.

## Symmetric frame
A symmetric frame (symmetrischer Rahmen) contains the reverse of each edge.

#1. Assume the antecedent at an arbitrary world.
#2. Trace the edges required by the conclusion. Identify the property supplying each edge.
#3. For failure draw a small frame missing that edge and assign atoms so that the implication fails.
''',
  '11.1': r'''
## Modal rank
Modal rank (Modalgrad) counts maximum nesting of modal operators, regardless of how many occur on other branches.

#1. Assign zero to each atom. Negation leaves rank unchanged.
#2. At a binary connective take the larger rank.
#3. Add one at each box or diamond. Read the value at the root.
''',
  '11.2': r'''
## Labelled tableau
A modal tableau (modales Tableau) labels each formula by its world. Opposite literals close a branch only at the same world.

## Diamond rule
A diamond needs a successor satisfying its body. Separate diamonds can have different witnesses.

## Box rule
A box sends its body to every successor of its world, including successors added later.

#1. Expand the ordinary connectives at the current world.
#2. Create witnesses for diamonds and record the accessibility edges.
#3. Apply every box along every relevant edge. Recheck boxes after new edges.
#4. Close local contradictions and read a model from a complete open branch.
''',
  '11.3': r'''
Use the concepts and methods from sections 6.2, 10.4, 11.2.
''',
  '11.4': r'''
## Transitive frame
In a transitive frame (transitiver Rahmen) consecutive edges require a shortcut. A box therefore constrains successors of successors too.

#1. Negate the proposed validity claim. First test it on a plain two-edge path.
#2. For the transitive case add the required shortcut or pass each box along with its body to successors.
#3. Reapply the tableau rules. Check whether the formerly open branch now closes.
''',
};
