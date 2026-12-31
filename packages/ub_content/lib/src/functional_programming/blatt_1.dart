import '../script.dart';

final blatt1 = ScriptSheet('Sets, lambdas and first functions', [
  lesson('1.1', 'Sets and relations', general: r'''
## Set
A set (Menge) lists distinct objects without order. Use braces for a short list and a rule for a whole family.

## Cartesian product
The Cartesian product (kartesisches Produkt) consists of all ordered pairs, one choice from each set.

## Relation
A relation (Relation) selects pairs satisfying a condition. An absolute difference accepts either order.

## Transitivity
Transitivity (Transitivität) requires a shortcut whenever two pairs share a middle value.

#1. Name the allowed numbers. List finite choices or write a generating expression and its range.
#2. For a pair condition, specify both variables and their restriction.
#3. Assume the relation holds from a to b and b to c. Derive a to c or find a triple that breaks the rule.
''', example: (r'''
Write the set of odd natural numbers below 10 by listing it and by a rule. Is $<$ on the integers transitive?
''', r'''
Listing gives $\{1,3,5,7,9\}$, a rule gives $\{n\in\mathbb{N} : n<10 \land n \text{ odd}\}$.

The relation $<$ is transitive: from $x<y$ and $y<z$ follows $x<z$.
'''), workedVersion: 'b', worked: (r'''
a) Write the following sets in mathematical set notation.

(1) The set of the different hours on the face of a clock

(2) The set of all cube numbers

(3) The set of all pairs of integers whose values have exactly the sum 10

b) Examine whether the following relations are transitive and give short reasons for your answers.

(1) $(x,y)\in S_1$ exactly when $x>y$

(2) $(x,y)\in S_2$ exactly when $|x-y|\le 1$

(3) $(x,y)\in S_3$ exactly when $x-y$ is even
''', r'''
a) (1) The set is small, so its elements can be listed. The dots stand for the numbers in between.

$$ \{1,2,3,\ldots,12\} $$

(2) Cubes are built from natural numbers, so describe how each element is built.

$$ \{n^3 : n\in\mathbb{N}\} $$

(3) One element is a pair of integers, so it comes from $\mathbb{Z}\times\mathbb{Z}$. The condition is the sum.

$$ \{(x,y)\in\mathbb{Z}\times\mathbb{Z} : x+y=10\} $$

b) (1) Transitive. If $x>y$ and $y>z$, then also $x>z$.

(2) Not transitive. Choose $x=1$, $y=2$, $z=3$: both steps have distance 1, but $|1-3|=2$ is too large.

(3) Transitive. Let $x-y=2k$ and $y-z=2m$ with integers $k,m$. Adding both equations gives an even number again.

$$ x-z=(x-y)+(y-z)=2(k+m) $$
'''), english: r'''
a) Write the following sets in mathematical set notation.

(1) The set of the different numbers of dots on a die

(2) The set of all square numbers

(3) The set of all pairs of integers whose values differ by exactly 3

b) Examine whether the following relations are transitive and give short reasons for your answers.

(1) $(x,y)\in R_1$ exactly when $x\le y$

(2) $(x,y)\in R_2$ exactly when $x\ne y$

(3) $(x,y)\in R_3$ exactly when $x$ is divisible by $y$ without remainder
''', worksheet: ('Aufgabe 1', r'''
a) Geben Sie folgende Mengen in mathematischer Mengenschreibweise an.

(1) Die Menge der verschiedenen Augenzahlen eines Würfel

(2) Die Menge aller Quadratzahlen

(3) Die Menge aller Paare ganzer Zahlen, deren Werte sich um genau 3 unterscheiden

b) Untersuchen Sie die folgenden Relationen auf Transitivität und begründen Sie Ihre Antworten kurz.

(1) $(x,y)\in R_1$ genau dann, wenn $x\le y$

(2) $(x,y)\in R_2$ genau dann, wenn $x\ne y$

(3) $(x,y)\in R_3$ genau dann, wenn $x$ durch $y$ ohne Rest teilbar ist
''')),

  lesson('1.2', 'Lambda expressions', general: r'''
## Lambda expression
A lambda expression (Lambda-Ausdruck) gives an unnamed function. In Haskell `\x -> x + 1` takes an input and adds one.

## Bound variable
A bound variable (gebundene Variable) gets its value from the enclosing parameter.

## Free variable
A free variable (freie Variable) keeps its meaning from outside the expression.

## Currying
Currying (Curryfizierung) takes one argument at a time. A function can return another function waiting for the next argument.

#1. Copy the formal parameters in their original order after the backslash.
#2. Put the body after the arrow. Keep any free names unchanged.
#3. For nested lambdas add one binder per argument. Check the scope of each name.
''', example: (r'''
Write $f(x)=3x$ and $g(x,y)=x-y$ as lambda expressions and in Haskell.
''', r'''
As lambda expressions: $\lambda x\to 3x$ and $\lambda x\to(\lambda y\to x-y)$.

```ghci
ghci> (\x -> 3 * x) 5
15
ghci> (\x y -> x - y) 9 4
5
```
'''), worked: (r'''
Write as lambda expressions: $f(x)=5-x$, $f(z)=z\cdot a^2$, $f(x,y)=2x-y$ and $f(a,b,c)=(a-b)\cdot c$.
''', r'''
Step 1 — One parameter $x$ and body $5-x$.

$$ \lambda x\to 5-x $$

Step 2 — Only $z$ is listed in the brackets, so $a$ is a free variable and gets no $\lambda$.

$$ \lambda z\to z\cdot a^2 $$

Step 3 — Two parameters, so two lambdas are nested. The outer one takes $x$.

$$ \lambda x\to(\lambda y\to 2x-y) $$

Step 4 — Three parameters in the order $a$, $b$, $c$.

$$ \lambda a\to(\lambda b\to(\lambda c\to(a-b)\cdot c)) $$

Step 5 — Test the last two in GHCi with small numbers: $2\cdot 5-1=9$ and $(7-3)\cdot 2=8$.

```ghci
ghci> (\x -> (\y -> 2*x - y)) 5 1
9
ghci> (\a b c -> (a - b) * c) 7 3 2
8
```

Conclusion: the names in the brackets become lambdas in the same order, everything else in the body stays as it is.
'''), english: r'''
Write the following functions as lambda expressions:

(1) $f(x)=x+2$

(2) $f(y)=y+x^2$

(3) $f(x,y)=y+3x$

(4) $f(x,y,z)=(x+y)\cdot(z-x)$
''', worksheet: ('Aufgabe 2', r'''
Schreiben Sie die folgenden Funktionen als Lambda-Ausdrücke:

(1) $f(x)=x+2$

(2) $f(y)=y+x^2$

(3) $f(x,y)=y+3x$

(4) $f(x,y,z)=(x+y)\cdot(z-x)$
''')),

  lesson('1.3', 'Function application', general: r'''
## Function application
Application (Funktionsanwendung) supplies an argument. `f x y` means `(f x) y`.

## Beta reduction
A beta reduction (Beta-Reduktion) replaces the bound occurrences of a parameter by its argument.

## Variable capture
Capture (Variablenbindung) happens if a free name in the argument becomes bound by an inner lambda. Rename that inner parameter first.

## Normal form
A normal form (Normalform) has no remaining reducible applications.

#1. Find a lambda with an argument. Mark the occurrences bound by that lambda.
#2. Rename conflicting inner parameters consistently. Substitute the argument in parentheses.
#3. Write the new expression after each replacement. Simplify the arithmetic when possible.
''', example: (r'''
Evaluate $(\lambda x\to(\lambda y\to x\cdot y))\,3\,5$ step by step.
''', r'''
The first argument 3 belongs to the outer $\lambda x$, the second argument 5 to the $\lambda y$ that remains.

```eval
  (\x -> (\y -> x * y)) 3 5
= (\y -> 3 * y) 5
= 3 * 5
= 15
```
'''), workedVersion: 'b', worked: (r'''
Evaluate the following lambda expressions step by step. Write down all necessary intermediate steps.

(1) $(\lambda x\to x-4)\,9$

(2) $(\lambda x\to x^3)\,2$

(3) $(\lambda y\to(\lambda x\to x^2-y)\,5)\,3$

(4) $(\lambda y\to(\lambda x\to x\cdot y))\,x$
''', r'''
(1) One application. Replace $x$ by 9 and calculate.

```eval
  (\x -> x - 4) 9
= 9 - 4
= 5
```

(2) Replace $x$ by 2.

```eval
  (\x -> x^3) 2
= 2^3
= 8
```

(3) 3 belongs to $\lambda y$ and 5 belongs to $\lambda x$. Start outside.

```eval
  (\y -> (\x -> x^2 - y) 5) 3
= (\x -> x^2 - 3) 5   -- y is 3
= 5^2 - 3             -- x is 5
= 22
```

(4) The argument is the free variable $x$, but the body contains $\lambda x$. Rename the bound variable first: $\lambda x\to x\cdot y$ becomes $\lambda z\to z\cdot y$. Now the replacement is safe.

$$ (\lambda y\to(\lambda z\to z\cdot y))\;x \;=\; \lambda z\to z\cdot x $$

Without renaming, the answer would be $\lambda x\to x\cdot x$, the square function, which is wrong.
'''), english: r'''
Evaluate the following lambda expressions step by step. Write down all necessary intermediate steps.

(1) $(\lambda x\to x+3)\,5$

(2) $(\lambda x\to x^2)\,3$

(3) $(\lambda y\to(\lambda x\to x^2+y)\,3)\,5$

(4) $(\lambda y\to(\lambda x\to x+y))\,x$
''', worksheet: ('Aufgabe 3', r'''
Werten Sie die folgenden Lambda-Ausdrücke schrittweise aus. Geben Sie dabei alle notwendigen Zwischenschritte an.

(1) $(\lambda x\to x+3)\,5$

(2) $(\lambda x\to x^2)\,3$

(3) $(\lambda y\to(\lambda x\to x^2+y)\,3)\,5$

(4) $(\lambda y\to(\lambda x\to x+y))\,x$
''')),

  lesson('1.4', 'Type signatures', general: r'''
## Type signature
A type signature (Typsignatur) follows `::`. Arrows separate inputs and the final result. `Int` is a machine integer and `Bool` a truth value.

## List type
A list (Liste) contains values of one element type. `[Int]` describes a list of integers.

## Tuple type
A tuple (Tupel) has a fixed number of positions. Their types may differ.

## Type variable
A type variable (Typvariable) stands for any one type. Reusing the same letter requires the same type.

## Type class
A type class (Typklasse) specifies available operations. `Eq` permits equality, `Ord` ordering and `Num` arithmetic.

#1. List the inputs in order and determine the output shape.
#2. Use independent variables for unrelated types. Add only constraints required by the operations.
#3. Write one equation matching the input shape. For a first element check whether an empty list is allowed.
''', example: (r'''
Which signatures fit a function that checks whether a number is even, and a function that returns the length of any list?
''', r'''
Checking one whole number gives a Boolean value. The length does not depend on what is in the list, so its elements get a type variable.

```hs
isEven :: Int -> Bool
isEven n = n `mod` 2 == 0

size :: [a] -> Int
size xs = length xs
```
'''), workedVersion: 'b', worked: (r'''
a) Give a suitable type signature (as precise as possible) for each of the following functions.

(1) `subTwo` takes an integer and returns it decreased by two.

(2) `productList` takes a list of integers and returns their product.

(3) `lastElement` returns the last element of a given list.

(4) `tripleAll` multiplies every element of a given list by three.

(5) `makeSwapped` takes two values of any types and returns them as a tuple in the opposite order.

b) Implement the function `subTwo` in Haskell.

c) Implement the function `lastElement` in Haskell.

d) Implement the function `makeSwapped` in Haskell.
''', r'''
a) (1) `subTwo :: Int -> Int`. One whole number goes in, one comes out.

(2) `productList :: [Int] -> Int`. A list goes in, a single number comes out.

(3) `lastElement :: [a] -> a`. The function only passes an element on, so the list may have any type.

(4) `tripleAll :: [Int] -> [Int]`. It calculates with the elements, so they must be numbers.

(5) `makeSwapped :: a -> b -> (b, a)`. The two types may differ, so there are two variables. In the result they change places.

b) One equation is enough.

```hs
subTwo :: Int -> Int
subTwo n = n - 2
```

c) A list with one element has this element as its last one. For a longer list the last element is in the rest.

```hs
lastElement :: [a] -> a
lastElement [x]    = x
lastElement (_:xs) = lastElement xs
```

The function is partial, because the empty list has no last element.

d) Name both values and write them into a tuple in the opposite order.

```hs
makeSwapped :: a -> b -> (b, a)
makeSwapped x y = (y, x)
```

Test with different types to see that the type variables work.

```ghci
ghci> subTwo 9
7
ghci> lastElement "hello"
'o'
ghci> makeSwapped 1 True
(True,1)
```
'''), english: r'''
a) Give a suitable type signature (as precise as possible) for each of the following functions.

(1) `addOne` takes an integer and returns it increased by one.

(2) `sumList` takes a list of integers and returns their sum.

(3) `firstElement` returns the first element of a given list.

(4) `doubleAll` multiplies every element of a given list by two.

(5) `makePair` takes two values of any types and returns them as a tuple.

b) Implement the function `addOne` in Haskell.

c) Implement the function `firstElement` in Haskell.

d) Implement the function `makePair` in Haskell.
''', worksheet: ('Aufgabe 4', r'''
a) Geben Sie für die folgenden Funktionen jeweils eine geeignete (möglichst präzise) Typsignatur an.

(1) `addOne` nimmt eine ganze Zahl entgegen und gibt diese um eins erhöht zurück.

(2) `sumList` nimmt eine Liste ganzer Zahlen entgegen und gibt deren Summe zurück.

(3) `firstElement` gibt das erste Element einer übergebenen Liste zurück.

(4) `doubleAll` multipliziert jedes Element einer übergebenen Liste mit zwei.

(5) `makePair` nimmt zwei Werte beliebiger Typen entgegen und gibt diese als Tupel zurück.

b) Implementieren Sie die Funktion `addOne` in Haskell.

c) Implementieren Sie die Funktion `firstElement` in Haskell.

d) Implementieren Sie die Funktion `makePair` in Haskell.
''')),

  lesson('1.5', 'If, patterns and guards', general: r'''
## Conditional expression
An if expression (Fallunterscheidung) chooses one of two results of the same type. A nested test handles more cases.

## Pattern matching
A pattern (Muster) checks the structure of an input. A literal matches itself and `_` accepts any value without binding it.

## Guards
Guards (Wächter) test conditions from top to bottom. `otherwise` accepts the remaining inputs.

#1. Separate the overlapping case where both coordinates are zero.
#2. Check each single zero before the catch-all case.
#3. Express that order using nested tests, separate patterns or guards. Try one input from each case.
''', example: (r'''
Write a function that returns the larger of two numbers, once with if and once with guards.
''', r'''
```hs
larger1, larger2 :: Int -> Int -> Int
larger1 x y = if x > y then x else y
larger2 x y
  | x > y     = x
  | otherwise = y
```

```ghci
ghci> larger1 3 8
8
ghci> larger2 3 8
8
```
'''), worked: (r'''
Two dice are thrown. `describeRoll` takes the pair of numbers and returns "double six" if both are 6, "first six" if only the first is 6, "second six" if only the second is 6, and "no six" otherwise. Write it in three ways.
''', r'''
Step 1 — The input is a pair of whole numbers and the output is text, so the type is `(Int, Int) -> String`. The case "both" comes first.

Step 2 — With if and else, combine two tests with `&&`.

```hs
describeRoll :: (Int, Int) -> String
describeRoll (x, y) =
  if x == 6 && y == 6 then "double six"
  else if x == 6 then "first six"
  else if y == 6 then "second six"
  else "no six"
```

Step 3 — With patterns the number 6 is written directly into the pair.

```hs
describeRoll :: (Int, Int) -> String
describeRoll (6, 6) = "double six"
describeRoll (6, _) = "first six"
describeRoll (_, 6) = "second six"
describeRoll _      = "no six"
```

Step 4 — With guards the conditions are the same as with if, but aligned.

```hs
describeRoll :: (Int, Int) -> String
describeRoll (x, y)
  | x == 6 && y == 6 = "double six"
  | x == 6           = "first six"
  | y == 6           = "second six"
  | otherwise        = "no six"
```

Step 5 — Test every case once.

```ghci
ghci> map describeRoll [(6,6),(6,1)]
["double six","first six"]
ghci> map describeRoll [(2,6),(3,4)]
["second six","no six"]
```

Conclusion: all three versions give the same results. Only the order of the cases keeps "first six" from appearing for the pair of two sixes.
'''), english: r'''
Implement a function `classifyPoint` that takes a tuple of two integers and returns a string depending on the coordinates:

– “Ursprung” (origin) if both coordinates are 0,

– “x-Achse” (x-axis) if only the y-coordinate is 0,

– “y-Achse” (y-axis) if only the x-coordinate is 0,

– “Sonstiges” (other) in all other cases.

Implement the function in three different ways:

(1) With if-then-else

(2) With patterns (pattern matching)

(3) With guards
''', worksheet: ('Aufgabe 5', r'''
Implementieren Sie eine Funktion `classifyPoint`, die ein Tupel aus zwei ganzen Zahlen entgegennimmt und abhängig von den Koordinaten einen String zurückgibt:

• „Ursprung“, wenn beide Koordinaten 0 sind,

• „x-Achse“, wenn nur die y-Koordinate 0 ist,

• „y-Achse“, wenn nur die x-Koordinate 0 ist,

• „Sonstiges“ in allen anderen Fällen.

Implementieren Sie die Funktion auf drei verschiedene Arten:

(1) Mithilfe von if-then-else

(2) Mithilfe von Mustern (Pattern Matching)

(3) Mithilfe von Wächtern (Guards)
''')),

  lesson('1.6', 'Boolean operators', general: r'''
## Exclusive or
Exclusive or (exklusives Oder) gives `True` exactly when the two Boolean inputs differ.

## Truth table implementation
A truth table (Wahrheitstabelle) specifies the result for every input pair.

#1. List all four Boolean pairs.
#2. Write each pair as two literal patterns and return the indicated value.
#3. Merge identical outcomes with a wildcard only after testing the exceptions.
''', example: (r'''
Define "or" by pattern matching with as few equations as possible.
''', r'''
Only the row with two false inputs gives `False`, so this row comes first and everything else is `True`.

```hs
myOr :: Bool -> Bool -> Bool
myOr False False = False
myOr _     _     = True
```

```ghci
ghci> myOr False True
True
ghci> False `myOr` False
False
```
'''), worked: (r'''
Define the implication `implies` by pattern matching. It is `False` only if the first input is `True` and the second is `False`. First use all rows, then shorten the definition.
''', r'''
Step 1 — Write down the truth table.

| `a` | `b` | `implies a b` |
| True | True | True |
| True | False | False |
| False | True | True |
| False | False | True |

Step 2 — Turn each row into an equation. The type is `Bool -> Bool -> Bool`.

```hs
implies :: Bool -> Bool -> Bool
implies True  True  = True
implies True  False = False
implies False True  = True
implies False False = True
```

Step 3 — Look for a common result. For the first input `True` the result is equal to the second input. For the first input `False` the result is always `True`.

Step 4 — Use this for a definition with two equations.

```hs
implies :: Bool -> Bool -> Bool
implies True b = b
implies _    _ = True
```

Step 5 — Check all four rows, in the order of the table.

```ghci
ghci> implies True True
True
ghci> implies True False
False
ghci> implies False True
True
ghci> implies False False
True
```

Conclusion: the short version covers all rows because `True b` handles the upper two and the wildcards handle the lower two.
'''), english: r'''
Define a function `xor` that implements the Boolean operator EXCLUSIVE OR (XOR). It returns `True` exactly when the two input values are different, otherwise `False`.

The function should behave according to the following truth table:

| `a` | `b` | `xor a b` |
| True | True | False |
| True | False | True |
| False | True | True |
| False | False | False |

Implement the function `xor` in Haskell using only patterns (pattern matching).
''', worksheet: ('Aufgabe 6', r'''
Definieren Sie eine Funktion `xor`, die den booleschen Operator EXCLUSIVE OR (XOR) implementiert. Dieser liefert genau dann `True`, wenn sich die beiden Eingabewerte unterscheiden, andernfalls `False`.

Die Funktion soll sich entsprechend der folgenden Wahrheitstabelle verhalten:

| `a` | `b` | `xor a b` |
| True | True | False |
| True | False | True |
| False | True | True |
| False | False | False |

Implementieren Sie die Funktion `xor` in Haskell ausschließlich mithilfe von Mustern (Pattern Matching).
''')),
]);
