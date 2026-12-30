// How to solve the exercise with the same number, step by step.
const Map<String, String> formalLogicApproaches = {
  '1.1': r'''
1. Write a column for every atom and a row for every valuation: $2^{n}$ rows for $n$ atoms.

2. Add one column for each subformula, from the smallest to the whole formula.

3. Read the last column: only 1 means valid, at least one 1 means satisfiable, only 0 means unsatisfiable.
''',
  '1.2': r'''
1. Give every simple statement its own letter and write down what it means.

2. Translate sentence by sentence. "$A$ only if $B$" is $A \Rightarrow B$, "$A$ if $B$" is $B \Rightarrow A$.

3. If someone who always lies or always tells the truth says $S$, write $A \Leftrightarrow S$. Then look for the rows in which all formulas are true.
''',
  '1.3': r'''
1. Draw the syntax tree: the main connective on top, the atoms at the bottom.

2. Every node is one occurrence of a subformula. Cross out repeated ones to count the different ones.

3. For a chain of $\oplus$, count the true operands: it is true exactly when their number is odd.
''',
  '1.4': r'''
1. To show that a set is complete, write $\neg$ and $\land$, or $\neg$ and $\lor$, with its connectives.

2. Check each of these formulas with a small truth table.

3. To show that it is not complete, find a property that all its formulas share, for example "true if all atoms are true", and a formula without it.
''',
  '2.1': r'''
1. Replace $P \Rightarrow Q$ by $\neg P \lor Q$ and move negations inwards with De Morgan.

2. Take out common parts with the distributive law, then use $Q \land \neg Q \equiv 0$ and $Q \lor \neg Q \equiv 1$.

3. Name the law at each step, and test one valuation at the end as a check.
''',
  '2.2': r'''
1. For commutativity compare $P \circ Q$ with $Q \circ P$. Only the rows with $P \ne Q$ matter.

2. For associativity compare $(P \circ Q) \circ R$ with $P \circ (Q \circ R)$ in all 8 rows.

3. One row with different values refutes the property. To prove it, all rows must agree.
''',
  '2.3': r'''
1. Assume that all premises are true and the conclusion is false.

2. Work out which values this forces.

3. If you get a contradiction, the conclusion follows. If a valuation is left over, it is a countermodel.
''',
  '2.4': r'''
1. Start with the formulas that force a value, such as single literals.

2. Put these values into the remaining formulas and repeat.

3. If all formulas become true, you have a common model. If one becomes false without any free choice, they are not jointly satisfiable.
''',
  '3.1': r'''
1. Remove $\Rightarrow$ and $\Leftrightarrow$, then move all negations to the atoms.

2. For the CNF distribute $\lor$ over $\land$, for the DNF distribute $\land$ over $\lor$.

3. Check the shape: a CNF is an AND of ORs, a DNF is an OR of ANDs.
''',
  '3.2': r'''
1. Write each clause as a fact, a rule or a constraint without a positive literal.

2. Mark all facts. Mark the conclusion of a rule as soon as all its premises are marked. Repeat until nothing changes.

3. If all atoms of a constraint are marked, the formula is unsatisfiable. If not, set exactly the marked atoms to true.
''',
  '3.3': r'''
1. Give each condition and each result a letter.

2. Turn "if $A$ and $B$, then $C$" into $\neg A \lor \neg B \lor C$, and "never $A$ and $B$ together" into $\neg A \lor \neg B$.

3. Count the positive literals. With at most one in every clause you can use the marking algorithm.
''',
  '3.4': r'''
1. For a DNF go through the terms one by one.

2. Cross out every term that contains an atom and its negation.

3. If a term is left, set its literals to true. This valuation satisfies the whole DNF.
''',
  '4.1': r'''
1. Write down what it means that the conclusion is false.

2. Try to make all premises true at the same time.

3. If this is impossible, the rule is sound. If it works, the valuation shows that the rule is not sound.
''',
  '4.2': r'''
1. Check that the tree is infinite.

2. Check that every single node has only finitely many children.

3. Only if both hold, use König's lemma: there is an infinite branch. If one fails, the lemma says nothing.
''',
  '4.3': r'''
1. Write out the first three or four formulas of the set.

2. Look what a value of $P_{1}$ forces for $P_{2}$, then for $P_{3}$, and guess the pattern.

3. Prove by induction that every model has the pattern, and check that each such valuation satisfies all formulas.
''',
  '4.4': r'''
1. Compare simple numbers first: vertices, edges, the largest degree and the longest path.

2. If the small tree needs more of one of them, it cannot be a subtree.

3. If nothing speaks against it, name for each vertex its partner and check that every edge goes to an edge.
''',
  '5.1': r'''
1. Write the CNF as a set of clauses and number them.

2. Choose two clauses with $P$ and $\neg P$, remove this one pair and join the rest. Prefer short clauses.

3. Stop at the empty clause (unsatisfiable), or when no new clause appears (satisfiable).
''',
  '5.2': r'''
1. To show that $H$ is valid, start with $\neg H$. To show that it follows from premises, take the premises and $\neg H$.

2. Turn everything into clauses.

3. Derive the empty clause. Then there is no counterexample, so the claim is true.
''',
  '5.3': r'''
1. Look for unit clauses. Set their literals to true.

2. Delete the clauses that are now true, and remove the false literals from the others.

3. To bound the steps, count the possible clauses: every atom is positive, negative or missing, so there are at most $3^{n}$.
''',
  '5.4': r'''
1. Write down the parent clauses and the clause that the rule derives.

2. Look for a valuation that makes both parents true and the derived clause false.

3. If there is one, the rule is not sound. If not, prove it by the value of the removed atom.
''',
  '6.1': r'''
1. Write the formula at the top. Expand conjunctions first, because they do not split the branch.

2. Split the branch for each disjunction. Read $P \Rightarrow Q$ as $\neg P \lor Q$.

3. Close every branch with $P$ and $\neg P$. The literals of a finished open branch give a model.
''',
  '6.2': r'''
1. Start with the negation of the claim. For a consequence, add the premises.

2. Expand all formulas as usual.

3. If all branches close, the claim is valid. An open branch gives the valuation that refutes it.
''',
  '6.3': r'''
1. Reflexive: check that $(x,x)$ is there for every element.

2. Symmetric: look for the reversed pair of every pair.

3. Transitive: for all $(x,y)$ and $(y,z)$ look for $(x,z)$. One missing pair refutes the property.
''',
  '6.4': r'''
1. Prove reflexive, symmetric and transitive, each with arbitrary elements.

2. If one fails, give elements that show it, and stop.

3. For the classes take one element, collect everything related to it, and go on with an element that is not used yet.
''',
  '7.1': r'''
1. Name the universe, then the meaning of every constant, function and predicate.

2. Work out the terms from the inside to the outside. Each gives an element.

3. Then check whether the predicate holds for these elements.
''',
  '7.2': r'''
1. Read the quantifiers from left to right.

2. For $\forall x$ go through all elements, for $\exists y$ look for one that works. A table with a row for each $x$ helps.

3. For a true $\exists$ name the element. For a false $\forall$ name the element for which it fails.
''',
  '7.3': r'''
1. Say the sentence in words: may $y$ depend on $x$, or must one $y$ work for all $x$?

2. Test both orders in a universe with two elements.

3. To show that two sentences are not equivalent, give one structure in which only one of them is true.
''',
  '7.4': r'''
1. At least $n$: write $n$ times $\exists$ and say that all pairs are different. That needs $\binom{n}{2}$ inequalities.

2. At most $n$: write $\forall$ for $n+1$ variables and say that two of them are equal.

3. Exactly $n$: join both with $\land$.
''',
  '8.1': r'''
1. Replace $\Rightarrow$ by $\neg$ and $\lor$.

2. Move each negation inwards. $\neg \forall$ becomes $\exists \neg$, and $\neg \exists$ becomes $\forall \neg$.

3. Remember which quantifier fits which connective: $\forall$ can be split over $\land$, $\exists$ over $\lor$.
''',
  '8.2': r'''
1. Rename the variables so that every quantifier has its own, and bring all quantifiers to the front.

2. Go from left to right. For each $\exists$ note the universal variables before it.

3. Replace the variable by a new function of exactly these variables, or by a new constant if there are none.
''',
  '8.3': r'''
1. Start with a universe of one element. Take a second one only if the formula asks for different objects.

2. Choose the predicates so that the formula becomes true. This shows that it is satisfiable.

3. Look for a second structure in which it is false. This shows that it is not valid.
''',
  '8.4': r'''
1. Mark for each variable the quantifier that binds it. What is left is free.

2. Rename bound variables that appear twice.

3. Move the quantifiers outwards. From the left side of $\Rightarrow$, $\forall$ turns into $\exists$ and $\exists$ into $\forall$.
''',
  '9.1': r'''
1. Give the two clauses different variables.

2. Compare the literals from left to right. At the first difference replace a variable by the other term, everywhere. This fails if the variable occurs in that term.

3. Put the substitution into both clauses, remove the pair and join the rest.
''',
  '9.2': r'''
1. Look for a counterexample with one or two elements first.

2. If you do not find one, negate the sentence, bring it into Skolem form and write the clauses.

3. Derive the empty clause to show that the sentence is valid.
''',
  '9.3': r'''
1. Choose the predicates, with one place for each object that they speak about.

2. "All $A$ are $B$" needs $\forall$ with $\Rightarrow$, "some $A$ is $B$" needs $\exists$ with $\land$, "no $A$ is $B$" is $\forall x \, (A(x) \Rightarrow \neg B(x))$.

3. Add the negation of the question, write clauses and resolve.
''',
  '9.4': r'''
1. For the Herbrand universe start with the constants, or with a new one if there are none.

2. Apply every function to everything found so far, and repeat.

3. With an equation $s = t$ you may replace $s$ by $t$ in any literal. Do this until two literals contradict each other.
''',
  '10.1': r'''
1. Try a universe of one element, where every function has only one possible value.

2. If two literals contradict each other there, take one more element and separate them.

3. Check every part of the formula in your structure. If no size works, look for a contradiction by resolution.
''',
  '10.2': r'''
1. Say what a world is and which worlds it can reach.

2. Translate "always" and "in every case" to $\Box$, "at some time" and "possibly" to $\diamond$.

3. Build nested phrases from the outside to the inside: "always possible again" is $\Box \diamond$.
''',
  '10.3': r'''
1. Write down the successors of each world.

2. Make a table with a row for each world and a column for each subformula, the innermost first.

3. $\Box F$ needs $F$ at all successors, $\diamond F$ at one of them. Without successors $\Box F$ is true and $\diamond F$ is false.
''',
  '10.4': r'''
1. To refute a formula, build a small frame: a world without a successor, one with a loop, or two worlds.

2. Make the left side of $\Rightarrow$ true and the right side false at one world.

3. To prove it on a class of frames, take any world and use the property of the class for the edges.
''',
  '11.1': r'''
1. Give every atom the rank 0.

2. Go outwards: $\neg$ changes nothing, $\land$, $\lor$ and $\Rightarrow$ take the larger rank, $\Box$ and $\diamond$ add 1.

3. The rank of the whole formula is the number at the outermost operator.
''',
  '11.2': r'''
1. Write the world in front of every formula and expand $\land$ and $\lor$ first.

2. For each $\diamond F$ at $w$ make a new successor of $w$ with $F$.

3. Put the content of every $\Box$ at $w$ into all successors of $w$. A branch closes only if $P$ and $\neg P$ stand at the same world.
''',
  '11.3': r'''
1. Negate the formula. For $F \Rightarrow G$ write $F$ and $\neg G$ at the same world.

2. Turn $\neg \Box$ into $\diamond \neg$ and $\neg \diamond$ into $\Box \neg$.

3. Build the tableau. If all branches close, the formula is valid. An open branch is a counterexample.
''',
  '11.4': r'''
1. Draw the edges and add every shortcut: with $w \to u$ and $u \to v$ also $w \to v$. Repeat until nothing is missing.

2. In a tableau for transitive frames, a $\Box$ at $w$ also applies to the successors of its successors.

3. To refute a formula on all frames, use a chain $w \to u \to v$ without the shortcut.
''',
};
