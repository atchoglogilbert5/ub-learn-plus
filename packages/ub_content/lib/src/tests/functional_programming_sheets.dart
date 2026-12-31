// Tasks like the ones on the exercise sheets, with other values and names.
const functionalProgrammingSheetQuestions = r'''
# 1.1 a) (1) > 1.1.1.4
? Which set contains exactly the numbers on the balls of a lottery with the numbers from 1 to 49?
+ $\{x\in\mathbb{N} : 1\le x\le 49\}$
- $\{1,49\}$
- $\{x\in\mathbb{N} : x=49\}$
- $\{(1,49)\}$
! The condition after the colon keeps every natural number from 1 to 49. $\{1,49\}$ has only two elements.

# 1.1 a) (2) > 1.1.1.4
? Which set contains exactly the square numbers?
+ $\{n^2 : n\in\mathbb{N}\}$
- $\{n\in\mathbb{N} : n^2\in\mathbb{N}\}$
- $\{n^2\}$
- $\{n\in\mathbb{N} : n=2n\}$
! In front of the colon stands the form of the elements. $\{n\in\mathbb{N} : n^2\in\mathbb{N}\}$ contains all natural numbers, because every square of one is in $\mathbb{N}$.

# 1.1 a) (3) > 1.1.2.2
? Which set contains exactly the pairs of integers whose sum is 7?
+ $\{(x,y)\in\mathbb{Z}\times\mathbb{Z} : x+y=7\}$
- $\{x+y : x+y=7\}$
- $\{(x,y)\in\mathbb{Z}\times\mathbb{Z} : x=7\land y=7\}$
- $\{x,y\in\mathbb{Z} : (x+y,7)\}$
! The elements are pairs from $\mathbb{Z}\times\mathbb{Z}$. The condition after the colon keeps the pairs with $x+y=7$.

# 1.1 a) (3) > 1.1.2.2
? You want all pairs of integers whose values differ by exactly 4. Which condition is right for $\{(x,y)\in\mathbb{Z}\times\mathbb{Z} : \ldots\}$?
+ $|x-y|=4$
- $x-y=4$
- $|x|-|y|=4$
- $x=4\lor y=4$
! Both $(5,1)$ and $(1,5)$ belong to the set. $x-y=4$ would leave out $(1,5)$.

# 1.1 b) (1) > 1.1.3.3
? $(x,y)\in R$ holds exactly when $x\ge y$. Is $R$ transitive?
+ Yes, $x\ge y$ and $y\ge z$ give $x\ge z$
- No, because $(1,2)\notin R$
- No, because $(2,1)\in R$ but $(1,2)\notin R$
- Yes, because $x\ge x$
! Transitive means: from $(x,y)$ and $(y,z)$ follows $(x,z)$. A pair without its reversed pair only shows that $R$ is not symmetric.

# 1.1 b) (2) > 1.1.4
? $(x,y)\in R$ holds exactly when $|x-y|=2$, on $\mathbb{Z}$. Is $R$ transitive?
+ No, because of 1, 3 and 5
- Yes, because distances add up
- Yes, because $|x-y|=|y-x|$
- No, because $(1,1)\notin R$
! $(1,3)$ and $(3,5)$ are in $R$, but $|1-5|=4$. A missing pair $(1,1)$ only shows that $R$ is not reflexive.

# 1.1 b) (2) > 1.1.4
? Which two pairs show that $\ne$ is not transitive?
+ $(1,2)$ and $(2,1)$
- $(1,2)$ and $(2,3)$
- $(1,1)$ and $(2,2)$
- $(1,2)$ and $(3,4)$
! From $1\ne2$ and $2\ne1$ transitivity would give $1\ne1$, which is false. $(1,2)$ and $(2,3)$ give $1\ne3$, which is true.

# 1.1 b) (3) > 1.1.3.4
? $x$ is divisible by $y$, and $y$ is divisible by $z$: $x=ky$ and $y=lz$. Which line proves that the relation is transitive?
+ $x=(kl)z$
- $y=\frac{x}{k}$
- $x=(k+l)z$
- $z=(kl)x$
! Replace $y$ in $x=ky$ by $lz$. So $x$ is a multiple of $z$.

# 1.2 (1) > 1.2.4
? Which lambda expression describes $f(x)=7-2x$?
+ $\lambda x\to 7-2x$
- $\lambda f\to 7-2x$
- $\lambda x\to f(x)$
- $\lambda 7\to 2x$
! The parameter stands in front of the arrow, the body behind it. The name $f$ is not needed.

# 1.2 (2) > 1.2.2.3
? Which lambda expression describes $f(z)=z\cdot b+1$?
+ $\lambda z\to z\cdot b+1$
- $\lambda z\to(\lambda b\to z\cdot b+1)$
- $\lambda b\to z\cdot b+1$
- $\lambda b\to(\lambda z\to z\cdot b+1)$
! Only $z$ is a parameter. $b$ is a free variable and gets no lambda.

# 1.2 (2) > 1.2.2.3
? $f(y)=y+x^2$. Why does $x$ get no $\lambda$?
+ $x$ is not in the brackets of $f(y)$, so it is free
- $x$ is squared
- $x$ stands on the right side of the plus
- Every lambda expression has only one variable
! Only names in the brackets become parameters. The answer is $\lambda y\to y+x^2$.

# 1.2 (3) > 1.2.3.2
? Which lambda expression describes $f(x,y)=x-4y$?
+ $\lambda x\to(\lambda y\to x-4y)$
- $\lambda y\to(\lambda x\to x-4y)$
- $\lambda x\to x-4y$
- $\lambda x\to(\lambda y\to y-4x)$
! The names in the brackets become lambdas in the same order: $x$ outside, then $y$.

# 1.2 (4) > 1.2.3.2
? Which lambda expression describes $f(x,y,z)=x\cdot z-y$?
+ $\lambda x\to(\lambda y\to(\lambda z\to x\cdot z-y))$
- $\lambda z\to(\lambda y\to(\lambda x\to x\cdot z-y))$
- $\lambda x\to(\lambda z\to(\lambda y\to x\cdot z-y))$
- $\lambda x\to x\cdot z-y$
! The order is the one in the brackets, $x$, $y$, $z$, and not the one in the body.

# 1.3 (1) > 1.3.2.1
? What is the value of $(\lambda x\to x-8)\,3$?
= -5
! Replace $x$ by 3: $3-8=-5$.

# 1.3 (2) > 1.3.2.1
? What is the value of $(\lambda x\to x^2+1)\,4$?
= 17
! Replace $x$ by 4: $4^2+1=17$.

# 1.3 (3) > 1.3.2.2
? What is the value of $(\lambda y\to(\lambda x\to 2x-y)\,6)\,5$?
= 7
! $y$ becomes 5 and $x$ becomes 6, so the value is $2\cdot 6-5=7$.

# 1.3 (3) > 1.3.2.2
? You evaluate $(\lambda y\to(\lambda x\to x^2+y)\,4)\,1$ and begin outside. What is the next line?
+ $(\lambda x\to x^2+1)\,4$
- $(\lambda x\to x^2+4)\,1$
- $(\lambda y\to 1^2+y)\,4$
- $(\lambda x\to 1^2+y)\,4$
! The outer $\lambda y$ takes the 1 that stands behind its bracket. Then $x$ becomes 4 and the value is 17.

# 1.3 (4) > 1.3.3.3
? What is $(\lambda y\to(\lambda x\to x\cdot y))\,x$?
+ $\lambda z\to z\cdot x$
- $\lambda x\to x\cdot x$
- $x\cdot x$
- $\lambda z\to z\cdot z$
! The argument $x$ is free, so the bound $x$ must be renamed before $y$ is replaced. Otherwise the free $x$ would be captured.

# 1.3 (4) > 1.3.3.2
? What is the first step for $(\lambda y\to(\lambda x\to x-y))\,x$?
+ Rename the inner $x$, for example to $z$
- Replace $y$ by $x$ at once
- Replace the inner $x$ by the argument $x$
- Nothing, it is already in normal form
! The argument $x$ is free. Without renaming, the inner $\lambda x$ would capture it, and $\lambda x\to x-x$ is wrong.

# 1.3 (4) > 1.3.3.3
? What is $(\lambda y\to(\lambda x\to x-y))\,x$?
+ $\lambda z\to z-x$
- $\lambda x\to x-x$
- $\lambda z\to x-z$
- 0
! After renaming, $(\lambda y\to(\lambda z\to z-y))\,x$ becomes $\lambda z\to z-x$.

# 1.4 a) (1) > 1.4.1.2
? `subThree` takes an integer and returns it decreased by three. Which signature is as precise as possible?
+ `Int -> Int`
- `a -> a`
- `Int -> [Int]`
- `Int`
! One integer goes in, one comes out. It calculates with the value, so `a -> a` would be too general.

# 1.4 a) (2) > 1.4.2.2
? `maxList` takes a list of integers and returns the largest one. Which signature is as precise as possible?
+ `[Int] -> Int`
- `[Int] -> [Int]`
- `Int -> Int`
- `[a] -> Int`
! The input is a list, the result is a single number.

# 1.4 a) (3) > 1.4.3.2
? `secondElement` returns the second element of any given list. Which signature is as precise as possible?
+ `[a] -> a`
- `[a] -> [a]`
- `[Int] -> Int`
- `[a] -> b`
! It works for every type of element, so a type variable is right. The result has the same type as the elements.

# 1.4 a) (4) > 1.4.2.2
? `negateAll` changes the sign of every number in a list of integers. Which signature is as precise as possible?
+ `[Int] -> [Int]`
- `[a] -> [a]`
- `Int -> Int`
- `[Int] -> Int`
! It takes a list of integers and returns one. It calculates with the elements, so a type variable would be too general.

# 1.4 a) (4) > 1.4.3.3
? Why is `[a] -> [a]` not a suitable signature for `doubleAll xs = [2 * x | x <- xs]`?
+ Not every type `a` can be multiplied by 2
- The result is no list
- The list could be empty
- `a` may only be used once in a signature
! For integers `[Int] -> [Int]` is right. With `a` alone a list of texts would have to work too.

# 1.4 a) (5) > 1.4.2.3
? `twice` takes one value of any type and returns a pair that contains it two times. Which signature is as precise as possible?
+ `a -> (a, a)`
- `a -> (a, b)`
- `a -> [a]`
- `a -> a -> (a, a)`
! Both parts of the pair are the same value, so they have the same type `a`. There is only one input.

# 1.4 a) (5) > 1.4.2.3
? `makePair` takes two values of any types and returns them as a tuple. Which signature is as precise as possible?
+ `a -> b -> (a, b)`
- `a -> a -> (a, a)`
- `(a, b) -> a -> b`
- `a -> b -> [a, b]`
! The two values may have different types, so they need two type variables.

# 1.4 b) > 1.4.4.2
? Which line implements a function that increases an integer by five?
+ `addFive x = x + 5`
- `addFive = x + 5`
- `addFive x -> x + 5`
- `addFive x = x = x + 5`
! Name, parameter, `=`, result. The arrow belongs to lambdas and types, and without the parameter `x` is unknown.

# 1.4 c) > 1.4.4.3
? Which line implements `firstElement`, so that `firstElement [4,7,9]` is 4?
+ `firstElement (x:_) = x`
- `firstElement [x] = x`
- `firstElement (_:x) = x`
- `firstElement x:_ = x`
! `(x:_)` splits a list into its first element and the rest. `[x]` fits only lists with exactly one element, and without the brackets the line is wrong.

# 1.4 d) > 1.4.4.2
? Which line implements `makePair`?
+ `makePair x y = (x, y)`
- `makePair x y = [x, y]`
- `makePair x = (x, x)`
- `makePair (x y) = x, y`
! A tuple stands in round brackets. A list could not hold values of different types.

# 1.5 (1) > 1.5.2.3
? What must stand in the gap?
```
classifyPoint (x, y) =
  if ... then "Ursprung"
  else if y == 0 then "x-Achse"
  else if x == 0 then "y-Achse"
  else "Sonstiges"
```
+ `x == 0 && y == 0`
- `x == 0 || y == 0`
- `x = 0 && y = 0`
- `(0, 0)`
! For the origin both coordinates must be 0. `==` compares, a single `=` defines.

# 1.5 (2) > 1.5.1.2
? `sign2 (x, y)` returns "both" if both numbers are 1, "left" if only `x` is 1, and "none" otherwise. In which order must the patterns stand?
+ `(1, 1)`, then `(1, _)`, then `_`
- `(1, _)`, then `(1, 1)`, then `_`
- `_`, then `(1, 1)`, then `(1, _)`
- The order does not matter
! Haskell takes the first pattern that fits. `(1, _)` also fits the pair `(1, 1)`, so the special case must come before it.

# 1.5 (2) > 1.5.3.2
? `classifyPoint` is written with patterns, and `(0, 0)` stands first. Which pattern belongs to "x-Achse", where only the y-coordinate is 0?
+ `(_, 0)`
- `(0, _)`
- `(x, y)`
- `(_, _)`
! The second place is the y-coordinate. `(0, 0)` was already caught by the pattern before.

# 1.5 (3) > 1.5.4
? What does `place (0, 3)` return?
```
place :: (Int, Int) -> String
place (x, y)
  | y == 0    = "bottom"
  | x == 0    = "left"
  | otherwise = "inside"
```
+ `"left"`
- `"bottom"`
- `"inside"`
- An error
! The guards are tested from top to bottom. $3=0$ is false, $0=0$ is true.

# 1.5 (3) > 1.5.4
? What does `classifyPoint (0, -2)` return?
```
classifyPoint :: (Int, Int) -> String
classifyPoint (x, y)
  | x == 0 && y == 0 = "Ursprung"
  | y == 0           = "x-Achse"
  | x == 0           = "y-Achse"
  | otherwise        = "Sonstiges"
```
+ `"y-Achse"`
- `"x-Achse"`
- `"Ursprung"`
- `"Sonstiges"`
! The first two guards are false because $-2\ne 0$. The third one is true.

# 1.6 > 1.6.3.2
? `nand a b` is `False` only if both inputs are `True`. Which definition is correct?
+ `nand True True = False` and `nand _ _ = True`
- `nand True _ = False` and `nand _ _ = True`
- `nand False False = True` and `nand _ _ = False`
- `nand _ _ = True` and `nand True True = False`
! The special case stands first and the wildcards cover the other three rows. In the opposite order the special case would never be reached.

# 1.6 > 1.6.3.3
? `same a b` is `True` exactly when both inputs are equal. The definition begins with `same True b = b`. What is the second equation?
+ `same False b = not b`
- `same False b = b`
- `same False _ = False`
- `same False _ = True`
! For `False` the result is `True` exactly when `b` is `False` too, and that is `not b`.

# 1.6 > 1.6.3.3
? `xor` is `True` exactly when the two inputs are different. Which definition is correct?
+ `xor True b = not b` and `xor False b = b`
- `xor True b = b` and `xor False b = not b`
- `xor True _ = True` and `xor False b = b`
- `xor a a = False` and `xor _ _ = True`
! For `True` the result is `True` if `b` is `False`, for `False` it is `b` itself. A name may not appear twice in a pattern, so `xor a a` is an error.

# 2.1 > 2.1.3.3
? Let $g(0)=2$ and $g(n)=3+g(n-1)$ for $n>0$. What is $(\lambda n\to 3+g(n-1))\,4$ after two function applications?
+ $3+(3+g(2))$
- $3+(3+g(3))$
- $3+g(3)$
- $6\cdot g(2)$
! The first application gives $3+g(3)$. Replacing $g(3)$ by the lambda applied to 3 gives $3+(3+g(2))$.

# 2.1 > 2.1.1.3
? Let $g(0)=2$ and $g(n)=n\cdot g(n-1)$ for $n>0$. What is $g(4)$?
= 48
! $4\cdot 3\cdot 2\cdot 1\cdot g(0)=24\cdot 2=48$.

# 2.1 > 2.1.3.4
? $f(0)=1$ and $f(n)=n\cdot f(n-1)$ for $n>0$. What is $(\lambda n\to n\cdot f(n-1))\,6$ after three function applications?
+ $6\cdot(5\cdot(4\cdot f(3)))$
- $6\cdot(5\cdot(4\cdot f(4)))$
- $6\cdot(5\cdot f(4))$
- $6\cdot 5\cdot 4$
! The three steps give $6\cdot f(5)$, then $6\cdot(5\cdot f(4))$, then $6\cdot(5\cdot(4\cdot f(3)))$.

# 2.2 (1) > 2.2.2.1
? `replaceZero` replaces every 0 in a list by 1. Which equation is right for a list that begins with 0?
+ `replaceZero (0:xs) = 1 : replaceZero xs`
- `replaceZero (0:xs) = replaceZero xs`
- `replaceZero (0:xs) = 1 : xs`
- `replaceZero (0:xs) = [1]`
! The new element 1 goes in front of the processed rest. Without the recursive call, later zeros would stay.

# 2.2 (1) > 2.2.2.2
? `removeElem` removes all occurrences of an element. What must stand in the gap?
```
removeElem _ [] = []
removeElem x (y:ys)
  | x == y    = ...
  | otherwise = y : removeElem x ys
```
+ `removeElem x ys`
- `ys`
- `y : removeElem x ys`
- `[]`
! `y` is left out, but the rest must still be searched. With `ys` alone, only the first occurrence would go.

# 2.2 (1) > 2.2.4
? Which signature fits `removeElem`, which takes an element and a list?
+ `Eq a => a -> [a] -> [a]`
- `a -> [a] -> [a]`
- `Eq a => a -> [a] -> a`
- `Eq a => [a] -> a -> [a]`
! The elements are compared with `==`, so the type must belong to the class `Eq`.

# 2.2 (2) > 2.2.3.1
? What does `f [4,1,7] [4,2,7,9]` return?
```
f :: [Int] -> [Int] -> Int
f (x:xs) (y:ys)
  | x /= y    = 1 + f xs ys
  | otherwise = f xs ys
f _ _ = 0
```
= 1
! `f` counts the positions where the elements differ. Only 1 and 2 differ, and the extra 9 is ignored.

# 2.2 (2) > 2.2.3.1
? `countEqual` counts the positions at which two lists agree. What must stand in the gap?
```
countEqual (x:xs) (y:ys)
  | x == y    = ...
  | otherwise = countEqual xs ys
countEqual _ _ = 0
```
+ `1 + countEqual xs ys`
- `1`
- `x + countEqual xs ys`
- `countEqual xs ys`
! This position counts as 1, and the rest is counted by the recursion.

# 2.2 (2) > 2.2.3.1
? `countEqual` counts the positions at which two lists agree. What does `countEqual [1,2,3,4] [1,5,3]` return?
= 2
! The positions with 1 and 3 agree. The extra 4 is ignored.

# 2.3 > 2.3.1.2
? Where does the evaluation of `dropSmall [1,2]` fail?
```
dropSmall :: [Int] -> [Int]
dropSmall (x:xs)
  | x > 5     = x : dropSmall xs
  | otherwise = dropSmall xs
```
+ At the call `dropSmall []`
- At the call `dropSmall [1,2]`
- At the call `dropSmall [2]`
- Nowhere, the result is `[]`
! 1 and 2 are left out, then the empty list remains. No equation fits it.

# 2.3 > 2.3.3.3
? `total (x:xs) = x + total xs` is the only equation of a function that adds numbers. Which equation repairs it?
+ `total [] = 0`
- `total [] = []`
- `total [x] = x`
- `total _ = 1`
! The call always ends at the empty list, and its sum is 0. With `[x]` alone, `total []` would still fail.

# 2.3 > 2.3.4
? What is the next line of the evaluation?
```
filter even [4,5]
= ...
```
+ `4 : filter even [5]`
- `4 : [5]`
- `filter even [5]`
- `[4] : filter even [5]`
! 4 is even, so it stays in front of the filtered rest. After that comes `4 : filter even []`.

# 2.3 > 2.3.3.3
? Which equation repairs the function `filter`, which has no equation for the empty list?
+ `filter _ [] = []`
- `filter _ [] = 0`
- `filter _ [x] = [x]`
- `filter [] _ = []`
! Every evaluation ends at the empty list, and nothing of it remains. The list is the second argument.

# 2.4 1. (a) > 2.4.2.1
? `sumSquares` adds the squares of a list with the pattern `f [] = v` and `f (x:xs) = op x (f xs)`. What are `v` and `op`?
+ `v = 0` and `op x r = x * x + r`
- `v = 1` and `op x r = x * x + r`
- `v = 0` and `op x r = x * x * r`
- `v = []` and `op x r = x * x : r`
! `r` is the result for the rest. The sum of the empty list is 0.

# 2.4 1. (b) > 2.4.2.1
? `allPositive` checks whether all numbers are greater than 0. The pattern is `f [] = v` and `f (x:xs) = op x (f xs)`. What are `v` and `op`?
+ `v = True` and `op x r = x > 0 && r`
- `v = False` and `op x r = x > 0 && r`
- `v = True` and `op x r = x > 0 || r`
- `v = 0` and `op x r = x > r`
! In the empty list no number breaks the rule, so it is `True`. With `False` the result would always be `False`.

# 2.4 2. > 2.4.3.1
? `longest` returns the length of the longest text in a list, and 0 for the empty list. Which definition is correct?
+ `longest = foldr (\t r -> max (length t) r) 0`
- `longest = foldr (\t r -> length t + r) 0`
- `longest = foldr max 0`
- `longest = foldr (\t r -> max t r) 0`
! The operation compares the length of the element `t` with the result `r` of the rest. The base value is 0.

# 2.4 2. > 2.4.3.1
? How do you write `allPositive` with `foldr`?
+ `allPositive = foldr (\x r -> x > 0 && r) True`
- `allPositive = foldr (&&) True`
- `allPositive = foldr (> 0) True`
- `allPositive = foldr (\x r -> x > 0 || r) False`
! `foldr` takes the operation and then the base value. `(&&)` alone would need a list of truth values.

# 2.4 3. > 2.4.4.1
? What does this print?
```
ghci> foldl (\r x -> 2 * r + x) 0 [1,0,1]
```
= 5
! From the left: $2\cdot 0+1=1$, then $2\cdot 1+0=2$, then $2\cdot 2+1=5$.

# 2.4 3. > 2.4.3.2
? What is the value of `foldr (-) 0 [5,3,1]`?
= 3
! `foldr` puts the brackets on the right: $5-(3-(1-0))=5-2=3$.

# 2.4 3. > 2.4.4.1
? What is the value of `foldl (-) 0 [5,3,1]`?
= -9
! `foldl` puts the brackets on the left: $((0-5)-3)-1=-9$. So `foldr` and `foldl` differ for minus.

# 2.4 3. > 2.4.4.2
? Why do `foldr (+) 0 [1,2,3]` and `foldl (+) 0 [1,2,3]` give the same result?
+ Plus is associative, and 0 is its neutral element
- Both begin with the first element
- The list is sorted
- `foldr` and `foldl` always give the same result
! The brackets stand in different places: $1+(2+(3+0))$ and $((0+1)+2)+3$. For plus this makes no difference.

# 2.4 4. > 2.4.3.3
? `ffilter p` returns all elements that satisfy `p`. Which definition with `foldr` is right?
+ `ffilter p = foldr (\x r -> if p x then x : r else r) []`
- `ffilter p = foldr (\x r -> if p x then r else x : r) []`
- `ffilter p = foldr (\x r -> p x : r) []`
- `ffilter p = foldr (\x r -> if p x then x else r) []`
! If `x` fits, it goes in front of the result `r` of the rest. If not, `r` stays as it is.

# 3.1 1. > 3.1.1
? How do you define `SeatNr` as a second name for the type `Int`?
+ `type SeatNr = Int`
- `data SeatNr = Int`
- `type Int = SeatNr`
- `SeatNr :: Int`
! `type` gives an existing type another name. `data` would create a new type with a constructor called `Int`.

# 3.1 2. > 3.1.2.3
? A `Ticket` is either a `Single` with a price in cents or a `Monthly` with a name and a price in cents. Which definition is right?
+ `data Ticket = Single Int | Monthly String Int`
- `type Ticket = Single Int | Monthly String Int`
- `data Ticket = Single Int Monthly String Int`
- `data Ticket = Int | String Int`
! Two variants mean two constructors with a bar between them. `type` can only give a second name to an existing type.

# 3.1 2. > 3.1.2.3
? Which definition fits a medium that is a `Buch` with book ID, title and author, or a `Film` with film ID, title and running time?
+ `data Medium = Buch BookId String String | Film Int String Int`
- `data Medium = Buch BookId String | Film Int String Int`
- `type Medium = Buch BookId String String | Film Int String Int`
- `data Medium = Medium BookId String String Int`
! Each variant has its own constructor with one type for each value. The bar means "or".

# 3.1 2. > 3.1.2.4
? What must be added to a `data` definition so that GHCi can display its values?
+ `deriving (Show)`
- `deriving (Eq)`
- `import Show`
- `show = True`
! With `Show` Haskell can turn the values into text. `Eq` would only allow comparing them.

# 3.1 3. > 3.1.3.2
? How does `titel` return the title of every medium?
```
data Medium = Buch BookId String String
            | Film Int String Int
```
+ `titel (Buch _ t _) = t` and `titel (Film _ t _) = t`
- `titel (Medium _ t _) = t`
- `titel Buch _ t _ = t` and `titel Film _ t _ = t`
- `titel (Buch t) = t` and `titel (Film t) = t`
! Patterns use the constructors, not the name of the type. Every value needs a place in the pattern, and the brackets keep it together.

# 3.1 4. > 3.1.4
? What does `map cheap [Single 250, Single 300, Monthly "A" 4900]` return?
```
data Ticket = Single Int | Monthly String Int
cheap :: Ticket -> Bool
cheap (Single c)    = c < 300
cheap (Monthly _ c) = c < 5000
```
+ `[True,False,True]`
- `[True,True,True]`
- `[True,False,False]`
- `[False,False,True]`
! $250<300$ is true, $300<300$ is false, and $4900<5000$ is true.

# 3.1 4. > 3.1.3.3
? A film counts as long if it runs for more than 120 minutes. What does `istLang (Film 7 "Up" 120)` return?
```
istLang (Buch _ t _) = length t > 20
istLang (Film _ _ m) = m > 120
```
+ `False`
- `True`
- `120`
- An error
! $120>120$ is false. "More than" means `>` and not `>=`.

# 3.1 5. > 3.1.4
? `filterLang` returns only the long media. Which two guards belong to `filterLang (m:ms)`?
+ `| istLang m = m : filterLang ms` and `| otherwise = filterLang ms`
- `| istLang m = filterLang ms` and `| otherwise = m : filterLang ms`
- `| istLang m = [m]` and `| otherwise = []`
- `| istLang m = m : ms` and `| otherwise = ms`
! A long medium goes in front of the filtered rest, all others are skipped. The recursion must go on in both cases.

# 3.2 1. > 3.2.1.3
? The root is 5, its left child is 2 and its right child is 8. Which value describes this tree?
```
data Baum a = Leer
            | Knoten (Baum a) a (Baum a)
```
@ tree_small
+ `Knoten (Knoten Leer 2 Leer) 5 (Knoten Leer 8 Leer)`
- `Knoten 2 5 8`
- `Knoten 5 (Knoten Leer 2 Leer) (Knoten Leer 8 Leer)`
- `Knoten (Leer 2 Leer) 5 (Leer 8 Leer)`
! Left tree, value, right tree. A node without children has `Leer` on both sides.

# 3.2 2. > 3.2.2.1
? The root is 8. Its left child is 3, its right child is 9, and 3 has the right child 5. What is the post-order traversal?
@ tree_right_child
+ `[5,3,9,8]`
- `[3,5,8,9]`
- `[8,3,5,9]`
- `[3,5,9,8]`
! Post-order means left, right, node. The left part gives 5, 3, the right part 9, and the root comes last.

# 3.2 2.; 4.; 5. > 3.2.3.3
? The in-order traversal of a tree is `[2,4,4,7]`. Is it a search tree, if left values must be smaller and right values larger?
+ No, the list is not strictly ascending
- Yes, the list is sorted
- Yes, every tree with four nodes is one
- No, 7 must stand first
! The value 4 appears twice, so for one of the two nodes the strict condition fails.

# 3.2 2. > 3.2.2.1
? The root is 6. Its left child is 4 with the children 1 and 5, its right child is 9. What is the pre-order traversal?
@ tree_five
+ `[6,4,1,5,9]`
- `[1,4,5,6,9]`
- `[1,5,4,9,6]`
- `[6,4,9,1,5]`
! Pre-order means node, left, right. `[1,4,5,6,9]` is in-order and `[1,5,4,9,6]` is post-order.

# 3.2 2. > 3.2.3.2
? The root is 6. Its left child is 4 with the children 1 and 7, its right child is 9. Is it a binary search tree?
@ tree_seven
+ No, 7 stands in the left subtree of 6
- Yes, every child is smaller on the left and larger on the right
- No, 9 has no children
- Yes, it has five different values
! All values of the left subtree must be smaller than 6. In-order gives `[1,4,7,6,9]`, which is not ascending.

# 3.2 3. > 3.2.2.2
? How does `listeInOrder` treat a node?
+ `listeInOrder (Knoten l x r) = listeInOrder l ++ [x] ++ listeInOrder r`
- `listeInOrder (Knoten l x r) = [x] ++ listeInOrder l ++ listeInOrder r`
- `listeInOrder (Knoten l x r) = listeInOrder l ++ x ++ listeInOrder r`
- `listeInOrder (Knoten l x r) = l ++ [x] ++ r`
! In-order means left, node, right. `++` joins lists, so `x` needs its own list.

# 3.2 4. > 3.2.4
? `istSortiert` checks for strictly ascending order. Which equation belongs to lists with at least two elements?
+ `istSortiert (x:y:ys) = x < y && istSortiert (y:ys)`
- `istSortiert (x:y:ys) = x < y && istSortiert ys`
- `istSortiert (x:y:ys) = x <= y && istSortiert (y:ys)`
- `istSortiert (x:y:ys) = x < y || istSortiert (y:ys)`
! `y` must also be compared with its successor, so it stays in the list. "Strictly" excludes equal values.

# 3.2 5. > 3.2.5
? How do you write `istBST` with the composition operator?
+ `istBST = istSortiert . listeInOrder`
- `istBST = listeInOrder . istSortiert`
- `istBST t = istSortiert . listeInOrder t`
- `istBST = istSortiert listeInOrder`
! The function on the right runs first: tree to list, then list to `Bool`.

# 3.3 1. > 3.3.2.2
? What does this print?
```
ghci> [x - y | x <- [5,6], y <- [1..3]]
```
+ `[4,3,2,5,4,3]`
- `[4,5,3,4,2,3]`
- `[4,3,2]`
- `[5,4,3,4,3,2]`
! For each `x`, `y` runs completely from 1 to 3: first $5-1,5-2,5-3$, then $6-1,6-2,6-3$.

# 3.3 1. > 3.3.1.2
? What does this print?
```
ghci> [x^2 + 1 | x <- [1..4]]
```
+ `[2,5,10,17]`
- `[2,4,6,8]`
- `[1,4,9,16]`
- `[4,9,16,25]`
! $1+1$, $4+1$, $9+1$ and $16+1$.

# 3.3 2. > 3.3.2.2
? What does this print?
```
ghci> [10*x + y | y <- [1,2], x <- [1..3]]
```
+ `[11,21,31,12,22,32]`
- `[11,12,21,22,31,32]`
- `[11,22,33]`
- `[11,21,31]`
! The generator on the right runs fastest: for `y = 1` all `x`, then for `y = 2` all `x`. With swapped generators the result would be `[11,12,21,22,31,32]`.

# 3.3 3. > 3.3.3.2
? Which comprehension creates all numbers from 1 to 40 that are divisible by 6 without remainder?
+ ``[x | x <- [1..40], x `mod` 6 == 0]``
- ``[x | x <- [1..40], x `div` 6 == 0]``
- ``[x `mod` 6 | x <- [1..40]]``
- `[6*x | x <- [1..40]]`
! `mod` gives the remainder. `[6*x | x <- [1..40]]` goes up to 240.

# 3.3 4. > 3.3.2.3
? Which comprehension creates `[(1,1),(2,1),(2,2),(3,1),(3,2),(3,3)]`?
+ `[(x,y) | x <- [1..3], y <- [1..x]]`
- `[(x,y) | x <- [1..3], y <- [x..3]]`
- `[(x,y) | y <- [1..3], x <- [1..y]]`
- `[(x,y) | x <- [1..3], y <- [1..3]]`
! The left number changes slowly, so it belongs to the generator on the left. The other number goes from 1 up to `x`.

# 3.3 4. > 3.3.2.3
? Which comprehension creates `[(1,1),(1,2),(1,3),(1,4),(2,2),(2,3),(2,4),(3,3),(3,4),(4,4)]`?
+ `[(x,y) | x <- [1..4], y <- [x..4]]`
- `[(x,y) | x <- [1..4], y <- [1..x]]`
- `[(x,y) | y <- [1..4], x <- [y..4]]`
- `[(x,y) | x <- [1..4], y <- [x+1..4]]`
! `x` changes slowly, so its generator stands on the left. `y` begins at `x`, because pairs like `(2,2)` are there.

# 3.4 1. > 3.4.1.2
? `doubleAll` doubles every element of a list. Which definition uses only a list comprehension?
+ `doubleAll xs = [2 * x | x <- xs]`
- `doubleAll xs = [2 * xs]`
- `doubleAll xs = [x | x <- 2 * xs]`
- `doubleAll xs = [x | x <- xs, 2 * x]`
! The calculation stands in front of the bar. Behind it comes the generator, and conditions must be `Bool`.

# 3.4 2. > 3.4.1.4
? `oddSquares` contains all odd square numbers with at most three digits. Which definition is right?
+ `oddSquares = [x^2 | x <- [1..31], odd x]`
- `oddSquares = [x | x <- [1..999], odd x]`
- `oddSquares = [x^2 | x <- [1..999], odd x]`
- `oddSquares = [x^2 | x <- [1..31], even x]`
! $31^2=961$ has three digits, $32^2=1024$ has four. The square of `x` is odd exactly when `x` is odd.

# 3.4 3. > 3.4.2
? `evenDivisors n` returns all divisors of `n` that are even. Which comprehension is right?
+ ``[d | d <- [1..n], n `mod` d == 0, even d]``
- ``[d | d <- [1..n], d `mod` n == 0, even d]``
- `[d | d <- [1..n], even n]`
- ``[2*d | d <- [1..n], n `mod` d == 0]``
! Two conditions belong together: `d` divides `n` without remainder, and `d` is even.

# 3.4 3. > 3.4.2
? `multiplesOfThree n` returns all divisors of `n` that are divisible by 3. What does `multiplesOfThree 18` return?
+ `[3,6,9,18]`
- `[1,2,3,6,9,18]`
- `[3,6,9,12,15,18]`
- `[3,6,9]`
! The divisors of 18 are 1, 2, 3, 6, 9 and 18. 12 and 15 do not divide 18.

# 3.4 4. > 3.4.3
? `pairsIncreasing n` creates all pairs with $1\le x<y\le n$. Which definition is right?
+ `pairsIncreasing n = [(x,y) | x <- [1..n], y <- [x+1..n]]`
- `pairsIncreasing n = [(x,y) | x <- [1..n], y <- [x..n]]`
- `pairsIncreasing n = [(x,y) | x <- [1..n], y <- [1..n]]`
- `pairsIncreasing n = [(x,x+1) | x <- [1..n]]`
! `y` must be larger than `x`, so it begins at `x+1`.

# 3.4 4. > 3.4.3
? `pairsIncreasing n` creates all pairs with $1\le x<y\le n$. How many pairs does `pairsIncreasing 5` create?
= 10
! For $x=1,2,3,4$ there are 4, 3, 2 and 1 pairs.

# 3.4 5. > 3.4.4.3
? What does `large [7,2,9,4]` return?
```
large :: [Int] -> [Int]
large xs = [i | (i, x) <- zip [0..] xs, x > 5]
```
+ `[0,2]`
- `[7,9]`
- `[1,3]`
- `[(0,7),(2,9)]`
! `zip [0..]` numbers the elements from 0. The numbers 7 and 9 stand at the positions 0 and 2, and only `i` is returned.

# 3.4 5. > 3.4.4.4
? `position` returns all indices at which an element occurs, counted from 0. Which definition is right?
+ `position e xs = [i | (i, x) <- zip [0..] xs, x == e]`
- `position e xs = [x | (i, x) <- zip [0..] xs, x == e]`
- `position e xs = [i | (i, x) <- zip [1..] xs, x == e]`
- `position e xs = [i | i <- xs, i == e]`
! `zip [0..]` numbers the elements. The condition looks at the element, the result is the number.

# 4.1 a) > 4.1.3.2
? `solutions` may leave out input numbers, because `choices` returns all permutations of all partial lists. What does a version need that must use every number exactly once?
+ Permutations of the whole list instead of `choices`
- A new constructor in `Op`
- A different `eval`
- Partial lists without the permutations
! Each permutation of the whole list contains every number once. The other helper functions can stay as they are.

# 4.1 a) > 4.1.3.2
? `perms` gives all orders of a list, `exprs` all expressions for a list. How do you define `solutionsAll`, which uses every number exactly once?
+ `solutionsAll ns n = [e | ns' <- perms ns, e <- exprs ns', eval e == [n]]`
- `solutionsAll ns n = [e | ns' <- choices ns, e <- exprs ns', eval e == [n]]`
- `solutionsAll ns n = [e | e <- exprs ns, eval e == [n]]`
- `solutionsAll ns n = [e | ns' <- perms ns, e <- exprs ns', eval e == n]`
! `choices` also gives shorter lists. Without `perms` only one order would be tried. `eval` returns a list, so it is compared with `[n]`.

# 4.1 a) > 4.1.3.2
? `solutions [2,3] 2` finds the expression `2`. Why is `solutionsAll [2,3] 2` empty?
+ The 3 would not be used
- 2 is smaller than 3
- The order of the numbers is wrong
- `eval` returns an empty list for 2
! `solutionsAll` must use 2 and 3. Together they never give 2 with the four operations.

# 4.1 b) > 4.1.4.1
? `Avg` gives the average and is allowed only if the sum is even. Which line belongs to `valid`?
+ `valid Avg x y = even (x + y)`
- ``valid Avg x y = (x + y) `div` 2``
- `valid Avg x y = even x && even y`
- `valid Avg _ _ = True`
! `valid` returns a `Bool`, the calculation belongs to `apply`. The sum $1+3$ is even although both numbers are odd.

# 4.1 b) > 4.1.4.2
? For powers the base must be greater than 1 and the exponent must lie in $[2,4]$. Which line belongs to `valid`?
+ `valid Pow x y = x > 1 && y >= 2 && y <= 4`
- `valid Pow x y = x > 1 && y > 2 && y < 4`
- `valid Pow x y = x >= 1 && y >= 2 && y <= 4`
- `valid Pow x y = x ^ y`
! The interval includes 2 and 4, but the base 1 is not allowed.

# 4.1 b) > 4.1.4.1
? You add the constructor `Pow` to `Op`. Which lines belong to `show` and `apply`?
+ `show Pow = "^"` and `apply Pow x y = x ^ y`
- `show Pow = "x^y"` and `apply Pow x y = "^"`
- `show Pow = ^` and `apply Pow x y = x * y`
- `show Pow = "^"` and `apply Pow x y = x > 1`
! `show` returns the character as a text, `apply` calculates the value.

# 4.1 b) > 4.1.4.1
? `Pow` is in `Op`, `show`, `valid` and `apply`, but `solutions [2,3] 8` still finds nothing. What is missing?
+ `Pow` in the list of operations in `combine`
- A new constructor in `Expr`
- A new equation in `eval`
- `Pow` in the function `perms`
! `combine` builds the expressions with `o <- [Add, Sub, Mul, Div]`. Without `Pow` there, no power is ever tried.

# 4.2 a) > 4.2.2.3
? `[6,2,5,1]` is sorted with insertion sort from left to right. What is the sorted part after three insertions?
+ `[2,5,6]`
- `[1,2,5]`
- `[2,6]`
- `[6,2,5]`
! 6, then 2 and then 5 are inserted. 1 has not been looked at yet.

# 4.2 a) > 4.2.2.3
? `[3,7,2,6,1]` is sorted with insertion sort from left to right. What is the sorted part after four insertions?
+ `[2,3,6,7]`
- `[1,2,3,6]`
- `[2,3,7,6]`
- `[3,7,2,6]`
! The steps are `[3]`, `[3,7]`, `[2,3,7]` and `[2,3,6,7]`. Only then 1 is inserted.

# 4.2 b) > 4.2.3.2
? Quicksort takes the first element of `[5,8,2,5,1]` as pivot. Equal values go to the right. Which two parts result?
+ `[2,1]` and `[8,5]`
- `[2,1]` and `[8]`
- `[1,2]` and `[5,8]`
- `[2,5,1]` and `[8]`
! The smaller values 2 and 1 go to the left. 8 and the second 5 go to the right, and the order inside the parts stays.

# 4.2 b) > 4.2.3.3
? Quicksort takes the first element as pivot. For `[3,6,1,5,2]` the right part is `[6,5]`. What happens with this part?
+ Pivot 6, left `[5]`, right `[]`
- Pivot 5, left `[]`, right `[6]`
- Pivot 6, left `[]`, right `[5]`
- It is already sorted
! The pivot is again the first element. 5 is smaller than 6, so it goes to the left.

# 4.2 c) > 4.2.4.2
? Insertion sort compares each new element from the right end of the sorted part. How many comparisons does it need for `[1,2,3,4,5]`?
= 4
! Each of the four later elements is compared once and stays at the end. So a sorted list is the best case.

# 4.2 c) > 4.2.4.2
? Insertion sort compares each new element from the right end of the sorted part. Which list is the worst case?
+ `[5,4,3,2,1]`
- `[1,2,3,4,5]`
- `[3,1,5,2,4]`
- `[2,1,3,4,5]`
! Every new element must pass all elements of the sorted part: $1+2+3+4=10$ comparisons.

# 4.2 c) > 4.2.4.3
? Why is a sorted list bad for quicksort with the first element as pivot?
+ One part is always empty, so the list gets shorter by only one element each time
- The pivot is always in the middle
- Quicksort does not stop for sorted lists
- Equal values end up in the wrong part
! The effort grows with $n^2$. With two parts of similar size it would be about $n\cdot\log n$.

# 4.3 a) > 4.3.1.2
? `insertAbs` keeps a list sorted by absolute value, the smallest first. Which guard belongs to `x : y : ys`?
```
insertAbs :: Int -> [Int] -> [Int]
insertAbs x [] = [x]
insertAbs x (y:ys)
  | ...       = x : y : ys
  | otherwise = y : insertAbs x ys
```
+ `abs x <= abs y`
- `x <= y`
- `abs x >= abs y`
- `abs y == x`
! `x` goes in front of `y` when it should come earlier in the result, so when its absolute value is not larger.

# 4.3 a) > 4.3.2.2
? `insertDesc` keeps a list in descending order. Which guard belongs to `x : y : ys`?
```
insertDesc x [] = [x]
insertDesc x (y:ys)
  | ...       = x : y : ys
  | otherwise = y : insertDesc x ys
```
+ `x >= y`
- `x <= y`
- `x < y`
- `x == y`
! The largest value stands first. So `x` goes in front of `y` if it is not smaller.

# 4.3 a) > 4.3.1.3
? `insertDesc` inserts one element into a sorted list. How do you define `insertionSortDesc` with it?
+ `insertionSortDesc = foldr insertDesc []`
- `insertionSortDesc = map insertDesc`
- `insertionSortDesc = foldr [] insertDesc`
- `insertionSortDesc = insertDesc []`
! The elements are inserted one after the other, beginning with the empty list.

# 4.3 b) > 4.3.2.2
? In a quicksort the pivot is `p = head xs`, and `rest` contains the other elements. Which list is right for descending order?
+ `sortD [x | x <- rest, x >= p] ++ [p] ++ sortD [x | x <- rest, x < p]`
- `sortD [x | x <- rest, x < p] ++ [p] ++ sortD [x | x <- rest, x >= p]`
- `sortD [x | x <- rest, x > p] ++ [p] ++ sortD [x | x <- rest, x < p]`
- `sortD [x | x <- xs, x >= p] ++ [p] ++ sortD [x | x <- xs, x < p]`
! Large values come first, and values equal to the pivot must be in one of the parts. With `xs` the pivot would stay in its own part, and the recursion would not end.

# 4.3 b) > 4.3.3.4
? The last element of `xs` is to be the pivot. Which lines give the pivot and the other elements?
+ `p = last xs` and `rest = init xs`
- `p = last xs` and `rest = tail xs`
- `p = head xs` and `rest = tail xs`
- `p = init xs` and `rest = last xs`
! `init` returns everything except the last element. With `tail` the first element would be lost and the pivot would appear twice.

# 4.3 b) > 4.3.3.3
? `quickSortLastPivot` sorts ascending with the pivot `p`. What must stand in the gap?
```
quickSortLastPivot xs =
  quickSortLastPivot [x | x <- rest, x < p]
  ++ [p] ++ ...
```
+ `quickSortLastPivot [x | x <- rest, x >= p]`
- `quickSortLastPivot [x | x <- rest, x > p]`
- `[x | x <- rest, x >= p]`
- `quickSortLastPivot [x | x <- xs, x >= p]`
! Values equal to the pivot must be in one part, or they would be lost. `xs` still contains the pivot, so that recursion would not end.

# 4.4 a) > 4.4.2.2
? Which definition also allows empty trees?
+ `data BaumExt a = Leer | BlattExt a | KnotenExt (BaumExt a) a (BaumExt a)`
- `data BaumExt a = Leer a | BlattExt a | KnotenExt (BaumExt a) a (BaumExt a)`
- `data BaumExt a = BlattExt a | KnotenExt (BaumExt a) a (BaumExt a)`
- `data BaumExt a = Leer | BlattExt a | KnotenExt a a a`
! `Leer` holds no value. The subtrees of a node are again of the type `BaumExt a`.

# 4.4 b) > 4.4.3.3
? Smaller or equal values go to the left. The tree is a single leaf with 6, and 6 is inserted again. What is the result?
+ `KnotenExt (BlattExt 6) 6 Leer`
- `KnotenExt Leer 6 (BlattExt 6)`
- `BlattExt 6`
- `KnotenExt Leer 6 Leer`
! The leaf becomes a node. The new value is equal, so it becomes the left subtree, and the right one stays empty.

# 4.4 b) > 4.4.3.2
? What does `insertBST` do with an empty tree?
+ `insertBST x Leer = BlattExt x`
- `insertBST x Leer = Leer`
- `insertBST x Leer = x`
- `insertBST x Leer = KnotenExt x Leer Leer`
! The new value becomes a leaf. The result must be a tree, not just the value.

# 4.4 c) > 4.4.4
? `inOrder Leer = []` is there. Which two equations complete `inOrder`?
+ `inOrder (BlattExt x) = [x]` and `inOrder (KnotenExt l x r) = inOrder l ++ [x] ++ inOrder r`
- `inOrder (BlattExt x) = x` and `inOrder (KnotenExt l x r) = inOrder l ++ x ++ inOrder r`
- `inOrder (BlattExt x) = [x]` and `inOrder (KnotenExt l x r) = [x] ++ inOrder l ++ inOrder r`
- `inOrder (BlattExt x) = []` and `inOrder (KnotenExt l x r) = inOrder l ++ inOrder r`
! Left subtree, value, right subtree. All parts must be lists.

# 4.4 d) > 4.4.5.1
? `foldr insertBST Leer [3,1,2]` builds a search tree. Which value is at the root?
= 2
! `foldr` begins at the end of the list. 2 is inserted into the empty tree and stays the root.

# 4.4 d) > 4.4.6
? How do you define `treeSort` with `foldr`, `insertBST` and `inOrder`?
+ `treeSort xs = inOrder (foldr insertBST Leer xs)`
- `treeSort xs = foldr insertBST Leer (inOrder xs)`
- `treeSort xs = inOrder (foldr Leer insertBST xs)`
- `treeSort xs = inOrder (insertBST xs Leer)`
! First the tree is built from the list, then it is read in order.

# 5.1 > 5.1.2.2
? `reveal word known` shows the known letters and a `?` for all others. Which comprehension is right?
+ ``[if c `elem` known then c else '?' | c <- word]``
- ``[c | c <- word, c `elem` known]``
- ``[if c `elem` word then c else '?' | c <- known]``
- ``[if c `elem` known then '?' else c | c <- word]``
! The generator runs over the word, so length and order stay. A guard would drop the unknown letters.

# 5.1 > 5.1.2.1
? `anzeige` shows guessed letters and `-` for all others. What does `anzeige "banana" ['n']` return?
+ `"--n-n-"`
- `"nn"`
- `"-n-n-n"`
- `"ba-a-a"`
! Every letter `n` is shown, here at the third and fifth place. The other four letters become `-`.

# 5.1 > 5.1.2.1
? `anzeige` shows guessed letters and `-` for all others. What does `anzeige "haskell" ['l','a']` return?
+ `"-a---ll"`
- `"-a--l-l"`
- `"all"`
- `"h-ske--"`
! The letters stay in the order of the word. The order of the guesses does not matter.

# 5.2 > 5.2.2.1
? `complete` checks whether every room in `rooms` is contained in the list `cleaned`. Which definition is right?
+ ``complete rooms cleaned = all (`elem` cleaned) rooms``
- ``complete rooms cleaned = all (`elem` rooms) cleaned``
- ``complete rooms cleaned = any (`elem` cleaned) rooms``
- `complete rooms cleaned = rooms == cleaned`
! The list that must be complete stands behind `all`. Order and additional rooms do not matter.

# 5.2 > 5.2.1.2
? What does this print?
```
ghci> all (`elem` ['a','n']) "banana"
```
+ `False`
- `True`
- `"anana"`
- An error
! The letter `b` is not in the list, so not all letters are found.

# 5.2 > 5.2.2.3
? `fertig` checks whether all letters of the word have been guessed. What does `fertig "test" ['x','t','e','s']` return?
+ `True`
- `False`
- `"test"`
- An error
! Every letter of the word is in the list. The wrong guess `x` does not matter.

# 5.2 > 5.2.3.3
? How do you define `fertig` with a predefined list function?
+ ``fertig wort geraten = all (`elem` geraten) wort``
- ``fertig wort geraten = any (`elem` geraten) wort``
- ``fertig wort geraten = all (`elem` wort) geraten``
- `fertig wort geraten = length wort == length geraten`
! Every letter of `wort` must be in `geraten`. The other way round a single right letter would be enough.

# 5.3 (1) > 5.3.2.1
? Which line of `spiel` prints the current state of the game?
+ `putStrLn (anzeige wort geraten)`
- `anzeige wort geraten`
- `putStrLn anzeige wort geraten`
- `return (anzeige wort geraten)`
! `anzeige` only calculates the text. `putStrLn` prints it, and the brackets make it one argument.

# 5.3 (2); (3) > 5.3.3.4
? In a game loop the last allowed attempt wins. Why must the test for victory stand before the test for the limit?
+ Otherwise the game would report a loss
- Otherwise the program would not compile
- Otherwise the loop would never end
- Otherwise the word would not be shown
! After the last attempt both conditions are true. The test that stands first decides.

# 5.3 (2) > 5.3.3.3
? Which condition tests in `spiel` whether the whole word has been guessed, and how many attempts were used?
+ `fertig wort geraten`, and `length geraten` attempts
- `wort == geraten`, and `length wort` attempts
- `fertig geraten wort`, and `maxV` attempts
- `null geraten`, and `length geraten` attempts
! Every guess is one element of `geraten`. The order of the guesses differs from the word, so `==` does not work.

# 5.3 (3) > 5.3.3.3
? The player loses when the limit `maxV` has been reached. Which condition is right?
+ `length geraten >= maxV`
- `length geraten < maxV`
- `length wort >= maxV`
- `geraten >= maxV`
! Every guess counts as one attempt, so the length of the list is the number of attempts used.

# 5.3 (4) > 5.3.3.2
? The state of a loop is the list `tries`. Which call continues the loop after the new character `c` was read?
```
loop :: String -> [Char] -> Int -> IO ()
```
+ `loop word (c : tries) limit`
- `loop word tries (limit - 1)`
- `loop word (tries ++ c) limit`
- `loop (c : word) tries limit`
! The list of attempts grows by one element. `tries ++ c` is a type error, because `c` is not a list.

# 5.3 (4) > 5.3.3.3
? The maximum is 7 attempts and `geraten` has 3 elements. How many remaining attempts does `spiel` show?
= 4
! `maxV - length geraten` is $7-3=4$.

# 5.4 > 5.4.2.3
? `starLine` reads a line without echo and prints `*` for every character. What does it do for a character that is not Enter?
+ Print `*`, read the rest, return the character in front of the rest
- Print `*`, read the rest, return `*` in front of the rest
- Read the rest, print the character, return the rest
- Print the character and return the empty text
! Only the screen shows `*`. The result must contain the characters that were typed.

# 5.4 > 5.4.1.2
? A function reads characters until Enter is pressed. What must it return in the case of Enter?
+ `return []`
- `return '\n'`
- `return ()`
- `[]`
! Enter ends the text, so nothing follows. `[]` alone would not be an action, and `return ()` has the wrong type.

# 5.4 > 5.4.1.4
? What must stand in the gap of `sgetLine`?
```
sgetLine = do
  c <- getCh
  if c == '\n' then do
    putChar c
    return []
  else do
    putChar '-'
    cs <- sgetLine
    ...
```
+ `return (c : cs)`
- `return ('-' : cs)`
- `return cs`
- `c : cs`
! The screen shows `-`, but the result contains the character that was typed. Without `return` it would be no action.

# 5.4 > 5.4.2.2
? Why does `sgetLine` use `getCh` and not `getChar`?
+ `getChar` would show the typed character on the screen
- `getChar` returns no character
- `getCh` reads a whole line
- `getChar` cannot read the Enter key
! The secret word must not be visible. So the program reads without echo and prints `-` itself.

# 5.5 (1) > 5.5.2.4
? A starting action reads a word with `sgetLine` and then calls `spiel`. Which line reads the word?
+ `word <- sgetLine`
- `let word = sgetLine`
- `word = sgetLine`
- `sgetLine word`
! `<-` runs the action and names its result. With `let`, `word` would be the action itself and not a text.

# 5.5 (2) > 5.5.2.3
? `getNat :: String -> IO Int` asks for a number with the given text. Which line reads the maximum number of attempts?
+ `maxV <- getNat "Attempts: "`
- `let maxV = getNat "Attempts: "`
- `maxV <- getNat`
- `maxV = read "Attempts: "`
! `getNat` needs the text for the question, and `<-` takes the number out of the action.

# 5.5 (3) > 5.5.3.1
? `spiel` takes the secret word, the letters guessed so far and the limit. How is it called at the start of the game?
+ `spiel word [] limit`
- `spiel word limit`
- `spiel word word limit`
- `spiel [] word limit`
! At the beginning no letter has been guessed, so the list is empty.

# 5.6 > 5.6.3.3
? Only inputs whose letters all occur in `word` count. Which expression gives the letters found so far?
+ ``concat (filter (all (`elem` word)) inputs)``
- ``filter (`elem` word) (concat inputs)``
- ``concat (filter (any (`elem` word)) inputs)``
- ``filter (all (`elem` inputs)) word``
! First whole inputs are accepted or rejected, then the accepted ones are joined. If you join first, single letters of a rejected input would count.

# 5.6 > 5.6.1.2
? The secret word is `lambda`. The inputs so far are `"lab"`, `"mx"` and `"d"`. How many attempts have been used?
= 3
! Every input counts as one attempt, also the rejected input `"mx"`.

# 5.6 > 5.6.3.2
? Several letters can be guessed at once. An input only counts if all its letters occur in the word. The word is `lambda` and the inputs are `"lam"` and `"mob"`. What is shown?
+ `lam--a`
- `lamb-a`
- `lam---`
- `------`
! `"mob"` contains `o`, so the whole input is ignored and `b` stays hidden. The `a` at the end belongs to `"lam"`.

# 5.6 > 5.6.1.1
? `spiel :: String -> [String] -> Int -> IO ()` stores the inputs so far. A new input `e` was read with `getLine`. How does the game continue?
+ `spiel wort (e : versuche) maxV`
- `spiel wort (e ++ versuche) maxV`
- `spiel wort [e] maxV`
- `spiel (e : wort) versuche maxV`
! `e` is a text and becomes one element of the list. So every input counts as exactly one attempt.
''';
