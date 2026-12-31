import '../script.dart';

final blatt2 = ScriptSheet('Recursion and folds', [
  lesson('2.1', 'Recursive functions', general: r'''
## Recursion
A recursive function (rekursive Funktion) calls itself on a smaller problem.

## Base case
A base case (Basisfall) returns directly. Factorial (Fakultät) uses one at zero.

## Recursive case
The recursive case (Rekursionsfall) leaves an operation waiting for the smaller call.

#1. Substitute the current number for the lambda parameter.
#2. Keep the outer product and reduce the input of the inner call.
#3. Count each application. Stop at the requested depth or use the base case and work back.
''', example: (r'''
How many times is `power2` called for the input 3, and which call ends the recursion?
''', r'''
Four times, with the inputs 3, 2, 1 and 0. The call with 0 fits the first equation and returns 1 without another call.
'''), worked: (r'''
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
## List decomposition
The empty list is `[]`. The constructor (Konstruktor) `x:xs` separates a first element from the remaining list.

## Element removal
Removal (Entfernung) skips a matching head but continues searching the tail, so later matches disappear too.

## Position comparison
Parallel recursion (parallele Rekursion) consumes one element from each list. Only aligned positions can contribute.

#1. Give equality-comparable inputs an `Eq` constraint.
#2. Return an empty result for removal on an empty list. For counting return zero when either list ends.
#3. Compare the heads. Keep or skip one element for removal, or add one or zero for counting. Recurse on the tails.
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
'''), worked: (r'''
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
## Partial function
A partial function (partielle Funktion) has no result for some allowed input. A missing pattern can fail only when evaluation reaches it.

## Predicate
A predicate (Prädikat) returns a Boolean. A filter keeps exactly the elements where the predicate succeeds.

#1. Trace each nonempty input and note the retained heads.
#2. Follow the last recursive call to the empty list. Check whether an equation matches.
#3. Supply the missing empty case with an empty result and retrace the call.
''', example: (r'''
Is the factorial function with the equations for 0 and for `n` total on `Int`?
''', r'''
No. All patterns are covered, but a negative input never reaches 0. Missing patterns are one reason for a partial function, endless recursion is the other.
'''), worked: (r'''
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
## Higher-order function
A higher-order function (Funktion höherer Ordnung) accepts a function or returns one. A fold accepts an operation and a starting value.

## Right fold
A right fold (Rechtsfaltung) replaces each list constructor with the operation and the empty list with the starting value.

## Left fold
A left fold (Linksfaltung) updates an accumulator (Akkumulator) with each element from the left.

#1. Choose the empty result, for example zero for a sum or an empty list for a filter.
#2. Write the step using the element and the result for its tail. A filter keeps or skips according to the predicate.
#3. For `foldr` put the recursive result on the right. For `foldl` carry the updated value forward. Write parentheses before evaluating.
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
'''), workedVersion: 'b', worked: (r'''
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
