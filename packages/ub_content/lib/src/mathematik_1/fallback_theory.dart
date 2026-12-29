const Map<String,String> generalFallback = {
  '1.4':'An implication is a conditional statement with a premise and conclusion. It fails only if the premise is true and the conclusion is false.',
  '2.2':'Negation reverses the truth of a statement. Quantifiers indicate whether a property applies to every object or at least one object.',
  '3.3':'Mathematical induction establishes claims indexed by natural numbers. The base case starts the chain; the induction step propagates it.',
  '3.6':'An inequality expresses an order between two numbers. Adding the same value preserves order; multiplication by a positive value preserves order.',
  '4.6':'A proof is valid only when each inference follows from its hypotheses. An induction proof requires every transition from its starting index onward.',
  '5.6':'A PIN is an ordered sequence of digits. Repetition means the same digit is permitted in several positions.',
  '5.7':'A team is an unordered subset. Labeled teams have distinct identities; unlabeled teams are distinguishable only by their members.',
  '6.3':'A partition is a collection of nonempty pairwise disjoint blocks covering a set. Stirling numbers of the second kind count these partitions.',
  '7.3':r"A root of a polynomial is a value making it zero. Every nonzero complex number has a positive modulus and an argument defined modulo $2\pi$.",
  '9.5':'A left inverse is a map that undoes a function when applied after it. A right inverse undoes a function when applied before it.',
  '10.3':'Rank is the dimension of a linear map’s image; nullity is the dimension of its kernel.',
};

const Map<String,String> targetedFallback = {
  '2.4':'Translate every claim about power sets into statements about subsets. To disprove an identity, test small disjoint singleton sets and the empty set.',
  '2.6':'Use the definitions with arbitrary inputs and outputs. In a composition, work from the outer equation to the inner function for injectivity; construct preimages in reverse order for surjectivity.',
  '3.4':'Prove order properties using integer factors. To disprove symmetry or totality, choose two small positive integers with the required failure.',
  '3.5':'Check order properties in each coordinate separately. For noncomparability, choose two vectors ordered in opposite directions in their two components.',
  '5.1':'Test closure, associativity, identity and inverses one at a time. One failed axiom is sufficient to reject a group.',
  '5.4':'First check the additive abelian group, then multiplication, then both distributive laws. A field also needs an identity and multiplicative inverses for all nonzero elements.',
  '5.5':'Use order compatibility and the field axioms; split into positive, zero and negative cases when proving nonnegativity of squares.',
  '8.5':'Find a candidate inverse, verify both compositions are identities, and use linearity of the original map. Alternatively show both spaces have equal finite dimension and show injectivity.',
  '8.7':'Multiply each row of the matrix with the input column. Applying the matrix to a standard unit vector extracts the corresponding column.',
  '8.8':'For matrix addition, compare dimensions and add matching entries. For multiplication, form row-column dot products and preserve operand order.',
  '9.5':'Apply the left inverse to an assumed output equality. To prove surjectivity of the left inverse, choose the original function value as a preimage.',
};
