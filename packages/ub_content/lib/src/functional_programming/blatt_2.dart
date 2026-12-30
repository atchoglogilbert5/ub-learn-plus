import '../script.dart';

final blatt2 = ScriptSheet('Recursion and folds', [
  lesson('2.1', 'Recursive functions', general: r'''
## What recursion is

A recursive function uses itself in its own definition. Haskell has no loops; repetition is written with recursion or with functions that hide it.

## Base case and recursive case

Every useful recursion has two parts. The base case gives a result directly. The recursive case reduces the problem to a smaller one and combines its result.

The power $2^n$ can be defined by $p(0)=1$ and $p(n)=2\cdot p(n-1)$ for $n>0$:

```hs
power2 :: Integer -> Integer
power2 0 = 1
power2 n = 2 * power2 (n - 1)
```

## Evaluating step by step

An evaluation first unfolds the calls down to the base case, then it calculates back up:

```eval
  power2 3
= 2 * power2 2
= 2 * (2 * power2 1)
= 2 * (2 * (2 * power2 0))
= 2 * (2 * (2 * 1))
= 8
```

## Recursion and induction

Recursion and mathematical induction belong together: the base case corresponds to the induction start, the recursive case to the induction step.
''', example: (r'''
How many times is `power2` called for the input 3, and which call ends the recursion?
''', r'''
Four times, with the inputs 3, 2, 1 and 0. The call with 0 fits the first equation and returns 1 without another call.
'''), targeted: r'''
A recursive case can be written as a lambda expression, for example $\lambda n\to 2\cdot p(n-1)$. A call $p(k)$ with $k>0$ may then be replaced by this lambda applied to $k$.

One functional application is one replacement of $n$ by the argument. Between two applications, replace the function name by its lambda again. This is not an application yet, only the insertion of the definition.

$$ p(3)=(\lambda n\to 2\cdot p(n-1))\;3 \;=\; 2\cdot p(2) $$

Keep the products that are already there. After several steps the expression has the form "numbers so far, times the remaining call". Do not calculate too early, otherwise the structure is no longer visible.

If a task asks for three applications, the last line still contains a recursive call. That is correct, you do not have to reach the base case.
''', approach: r'''
One application means: remove $\lambda n$ and put the argument in place of $n$. Then replace the name of the function by its lambda expression and do the same with the smaller argument. Keep all brackets and count the applications.
''', worked: (r'''
Let $s(0)=0$ and $s(n)=n+s(n-1)$ for $n>0$. The recursive case is $\lambda n\to n+s(n-1)$. Carry out three functional applications for $(\lambda n\to n+s(n-1))\,4$.
''', r'''
Step 1 — First application: replace $n$ by 4.

$$ (\lambda n\to n+s(n-1))\;4 \;=\; 4+s(3) $$

Step 2 — Replace the name $s$ by its lambda expression. The argument is now 3.

$$ 4+s(3) \;=\; 4+(\lambda n\to n+s(n-1))\;3 $$

Step 3 — Second application: replace $n$ by 3.

$$ 4+(\lambda n\to n+s(n-1))\;3 \;=\; 4+(3+s(2)) $$

Step 4 — Insert the lambda for $s(2)$ and carry out the third application with $n=2$.

$$ 4+(3+(\lambda n\to n+s(n-1))\;2) \;=\; 4+(3+(2+s(1))) $$

Step 5 — Check the result by finishing the calculation: $s(1)=1$, so the value is $4+3+2+1=10$. Haskell agrees.

```hs
s :: Integer -> Integer
s 0 = 0
s n = n + s (n - 1)
```

```ghci
ghci> s 4
10
```

Conclusion: after three applications the expression is $4+(3+(2+s(1)))$. Each application removes one $\lambda n$ and leaves one smaller call.
'''), english: r'''
Given is the recursive factorial function:

$f(0)=1$

$f(n)=n\cdot f(n-1)$ for $n>0$

The recursive case can be written as a lambda expression:

$$ \lambda n\to n\cdot f(n-1) $$

Carry out three function applications step by step for the following expression. Replace the recursive function calls by the lambda expression and mark each application.

$$ (\lambda n\to n\cdot f(n-1))\;5 $$
''', worksheet: ('Aufgabe 1', r'''
Gegeben sei die rekursive Fakultätsfunktion:

$f(0)=1$

$f(n)=n\cdot f(n-1)$ für $n>0$

Der rekursive Fall lässt sich als Lambda-Ausdruck darstellen:

$$ \lambda n\to n\cdot f(n-1) $$

Führen Sie für den folgenden Ausdruck schrittweise drei funktionale Anwendungen durch. Ersetzen Sie dabei die rekursiven Funktionsaufrufe durch den Lambda-Ausdruck und kennzeichnen Sie die einzelnen Anwendungen.

$$ (\lambda n\to n\cdot f(n-1))\;5 $$
''')),

  lesson('2.2', 'Recursion on lists', general: r'''
## Structure of a list

A list is either empty, written `[]`, or it has a first element `x` in front of a remaining list `xs`, written `x:xs`. The operator `:` is called cons.

```ghci
ghci> 1 : 2 : 3 : []
[1,2,3]
```

## One equation per case

Functions on lists follow this structure: one equation for `[]` and one for `(x:xs)`. The recursive call works on `xs`, which is one element shorter.

```hs
total :: [Int] -> Int
total []     = 0
total (x:xs) = x + total xs
```

```eval
  total [4,1,7]
= 4 + total [1,7]
= 4 + (1 + total [7])
= 4 + (1 + (7 + total []))
= 4 + (1 + (7 + 0))
= 12
```

## Lists as results

The result can also be a list. Then the recursive case usually puts one element in front of the recursive result.

```hs
squares :: [Int] -> [Int]
squares []     = []
squares (x:xs) = x * x : squares xs
```

```ghci
ghci> squares [1,2,3]
[1,4,9]
```
''', example: (r'''
Write a function that returns only the positive numbers of a list.
''', r'''
A guard decides whether the first element is kept. In both cases the recursion continues with the rest.

```hs
positives :: [Int] -> [Int]
positives [] = []
positives (x:xs)
  | x > 0     = x : positives xs
  | otherwise = positives xs
```

```ghci
ghci> positives [3,-1,0,5]
[3,5]
```
'''), targeted: r'''
If elements are compared with a given value, the type needs `Eq a =>`, because `==` is not available for every type.

"Remove all" means: do not stop at the first hit. When the element is found, continue with the rest and simply leave the element out.

A function on two lists needs both patterns in one equation, for example `f (x:xs) (y:ys)`. The recursion then shortens both lists at the same time, so positions stay together.

Think about the cases in which at least one list is empty. If the additional elements of the longer list are to be ignored, one last equation `f _ _` with the base value covers all these cases.

When counting, the recursive case adds 1 for a hit and passes the recursive result on otherwise.
''', approach: r'''
Write the type first. If elements are compared, `Eq a` is needed. Then one equation for `[]` and one for `(x:xs)`: decide what happens with `x`, and call the function again for `xs`. With two lists, describe the case in which both have an element, and catch the rest with `_`.
''', worked: (r'''
Implement with recursion and pattern matching: `countElem` counts how often a value occurs in a list. `pairMax` takes two lists of numbers and returns the larger number at each position, ignoring additional elements of the longer list.
''', r'''
Step 1 — `countElem` takes a value and a list of the same type and returns a number. It compares values, so `Eq a` is needed.

Step 2 — The empty list contains the value zero times. Otherwise compare the first element and add 1 if it matches.

```hs
countElem :: Eq a => a -> [a] -> Int
countElem _ [] = 0
countElem e (x:xs)
  | e == x    = 1 + countElem e xs
  | otherwise = countElem e xs
```

Step 3 — `pairMax` walks through both lists together. The result has one element for each common position.

```hs
pairMax :: [Int] -> [Int] -> [Int]
pairMax (x:xs) (y:ys) =
  max x y : pairMax xs ys
pairMax _ _ = []
```

Step 4 — Follow one evaluation to see what happens with lists of different length. After two steps the first list is empty, so the last equation fits.

```eval
  pairMax [1,8] [5,2,9]
= 5 : pairMax [8] [2,9]
= 5 : 8 : pairMax [] [9]
= 5 : 8 : []
= [5,8]
```

Step 5 — Test the special cases.

```ghci
ghci> countElem 'a' "banana"
3
ghci> countElem 7 []
0
ghci> pairMax [] [1,2]
[]
```

Conclusion: one list needs the cases `[]` and `(x:xs)`. For two lists it is easiest to describe the case with two elements first and to catch the rest with wildcards.
'''), english: r'''
Implement the following functions in Haskell with recursion and pattern matching. Give a suitable type signature for each.

(1) `removeElem` – Takes an element and a list and removes all occurrences of the element from the list.

(2) `countEqual` – Takes two lists and counts the positions at which their elements agree. Extra elements of the longer list are ignored.
''', worksheet: ('Aufgabe 2', r'''
Implementieren Sie die folgenden Funktionen in Haskell mithilfe von Rekursion und Pattern Matching. Geben Sie jeweils eine geeignete Typsignatur an.

(1) `removeElem` – Bekommt ein Element und eine Liste und entfernt alle Vorkommen des Elements aus der Liste.

(2) `countEqual` – Nimmt zwei Listen entgegen und zählt die Positionen, an denen ihre Elemente übereinstimmen. Überzählige Elemente der längeren Liste werden ignoriert.
''')),

  lesson('2.3', 'Partial functions', general: r'''
## Total and partial functions

A total function returns a result for every input of its type. A partial function has inputs without a result: the program stops with an error or runs forever.

## Missing cases

The usual reason is a missing case in pattern matching. Haskell checks the equations from top to bottom; if none fits, it reports non-exhaustive patterns.

```hs
lastOne :: [a] -> a
lastOne [x]    = x
lastOne (_:xs) = lastOne xs
```

```ghci
ghci> lastOne [4,5,6]
6
ghci> lastOne []
*** Exception: Non-exhaustive patterns
```

## Partial library functions

Some functions of the standard library are partial too: `head`, `tail`, `maximum` and `div` with 0.

## Finding missing cases

GHC finds missing cases when it is started with the option `-Wall`, or with `:set -Wall` in GHCi. It then shows the patterns that are not covered.

## Safe results with `Maybe`

A function can also return `Maybe a`: either `Just x` with a value or `Nothing`. This makes the missing result visible in the type.

```hs
safeLast :: [a] -> Maybe a
safeLast []     = Nothing
safeLast [x]    = Just x
safeLast (_:xs) = safeLast xs
```
''', example: (r'''
Is the factorial function with the equations for 0 and for `n` total on `Int`?
''', r'''
No. All patterns are covered, but a negative input never reaches 0. Missing patterns are one reason for a partial function, endless recursion is the other.
'''), targeted: r'''
A recursion on a list shortens the list until it is empty. So the call with `[]` is reached for every finite list, even if the original input was not empty. If the equation for `[]` is missing, every complete evaluation fails.

When you evaluate step by step, write the part of the result that is already known on the left and the open call on the right. After the last element the call with `[]` remains. Name this line as the position of the error.

The repaired equation must return a value that does not disturb the result. For a function that builds a list with `:` this is `[]`; for a sum it is 0 and for a product it is 1.
''', approach: r'''
Evaluate one call after the other and check each time which equation fits. The error occurs at the first call that fits no equation; usually this is the empty list. Add the missing equation and choose a result that is correct for this case.
''', worked: (r'''
The function `prefix` returns the elements at the beginning of a list as long as a condition holds. Evaluate `prefix (< 5) [1,3]`, explain the error and repair the function.
''', r'''
Step 1 — Look at the given definition. There is only an equation for lists with at least one element.

```hs
prefix :: (a -> Bool) -> [a] -> [a]
prefix p (x:xs)
  | p x       = x : prefix p xs
  | otherwise = []
```

Step 2 — Evaluate. First $1<5$ holds, then $3<5$ holds.

```text
  prefix (< 5) [1,3]
= 1 : prefix (< 5) [3]
= 1 : 3 : prefix (< 5) []
= 1 : 3 : error
```

Step 3 — Find the position of the error. The call `prefix (< 5) []` fits no equation, because `[]` cannot be split into `x` and `xs`.

```ghci
ghci> prefix (< 5) [1,3]
[1,3*** Exception: Non-exhaustive patterns
```

Step 4 — Notice when no error occurs. For the list `[1,9,3]` the condition fails at 9 and the second guard returns `[]` before the end is reached. That is why such a mistake can stay hidden in tests.

Step 5 — Repair it with an equation for the empty list. An empty list has no elements at its beginning, so the result is `[]`.

```hs
prefix :: (a -> Bool) -> [a] -> [a]
prefix _ [] = []
prefix p (x:xs)
  | p x       = x : prefix p xs
  | otherwise = []
```

```ghci
ghci> prefix (< 5) [1,3]
[1,3]
ghci> prefix (< 5) [1,9,3]
[1]
```

Conclusion: the missing base case made the function partial. With the equation for `[]` it is total on finite lists.
'''), english: r'''
Given is the following function `filter`:

```given
filter :: (a -> Bool) -> [a] -> [a]
filter p (x:xs)
  | p x       = x : filter p xs
  | otherwise = filter p xs
```

Evaluate the following function call step by step. Explain at which point an error occurs. Fix the error in the function `filter` and give the corrected function definition.

```given
filter even [1, 2, 3, 4, 5, 6]
```
''', worksheet: ('Aufgabe 3', r'''
Gegeben sei die folgende Funktion `filter`:

```given
filter :: (a -> Bool) -> [a] -> [a]
filter p (x:xs)
  | p x       = x : filter p xs
  | otherwise = filter p xs
```

Werten Sie den folgenden Funktionsaufruf schrittweise aus. Erklären Sie, an welcher Stelle ein Fehler auftritt. Beheben Sie den Fehler in der Funktion `filter` und geben Sie die angepasste Funktionsdefinition an.

```given
filter even [1, 2, 3, 4, 5, 6]
```
''')),

  lesson('2.4', 'Folds and higher-order functions', general: r'''
## Higher-order functions

A higher-order function takes a function as an argument or returns one. The most common examples on lists are `map`, `filter` and the folds.

```ghci
ghci> map (+1) [1,2,3]
[2,3,4]
ghci> filter odd [1,2,3]
[1,3]
```

## The common pattern

Many list functions have the same structure: a base value $v$ for the empty list and an operation that combines the first element with the recursive result.

```text
f []     = v
f (x:xs) = op x (f xs)
```

## `foldr`

The function `foldr` contains this recursion once and for all. Only `op` and `v` have to be supplied:

```hs
foldr :: (a -> b -> b) -> b -> [a] -> b
foldr op v []     = v
foldr op v (x:xs) = op x (foldr op v xs)
```

You can picture `foldr op v` as a replacement: every `:` becomes `op` and `[]` becomes `v`. The brackets close on the right.

$$ \text{foldr}\;(\oplus)\;v\;[a,b,c] = a\oplus(b\oplus(c\oplus v)) $$

## `foldl`

`foldl` goes through the list from the left and carries an intermediate result with it. Its brackets close on the left.

$$ \text{foldl}\;(\oplus)\;v\;[a,b,c] = ((v\oplus a)\oplus b)\oplus c $$
''', example: (r'''
Write the length of a list with `foldr`.
''', r'''
The empty list has length 0. For each element the operation ignores its value and adds 1 to the result for the rest.

```hs
len :: [a] -> Int
len = foldr (\_ n -> n + 1) 0
```

```ghci
ghci> len "abcd"
4
```
'''), targeted: r'''
To find $v$, ask what the function must return for the empty list. For a statement about all elements it is `True`: there is no element that violates it. For a statement about at least one element it is `False`.

To find `op`, assume that the result `r` for the rest is already correct. Then write down how the first element `x` changes it: `op x r`. The first parameter is an element, the second one is a result; they can have different types.

Turning the pattern into a fold is then only a matter of writing: `f = foldr op v`. The list does not have to be mentioned on both sides.

A fold can also build a list. Then $v$ is `[]`, and `op` decides whether `x` is put in front of the result. If an additional condition is needed, `op` may use it as in `\x r -> if ... then ... else r`.

To compare `foldr` and `foldl`, write down the brackets first and calculate afterwards. For addition, associativity and the neutral element 0 explain why both agree.
''', approach: r'''
Ask two questions: what is the result for the empty list? This is `v`. How do you get the result from the first element and the result of the rest? This is `op`. With both, the recursion and `foldr op v` are written at once. For the comparison, write down the brackets: `foldr` puts them on the right, `foldl` on the left.
''', workedVersion: 'b', worked: (r'''
The structural pattern for recursion on lists is given again:

```given
f []     = v
f (x:xs) = op x (f xs)
```

1. Implement the following functions with the recursion pattern. For each, find the base value `v` and the operation `op`. Give suitable type signatures.

(a) `produkt`: Calculates the product of a list of integers.

(b) `anyEven`: Checks whether at least one number of a list is even.

2. Now implement both functions with `foldr`.

3. Evaluate `foldr (*) 1 [2,3,4]` and `foldl (*) 1 [2,3,4]` step by step and explain why they give the same result. Then name an operation for which `foldr` and `foldl` give different results.

4. Use `foldr` to implement a function `reject` that returns all elements of a list that do not satisfy a given predicate. Its type is `(a -> Bool) -> [a] -> [a]`.
''', r'''
1. (a) The base value is 1, because multiplying by 1 changes nothing. The operation is `*`.

```hs
produkt :: [Int] -> Int
produkt []     = 1
produkt (x:xs) = x * produkt xs
```

(b) The base value is `False`: the empty list has no even number. The operation checks `x` or takes the result of the rest.

```hs
anyEven :: [Int] -> Bool
anyEven []     = False
anyEven (x:xs) = even x || anyEven xs
```

2. Move the base values and operations into `foldr`.

```hs
produkt2 :: [Int] -> Int
produkt2 = foldr (*) 1

anyEven2 :: [Int] -> Bool
anyEven2 = foldr (\x r -> even x || r) False
```

3. `foldr` puts the brackets on the right, `foldl` on the left.

```eval
  foldr (*) 1 [2,3,4]
= 2 * foldr (*) 1 [3,4]
= 2 * (3 * foldr (*) 1 [4])
= 2 * (3 * (4 * foldr (*) 1 []))
= 2 * (3 * (4 * 1))
= 24
```

```eval
  foldl (*) 1 [2,3,4]
= foldl (*) (1 * 2) [3,4]
= foldl (*) ((1 * 2) * 3) [4]
= foldl (*) (((1 * 2) * 3) * 4) []
= ((1 * 2) * 3) * 4
= 24
```

Both give 24, because multiplication is associative and 1 is neutral. For the power `^` the brackets matter:

```ghci
ghci> foldr (^) 1 [2,3]
8
ghci> foldl (^) 1 [2,3]
1
```

The first is $2^{(3^1)}=8$, the second is $(1^2)^3=1$.

4. The result is a list, so `v` is `[]`. The operation drops the element if the predicate holds, and otherwise puts it in front.

```hs
reject :: (a -> Bool) -> [a] -> [a]
reject p =
  foldr (\x r -> if p x then r else x : r) []
```

```ghci
ghci> anyEven2 [1,3,6]
True
ghci> reject even [1,2,3,4,5]
[1,3,5]
```
'''), english: r'''
From the lecture you know the following structural pattern for recursion on lists:

```given
f []     = v
f (x:xs) = op x (f xs)
```

Here `v` is the base value and `op` a suitable function that combines the values.

1. Implement the following functions with the recursion pattern. For each, find the base value `v` and the operation `op`. Give suitable type signatures.

(a) `summe`: Calculates the sum of a list of integers.

(b) `allPositive`: Checks whether all numbers of a list are greater than 0.

2. Now implement both functions with `foldr`.

3. Evaluate the following expressions step by step and explain why they give the same result. Then name an operation for which `foldr` and `foldl` give different results.

```given
foldr (+) 0 [1,2,3]
foldl (+) 0 [1,2,3]
```

4. Use `foldr` to implement a function `ffilter` that returns all elements of a list that satisfy a given predicate. Use the following type signature:

```given
ffilter :: (a -> Bool) -> [a] -> [a]
```
''', worksheet: ('Aufgabe 4', r'''
Aus der Vorlesung kennen Sie das folgende strukturelle Muster für Rekursion auf Listen:

```given
f []     = v
f (x:xs) = op x (f xs)
```

Dabei bezeichnet `v` den Basiswert und `op` eine geeignete Verknüpfungsfunktion.

1. Implementieren Sie die folgenden Funktionen mithilfe des Rekursionsmusters. Bestimmen Sie jeweils den Basiswert `v` und die Verknüpfung `op`. Geben Sie geeignete Typsignaturen an.

(a) `summe`: Berechnet die Summe einer Liste ganzer Zahlen.

(b) `allPositive`: Prüft, ob alle Zahlen einer Liste größer als 0 sind.

2. Implementieren Sie die beiden Funktionen nun mithilfe von `foldr`.

3. Werten Sie die folgenden Ausdrücke schrittweise aus und erklären Sie, warum sie dasselbe Ergebnis liefern. Geben Sie anschließend eine Operation an, bei der `foldr` und `foldl` unterschiedliche Ergebnisse liefern.

```given
foldr (+) 0 [1,2,3]
foldl (+) 0 [1,2,3]
```

4. Implementieren Sie mithilfe von `foldr` eine Funktion `ffilter`, die alle Elemente einer Liste zurückgibt, welche ein übergebenes Prädikat erfüllen. Verwenden Sie die folgende Typsignatur:

```given
ffilter :: (a -> Bool) -> [a] -> [a]
```
''')),
]);
