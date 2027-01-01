import 'functional_programming_programs.dart';

// The original Functional Programming exercise sheets as tests: every part of every Aufgabe with its own functions and values,
// in the order of the sheet. A block with a solution is a program to write, see parseCodeTasks. The others are described at
// parseQuestions. The lines with = in a program are what the Haskell compiler prints for the model solution.
const functionalProgrammingSheetQuestions = r'''
# 1.1 a) (1) > 1.1.1.4
? Which set contains exactly the numbers of dots on a die?
+ $\{x\in\mathbb{N} : 1\le x\le 6\}$
- $\{1,6\}$
- $\{x\in\mathbb{N} : x=6\}$
- $\{(1,6)\}$
! The condition after the colon keeps 1, 2, 3, 4, 5 and 6. You can also list them: $\{1,2,3,4,5,6\}$.

# 1.1 a) (2) > 1.1.1.4
? Which set contains exactly the square numbers?
+ $\{n^2 : n\in\mathbb{N}\}$
- $\{n\in\mathbb{N} : n^2\in\mathbb{N}\}$
- $\{n^2\}$
- $\{n\in\mathbb{N} : n=2n\}$
! In front of the colon stands the form of the elements. $\{n\in\mathbb{N} : n^2\in\mathbb{N}\}$ contains all natural numbers, because every square of one is in $\mathbb{N}$.

# 1.1 a) (3) > 1.1.2.2
? Which set contains exactly the pairs of integers whose values differ by exactly 3?
+ $\{(x,y)\in\mathbb{Z}\times\mathbb{Z} : |x-y|=3\}$
- $\{(x,y)\in\mathbb{Z}\times\mathbb{Z} : x-y=3\}$
- $\{|x-y| : x,y\in\mathbb{Z}\}$
- $\{(x,y)\in\mathbb{Z}\times\mathbb{Z} : x=3\lor y=3\}$
! Both $(4,1)$ and $(1,4)$ belong to the set. $x-y=3$ would leave out $(1,4)$.

# 1.1 b) (1) > 1.1.3.3
? $(x,y)\in R_1$ exactly when $x\le y$. Is $R_1$ transitive?
+ Yes, $x\le y$ and $y\le z$ give $x\le z$
- No, because $(2,1)\notin R_1$
- No, because $(1,2)\in R_1$ but $(2,1)\notin R_1$
- Yes, because $x\le x$
! Transitive means: from $(x,y)$ and $(y,z)$ follows $(x,z)$. $x\le x$ only shows that $R_1$ is reflexive.

# 1.1 b) (2) > 1.1.4
? $(x,y)\in R_2$ exactly when $x\ne y$. Which pairs show that $R_2$ is not transitive?
+ $(1,2)$ and $(2,1)$
- $(1,2)$ and $(2,3)$
- $(1,1)$ and $(2,2)$
- $(1,2)$ and $(3,4)$
! From $1\ne2$ and $2\ne1$ transitivity would give $1\ne1$, which is false. $(1,2)$ and $(2,3)$ give $1\ne3$, which is true.

# 1.1 b) (3) > 1.1.3.4
? $(x,y)\in R_3$ exactly when $x$ is divisible by $y$. With $x=ky$ and $y=lz$: which line proves that $R_3$ is transitive?
+ $x=(kl)z$
- $y=\frac{x}{k}$
- $x=(k+l)z$
- $z=(kl)x$
! Replace $y$ in $x=ky$ by $lz$. So $x$ is divisible by $z$ too.

# 1.2 (1) > 1.2.4
? Which lambda expression describes $f(x)=x+2$?
+ $\lambda x\to x+2$
- $\lambda f\to x+2$
- $\lambda x\to f(x)$
- $\lambda 2\to x+2$
! The parameter stands in front of the arrow, the body behind it. The name $f$ is not needed.

# 1.2 (2) > 1.2.2.2
? Which lambda expression describes $f(y)=y+x^2$?
+ $\lambda y\to y+x^2$
- $\lambda x\to(\lambda y\to y+x^2)$
- $\lambda x\to y+x^2$
- $\lambda y\to(\lambda x\to y+x^2)$
! Only $y$ stands in the brackets of $f(y)$, so only $y$ is a parameter. $x$ is free and gets no $\lambda$.

# 1.2 (3) > 1.2.3.2
? Which lambda expression describes $f(x,y)=y+3x$?
+ $\lambda x\to(\lambda y\to y+3x)$
- $\lambda y\to(\lambda x\to y+3x)$
- $\lambda x\to y+3x$
- $\lambda x\to(\lambda y\to x+3y)$
! The names in the brackets become lambdas in the same order: $x$ outside, then $y$. The order in the body does not matter.

# 1.2 (4) > 1.2.3.2
? Which lambda expression describes $f(x,y,z)=(x+y)\cdot(z-x)$?
+ $\lambda x\to(\lambda y\to(\lambda z\to(x+y)\cdot(z-x)))$
- $\lambda z\to(\lambda y\to(\lambda x\to(x+y)\cdot(z-x)))$
- $\lambda x\to(\lambda y\to(x+y))\cdot(\lambda z\to(z-x))$
- $\lambda x\to(x+y)\cdot(z-x)$
! Three parameters give three lambdas inside each other. The whole product is the body.

# 1.3 (1) > 1.3.2.1
? What is the value of $(\lambda x\to x+3)\,5$?
= 8
! Replace $x$ by 5: $5+3=8$.

# 1.3 (2) > 1.3.2.1
? What is the value of $(\lambda x\to x^2)\,3$?
= 9
! Replace $x$ by 3: $3^2=9$.

# 1.3 (3) > 1.3.2.2
? You evaluate $(\lambda y\to(\lambda x\to x^2+y)\,3)\,5$ and begin outside. What is the next line?
+ $(\lambda x\to x^2+5)\,3$
- $(\lambda x\to x^2+3)\,5$
- $(\lambda y\to 5^2+y)\,3$
- $(\lambda x\to 5^2+y)\,3$
! The outer $\lambda y$ takes the 5 that stands behind its bracket.

# 1.3 (3) > 1.3.2.2
? What is the value of $(\lambda y\to(\lambda x\to x^2+y)\,3)\,5$?
= 14
! $y$ becomes 5 and $x$ becomes 3: $3^2+5=14$.

# 1.3 (4) > 1.3.3.2
? What is the first step for $(\lambda y\to(\lambda x\to x+y))\,x$?
+ Rename the inner $x$, for example to $z$
- Replace $y$ by $x$ at once
- Replace the inner $x$ by the argument $x$
- Nothing, it is already in normal form
! The argument $x$ is free. Without renaming, the inner $\lambda x$ would capture it, and $\lambda x\to x+x$ is wrong.

# 1.3 (4) > 1.3.3.3
? What is the result of $(\lambda y\to(\lambda x\to x+y))\,x$?
+ $\lambda z\to z+x$
- $\lambda x\to x+x$
- $2x$
- $\lambda z\to z+z$
! After renaming, $(\lambda y\to(\lambda z\to z+y))\,x$ becomes $\lambda z\to z+x$. It is still a function.

# 1.4 a) (1) > 1.4.1.2
? `addOne` takes an integer and returns it increased by one. Which signature is as precise as possible?
+ `addOne :: Int -> Int`
- `addOne :: a -> a`
- `addOne :: Int`
- `addOne :: Int -> Int -> Int`
! One integer goes in, one comes out. It calculates with the value, so `a -> a` would be too general.

# 1.4 a) (2) > 1.4.2.2
? `sumList` takes a list of integers and returns their sum. Which signature is as precise as possible?
+ `sumList :: [Int] -> Int`
- `sumList :: [Int] -> [Int]`
- `sumList :: Int -> Int`
- `sumList :: [a] -> Int`
! The input is a list, the result is a single number.

# 1.4 a) (3) > 1.4.3.2
? `firstElement` returns the first element of a given list. Which signature is as precise as possible?
+ `firstElement :: [a] -> a`
- `firstElement :: [a] -> [a]`
- `firstElement :: [Int] -> Int`
- `firstElement :: [a] -> b`
! It works for every type of element, so a type variable is right. The result has the same type as the elements.

# 1.4 a) (4) > 1.4.3.3
? `doubleAll` multiplies every element of a given list by two. Why is `[a] -> [a]` not suitable for integers, and what fits?
+ Not every type can be multiplied, so `[Int] -> [Int]`
- The result is no list, so `[Int] -> Int`
- The list could be empty, so `Int -> Int`
- `a` may appear only once, so `[a] -> [b]`
! With `[a] -> [a]` a list of texts would have to work too. A function on lists of integers has the type `[Int] -> [Int]`.

# 1.4 a) (5) > 1.4.2.3
? `makePair` takes two values of any types and returns them as a tuple. Which signature is as precise as possible?
+ `makePair :: a -> b -> (a, b)`
- `makePair :: a -> a -> (a, a)`
- `makePair :: (a, b) -> a -> b`
- `makePair :: a -> b -> [a, b]`
! The two values may have different types, so they need two type variables.

# 1.4 b) > 1.4.4.2 | 1
? Implement the function `addOne` in Haskell.
. It takes an integer and returns it increased by one.
```start
addOne :: Int -> Int
```
```solution
addOne :: Int -> Int
addOne x = x + 1
```
> addOne 4
= 5
> addOne (-1)
= 0
! Name, parameter, `=`, result.

# 1.4 c) > 1.4.4.3 | 1
? Implement the function `firstElement` in Haskell.
. It returns the first element of a given list. The list has at least one element.
```start
firstElement :: [a] -> a
```
```solution
firstElement :: [a] -> a
firstElement (x:_) = x
```
> firstElement [4,7,9]
= 4
> firstElement "Haskell"
= 'H'
> firstElement [True]
= True
! The pattern `(x:_)` splits a list into its first element and the rest. `firstElement xs = head xs` is right too.

# 1.4 d) > 1.4.4.2 | 1
? Implement the function `makePair` in Haskell.
. It takes two values of any types and returns them as a tuple.
```start
makePair :: a -> b -> (a, b)
```
```solution
makePair :: a -> b -> (a, b)
makePair x y = (x, y)
```
> makePair 1 'x'
= (1,'x')
> makePair "a" True
= ("a",True)
! A tuple stands in round brackets and can hold values of different types.

# 1.5 (1) > 1.5.2.3
? For which input must `classifyPoint` return "x-Achse"?
+ `(5, 0)`
- `(0, 5)`
- `(0, 0)`
- `(5, 5)`
! Only the y-coordinate is 0. For `(0, 0)` both are 0, and that is "Ursprung".

# 1.5 (1) > 1.5.2.3 | 3
? Implement `classifyPoint` with if-then-else.
. It takes a tuple of two integers and returns `"Ursprung"` if both are 0, `"x-Achse"` if only the y-coordinate is 0, `"y-Achse"` if only the x-coordinate is 0, and `"Sonstiges"` in all other cases.
```start
classifyPoint :: (Int, Int) -> String
classifyPoint (x, y) =
```
```solution
classifyPoint :: (Int, Int) -> String
classifyPoint (x, y) =
  if x == 0 && y == 0 then "Ursprung"
  else if y == 0 then "x-Achse"
  else if x == 0 then "y-Achse"
  else "Sonstiges"
```
> classifyPoint (0,0)
= "Ursprung"
> classifyPoint (5,0)
= "x-Achse"
> classifyPoint (0,-2)
= "y-Achse"
> classifyPoint (3,4)
= "Sonstiges"
+ classifyPoint #if | `classifyPoint` must use if-then-else.
- classifyPoint #guards | `classifyPoint` must not use guards here.
! The origin must be tested first, because it also fits the next two conditions.

# 1.5 (2) > 1.5.1.2
? `classifyPoint` is written with patterns. In which order must they stand?
+ `(0, 0)`, then `(_, 0)`, then `(0, _)`, then `_`
- `(_, 0)`, then `(0, _)`, then `(0, 0)`, then `_`
- `_`, then `(0, 0)`, then `(_, 0)`, then `(0, _)`
- The order does not matter
! Haskell takes the first pattern that fits. `(_, 0)` also fits the pair `(0, 0)`, so the special case must come before it.

# 1.5 (2) > 1.5.3.2 | 3
? Implement `classifyPoint` with patterns (pattern matching).
. It returns the same four strings: `"Ursprung"`, `"x-Achse"`, `"y-Achse"` and `"Sonstiges"`.
```start
classifyPoint :: (Int, Int) -> String
```
```solution
classifyPoint :: (Int, Int) -> String
classifyPoint (0, 0) = "Ursprung"
classifyPoint (_, 0) = "x-Achse"
classifyPoint (0, _) = "y-Achse"
classifyPoint _      = "Sonstiges"
```
> classifyPoint (0,0)
= "Ursprung"
> classifyPoint (5,0)
= "x-Achse"
> classifyPoint (0,-2)
= "y-Achse"
> classifyPoint (3,4)
= "Sonstiges"
+ classifyPoint #patterns | `classifyPoint` must use patterns.
- classifyPoint #if | `classifyPoint` must not use if here.
- classifyPoint #guards | `classifyPoint` must not use guards here.
! One equation for each case. `_` stands for any value.

# 1.5 (3) > 1.5.4 | 3
? Implement `classifyPoint` with guards.
. It returns the same four strings: `"Ursprung"`, `"x-Achse"`, `"y-Achse"` and `"Sonstiges"`.
```start
classifyPoint :: (Int, Int) -> String
classifyPoint (x, y)
```
```solution
classifyPoint :: (Int, Int) -> String
classifyPoint (x, y)
  | x == 0 && y == 0 = "Ursprung"
  | y == 0           = "x-Achse"
  | x == 0           = "y-Achse"
  | otherwise        = "Sonstiges"
```
> classifyPoint (0,0)
= "Ursprung"
> classifyPoint (5,0)
= "x-Achse"
> classifyPoint (0,-2)
= "y-Achse"
> classifyPoint (3,4)
= "Sonstiges"
+ classifyPoint #guards | `classifyPoint` must use guards.
- classifyPoint #if | `classifyPoint` must not use if here.
! The guards are tested from top to bottom. There is no `=` behind the parameters, only behind each guard.

# 1.6 > 1.6.3.1
? How many rows of the truth table of `xor` have the result `True`?
= 2
! The two rows in which the inputs are different: `True False` and `False True`.

# 1.6 > 1.6.3.2 | 3
? Implement the function `xor` using only patterns (pattern matching).
. It returns `True` exactly when the two input values are different, otherwise `False`.
. Do not use `==`, `/=`, `not`, if or guards.
```start
xor :: Bool -> Bool -> Bool
```
```solution
xor :: Bool -> Bool -> Bool
xor True  False = True
xor False True  = True
xor _     _     = False
```
> xor True True
= False
> xor True False
= True
> xor False True
= True
> xor False False
= False
+ xor #patterns | `xor` must use patterns.
- xor #if | `xor` must not use if.
- xor #guards | `xor` must not use guards.
- xor == | `xor` must not use `==`.
- xor /= | `xor` must not use `/=`.
- xor not | `xor` must not use `not`.
! Every row of the truth table can become one equation. The two rows with `False` can be joined with `_` at the end.

# 1.6 > 1.6.3.3
? Which shorter definition of `xor` is also right?
+ `xor True b = not b` and `xor False b = b`
- `xor True b = b` and `xor False b = not b`
- `xor True _ = True` and `xor False b = b`
- `xor a a = False` and `xor _ _ = True`
! For `True` the result is `True` if `b` is `False`, for `False` it is `b` itself. A name may not appear twice in a pattern, so `xor a a` is an error.

# 2.1 > 2.1.3.2
? What is $(\lambda n\to n\cdot f(n-1))\,5$ after the first function application?
+ $5\cdot f(4)$
- $5\cdot f(5)$
- $n\cdot f(4)$
- $4\cdot f(5)$
! Every $n$ in the body becomes 5: $5\cdot f(5-1)$.

# 2.1 > 2.1.3.2
? $5\cdot f(4)$ was the first step. How is $f(4)$ replaced for the second application?
+ $5\cdot((\lambda n\to n\cdot f(n-1))\,4)$
- $5\cdot((\lambda n\to n\cdot f(n-1))\,5)$
- $5\cdot(\lambda n\to 4\cdot f(n-1))$
- $5\cdot 24$
! The name $f$ is replaced by the lambda expression, and the argument 4 stays behind it. This gives $5\cdot(4\cdot f(3))$.

# 2.1 > 2.1.3.3
? What is $(\lambda n\to n\cdot f(n-1))\,5$ after three function applications?
+ $5\cdot(4\cdot(3\cdot f(2)))$
- $5\cdot(4\cdot(3\cdot f(3)))$
- $5\cdot(4\cdot f(3))$
- $5\cdot 4\cdot 3$
! The three steps give $5\cdot f(4)$, then $5\cdot(4\cdot f(3))$, then $5\cdot(4\cdot(3\cdot f(2)))$.

# 2.2 (1) > 2.2.2.2
? What must `removeElem 1 [1,2,1]` return?
+ `[2]`
- `[2,1]`
- `[1,1]`
- `[0,2,0]`
! All occurrences are removed, not only the first one. So the recursion must go on after a match.

# 2.2 (1) > 2.2.5 | 4
? Implement `removeElem` with recursion and pattern matching.
. It takes an element and a list and removes all occurrences of the element from the list.
. Give a suitable type signature.
```start
removeElem ::
```
```solution
removeElem :: Eq a => a -> [a] -> [a]
removeElem _ [] = []
removeElem x (y:ys)
  | x == y    = removeElem x ys
  | otherwise = y : removeElem x ys
```
> removeElem 1 [1,2,1]
= [2]
> removeElem 'l' "haskell"
= "haske"
> removeElem 5 [1,2]
= [1,2]
> removeElem True []
= []
+ removeElem #recursion | `removeElem` must call itself.
! The elements are compared, so the type needs `Eq a`. If `y` fits, it is left out, and the rest is still searched.

# 2.2 (2) > 2.2.3.1
? What must `countEqual [1,2,3,4] [1,5,3]` return?
= 2
! The positions with 1 and 3 agree. The extra 4 is ignored.

# 2.2 (2) > 2.2.5 | 4
? Implement `countEqual` with recursion and pattern matching.
. It takes two lists and counts the positions at which their elements agree. Extra elements of the longer list are ignored.
. Give a suitable type signature.
```start
countEqual ::
```
```solution
countEqual :: Eq a => [a] -> [a] -> Int
countEqual (x:xs) (y:ys)
  | x == y    = 1 + countEqual xs ys
  | otherwise = countEqual xs ys
countEqual _ _ = 0
```
> countEqual [1,2,3,4] [1,5,3]
= 2
> countEqual "haus" "maus"
= 3
> countEqual [1,2] [2,1]
= 0
> countEqual [] [1,2]
= 0
+ countEqual #recursion | `countEqual` must call itself.
! The last equation catches every case in which one list is empty.

# 2.3 > 2.3.4
? What is the first step of the evaluation?
```
filter even [1, 2, 3, 4, 5, 6]
= ...
```
+ `filter even [2, 3, 4, 5, 6]`
- `1 : filter even [2, 3, 4, 5, 6]`
- `[2, 4, 6]`
- `filter even [2, 4, 6]`
! 1 is not even, so the second guard is used and 1 is left out.

# 2.3 > 2.3.4
? The evaluation goes on. What is the next line?
```
filter even [2, 3, 4, 5, 6]
= ...
```
+ `2 : filter even [3, 4, 5, 6]`
- `2 : [3, 4, 5, 6]`
- `filter even [3, 4, 5, 6]`
- `[2] : filter even [3, 4, 5, 6]`
! 2 is even, so it stays in front of the filtered rest.

# 2.3 > 2.3.1.2
? At which point does the error occur?
+ At `2 : (4 : (6 : filter even []))`, because no equation fits the empty list
- At `filter even [1, 2, 3, 4, 5, 6]`, because 1 is not even
- At `6 : filter even [6]`, because 6 is the last element
- Nowhere, the result is `[2, 4, 6]`
! The function has only an equation for `(x:xs)`. The recursion always ends with `[]`, so the function is partial.

# 2.3 > 2.3.3.3 | 2
? Fix the error in the function `filter`.
. Give the corrected function definition. `filter even [1, 2, 3, 4, 5, 6]` must give `[2,4,6]`.
```given
import Prelude hiding (filter)
```
```start
filter :: (a -> Bool) -> [a] -> [a]
filter p (x:xs)
  | p x       = x : filter p xs
  | otherwise = filter p xs
```
```solution
filter :: (a -> Bool) -> [a] -> [a]
filter _ [] = []
filter p (x:xs)
  | p x       = x : filter p xs
  | otherwise = filter p xs
```
> filter even [1, 2, 3, 4, 5, 6]
= [2,4,6]
> filter even []
= []
> filter (== 'l') "haskell"
= "ll"
+ filter #recursion | `filter` must call itself.
! The missing base case is `filter _ [] = []`. Every evaluation ends there, and nothing of the empty list remains.

# 2.4 1. (a) > 2.4.2.1
? What are the base value `v` and the operation `op` for `summe`, the sum of a list of integers?
+ `v = 0` and `op = (+)`
- `v = 1` and `op = (+)`
- `v = 0` and `op = (*)`
- `v = []` and `op = (:)`
! The sum of the empty list is 0, and 0 does not change a sum.

# 2.4 1. (a) > 2.4.2.1 | 2
? Implement `summe` with the recursion pattern.
. The pattern is `f [] = v` and `f (x:xs) = op x (f xs)`. `summe` calculates the sum of a list of integers.
. Give a suitable type signature. Do not use `foldr` or `sum` yet.
```start
summe ::
```
```solution
summe :: [Int] -> Int
summe []     = 0
summe (x:xs) = x + summe xs
```
> summe [1,2,3]
= 6
> summe []
= 0
> summe [5,-7]
= -2
+ summe #recursion | `summe` must call itself.
- summe sum | `summe` must not use `sum`.
- summe foldr | `summe` must not use `foldr` yet.
! `v` is 0 and `op` is `(+)`.

# 2.4 1. (b) > 2.4.2.1
? What are the base value `v` and the operation `op` for `allPositive`, which checks whether all numbers are greater than 0?
+ `v = True` and `op x r = x > 0 && r`
- `v = False` and `op x r = x > 0 && r`
- `v = True` and `op x r = x > 0 || r`
- `v = 0` and `op x r = x > r`
! In the empty list no number breaks the rule, so it is `True`. With `False` the result would always be `False`.

# 2.4 1. (b) > 2.4.2.1 | 2
? Implement `allPositive` with the recursion pattern.
. The pattern is `f [] = v` and `f (x:xs) = op x (f xs)`. `allPositive` checks whether all numbers of a list are greater than 0.
. Give a suitable type signature. Do not use `foldr` or `all` yet.
```start
allPositive ::
```
```solution
allPositive :: [Int] -> Bool
allPositive []     = True
allPositive (x:xs) = x > 0 && allPositive xs
```
> allPositive [1,2,3]
= True
> allPositive [1,0,3]
= False
> allPositive []
= True
+ allPositive #recursion | `allPositive` must call itself.
- allPositive all | `allPositive` must not use `all`.
- allPositive foldr | `allPositive` must not use `foldr` yet.
! `v` is `True` and `op x r = x > 0 && r`.

# 2.4 2. > 2.4.5 | 3
? Now implement both functions with `foldr`.
. `summe` calculates the sum of a list of integers. `allPositive` checks whether all numbers of a list are greater than 0.
```start
summe :: [Int] -> Int

allPositive :: [Int] -> Bool
```
```solution
summe :: [Int] -> Int
summe = foldr (+) 0

allPositive :: [Int] -> Bool
allPositive = foldr (\x r -> x > 0 && r) True
```
> summe [1,2,3]
= 6
> summe []
= 0
> allPositive [1,2,3]
= True
> allPositive [1,0,3]
= False
> allPositive []
= True
+ summe foldr | `summe` must use `foldr`.
+ allPositive foldr | `allPositive` must use `foldr`.
- summe #recursion | `summe` must not call itself.
- allPositive #recursion | `allPositive` must not call itself.
! `foldr` takes the operation and then the base value. In the lambda `x` is the current element and `r` the result of the rest.

# 2.4 3. > 2.4.3.2
? How does the evaluation of `foldr (+) 0 [1,2,3]` put the brackets?
+ `1 + (2 + (3 + 0))`
- `((0 + 1) + 2) + 3`
- `3 + (2 + (1 + 0))`
- `(1 + 2) + (3 + 0)`
! `foldr` begins the calculation on the right, and the base value stands at the end. The result is 6.

# 2.4 3. > 2.4.4.1
? How does the evaluation of `foldl (+) 0 [1,2,3]` put the brackets?
+ `((0 + 1) + 2) + 3`
- `1 + (2 + (3 + 0))`
- `((3 + 2) + 1) + 0`
- `(0 + 1) + (2 + 3)`
! `foldl` begins on the left with the base value. The result is 6 too.

# 2.4 3. > 2.4.4.2
? Why do `foldr (+) 0 [1,2,3]` and `foldl (+) 0 [1,2,3]` give the same result?
+ Plus is associative, and 0 is its neutral element
- Both begin with the first element
- The list is sorted
- `foldr` and `foldl` always give the same result
! The brackets stand in different places, but for plus this makes no difference.

# 2.4 3. > 2.4.4.2
? For which operation do `foldr` and `foldl` give different results with the base value 0 and `[1,2,3]`?
+ `(-)`: `foldr` gives 2, `foldl` gives -6
- `(*)`: `foldr` gives 6, `foldl` gives 0
- `max`: `foldr` gives 3, `foldl` gives 0
- `(+)`: `foldr` gives 6, `foldl` gives -6
! $1-(2-(3-0))=2$, but $((0-1)-2)-3=-6$. Minus is not associative.

# 2.4 4. > 2.4.3.3 | 3
? Use `foldr` to implement the function `ffilter`.
. It returns all elements of a list that satisfy a given predicate. Do not use `filter`.
```start
ffilter :: (a -> Bool) -> [a] -> [a]
```
```solution
ffilter :: (a -> Bool) -> [a] -> [a]
ffilter p = foldr (\x r -> if p x then x : r else r) []
```
> ffilter even [1,2,3,4]
= [2,4]
> ffilter (> 5) [1,2]
= []
> ffilter (/= 'l') "haskell"
= "haske"
+ ffilter foldr | `ffilter` must use `foldr`.
- ffilter filter | `ffilter` must not use `filter`.
- ffilter #recursion | `ffilter` must not call itself.
! If `x` fits, it goes in front of the result `r` of the rest. If not, `r` stays as it is.

# 3.1 1. > 3.1.1 | 1
? Define a type alias `BookId` for the type `Int`.
```start
type BookId =
```
```solution
type BookId = Int
```
> (7 :: BookId)
= 7
> (7 :: BookId) + (1 :: Int)
= 8
! `type` gives an existing type another name. `data` would create a new type.

# 3.1 2. > 3.1.2.3
? How many values does the constructor `Film` hold, and of which types?
+ Three: `Int`, `String`, `Int`
- Three: `BookId`, `String`, `String`
- Two: `String`, `Int`
- One: a tuple
! The film ID and the running time are `Int`, the title is a `String`. `BookId` is only used for the book ID.

# 3.1 2. > 3.1.2.3 | 3
? Define the data type `Medium` with the constructors `Buch` and `Film`.
. (a) `Buch` (book): book ID, title and author
. (b) `Film`: film ID, title and running time in minutes
. Use the type `BookId` for the book ID, `Int` for the film ID and the running time, and `String` for all texts. It should be possible to display the values in GHCi.
```given
type BookId = Int
```
```start
data Medium =
```
```solution
data Medium
  = Buch BookId String String
  | Film Int String Int
  deriving (Show)
```
> Buch 1 "Faust" "Goethe"
= Buch 1 "Faust" "Goethe"
> Film 2 "Metropolis" 153
= Film 2 "Metropolis" 153
> [Film 3 "M" 111, Buch 4 "Emma" "Austen"]
= [Film 3 "M" 111,Buch 4 "Emma" "Austen"]
! Two variants mean two constructors with a bar between them. `deriving (Show)` makes the values visible.

# 3.1 3. > 3.1.3.2 | 2
? Implement the function `titel` that returns the title of a medium.
```given
type BookId = Int

data Medium
  = Buch BookId String String
  | Film Int String Int
  deriving (Show)
```
```start
titel :: Medium -> String
```
```solution
titel :: Medium -> String
titel (Buch _ t _) = t
titel (Film _ t _) = t
```
> titel (Buch 1 "Faust" "Goethe")
= "Faust"
> titel (Film 2 "Metropolis" 153)
= "Metropolis"
! Each constructor needs its own equation. Every value needs a place in the pattern, and the brackets keep it together.

# 3.1 4. > 3.1.3.3
? A film runs for exactly 120 minutes. What must `istLang` return?
+ `False`
- `True`
- `120`
- An error
! More than 120 minutes means `>` and not `>=`.

# 3.1 4. > 3.1.4 | 3
? Implement the function `istLang` that checks whether a medium is long.
. A book counts as long if its title has more than 20 characters. A film counts as long if its running time is more than 120 minutes.
```given
type BookId = Int

data Medium
  = Buch BookId String String
  | Film Int String Int
  deriving (Show)
```
```start
istLang :: Medium -> Bool
```
```solution
istLang :: Medium -> Bool
istLang (Buch _ t _) = length t > 20
istLang (Film _ _ m) = m > 120
```
> istLang (Buch 1 "Die Verwandlung" "Kafka")
= False
> istLang (Buch 2 "12345678901234567890" "A")
= False
> istLang (Buch 2 "123456789012345678901" "A")
= True
> istLang (Film 3 "Metropolis" 153)
= True
> istLang (Film 4 "Up" 120)
= False
! `length` counts the characters of the title, because a `String` is a list of characters.

# 3.1 5. > 3.1.4 | 3
? Implement the function `filterLang` that returns only the long media from a list of media.
. Use recursion and not the predefined function `filter`.
```given
type BookId = Int

data Medium
  = Buch BookId String String
  | Film Int String Int
  deriving (Show)

istLang :: Medium -> Bool
istLang (Buch _ t _) = length t > 20
istLang (Film _ _ m) = m > 120
```
```start
filterLang :: [Medium] -> [Medium]
```
```solution
filterLang :: [Medium] -> [Medium]
filterLang [] = []
filterLang (m:ms)
  | istLang m = m : filterLang ms
  | otherwise = filterLang ms
```
> filterLang [Film 1 "Metropolis" 153, Buch 2 "Faust" "Goethe", Film 3 "Up" 96]
= [Film 1 "Metropolis" 153]
> filterLang [Film 1 "A" 121, Film 2 "B" 122]
= [Film 1 "A" 121,Film 2 "B" 122]
> filterLang []
= []
+ filterLang #recursion | `filterLang` must call itself.
- filterLang filter | `filterLang` must not use `filter`.
! A long medium goes in front of the filtered rest, all others are skipped. The recursion goes on in both cases.

# 3.2 1. > 3.2.1.3 | 3
? Write the tree in Haskell with the data constructors `Leer` and `Knoten`.
. 4 is the root. Its left child is 2 with the children 1 and 3. Its right child is 7.
```given
data Baum a
  = Leer
  | Knoten (Baum a) a (Baum a)
  deriving (Show)
```
```start
baum :: Baum Int
```
```solution
baum :: Baum Int
baum = Knoten
  (Knoten (Knoten Leer 1 Leer) 2 (Knoten Leer 3 Leer))
  4
  (Knoten Leer 7 Leer)
```
> baum
= Knoten (Knoten (Knoten Leer 1 Leer) 2 (Knoten Leer 3 Leer)) 4 (Knoten Leer 7 Leer)
> case baum of Knoten _ wurzel _ -> wurzel
= 4
! Left tree, value, right tree. A node without children has `Leer` on both sides.

# 3.2 2. > 3.2.2.1
? What is the pre-order traversal of the tree? Write it as a list, for example `[1,2]`.
@ tree_sheet
= [4,2,1,3,7]
! Pre-order means node, left, right.

# 3.2 2. > 3.2.2.1
? What is the in-order traversal of the tree? Write it as a list.
@ tree_sheet
= [1,2,3,4,7]
! In-order means left, node, right.

# 3.2 2. > 3.2.2.1
? What is the post-order traversal of the tree? Write it as a list.
@ tree_sheet
= [1,3,2,7,4]
! Post-order means left, right, node. The root comes last.

# 3.2 2. > 3.2.3.3
? Is the tree a binary search tree?
@ tree_sheet
+ Yes, its in-order traversal is strictly ascending
- Yes, every node has two children
- No, 3 is larger than 2
- No, its pre-order traversal is not ascending
! In-order gives `[1,2,3,4,7]`. So all values on the left are smaller and all on the right are larger than each node.

# 3.2 3. > 3.2.2.2 | 3
? Implement the function `listeInOrder` that turns a tree into a list by in-order traversal.
```given
data Baum a
  = Leer
  | Knoten (Baum a) a (Baum a)
  deriving (Show)
```
```start
listeInOrder :: Baum a -> [a]
```
```solution
listeInOrder :: Baum a -> [a]
listeInOrder Leer           = []
listeInOrder (Knoten l x r) = listeInOrder l ++ [x] ++ listeInOrder r
```
> listeInOrder (Knoten (Knoten (Knoten Leer 1 Leer) 2 (Knoten Leer 3 Leer)) 4 (Knoten Leer 7 Leer))
= [1,2,3,4,7]
> listeInOrder (Knoten (Knoten Leer 'b' Leer) 'a' Leer)
= "ba"
! `++` joins lists, so `x` needs its own list `[x]`.

# 3.2 4. > 3.2.4 | 3
? Implement the function `istSortiert` that checks whether a list is sorted in strictly ascending order.
```start
istSortiert :: Ord a => [a] -> Bool
```
```solution
istSortiert :: Ord a => [a] -> Bool
istSortiert (x:y:rest) = x < y && istSortiert (y:rest)
istSortiert _          = True
```
> istSortiert [1,2,3,4,7]
= True
> istSortiert [1,1]
= False
> istSortiert [3,1,2]
= False
> istSortiert ([] :: [Int])
= True
> istSortiert [5]
= True
! `y` must also be compared with its successor, so it stays in the list. "Strictly" excludes equal values.

# 3.2 5. > 3.2.5 | 2
? Implement the function `istBST` that checks whether a tree is a binary search tree.
. Use `listeInOrder` and `istSortiert`, and the composition operator `(.)`.
```given
data Baum a
  = Leer
  | Knoten (Baum a) a (Baum a)
  deriving (Show)

listeInOrder :: Baum a -> [a]
listeInOrder Leer           = []
listeInOrder (Knoten l x r) = listeInOrder l ++ [x] ++ listeInOrder r

istSortiert :: Ord a => [a] -> Bool
istSortiert (x:y:rest) = x < y && istSortiert (y:rest)
istSortiert _          = True
```
```start
istBST :: Ord a => Baum a -> Bool
```
```solution
istBST :: Ord a => Baum a -> Bool
istBST = istSortiert . listeInOrder
```
> istBST (Knoten (Knoten (Knoten Leer 1 Leer) 2 (Knoten Leer 3 Leer)) 4 (Knoten Leer 7 Leer))
= True
> istBST (Knoten (Knoten Leer 1 (Knoten Leer 6 Leer)) 4 Leer)
= False
> istBST (Knoten (Knoten Leer 4 Leer) 4 Leer)
= False
+ istBST . | `istBST` must use the operator `(.)`.
! The function on the right runs first: tree to list, then list to `Bool`.

# 3.3 1. > 3.3.1.2
? What is the result of `[x^2 | x <- [1..5]]`? Write the list.
= [1,4,9,16,25]
! Every number from 1 to 5 is squared.

# 3.3 1. > 3.3.2.2
? What is the result of `[x*y | x <- [1..3], y <- [1..2]]`? Write the list.
= [1,2,2,4,3,6]
! For each `x`, `y` runs completely: $1\cdot1$, $1\cdot2$, then $2\cdot1$, $2\cdot2$, then $3\cdot1$, $3\cdot2$.

# 3.3 2. > 3.3.2.2
? What is the result of `[x*y | y <- [1..2], x <- [1..3]]`, with the two generators swapped? Write the list.
= [1,2,3,2,4,6]
! Now `x` runs completely for `y = 1`, and then again for `y = 2`.

# 3.3 2. > 3.3.2.2
? What changes when the order of the two generators is swapped?
+ Only the order of the elements, because the generator on the right runs fastest
- Nothing, multiplication is commutative
- The number of elements
- Only the first and the last element
! Both lists have the same 6 products. The generator on the left changes slowly.

# 3.3 3. > 3.3.3.2 | 2
? Give a list comprehension that creates all numbers from 1 to 30 that are divisible by 3 without remainder.
```start
zahlen :: [Int]
zahlen =
```
```solution
zahlen :: [Int]
zahlen = [x | x <- [1..30], x `mod` 3 == 0]
```
> zahlen
= [3,6,9,12,15,18,21,24,27,30]
> length zahlen
= 10
+ zahlen #comprehension | `zahlen` must be a list comprehension.
! `mod` gives the remainder. The condition stands behind the generator.

# 3.3 4. > 3.3.2.3 | 3
? Give a list comprehension that creates the list `[(1,1),(1,2),(1,3),(2,2),(2,3),(3,3)]`.
```start
paare :: [(Int, Int)]
paare =
```
```solution
paare :: [(Int, Int)]
paare = [(x, y) | x <- [1..3], y <- [x..3]]
```
> paare
= [(1,1),(1,2),(1,3),(2,2),(2,3),(3,3)]
> length paare
= 6
+ paare #comprehension | `paare` must be a list comprehension.
! The left number changes slowly, so its generator stands on the left. `y` begins at `x`.

# 3.4 1. > 3.4.1.2 | 2
? Implement `doubleAll` using only a list comprehension.
. It takes a list of integers and doubles every element.
```start
doubleAll :: [Int] -> [Int]
```
```solution
doubleAll :: [Int] -> [Int]
doubleAll xs = [2 * x | x <- xs]
```
> doubleAll [1,2,3]
= [2,4,6]
> doubleAll []
= []
> doubleAll [-5,0]
= [-10,0]
+ doubleAll #comprehension | `doubleAll` must use a list comprehension.
! The calculation stands in front of the bar, the generator behind it.

# 3.4 2. > 3.4.1.4
? What is the largest number whose square has at most three digits?
= 31
! $31^2=961$ has three digits, $32^2=1024$ has four. So `x` runs from 1 to 31 in `oddSquares`.

# 3.4 2. > 3.4.1.3 | 2
? Implement `oddSquares` using only a list comprehension.
. It creates a list of all odd square numbers with at most three digits.
```start
oddSquares :: [Int]
```
```solution
oddSquares :: [Int]
oddSquares = [x * x | x <- [1..31], odd x]
```
> oddSquares
= [1,9,25,49,81,121,169,225,289,361,441,529,625,729,841,961]
> length oddSquares
= 16
+ oddSquares #comprehension | `oddSquares` must use a list comprehension.
! The square of `x` is odd exactly when `x` is odd.

# 3.4 3. > 3.4.2 | 2
? Implement `multiplesOfThree` using only a list comprehension.
. It takes a positive integer and returns all its positive divisors that are divisible by 3. Example: `multiplesOfThree 12` gives `[3,6,12]`.
```start
multiplesOfThree :: Int -> [Int]
```
```solution
multiplesOfThree :: Int -> [Int]
multiplesOfThree n = [d | d <- [1..n], n `mod` d == 0, d `mod` 3 == 0]
```
> multiplesOfThree 12
= [3,6,12]
> multiplesOfThree 18
= [3,6,9,18]
> multiplesOfThree 10
= []
+ multiplesOfThree #comprehension | `multiplesOfThree` must use a list comprehension.
! Two conditions stand behind the generator: `d` divides `n`, and 3 divides `d`. Both must hold.

# 3.4 4. > 3.4.3
? How many pairs does `pairsIncreasing 5` create, so all $(x,y)$ with $1\le x<y\le 5$?
= 10
! For $x=1,2,3,4$ there are 4, 3, 2 and 1 pairs.

# 3.4 4. > 3.4.3 | 2
? Implement `pairsIncreasing` using only a list comprehension.
. It takes an integer `n` and creates all pairs of numbers $(x,y)$ with $1\le x<y\le n$. Example: `pairsIncreasing 3` gives `[(1,2),(1,3),(2,3)]`.
```start
pairsIncreasing :: Int -> [(Int, Int)]
```
```solution
pairsIncreasing :: Int -> [(Int, Int)]
pairsIncreasing n = [(x, y) | x <- [1..n], y <- [x+1..n]]
```
> pairsIncreasing 3
= [(1,2),(1,3),(2,3)]
> pairsIncreasing 1
= []
> length (pairsIncreasing 5)
= 10
+ pairsIncreasing #comprehension | `pairsIncreasing` must use a list comprehension.
! `y` must be larger than `x`, so it begins at `x+1`.

# 3.4 5. > 3.4.4.4 | 3
? Implement `position` using only a list comprehension.
. It takes an element and a list and returns all indices at which the element occurs. Example: `position 0 [1,0,0,1,0]` gives `[1,2,4]`.
```start
position :: Eq a => a -> [a] -> [Int]
```
```solution
position :: Eq a => a -> [a] -> [Int]
position e xs = [i | (i, x) <- zip [0..] xs, x == e]
```
> position 0 [1,0,0,1,0]
= [1,2,4]
> position 'l' "haskell"
= [5,6]
> position 9 [1,2]
= []
+ position #comprehension | `position` must use a list comprehension.
! `zip [0..] xs` gives every element its index, counted from 0. The condition looks at the element, the result is the index.

# 4.1 a) > 4.1.3.2
? Why is `solutionsAll [2,3] 2` the empty list, although `solutions [2,3] 2` finds the expression `2`?
+ The 3 would not be used
- 2 is smaller than 3
- The order of the numbers is wrong
- `eval` returns an empty list for 2
! `solutionsAll` must use every input number exactly once. With 2 and 3 together the four operations never give 2.

# 4.1 a) > 4.1.3.2
? `choices` returns all permutations of all partial lists. What does `solutionsAll` need instead?
+ Permutations of the whole list
- Partial lists without the permutations
- A new constructor in `Op`
- A different `eval`
! Each permutation of the whole list contains every number once. The existing helper functions stay as they are.

# 4.1 a) > 4.1.5 | 5
? Implement the function `solutionsAll` that uses every input number exactly once.
. Do not change the existing helper functions.
. Example: `solutionsAll [2,3] 2` gives `[]`, and `solutionsAll [2,3] 5` gives `[(2+3),(3+2)]`.
```given
''' '$countdownProgram' r'''

```
```start
solutionsAll :: [Int] -> Int -> [Expr]
```
```solution
solutionsAll :: [Int] -> Int -> [Expr]
solutionsAll ns n =
  [e | ns' <- perms ns, e <- exprs ns', eval e == [n]]
```
> solutionsAll [2,3] 2
= []
> solutionsAll [2,3] 5
= [(2+3),(3+2)]
> solutionsAll [4] 4
= [4]
> solutionsAll [1,2,3] 9
= [((1+2)*3),((2+1)*3),(3*(1+2)),(3*(2+1))]
! `perms` gives every order of the whole list. `eval` returns a list, so it is compared with `[n]`.

# 4.1 b) > 4.1.4.2
? For powers the base is greater than 1 and the exponent lies in the interval $[2,4]$. Which line belongs to `valid`?
+ `valid Pow x y = x > 1 && y >= 2 && y <= 4`
- `valid Pow x y = x > 1 && y > 2 && y < 4`
- `valid Pow x y = x >= 1 && y >= 2 && y <= 4`
- `valid Pow x y = x ^ y`
! The interval includes 2 and 4, but the base 1 is not allowed.

# 4.1 b) > 4.1.4.1
? `Pow` is in `Op`, `show`, `valid` and `apply`, but `solutions [2,3] 8` still finds nothing. What is missing?
+ `Pow` in the list of operations in `combine`
- A new constructor in `Expr`
- A new equation in `eval`
- `Pow` in the function `perms`
! `combine` builds the expressions with `o <- [Add, Sub, Mul, Div]`. Without `Pow` there, no power is ever tried.

# 4.1 b) > 4.1.4.1 | 7
? Extend the data type `Op` by the constructor `Pow`.
. Adapt the Show instance and the functions `valid`, `apply` and `combine`.
. The base is greater than 1, the exponent lies in the interval $[2,4]$, and the power is displayed with the character `^`.
. Example: `eval (App Pow (Val 2) (Val 3))` gives `[8]`, and `solutions [2,3] 8` gives `[(2^3)]`.
```given
''' '$countdownProgram' r'''

```
```start
data Op = Add | Sub | Mul | Div

instance Show Op where
  show Add = "+"
  show Sub = "-"
  show Mul = "*"
  show Div = "/"

valid :: Op -> Int -> Int -> Bool
valid Add _ _ = True
valid Sub x y = x > y
valid Mul _ _ = True
valid Div x y = x `mod` y == 0

apply :: Op -> Int -> Int -> Int
apply Add x y = x + y
apply Sub x y = x - y
apply Mul x y = x * y
apply Div x y = x `div` y

combine :: Expr -> Expr -> [Expr]
combine l r = [App o l r | o <- [Add, Sub, Mul, Div]]
```
```solution
data Op = Add | Sub | Mul | Div | Pow

instance Show Op where
  show Add = "+"
  show Sub = "-"
  show Mul = "*"
  show Div = "/"
  show Pow = "^"

valid :: Op -> Int -> Int -> Bool
valid Add _ _ = True
valid Sub x y = x > y
valid Mul _ _ = True
valid Div x y = x `mod` y == 0
valid Pow x y = x > 1 && y >= 2 && y <= 4

apply :: Op -> Int -> Int -> Int
apply Add x y = x + y
apply Sub x y = x - y
apply Mul x y = x * y
apply Div x y = x `div` y
apply Pow x y = x ^ y

combine :: Expr -> Expr -> [Expr]
combine l r = [App o l r | o <- [Add, Sub, Mul, Div, Pow]]
```
> App Pow (Val 2) (Val 3)
= (2^3)
> eval (App Pow (Val 2) (Val 3))
= [8]
> eval (App Pow (Val 1) (Val 3))
= []
> eval (App Pow (Val 2) (Val 5))
= []
> eval (App Pow (Val 3) (Val 4))
= [81]
> solutions [2,3] 8
= [(2^3)]
! A new operation needs one place in each of the five parts. Without the change in `combine`, `solutions` never tries it.

# 4.2 a) > 4.2.2.3
? Insertion sort of `[5,2,4,1,3]` from left to right. What is the sorted list after inserting 5 and 2? Write the list.
= [2,5]
! 5 is inserted into the empty list. 2 is smaller, so it goes in front of it.

# 4.2 a) > 4.2.2.3
? Insertion sort of `[5,2,4,1,3]`. What is the sorted list after the third insertion step?
= [2,4,5]
! 4 goes between 2 and 5.

# 4.2 a) > 4.2.2.3
? Insertion sort of `[5,2,4,1,3]`. What is the sorted list after the fourth insertion step?
= [1,2,4,5]
! 1 is smaller than all elements. The last step then inserts 3: `[1,2,3,4,5]`.

# 4.2 b) > 4.2.3.2
? Quicksort of `[4,1,6,2,5,3]` with the first element as the pivot. What are the pivot and the two sublists of the first step?
+ Pivot 4, left `[1,2,3]`, right `[6,5]`
- Pivot 4, left `[6,5]`, right `[1,2,3]`
- Pivot 3, left `[1,2]`, right `[4,6,5]`
- Pivot 4, left `[1,2,3,4]`, right `[6,5]`
! Smaller values stand on the left, larger or equal values on the right. The order inside the sublists stays, and the pivot is in neither of them.

# 4.2 b) > 4.2.3.3
? The left sublist is `[1,2,3]`. What does the next step give?
+ Pivot 1, left `[]`, right `[2,3]`
- Pivot 2, left `[1]`, right `[3]`
- Pivot 1, left `[2,3]`, right `[]`
- Pivot 3, left `[1,2]`, right `[]`
! The pivot is again the first element, and nothing is smaller than 1. After that, `[2,3]` has the pivot 2, left `[]` and right `[3]`.

# 4.2 b) > 4.2.3.3
? The right sublist is `[6,5]`. What does the next step give?
+ Pivot 6, left `[5]`, right `[]`
- Pivot 5, left `[]`, right `[6]`
- Pivot 6, left `[]`, right `[5]`
- It is already sorted
! 5 is smaller than 6, so it goes to the left. Together: `[1,2,3]`, 4, `[5,6]`.

# 4.2 c) > 4.2.4.2
? Which of the three lists is particularly good for insertion sort, and why?
+ `[1,2,3,4,5]`, because every new element is already in the right place
- `[5,4,3,2,1]`, because every new element goes to the front
- `[3,1,5,2,4]`, because it is mixed
- All three are equally good
! If a new element is compared from the right end, each one needs only one comparison: 4 in total.

# 4.2 c) > 4.2.4.2
? Which of the three lists is particularly bad for insertion sort, and why?
+ `[5,4,3,2,1]`, because every new element must pass all sorted elements
- `[1,2,3,4,5]`, because there is nothing to sort
- `[3,1,5,2,4]`, because no element is in the right place
- `[5,4,3,2,1]`, because it has the largest values
! It needs $1+2+3+4=10$ comparisons from the right end.

# 4.2 c) > 4.2.4.3
? Why are lists that are already sorted bad for quicksort with the first element as the pivot?
+ One sublist is always empty, so the list gets shorter by only one element each time
- The pivot is always in the middle
- Quicksort does not stop for sorted lists
- Equal values end up in the wrong sublist
! The effort grows with $n^2$. With two sublists of similar size it would be about $n\cdot\log n$.

# 4.3 a) > 4.3.2.2
? `insertDesc x (y:ys)` keeps a list in descending order. When does `x` go in front of `y`?
+ If `x >= y`
- If `x <= y`
- If `x < y`
- Always
! The largest value stands first.

# 4.3 a) > 4.3.4 | 5
? Implement `insertDesc` and `insertionSortDesc`, which return their results in descending order.
. `insertDesc` inserts one element into a list that is already sorted in descending order. Example: `insertionSortDesc [3,1,5,2,4]` gives `[5,4,3,2,1]`.
```start
insertDesc :: Ord a => a -> [a] -> [a]

insertionSortDesc :: Ord a => [a] -> [a]
```
```solution
insertDesc :: Ord a => a -> [a] -> [a]
insertDesc x [] = [x]
insertDesc x (y:ys)
  | x >= y    = x : y : ys
  | otherwise = y : insertDesc x ys

insertionSortDesc :: Ord a => [a] -> [a]
insertionSortDesc = foldr insertDesc []
```
> insertDesc 3 [5,4,2,1]
= [5,4,3,2,1]
> insertDesc 0 []
= [0]
> insertionSortDesc [3,1,5,2,4]
= [5,4,3,2,1]
> insertionSortDesc "haskell"
= "sllkhea"
> insertionSortDesc [2,2,1]
= [2,2,1]
+ insertDesc #recursion | `insertDesc` must call itself.
+ insertionSortDesc insertDesc | `insertionSortDesc` must use `insertDesc`.
! Only the comparison differs from the ascending version. `foldr` inserts all elements into the empty list.

# 4.3 b) > 4.3.3.4
? The last element of `xs` is the pivot. Which functions give the pivot and the other elements?
+ `last xs` and `init xs`
- `last xs` and `tail xs`
- `head xs` and `tail xs`
- `init xs` and `last xs`
! `init` returns everything except the last element. With `tail` the first element would be lost and the pivot would appear twice.

# 4.3 b) > 4.3.4 | 5
? Implement `quickSortLastPivot` so that the last element of a nonempty input list is always the pivot.
. Example: `quickSortLastPivot [4,2,5,1,3]` gives `[1,2,3,4,5]`.
```start
quickSortLastPivot :: Ord a => [a] -> [a]
```
```solution
quickSortLastPivot :: Ord a => [a] -> [a]
quickSortLastPivot [] = []
quickSortLastPivot xs =
  quickSortLastPivot [x | x <- rest, x < p]
  ++ [p]
  ++ quickSortLastPivot [x | x <- rest, x >= p]
  where
    p    = last xs
    rest = init xs
```
> quickSortLastPivot [4,2,5,1,3]
= [1,2,3,4,5]
> quickSortLastPivot ([] :: [Int])
= []
> quickSortLastPivot [2,1,2]
= [1,2,2]
> quickSortLastPivot "haskell"
= "aehklls"
+ quickSortLastPivot #recursion | `quickSortLastPivot` must call itself.
! Values equal to the pivot must be in one part, or they would be lost. The pivot itself is in neither part, so the lists get shorter.

# 4.4 a) > 4.4.2.2
? Why does the type `Baum` from the lecture not allow empty trees?
+ Both constructors, `Blatt` and `Knoten`, hold at least one value
- It has no `deriving (Show)`
- `a` may not be empty
- A `Knoten` must have two different subtrees
! The smallest tree is `Blatt x`. A new constructor without a value is needed.

# 4.4 a) > 4.4.2.2 | 3
? Define a new data type `BaumExt a` that also allows empty trees.
. Use the constructors `Leer`, `BlattExt` (one value) and `KnotenExt` (left tree, value, right tree). It should be possible to display the trees.
```start
data BaumExt a =
```
```solution
data BaumExt a
  = Leer
  | BlattExt a
  | KnotenExt (BaumExt a) a (BaumExt a)
  deriving (Show)
```
> KnotenExt Leer 5 (BlattExt 7)
= KnotenExt Leer 5 (BlattExt 7)
> KnotenExt (BlattExt 'a') 'b' Leer
= KnotenExt (BlattExt 'a') 'b' Leer
! `Leer` holds no value. The subtrees of a node are again of the type `BaumExt a`.

# 4.4 b) > 4.4.3.2
? The tree is the single leaf `BlattExt 6`, and 6 is inserted again. What is the result?
+ `KnotenExt (BlattExt 6) 6 Leer`
- `KnotenExt Leer 6 (BlattExt 6)`
- `BlattExt 6`
- `KnotenExt Leer 6 Leer`
! The leaf becomes a node. Smaller or equal values go to the left, and the right side stays empty.

# 4.4 b) > 4.4.3.2 | 5
? Implement `insertBST` so that smaller or equal values are inserted on the left and larger values on the right.
. If the tree is empty, a new leaf is created. Also consider the case in which an existing leaf is extended by a new value.
```given
data BaumExt a
  = Leer
  | BlattExt a
  | KnotenExt (BaumExt a) a (BaumExt a)
  deriving (Show)
```
```start
insertBST :: Ord a => a -> BaumExt a
          -> BaumExt a
```
```solution
insertBST :: Ord a => a -> BaumExt a
          -> BaumExt a
insertBST x Leer = BlattExt x
insertBST x (BlattExt y)
  | x <= y    = KnotenExt (BlattExt x) y Leer
  | otherwise = KnotenExt Leer y (BlattExt x)
insertBST x (KnotenExt l y r)
  | x <= y    = KnotenExt (insertBST x l) y r
  | otherwise = KnotenExt l y (insertBST x r)
```
> insertBST 4 Leer
= BlattExt 4
> insertBST 2 (BlattExt 4)
= KnotenExt (BlattExt 2) 4 Leer
> insertBST 4 (BlattExt 4)
= KnotenExt (BlattExt 4) 4 Leer
> insertBST 5 (KnotenExt (BlattExt 2) 4 Leer)
= KnotenExt (BlattExt 2) 4 (BlattExt 5)
> insertBST 1 (KnotenExt (BlattExt 2) 4 (BlattExt 5))
= KnotenExt (KnotenExt (BlattExt 1) 2 Leer) 4 (BlattExt 5)
+ insertBST #recursion | `insertBST` must call itself.
! One equation for each constructor. In a node only one side changes, and the other side is copied as it is.

# 4.4 c) > 4.4.4 | 3
? Implement `inOrder`, which returns a list.
. Process the left subtree, then the value at the node and finally the right subtree.
```given
data BaumExt a
  = Leer
  | BlattExt a
  | KnotenExt (BaumExt a) a (BaumExt a)
  deriving (Show)
```
```start
inOrder :: BaumExt a -> [a]
```
```solution
inOrder :: BaumExt a -> [a]
inOrder Leer              = []
inOrder (BlattExt x)      = [x]
inOrder (KnotenExt l x r) = inOrder l ++ [x] ++ inOrder r
```
> inOrder (KnotenExt (KnotenExt (BlattExt 1) 2 Leer) 4 (BlattExt 5))
= [1,2,4,5]
> inOrder (BlattExt 'x')
= "x"
> length (inOrder Leer)
= 0
! A leaf gives a list with one element. All parts must be lists for `++`.

# 4.4 d) > 4.4.5.1
? `foldr insertBST Leer [4,2,5,1,3,2]` builds the search tree. Which value is at the root?
= 2
! `foldr` begins at the end of the list. The last 2 is inserted into the empty tree and stays the root.

# 4.4 d) > 4.4.6 | 3
? Implement the function `treeSort`.
. Build a search tree from the input list with `foldr` and `insertBST`, and then traverse it with `inOrder`. Example: `treeSort [4,2,5,1,3,2]` gives `[1,2,2,3,4,5]`.
```given
data BaumExt a
  = Leer
  | BlattExt a
  | KnotenExt (BaumExt a) a (BaumExt a)
  deriving (Show)

insertBST :: Ord a => a -> BaumExt a -> BaumExt a
insertBST x Leer = BlattExt x
insertBST x (BlattExt y)
  | x <= y    = KnotenExt (BlattExt x) y Leer
  | otherwise = KnotenExt Leer y (BlattExt x)
insertBST x (KnotenExt l y r)
  | x <= y    = KnotenExt (insertBST x l) y r
  | otherwise = KnotenExt l y (insertBST x r)

inOrder :: BaumExt a -> [a]
inOrder Leer              = []
inOrder (BlattExt x)      = [x]
inOrder (KnotenExt l x r) = inOrder l ++ [x] ++ inOrder r
```
```start
treeSort :: Ord a => [a] -> [a]
```
```solution
treeSort :: Ord a => [a] -> [a]
treeSort xs = inOrder (foldr insertBST Leer xs)
```
> treeSort [4,2,5,1,3,2]
= [1,2,2,3,4,5]
> treeSort "haskell"
= "aehklls"
> treeSort ([] :: [Int])
= []
+ treeSort foldr | `treeSort` must use `foldr`.
+ treeSort insertBST | `treeSort` must use `insertBST`.
+ treeSort inOrder | `treeSort` must use `inOrder`.
! First the tree is built from the list, then it is read in order.

# 5.1 > 5.1.2.1
? What does `anzeige "haskell" ['s', 'l']` return?
+ `"--s--ll"`
- `"sll"`
- `"ha-ke--"`
- `"--s--l-"`
! Every letter `s` and `l` is shown at its place, all others become `-`.

# 5.1 > 5.1.2.1
? In the sample run the letters u, k, l and h were guessed. What does `anzeige` return for "haskell" now?
+ `"h--k-ll"`
- `"hkll"`
- `"-ukl-h-"`
- `"h--k-l-"`
! The letters stay in the order of the word. u does not occur, so it changes nothing.

# 5.1 > 5.1.4 | 3
? Implement the function `anzeige` that partly uncovers a secret word.
. Letters that have already been guessed are shown, all others are replaced by `-`. Use a list comprehension. Example: `anzeige "haskell" ['s', 'l']` gives `"--s--ll"`.
```start
anzeige :: String -> [Char] -> String
```
```solution
anzeige :: String -> [Char] -> String
anzeige wort geraten =
  [if c `elem` geraten then c else '-' | c <- wort]
```
> anzeige "haskell" ['s', 'l']
= "--s--ll"
> anzeige "haskell" []
= "-------"
> anzeige "haskell" "lleksah"
= "haskell"
> anzeige "" ['x']
= ""
+ anzeige #comprehension | `anzeige` must use a list comprehension.
! Every character stays in the list, so the choice stands in front of the bar as if-then-else, and not as a condition behind it.

# 5.2 > 5.2.2.3
? In the sample run u, k, l, h, a and s were guessed. What does `fertig "haskell" "uklhas"` return?
+ `False`
- `True`
- `"hask-ll"`
- An error
! The letter e is still missing. The wrong guess u does not matter.

# 5.2 > 5.2.3
? Which predefined list function fits `fertig`, and which list must it go through?
+ `all`, through the letters of the word
- `any`, through the letters of the word
- `all`, through the letters guessed
- `any`, through the letters guessed
! Every letter of the word must be guessed. The other way round a single right letter would be enough.

# 5.2 > 5.2.1.3 | 2
? Implement the function `fertig` that checks whether all letters of the secret word have already been guessed.
. Use a predefined list function for this. Example: `fertig "test" ['t','e','s']` gives `True`.
```start
fertig :: String -> [Char] -> Bool
```
```solution
fertig :: String -> [Char] -> Bool
fertig wort geraten = all (`elem` geraten) wort
```
> fertig "test" ['t','e','s']
= True
> fertig "test" ['t','e']
= False
> fertig "test" "xset"
= True
> fertig "" []
= True
- fertig #recursion | `fertig` must not call itself. Use a predefined list function.
! `all` is `True` exactly when the condition holds for every element of the list.

# 5.3 (1) > 5.3.2.1
? Which line of `spiel` prints the current state of the game?
+ `putStrLn (anzeige wort geraten)`
- `anzeige wort geraten`
- `putStrLn anzeige wort geraten`
- `return (anzeige wort geraten)`
! `anzeige` only calculates the text. `putStrLn` prints it, and the brackets make it one argument.

# 5.3 (2) > 5.3.3.3
? Which condition tests whether the whole word has been guessed, and how many attempts were used?
+ `fertig wort geraten`, and `length geraten` attempts
- `wort == geraten`, and `length wort` attempts
- `fertig geraten wort`, and `maxV` attempts
- `null geraten`, and `length geraten` attempts
! Every guess is one element of `geraten`. The order of the guesses differs from the word, so `==` does not work.

# 5.3 (3) > 5.3.3.3
? The limit of attempts is `maxV`. Which condition shows that it has been reached?
+ `length geraten >= maxV`
- `length geraten < maxV`
- `length wort >= maxV`
- `geraten >= maxV`
! Every guess counts as one attempt. This test must stand behind the test for victory, or a word that is completed with the last attempt would lose.

# 5.3 (4) > 5.3.3.2
? A new letter `c` was read. Which call continues the game?
+ `spiel wort (c : geraten) maxV`
- `spiel wort geraten (maxV - 1)`
- `spiel wort (geraten ++ c) maxV`
- `spiel (c : wort) geraten maxV`
! The list of guesses grows by one element. `geraten ++ c` is a type error, because `c` is not a list.

# 5.3 (4) > 5.3.3.3
? The maximum is 7 attempts and `geraten` has 3 elements. How many remaining attempts does `spiel` show?
= 4
! `maxV - length geraten` is $7-3=4$.

# 5.3 (1); (2); (3); (4) > 5.3.4 | 9
? Implement the recursive game loop `spiel`.
. It receives the secret word, the letters guessed so far and the maximum number of attempts. In every call:
. (1) the current state of the game is printed with `anzeige`,
. (2) if the whole word has been guessed, `Gewonnen nach 7 Versuchen!` appears with the number of attempts,
. (3) if the limit of attempts has been reached, `Verloren! Das Wort war haskell` appears with the secret word,
. (4) otherwise `Rate einen Buchstaben (7 Versuche uebrig): ` is shown without a new line, a line is read with `getLine`, and the game continues with its first letter.
. Every guessed letter counts as one attempt.
```given
anzeige :: String -> [Char] -> String
anzeige wort geraten =
  [if c `elem` geraten then c else '-' | c <- wort]

fertig :: String -> [Char] -> Bool
fertig wort geraten = all (`elem` geraten) wort
```
```start
spiel :: String -> [Char] -> Int -> IO ()
spiel wort geraten maxV = do
```
```solution
spiel :: String -> [Char] -> Int -> IO ()
spiel wort geraten maxV = do
  putStrLn (anzeige wort geraten)
  let versuche = length geraten
  if fertig wort geraten
    then putStrLn ("Gewonnen nach " ++ show versuche ++ " Versuchen!")
    else if versuche >= maxV
      then putStrLn ("Verloren! Das Wort war " ++ wort)
      else do
        putStr ("Rate einen Buchstaben (" ++ show (maxV - versuche) ++ " Versuche uebrig): ")
        zeile <- getLine
        spiel wort (head zeile : geraten) maxV
```
> spiel "haskell" [] 7
< u|k|l|h|a|s|e
= -------
= Rate einen Buchstaben (7 Versuche uebrig): -------
= Rate einen Buchstaben (6 Versuche uebrig): ---k---
= Rate einen Buchstaben (5 Versuche uebrig): ---k-ll
= Rate einen Buchstaben (4 Versuche uebrig): h--k-ll
= Rate einen Buchstaben (3 Versuche uebrig): ha-k-ll
= Rate einen Buchstaben (2 Versuche uebrig): hask-ll
= Rate einen Buchstaben (1 Versuche uebrig): haskell
= Gewonnen nach 7 Versuchen!
> spiel "test" "xy" 2
= ----
= Verloren! Das Wort war test
> spiel "ab" [] 1
< a
= --
= Rate einen Buchstaben (1 Versuche uebrig): a-
= Verloren! Das Wort war ab
+ spiel #recursion | `spiel` must call itself.
+ spiel anzeige | `spiel` must use `anzeige`.
! The test for victory stands before the test for the limit. So a word that is completed with the last attempt still wins, as in the sample run.

# 5.4 > 5.4.2.2
? Why does `sgetLine` use `getCh` and not `getChar`?
+ `getChar` would show the typed character on the screen
- `getChar` returns no character
- `getCh` reads a whole line
- `getChar` cannot read the Enter key
! The secret word must not be visible. So the program reads without echo and prints `-` itself.

# 5.4 > 5.4.1.2
? What must `sgetLine` return when the Enter key was pressed?
+ `return []`
- `return '\n'`
- `return ()`
- `[]`
! Enter ends the input, so nothing follows. `[]` alone would not be an action, and `return ()` has the wrong type.

# 5.4 > 5.4.3 | 6
? Implement the function `sgetLine` that reads a string without showing the characters that are typed.
. Instead, a `-` is printed for every character. Use the helper function `getCh`, which reads a character without printing it.
. The input ends with the Enter key `'\n'`. Then print a new line and return the text without the `'\n'`.
```given
import System.IO

getCh :: IO Char
getCh = do
  hSetEcho stdin False
  c <- getChar
  hSetEcho stdin True
  return c
```
```start
sgetLine :: IO String
sgetLine = do
```
```solution
sgetLine :: IO String
sgetLine = do
  c <- getCh
  if c == '\n'
    then do
      putChar '\n'
      return []
    else do
      putChar '-'
      cs <- sgetLine
      return (c : cs)
```
> sgetLine >>= putStrLn . reverse
< haskell
= -------
= lleksah
> sgetLine >>= print . length
< a b
= ---
= 3
> sgetLine >>= print
< 
= 
= ""
+ sgetLine getCh | `sgetLine` must use `getCh`.
! The screen shows `-`, but `return (c : cs)` contains the character that was typed.

# 5.5 (1) > 5.3.2.2
? Which line of `hangman` reads the secret word?
+ `wort <- sgetLine`
- `let wort = sgetLine`
- `wort = sgetLine`
- `sgetLine wort`
! `<-` runs the action and names its result. With `let`, `wort` would be the action itself and not a text.

# 5.5 (2) > 5.5.2.3
? `getNat :: String -> IO Int` asks for a number with the given text. Which line reads the maximum number of attempts?
+ `maxV <- getNat "Maximale Anzahl an Versuchen: "`
- `let maxV = getNat "Maximale Anzahl an Versuchen: "`
- `maxV <- getNat`
- `maxV = read "Maximale Anzahl an Versuchen: "`
! `getNat` needs the text for the question, and `<-` takes the number out of the action.

# 5.5 (3) > 5.5.3.1
? Which line starts the game with `spiel`?
+ `spiel wort [] maxV`
- `spiel wort maxV`
- `spiel wort wort maxV`
- `spiel [] wort maxV`
! At the beginning no letter has been guessed, so the list is empty.

# 5.5 (1); (2); (3) > 5.5.4 | 5
? Implement the function `hangman` that starts the game.
. (1) Print the line `Gib ein geheimes Wort ein:` and read the secret word with `sgetLine`.
. (2) Read the maximum number of attempts with `getNat "Maximale Anzahl an Versuchen: "`.
. (3) Print an empty line and the line `Spiel startet!`, and start the game with `spiel`.
```given
import System.IO
import Data.Char (isDigit)

getCh :: IO Char
getCh = do
  hSetEcho stdin False
  c <- getChar
  hSetEcho stdin True
  return c

sgetLine :: IO String
sgetLine = do
  c <- getCh
  if c == '\n'
    then do { putChar '\n'; return [] }
    else do { putChar '-'; cs <- sgetLine; return (c : cs) }

getNat :: String -> IO Int
getNat prompt = do
  putStr prompt
  zeile <- getLine
  if zeile /= "" && all isDigit zeile
    then return (read zeile)
    else do
      putStrLn "Bitte eine Zahl eingeben."
      getNat prompt

anzeige :: String -> [Char] -> String
anzeige wort geraten =
  [if c `elem` geraten then c else '-' | c <- wort]

spiel :: String -> [Char] -> Int -> IO ()
spiel wort geraten maxV = do
  putStrLn (anzeige wort geraten)
  if all (`elem` geraten) wort
    then putStrLn ("Gewonnen nach " ++ show (length geraten) ++ " Versuchen!")
    else if length geraten >= maxV
      then putStrLn ("Verloren! Das Wort war " ++ wort)
      else do
        putStr ("Rate einen Buchstaben (" ++ show (maxV - length geraten) ++ " Versuche uebrig): ")
        zeile <- getLine
        spiel wort (take 1 zeile ++ geraten) maxV
```
```start
hangman :: IO ()
hangman = do
```
```solution
hangman :: IO ()
hangman = do
  putStrLn "Gib ein geheimes Wort ein:"
  wort <- sgetLine
  maxV <- getNat "Maximale Anzahl an Versuchen: "
  putStrLn ""
  putStrLn "Spiel startet!"
  spiel wort [] maxV
```
> hangman
< ab|3|a|b
= Gib ein geheimes Wort ein:
= --
= Maximale Anzahl an Versuchen: 
= Spiel startet!
= --
= Rate einen Buchstaben (3 Versuche uebrig): a-
= Rate einen Buchstaben (2 Versuche uebrig): ab
= Gewonnen nach 2 Versuchen!
> hangman
< x|1|y
= Gib ein geheimes Wort ein:
= -
= Maximale Anzahl an Versuchen: 
= Spiel startet!
= -
= Rate einen Buchstaben (1 Versuche uebrig): -
= Verloren! Das Wort war x
+ hangman sgetLine | `hangman` must use `sgetLine`.
+ hangman getNat | `hangman` must use `getNat`.
+ hangman spiel | `hangman` must use `spiel`.
! `<-` takes the result out of an action. `wort` is then a normal `String` and `maxV` a normal `Int`, so `spiel` can use them.

# 5.6 > 5.6.3.2
? The secret word is `haskell`. First `has` is entered, then `kil`. What is shown after `kil`?
+ `has----`
- `hask-ll`
- `-------`
- `has--ll`
! i does not occur in the word, so the whole input `kil` is ignored. The letters of `has` stay visible.

# 5.6 > 5.6.1.2
? The inputs were `has`, `kil` and `kel`. How many attempts were used?
= 3
! Every input counts as exactly one attempt, no matter how long it is, and also if it is rejected.

# 5.6 > 5.6.3.3
? Which expression gives the letters found so far?
+ ``concat (filter (all (`elem` wort)) eingaben)``
- ``filter (`elem` wort) (concat eingaben)``
- ``concat (filter (any (`elem` wort)) eingaben)``
- ``filter (all (`elem` eingaben)) wort``
! First whole inputs are accepted or rejected, then the accepted ones are joined. If you join first, single letters of a rejected input would count.

# 5.6 > 5.6.4 | 10
? Extend `spiel` so that several letters can be guessed at the same time in one attempt.
. The letters are only uncovered if all letters entered occur in the secret word. Otherwise the state of the game stays unchanged. Letters that are already uncovered stay visible. Every input counts as exactly one attempt.
. Change only `spiel`. Store the inputs so far as a list of strings and use `getLine` to read them.
. The texts are the same as before: `Gewonnen nach 3 Versuchen!`, `Verloren! Das Wort war haskell` and `Rate einen Buchstaben (7 Versuche uebrig): `.
```given
anzeige :: String -> [Char] -> String
anzeige wort geraten =
  [if c `elem` geraten then c else '-' | c <- wort]

fertig :: String -> [Char] -> Bool
fertig wort geraten = all (`elem` geraten) wort
```
```start
spiel :: String -> [String] -> Int -> IO ()
spiel wort eingaben maxV = do
```
```solution
spiel :: String -> [String] -> Int -> IO ()
spiel wort eingaben maxV = do
  let gefunden = concat (filter (all (`elem` wort)) eingaben)
      versuche = length eingaben
  putStrLn (anzeige wort gefunden)
  if fertig wort gefunden
    then putStrLn ("Gewonnen nach " ++ show versuche ++ " Versuchen!")
    else if versuche >= maxV
      then putStrLn ("Verloren! Das Wort war " ++ wort)
      else do
        putStr ("Rate einen Buchstaben (" ++ show (maxV - versuche) ++ " Versuche uebrig): ")
        zeile <- getLine
        spiel wort (zeile : eingaben) maxV
```
> spiel "haskell" [] 7
< has|kil|kel
= -------
= Rate einen Buchstaben (7 Versuche uebrig): has----
= Rate einen Buchstaben (6 Versuche uebrig): has----
= Rate einen Buchstaben (5 Versuche uebrig): haskell
= Gewonnen nach 3 Versuchen!
> spiel "haskell" [] 2
< haskell
= -------
= Rate einen Buchstaben (2 Versuche uebrig): haskell
= Gewonnen nach 1 Versuchen!
> spiel "test" ["te","x"] 2
= te-t
= Verloren! Das Wort war test
+ spiel #recursion | `spiel` must call itself.
! `filter` keeps the inputs whose letters all occur in the word, and `concat` joins them. The number of attempts still counts all inputs.
''';
