import '../script.dart';

final blatt3 = ScriptSheet('Data types, trees and list comprehensions', [
  lesson('3.1', 'Own data types', general: r'''
## Type alias
A type alias (Typsynonym) introduced by `type` gives an existing type another name.

## Algebraic data type
A `data` declaration introduces a new type (Datentyp) with one alternative per variant.

## Value constructor
A constructor (Datenkonstruktor) names the variant and carries its fields in a fixed order.

## Derived display
`deriving (Show)` gives values a printable representation (Textdarstellung).

#1. Choose the identifier alias and list the fields for each medium.
#2. Write one constructor per variant. Match its fields in declaration order.
#3. Define the length test separately for each variant and use the correct unit.
#4. Walk the list as in 2.2 and retain every passing medium.
''', example: (r'''
Define a type for traffic lights and a function that returns the next colour.
''', r'''
The constructors need no stored values here.

```hs
data Light = Red | Green | Yellow
  deriving (Show)

next :: Light -> Light
next Red    = Green
next Green  = Yellow
next Yellow = Red
```

```ghci
ghci> next Yellow
Red
```
'''), worked: (r'''
A shop sells drinks and snacks. Define an alias `ItemId` for `Int` and a type `Item` with `Drink` (id, name, volume in ml) and `Snack` (id, name, brand). Write `name`, `isBig` (a drink is big above 1000 ml, a snack if its name has more than 10 characters) and `onlyBig` with recursion.
''', r'''
Step 1 — The alias uses `type`, because it is only another name.

```hs
type ItemId = Int
```

Step 2 — Two variants give two constructors. The values are listed in the order of the description, and `Show` makes them printable.

```hs
data Item
  = Drink ItemId String Int
  | Snack ItemId String String
  deriving (Show)
```

Step 3 — The name is the second value in both cases, but each constructor needs its own equation.

```hs
name :: Item -> String
name (Drink _ n _) = n
name (Snack _ n _) = n
```

Step 4 — `isBig` checks a different value for each constructor.

```hs
isBig :: Item -> Bool
isBig (Drink _ _ ml) = ml > 1000
isBig (Snack _ n _)  = length n > 10
```

Step 5 — `onlyBig` walks through the list and keeps the items for which `isBig` is true.

```hs
onlyBig :: [Item] -> [Item]
onlyBig [] = []
onlyBig (x:xs)
  | isBig x   = x : onlyBig xs
  | otherwise = onlyBig xs
```

```ghci
ghci> name (Snack 7 "Nuts" "Nibble")
"Nuts"
ghci> onlyBig [Drink 1 "Tea" 1500, Drink 2 "" 9]
[Drink 1 "Tea" 1500]
ghci> isBig (Drink 3 "Juice" 1000)
False
```

Conclusion: variants become constructors, and every function handles each constructor once. Exactly 1000 ml is not big, because the limit must be exceeded.
'''), english: r'''
In this task you model a simple library system with your own data types in Haskell.

1. Define a type alias `BookId` for the type `Int`.

2. Define a data type `Medium` with the following constructors:

(a) `Buch` (book): book ID, title and author

(b) `Film`: film ID, title and running time in minutes

Use the type `BookId` for the book ID, `Int` for the film ID and the running time, and `String` for all texts. It should be possible to display the values in GHCi.

3. Implement a function `titel` that returns the title of a medium.

4. Implement a function `istLang` that checks whether a medium is long. A book counts as long if its title has more than 20 characters. A film counts as long if its running time is more than 120 minutes.

5. Implement a function `filterLang` that returns only the long media from a list of media. Use recursion and not the predefined function `filter`.
''', worksheet: ('Aufgabe 1', r'''
In dieser Aufgabe modellieren Sie eine einfache Bibliotheksverwaltung mithilfe eigener Datentypen in Haskell.

1. Definieren Sie ein Typalias `BookId` für den Typ `Int`.

2. Definieren Sie einen Datentyp `Medium` mit den folgenden Konstruktoren:

(a) `Buch`: Buch-ID, Titel und Autor

(b) `Film`: Film-ID, Titel und Laufzeit in Minuten

Verwenden Sie für die Buch-ID den Typ `BookId`, für die Film-ID und die Laufzeit `Int` sowie für alle Textangaben `String`. Die Werte sollen in GHCi darstellbar sein.

3. Implementieren Sie eine Funktion `titel`, die den Titel eines Mediums zurückgibt.

4. Implementieren Sie eine Funktion `istLang`, die überprüft, ob ein Medium lang ist. Ein Buch gilt als lang, wenn sein Titel mehr als 20 Zeichen besitzt. Ein Film gilt als lang, wenn seine Laufzeit 120 Minuten überschreitet.

5. Implementieren Sie eine Funktion `filterLang`, die aus einer Liste von Medien nur die langen Medien zurückgibt. Verwenden Sie Rekursion und nicht die vordefinierte Funktion `filter`.
''')),

  lesson('3.2', 'Binary search trees', general: r'''
## Binary tree
A binary tree (Binärbaum) is empty or has a left tree, a value and a right tree.

## Binary search tree
A search tree (Suchbaum) here requires every left value to be smaller than its root and every right value larger.

## In-order traversal
In-order traversal (Inorder-Durchlauf) visits the left subtree, the node and the right subtree.

## Function composition
Composition (Verkettung) connects two functions. In `f . g`, `g` runs first.

#1. Translate empty children and nodes from the leaves upwards.
#2. Return an empty list for an empty tree. At a node join the left result, the value and the right result.
#3. Compare adjacent values for strict increase. Empty and one-element lists pass.
#4. Compose the order check with the traversal using `(.)`.

```hs
data Tree a
  = Empty
  | Node (Tree a) a (Tree a)
  deriving (Show)
```
''', example: (r'''
Give the three traversals of the tree with root 5, left child 3 and right child 8.
''', r'''
```text
    5
   / \
  3   8
```

Pre-order gives 5, 3, 8. In-order gives 3, 5, 8. Post-order gives 3, 8, 5.
'''), worked: (r'''
Take the tree below. (1) Write it in Haskell. (2) Give all traversals and decide whether it is a search tree. (3) Implement `listPostOrder`. (4) Implement `isFalling`, which tests whether a list is strictly decreasing. (5) Combine an in-order function with `isFalling` to test for a "mirrored" search tree, with larger values on the left.

```text
      6
     / \
    9   2
   /   / \
  11  4   1
```
''', r'''
Step 1 — Begin with the root. The node 9 has no right child, so `Empty` stands there.

```hs
tree :: Tree Int
tree = Node
  (Node (Node Empty 11 Empty) 9 Empty)
  6
  (Node (Node Empty 4 Empty)
        2
        (Node Empty 1 Empty))
```

Step 2 — Treat the subtrees as blocks. Pre-order: 6, 9, 11, 2, 4, 1. In-order: 11, 9, 6, 4, 2, 1. Post-order: 11, 9, 4, 1, 2, 6. It is not a search tree, because the in-order list is not increasing. For example, 9 lies to the left of 6.

Step 3 — In post-order the lists of both subtrees come first and the node comes last.

```hs
listPostOrder :: Tree a -> [a]
listPostOrder Empty = []
listPostOrder (Node l x r) =
  listPostOrder l ++ listPostOrder r ++ [x]
```

Step 4 — Compare neighbours. The third equation catches the empty list and lists with one element.

```hs
isFalling :: Ord a => [a] -> Bool
isFalling (x:y:rest) =
  x > y && isFalling (y:rest)
isFalling _ = True
```

Step 5 — The in-order list has the node in the middle. The test first builds this list and then checks it, so `isFalling` stands on the left of the dot.

```hs
listInOrder :: Tree a -> [a]
listInOrder Empty = []
listInOrder (Node l x r) =
  listInOrder l ++ [x] ++ listInOrder r

isMirrored :: Ord a => Tree a -> Bool
isMirrored = isFalling . listInOrder
```

```ghci
ghci> listPostOrder tree
[11,9,4,1,2,6]
ghci> listInOrder tree
[11,9,6,4,2,1]
ghci> isMirrored tree
True
```

Conclusion: the traversals only differ in the position of `[x]`. A property of a whole tree becomes a simple property of a list.
'''), english: r'''
Given is the following data type for binary trees:

```given
data Baum a
  = Leer
  | Knoten (Baum a) a (Baum a)
  deriving (Show)
```

A binary search tree is a binary tree in which all values in the left subtree are smaller and all values in the right subtree are larger than the value of the respective node. Look at the following tree:

```text
      4
     / \
    2   7
   / \
  1   3
```

1. Write the tree shown above in Haskell with the data constructors `Leer` and `Knoten`. Use the following type signature:

```given
baum :: Baum Int
```

2. Give the pre-order, in-order and post-order traversal of the tree as lists. Give reasons whether it is a binary search tree.

3. Implement the function `listeInOrder` that turns a tree into a list by in-order traversal.

```given
listeInOrder :: Baum a -> [a]
```

4. Implement a function `istSortiert` that checks whether a list is sorted in strictly ascending order.

```given
istSortiert :: Ord a => [a] -> Bool
```

5. Use the two previous functions to implement a function `istBST` that checks whether a tree is a binary search tree. Use the composition operator `(.)` for this.

```given
istBST :: Ord a => Baum a -> Bool
```
''', worksheet: ('Aufgabe 2', r'''
Gegeben sei der folgende Datentyp für binäre Bäume:

```given
data Baum a
  = Leer
  | Knoten (Baum a) a (Baum a)
  deriving (Show)
```

Ein binärer Suchbaum ist ein binärer Baum, bei dem alle Werte im linken Teilbaum kleiner und alle Werte im rechten Teilbaum größer als der Wert des jeweiligen Knotens sind. Betrachten Sie den folgenden Baum:

```text
      4
     / \
    2   7
   / \
  1   3
```

1. Stellen Sie den abgebildeten Baum mithilfe der Datenkonstruktoren `Leer` und `Knoten` in Haskell dar. Verwenden Sie die folgende Typsignatur:

```given
baum :: Baum Int
```

2. Geben Sie die Pre-Order-, In-Order- und Post-Order-Traversierung des Baumes als Listen an. Begründen Sie, ob es sich um einen binären Suchbaum handelt.

3. Implementieren Sie die Funktion `listeInOrder`, die einen Baum durch In-Order-Traversierung in eine Liste überführt.

```given
listeInOrder :: Baum a -> [a]
```

4. Implementieren Sie eine Funktion `istSortiert`, die überprüft, ob eine Liste strikt aufsteigend sortiert ist.

```given
istSortiert :: Ord a => [a] -> Bool
```

5. Implementieren Sie mithilfe der beiden vorherigen Funktionen eine Funktion `istBST`, die überprüft, ob ein Baum ein binärer Suchbaum ist. Verwenden Sie dazu den Kompositionsoperator `(.)`.

```given
istBST :: Ord a => Baum a -> Bool
```
''')),

  lesson('3.3', 'List comprehensions', general: r'''
## List comprehension
A list comprehension (Listenkomprehension) specifies what to output for each accepted choice. It keeps order and repetitions.

## Generator
A generator (Generator) draws values from a list. The leftmost generator changes slowest.

## Range
A range (Bereich) such as `[1..3]` includes both endpoints for a unit step.

## Comprehension guard
A guard (Filterbedingung) rejects a choice when its condition fails. A zero remainder tests divisibility.

#1. List choices in generator order.
#2. Restrict later ranges using earlier values if necessary. Apply each guard.
#3. Calculate the output expression once per surviving choice.
''', example: (r'''
Which list is `[x*x | x <- [1..6], even x]`?
''', r'''
The numbers 2, 4 and 6 pass the guard. Then they are squared.

```ghci
ghci> [x*x | x <- [1..6], even x]
[4,16,36]
```
'''), worked: (r'''
(1) Determine `[x+10 | x <- [1..4]]` and `[10*x+y | x <- [1..2], y <- [1..3]]`. (2) What changes if the generators of the second expression are exchanged? (3) Write all numbers from 1 to 50 that are divisible by 7. (4) Write a comprehension for `[(2,1),(3,1),(3,2),(4,1),(4,2),(4,3)]`.
''', r'''
Step 1 — The first expression adds 10 to each number. In the second one `y` runs completely from 1 to 3 for each `x`.

```ghci
ghci> [x+10 | x <- [1..4]]
[11,12,13,14]
ghci> [10*x+y | x <- [1..2], y <- [1..3]]
[11,12,13,21,22,23]
```

Step 2 — After the exchange `x` changes fastest. The list has the same six numbers in a different order.

```ghci
ghci> [10*x+y | y <- [1..3], x <- [1..2]]
[11,21,12,22,13,23]
```

Step 3 — The basic list is `[1..50]` and the guard tests the remainder.

```ghci
ghci> [x | x <- [1..50], x `mod` 7 == 0]
[7,14,21,28,35,42,49]
```

Step 4 — In the list of pairs the first part goes from 2 to 4 and changes slowly. The second part starts at 1 and ends just before the first part.

Step 5 — So the second generator depends on `x` and ends at `x-1`.

```ghci
ghci> [(x,y) | x <- [2..4], y <- [1..x-1]]
[(2,1),(3,1),(3,2),(4,1),(4,2),(4,3)]
```

Conclusion: the right generator is the inner loop. Dependent ranges describe triangular lists of pairs without any guard.
'''), english: r'''
In Haskell, lists can be created with list comprehensions.

1. Find the results of the following expressions:

```given
[x^2 | x <- [1..5]]
[x*y | x <- [1..3], y <- [1..2]]
```

2. How does the result of the second expression change if the order of the two generators is swapped? Explain the difference.

3. Give a list comprehension that creates all numbers from 1 to 30 that are divisible by 3 without remainder.

4. Give a list comprehension that creates the following list of tuples:

```given
[(1,1),(1,2),(1,3),(2,2),(2,3),(3,3)]
```
''', worksheet: ('Aufgabe 3', r'''
In Haskell können Listen mithilfe von Listenbeschreibungen (List Comprehensions) erzeugt werden.

1. Bestimmen Sie die Ergebnisse der folgenden Ausdrücke:

```given
[x^2 | x <- [1..5]]
[x*y | x <- [1..3], y <- [1..2]]
```

2. Wie verändert sich das Ergebnis des zweiten Ausdrucks, wenn die Reihenfolge der beiden Generatoren vertauscht wird? Erklären Sie den Unterschied.

3. Geben Sie eine Listenbeschreibung an, die alle Zahlen von 1 bis 30 erzeugt, die ohne Rest durch 3 teilbar sind.

4. Geben Sie eine Listenbeschreibung an, die folgende Liste von Tupeln erzeugt:

```given
[(1,1),(1,2),(1,3),(2,2),(2,3),(3,3)]
```
''')),

  lesson('3.4', 'Functions with list comprehensions', general: r'''
## Indexed pairing
`zip` combines corresponding values (Paarbildung) and stops when either list ends. Pair with `[0..]` to attach indices.

## Generator pattern
A tuple pattern (Tupelmuster) in a generator names both parts of each pair.

#1. Choose whether to return a changed value, a pair or an index.
#2. For positions pair indices and values first. For pairs use two generators and the required order test.
#3. Guard on the original input before forming the result. Check duplicates and index zero.
''', example: (r'''
Write a function that returns all divisors of a positive number.
''', r'''
Every divisor lies between 1 and the number itself. The guard keeps those without a remainder.

```hs
factors :: Int -> [Int]
factors n = [d | d <- [1..n], n `mod` d == 0]
```

```ghci
ghci> factors 12
[1,2,3,4,6,12]
```
'''), worked: (r'''
Use only list comprehensions: `halves` halves all even numbers of a list and drops the odd ones. `evenCubes` contains all even cubes with at most four digits. `bigFactors n` returns the divisors of `n` above 10. `pairsWithSum n` returns all pairs $(x,y)$ with $1\le x\le y$ and $x+y=n$. `spaces` returns the positions of all spaces in a text.
''', r'''
Step 1 — `halves` selects and changes at the same time.

```hs
halves :: [Int] -> [Int]
halves xs = [x `div` 2 | x <- xs, even x]
```

Step 2 — For the cubes the generator runs over the numbers that are cubed. Because $21^3=9261$ and $22^3=10648$, 21 is the last possible one. A cube is even exactly when this number is even.

```hs
evenCubes :: [Int]
evenCubes = [n^3 | n <- [1..21], even n]
```

Step 3 — `bigFactors` has two conditions: $d$ divides $n$, and $d$ is larger than 10.

```hs
bigFactors :: Int -> [Int]
bigFactors n =
  [d | d <- [1..n], n `mod` d == 0, d > 10]
```

Step 4 — For the pairs, `y` starts at `x`, and the guard checks the sum.

```hs
pairsWithSum :: Int -> [(Int, Int)]
pairsWithSum n =
  [(x,y) | x <- [1..n], y <- [x..n], x+y == n]
```

Step 5 — For the positions the text is numbered. The pattern `(i, c)` names the position and the character.

```hs
spaces :: String -> [Int]
spaces text =
  [i | (i, c) <- zip [0..] text, c == ' ']
```

```ghci
ghci> halves [4,7,10]
[2,5]
ghci> take 4 evenCubes
[8,64,216,512]
ghci> bigFactors 36
[12,18,36]
ghci> pairsWithSum 6
[(1,5),(2,4),(3,3)]
ghci> spaces "a bc d"
[1,4]
```

Conclusion: decide on the element, the source and the conditions, in this order. Good ranges make many guards unnecessary.
'''), english: r'''
Implement the following functions in Haskell using only list comprehensions. Use the given type signatures.

1. `doubleAll` – Takes a list of integers and doubles every element.

```given
doubleAll :: [Int] -> [Int]
```

2. `oddSquares` – Creates a list of all odd square numbers with at most three digits.

```given
oddSquares :: [Int]
```

3. `multiplesOfThree` – Takes a positive integer and returns all its positive divisors that are divisible by 3.

```given
multiplesOfThree :: Int -> [Int]
```

Example: `multiplesOfThree 12` gives `[3,6,12]`.

4. `pairsIncreasing` – Takes an integer `n` and creates all pairs of numbers $(x,y)$ with $1\le x<y\le n$.

```given
pairsIncreasing :: Int -> [(Int, Int)]
```

Example: `pairsIncreasing 3` gives `[(1,2),(1,3),(2,3)]`.

5. `position` – Takes an element and a list and returns all indices at which the element occurs.

```given
position :: Eq a => a -> [a] -> [Int]
```

Example: `position 0 [1,0,0,1,0]` gives `[1,2,4]`.
''', worksheet: ('Aufgabe 4', r'''
Implementieren Sie die folgenden Funktionen in Haskell ausschließlich mithilfe von Listenbeschreibungen. Verwenden Sie die angegebenen Typsignaturen.

1. `doubleAll` – Nimmt eine Liste ganzer Zahlen entgegen und verdoppelt jedes Element.

```given
doubleAll :: [Int] -> [Int]
```

2. `oddSquares` – Erzeugt eine Liste aller ungeraden Quadratzahlen mit höchstens drei Stellen.

```given
oddSquares :: [Int]
```

3. `multiplesOfThree` – Nimmt eine positive ganze Zahl entgegen und gibt alle ihre positiven Teiler zurück, die durch 3 teilbar sind.

```given
multiplesOfThree :: Int -> [Int]
```

Beispiel: `multiplesOfThree 12` ergibt `[3,6,12]`.

4. `pairsIncreasing` – Nimmt eine ganze Zahl `n` entgegen und erzeugt alle Zahlenpaare $(x,y)$ mit $1\le x<y\le n$.

```given
pairsIncreasing :: Int -> [(Int, Int)]
```

Beispiel: `pairsIncreasing 3` ergibt `[(1,2),(1,3),(2,3)]`.

5. `position` – Nimmt ein Element und eine Liste entgegen und gibt alle Indizes zurück, an denen das Element vorkommt.

```given
position :: Eq a => a -> [a] -> [Int]
```

Beispiel: `position 0 [1,0,0,1,0]` ergibt `[1,2,4]`.
''')),
]);
