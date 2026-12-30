import '../script.dart';

final blatt1 = ScriptSheet('Sets, lambdas and first functions', [
  lesson('1.1', 'Sets and relations', general: r'''
## Sets

A set is a collection of distinct elements; order and repetition do not matter, so $\{1,2,2\}=\{2,1\}$. A small set is written by listing its elements. A larger set is described by a rule: $\{x\in M : P(x)\}$ is the set of all $x$ from $M$ for which the predicate $P(x)$ is true.

Another form describes how each element is built: $\{2n : n\in\mathbb{N}\}$ is the set of all even natural numbers. Haskell copies this notation in its list comprehensions.

## Cartesian product

The Cartesian product $A\times B$ contains all pairs $(a,b)$ with $a\in A$ and $b\in B$. In a pair the order matters: $(1,2)\ne (2,1)$.

## Relations

A relation on $M$ is a subset $R\subseteq M\times M$. The statement $(x,y)\in R$ means that $x$ is related to $y$. For example, $<$ on the integers is the set of all pairs whose first entry is smaller.

| Property | Meaning for all $x,y,z\in M$ |
| Reflexive | $(x,x)\in R$ |
| Symmetric | $(x,y)\in R \Rightarrow (y,x)\in R$ |
| Transitive | $(x,y)\in R \land (y,z)\in R \Rightarrow (x,z)\in R$ |

## Functions as relations

A function is a special relation: every input is related to exactly one output. This is why sets and relations come first in a course about functions.
''', example: (r'''
Write the set of odd natural numbers below 10 by listing it and by a rule. Is $<$ on the integers transitive?
''', r'''
Listing gives $\{1,3,5,7,9\}$, a rule gives $\{n\in\mathbb{N} : n<10 \land n \text{ odd}\}$.

The relation $<$ is transitive: from $x<y$ and $y<z$ follows $x<z$.
'''), targeted: r'''
To write a set from a description, answer two questions: which basic set do the elements come from ($\mathbb{N}$, $\mathbb{Z}$ or pairs $\mathbb{Z}\times\mathbb{Z}$), and which condition selects them? If the description names a construction such as "all cubes", the form $\{\ldots : n\in\mathbb{N}\}$ is shorter.

For a distance between two numbers use the absolute value. A difference of exactly $d$ in either direction is $|x-y|=d$; writing $x-y=d$ would forget the pairs in which $y$ is larger.

To prove transitivity, take arbitrary $x,y,z$, assume $(x,y)\in R$ and $(y,z)\in R$, write both assumptions as equations or inequalities and combine them until $(x,z)\in R$ appears.

To disprove it, one counterexample with concrete numbers is enough. A useful trick is to try $z=x$: if $x$ is related to $y$ and $y$ to $x$, transitivity would force $(x,x)\in R$.
''', approach: r'''
Sets: first decide what one element looks like (a number or a pair). Then either list the elements, give a condition after the colon, or describe how each element is built. Transitive: assume $(x,y)$ and $(y,z)$ and try to derive $(x,z)$. If this fails, look for three small numbers as a counterexample.
''', workedVersion: 'b', worked: (r'''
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
## Functions without a name

A lambda expression describes a function without giving it a name. In $\lambda x\to x+1$ the part before the arrow is the parameter, the part after it is the body, the value that is returned.

The definition $f(x)=x+1$ and the expression $\lambda x\to x+1$ describe the same function. The first one also introduces the name $f$, the second one can be used directly, for example as an argument of another function.

## Lambda in Haskell

In Haskell the letter $\lambda$ is written as a backslash:

```hs
increase = \x -> x + 1
```

```ghci
ghci> increase 4
5
ghci> (\x -> x + 1) 4
5
```

## Several parameters: currying

A lambda takes exactly one parameter. A function with two parameters is a function that returns another function: $\lambda x\to(\lambda y\to x+y)$. This technique is called currying. The short form $\lambda x\,y\to x+y$ means the same.

## Bound and free variables

A variable is bound if a surrounding $\lambda$ introduces it, otherwise it is free. In $\lambda x\to x+a$ the variable $x$ is bound and $a$ is free: its value must come from outside.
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
'''), targeted: r'''
Translate a definition $f(x)=\ldots$ in one move: the parameters in the brackets go behind $\lambda$, the right side becomes the body.

Look closely at the brackets. Only the names listed there become parameters. In $f(y)=\ldots$ a variable $x$ on the right side stays free, even though we often use $x$ as an input.

With several parameters, write one $\lambda$ per parameter from left to right. The order is important because arguments are supplied in this order.

In Haskell every multiplication needs the sign `*`: write `3 * x`, not `3x`. Powers are written with `^`, for example `x ^ 2`.
''', approach: r'''
Look at the brackets of $f(\ldots)$: every name in them gets its own $\lambda$, in the same order from outside to inside. The right side stays unchanged. Names that are not in the brackets are free and get no $\lambda$.
''', worked: (r'''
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
## Applying a function

Applying a function means giving it an argument. In Haskell and in the lambda calculus the argument simply stands behind the function: $f\,3$ instead of $f(3)$.

## Beta reduction

Evaluating $(\lambda x\to B)\,a$ takes one step: every free occurrence of $x$ in the body $B$ is replaced by the argument $a$, and the $\lambda x$ disappears. This step is called beta reduction.

$$ (\lambda x\to 2x+1)\;4 \;=\; 2\cdot 4+1 \;=\; 9 $$

## Partial application

Application binds to the left: `f 1 2` means `(f 1) 2`. The first argument produces a new function, which then receives the second argument. Giving fewer arguments than possible is called partial application.

```hs
add = \x -> (\y -> x + y)
addTen = add 10
```

```ghci
ghci> add 3 4
7
ghci> addTen 5
15
```

## Normal form

An expression without any possible step is in normal form. If an evaluation ends at all, every order of steps leads to the same normal form.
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
'''), targeted: r'''
Write every step on its own line and change only one application per line. Mark which $\lambda$ takes which argument.

With nested lambdas such as $(\lambda y\to(\lambda x\to\ldots)\,a)\,b$, find out which argument stands directly behind which bracket. The inner bracket $(\lambda x\to\ldots)$ takes $a$, the whole outer bracket takes $b$. You may start inside or outside, the result is the same.

Before replacing, check the argument: does it contain a variable that is also bound inside the body? If yes, rename the bound variable first.

The result can be a function. $\lambda z\to z+x$ is a finished answer when no argument is left, even though $x$ is unknown.
''', approach: r'''
Find out which argument belongs to which $\lambda$: the outermost $\lambda$ takes the argument that stands directly behind its bracket. Replace one variable per step and calculate at the end. If a free variable of the argument has the same name as a bound one, rename the bound variable first.
''', workedVersion: 'b', worked: (r'''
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
## Basic types

Every expression in Haskell has a type, which says what kind of value it is. The sign `::` is read as "has type".

| Type | Values |
| `Int` | whole numbers of limited size |
| `Integer` | whole numbers of any size |
| `Double` | numbers with decimals |
| `Bool` | `True`, `False` |
| `Char` | one character: `'a'` |
| `String` | text, the same as `[Char]` |
| `[a]` | list of values of type `a` |
| `(a, b)` | pair of an `a` and a `b` |

## Type signatures

The type signature of a function lists its parameters and its result, separated by `->`. The last type is always the result.

```hs
isLonger :: String -> Int -> Bool
isLonger text n = length text > n
```

## Type variables

A small letter such as `a` is a type variable and stands for any type. A function whose type contains type variables is polymorphic: it works in the same way for every type.

```ghci
ghci> :t length "abc"
length "abc" :: Int
ghci> :t fst
fst :: (a, b) -> a
```

## Type classes

A type class restricts a type variable to types that support certain operations. `Num a =>` allows arithmetic, `Eq a =>` allows `==`, `Ord a =>` allows `<`, and `Show a =>` allows printing.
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
'''), targeted: r'''
Read the description sentence by sentence. What goes in gives the types before the arrows, "returns" gives the last type.

For each input, ask whether the function does anything that needs a special type. If the elements are only moved, copied or put into a pair, use a type variable. If they are added or multiplied, use `Int` as in the description or a class such as `Num a =>`.

Use different type variables if the types may differ. `a -> a -> (a, a)` forces both inputs to have the same type, `a -> b -> (a, b)` does not.

A list can be taken apart with the pattern `(x:xs)`: `x` is the first element and `xs` is the rest. If only one part is needed, `_` takes the place of the other.

A function that takes the first element of a list has no result for the empty list. It is a partial function; this is allowed, but calling it with `[]` stops the program with an error.
''', approach: r'''
Ask for each input and for the result: number, text, list or pair? Use concrete types where the function calculates, and type variables where it only passes values on. Different variables mean that the types may differ. To implement, write one equation with a pattern that fits the input.
''', workedVersion: 'b', worked: (r'''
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
## Choosing between results

Haskell offers several ways to choose between results. All of them are expressions: they have a value, and every branch must have the same type.

## `if`, `then`, `else`

The form `if c then a else b` needs a condition of type `Bool`. The `else` part is required because there must be a value in every case.

```hs
sign1 :: Int -> String
sign1 n = if n < 0 then "minus"
          else if n == 0 then "zero"
          else "plus"
```

## Pattern matching

With pattern matching a function has several equations. Haskell tries them from top to bottom and uses the first one whose pattern fits. A pattern can be a fixed value, a variable that fits everything, or `_` for a value that is not needed.

```hs
sayNumber :: Int -> String
sayNumber 0 = "zero"
sayNumber 1 = "one"
sayNumber _ = "many"
```

## Guards

Guards are conditions behind a vertical bar. They are also tested from top to bottom, and `otherwise` is just another name for `True`.

```hs
sign2 :: Int -> String
sign2 n
  | n < 0     = "minus"
  | n == 0    = "zero"
  | otherwise = "plus"
```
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
'''), targeted: r'''
A tuple can be taken apart directly in the parameter: `f (x, y) = ...` names both parts. Values and variables can be mixed, so `(0, y)` fits every pair whose first part is 0.

Start with the most special case. "Both parts" must be tested before "only one part", otherwise the case for one part catches it first.

With this order the word "only" in a description needs no extra test: if the case "both" has already been handled, reaching the next case means that not both conditions hold.

Compare the three styles: patterns are shortest when you test for fixed values. Guards are best for comparisons such as `x > 0`. A chain of if and else can do both but is harder to read.
''', approach: r'''
Write down the type and the list of all cases. Put the most special case first, because Haskell takes the first case that fits. Then write the same cases three times: as conditions with `if`, as patterns in the tuple, and as guards.
''', worked: (r'''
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
## The type `Bool`

The type `Bool` has exactly two values, `True` and `False`. They are constructors, so they can be used as patterns.

## And, or, not

Haskell has the operators `&&` (and), `||` (or) and the function `not`. They could be defined by pattern matching like this:

```hs
myNot :: Bool -> Bool
myNot True  = False
myNot False = True

myAnd :: Bool -> Bool -> Bool
myAnd True True = True
myAnd _    _    = False
```

## From a truth table to equations

A truth table with two inputs has four rows. Every row can become one equation, and equations with the same result can often be joined with a variable or `_`.

## Functions between their arguments

A function with two parameters can be written between its arguments if its name is put in backquotes. The function `mod`, for example, is usually written between two numbers.

## Lazy evaluation

Pattern matching from top to bottom also saves work: `False && x` never looks at `x`. This is called lazy evaluation.

```ghci
ghci> False && (1 `div` 0 == 1)
False
```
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
'''), targeted: r'''
"Only pattern matching" means: no `if`, no guards, no `==`, no `&&` or `||`. The right side of each equation is a fixed value or one of the parameters.

The safe way is to copy the truth table, one equation per row. Then check that all four combinations are covered.

To shorten it, fix the first input and read the other column. If the result is always equal to the second input, return it. If it is always the opposite, return `not` of it. If the result does not depend on it, use `_`.
''', approach: r'''
Each row of the truth table is one equation: the inputs on the left, the result on the right. This already is a correct solution. To shorten it, look at which rows only repeat the second input or have the same result.
''', worked: (r'''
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
