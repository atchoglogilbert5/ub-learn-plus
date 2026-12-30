import '../script.dart';

final blatt4 = ScriptSheet('Countdown and sorting', [
  lesson('4.1', 'The countdown problem', general: r'''
## The game

In the countdown game some numbers and a target are given. The numbers are to be combined with arithmetic operations so that the result is the target. Every intermediate result must be a positive whole number.

## The data types

The program from the lecture solves this by brute force: it generates every possible expression and keeps those with the correct value. Operations and expressions are own data types.

```hs
data Op = Add | Sub | Mul | Div

instance Show Op where
  show Add = "+"
  show Sub = "-"
  show Mul = "*"
  show Div = "/"

data Expr = Val Int | App Op Expr Expr

instance Show Expr where
  show (Val n)     = show n
  show (App o l r) =
    "(" ++ show l ++ show o ++ show r ++ ")"
```

## Instances written by hand

An instance such as `instance Show Op` says how a class works for a type. Here it is written by hand instead of using `deriving`, so that `Add` appears as a plus sign.

## Expressions are trees

An expression is a tree: `Val` is a leaf with a number, `App` is a node with an operation and two parts.

## `valid` and `apply`

`valid` decides whether an operation is allowed for two numbers, `apply` carries it out:

```hs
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
```

## `eval`

`eval` returns a list: `[n]` for a valid expression with the value `n`, and `[]` if a step is not allowed. The empty list plays the role of a failure.

```hs
eval :: Expr -> [Int]
eval (Val n) = [n | n > 0]
eval (App o l r) =
  [apply o x y | x <- eval l, y <- eval r,
                 valid o x y]
```
''', example: (r'''
Evaluate the expressions for $2+3$ and $2-3$.
''', r'''
```ghci
ghci> App Add (Val 2) (Val 3)
(2+3)
ghci> eval (App Add (Val 2) (Val 3))
[5]
ghci> eval (App Sub (Val 2) (Val 3))
[]
```

The second one fails because $2>3$ is false: the result would not be positive.
'''), targeted: r'''
The search consists of small functions. `perms` returns all orders of a list, `choices` all orders of all selections. `split` cuts a list into two nonempty parts in every possible way.

```hs
subs :: [a] -> [[a]]
subs []     = [[]]
subs (x:xs) = yss ++ map (x:) yss
  where yss = subs xs

interleave :: a -> [a] -> [[a]]
interleave x []     = [[x]]
interleave x (y:ys) =
  (x:y:ys) : map (y:) (interleave x ys)

perms :: [a] -> [[a]]
perms []     = [[]]
perms (x:xs) =
  concat (map (interleave x) (perms xs))

choices :: [a] -> [[a]]
choices = concat . map perms . subs

split :: [a] -> [([a],[a])]
split []     = []
split [_]    = []
split (x:xs) =
  ([x], xs) : [(x:ls, rs) | (ls, rs) <- split xs]
```

`exprs` builds every expression that uses exactly the numbers of its list, in this order. `combine` connects two expressions with every operation.

```hs
exprs :: [Int] -> [Expr]
exprs []  = []
exprs [n] = [Val n]
exprs ns  = [e | (ls, rs) <- split ns,
                 l <- exprs ls, r <- exprs rs,
                 e <- combine l r]

combine :: Expr -> Expr -> [Expr]
combine l r =
  [App o l r | o <- [Add, Sub, Mul, Div]]

solutions :: [Int] -> Int -> [Expr]
solutions ns n =
  [e | ns' <- choices ns, e <- exprs ns',
       eval e == [n]]
```

Read `solutions` as a chain: choose numbers, build an expression, check its value. If a variant only restricts which numbers are used, only the first generator has to change. Compare what `perms` and `choices` return for the same list.

A new operation touches four places: the constructor in `Op`, its symbol in `Show`, a rule in `valid` and a calculation in `apply`. In addition, `combine` must offer it, otherwise it is never tried.

All conditions of the new operation belong in `valid`. An interval such as $2\le y\le 4$ is written with `&&` as two comparisons.
''', approach: r'''
Find the one place that must change. If only the choice of numbers is different, write a new `solutions` and leave everything else. For a new operation go through the program in order: `data`, `show`, `valid`, `apply` and `combine` each need one more line.
''', worked: (r'''
(1) Write `solutionsShort`, which only returns solutions with at most two numbers. (2) Add an operation `Mod` with the symbol `%` for the remainder. It is allowed if the divisor is larger than 1 and the remainder is not 0.
''', r'''
Step 1 — For `solutionsShort` the expressions and the check stay the same. Only the choices are restricted by a guard on their length.

```hs
solutionsShort :: [Int] -> Int -> [Expr]
solutionsShort ns n =
  [e | ns' <- choices ns, length ns' <= 2,
       e <- exprs ns', eval e == [n]]
```

```ghci
ghci> solutionsShort [1,2,3] 5
[(2+3),(3+2)]
```

Step 2 — Add the constructor and its symbol.

```hs
data Op = Add | Sub | Mul | Div | Mod

instance Show Op where
  show Add = "+"
  show Sub = "-"
  show Mul = "*"
  show Div = "/"
  show Mod = "%"
```

Step 3 — Add the rule. Both conditions must hold. The order is useful: if `y` is 1 or less, the remainder is not calculated any more.

```hs
valid :: Op -> Int -> Int -> Bool
valid Add _ _ = True
valid Sub x y = x > y
valid Mul _ _ = True
valid Div x y = x `mod` y == 0
valid Mod x y = y > 1 && x `mod` y /= 0
```

Step 4 — Add the calculation.

```hs
apply :: Op -> Int -> Int -> Int
apply Add x y = x + y
apply Sub x y = x - y
apply Mul x y = x * y
apply Div x y = x `div` y
apply Mod x y = x `mod` y
```

Step 5 — Finally, `combine` must try the new operation. Without this change `eval` could handle it, but `solutions` would never produce it.

```hs
combine :: Expr -> Expr -> [Expr]
combine l r =
  [App o l r | o <- [Add, Sub, Mul, Div, Mod]]
```

```ghci
ghci> eval (App Mod (Val 17) (Val 5))
[2]
ghci> eval (App Mod (Val 15) (Val 5))
[]
ghci> solutions [17,5] 2
[(17%5)]
```

Conclusion: the data type, its display, the rule, the calculation and the generation each need one more line. The search itself stays unchanged.
'''), english: r'''
From the lecture you know the countdown problem with the data types `Op` and `Expr` and the various helper functions. Now extend the code from the lecture as follows:

a) The function `solutions` can also create expressions that use only some of the input numbers. Implement a function `solutionsAll` that uses every input number exactly once. Do not change the existing helper functions.

```given
solutionsAll :: [Int] -> Int -> [Expr]
solutionsAll [2,3] 2  -- []
solutionsAll [2,3] 5  -- [(2+3),(3+2)]
```

b) Extend the data type `Op` by the constructor `Pow`. Adapt the Show instance and the functions `valid`, `apply` and `combine`. The following conditions apply to powers: the base is greater than 1, the exponent lies in the interval $[2,4]$, and it is displayed with the character `^`.

```given
eval (App Pow (Val 2) (Val 3))  -- [8]
solutions [2,3] 8  -- [(2^3)]
```
''', worksheet: ('Aufgabe 1', r'''
Aus der Vorlesung kennen Sie das Countdown-Problem mit den Datentypen `Op` und `Expr` sowie den verschiedenen Hilfsfunktionen. Erweitern Sie den Code aus der Vorlesung nun wie folgt:

a) Die Funktion `solutions` kann auch Ausdrücke erzeugen, die nur einen Teil der Eingabezahlen verwenden. Implementieren Sie eine Funktion `solutionsAll`, die jede Eingabezahl genau einmal verwendet. Verändern Sie die vorhandenen Hilfsfunktionen nicht.

```given
solutionsAll :: [Int] -> Int -> [Expr]
solutionsAll [2,3] 2  -- []
solutionsAll [2,3] 5  -- [(2+3),(3+2)]
```

b) Erweitern Sie den Datentyp `Op` um den Konstruktor `Pow`. Passen Sie die Show-Instanz sowie die Funktionen `valid`, `apply` und `combine` an. Für Potenzierungen sollen folgende Bedingungen gelten: Die Basis ist größer als 1, der Exponent liegt im Intervall $[2,4]$, und die Darstellung erfolgt mit dem Zeichen `^`.

```given
eval (App Pow (Val 2) (Val 3))  -- [8]
solutions [2,3] 8  -- [(2^3)]
```
''')),

  lesson('4.2', 'Understanding sorting algorithms', general: r'''
## Sorting

Sorting means putting the elements of a list in order. The two algorithms here take the problem apart in different ways.

## Insertion sort

Insertion sort keeps a sorted list that is empty at the beginning. It takes one element after the other and inserts it at the correct position. To find this position, the new element is compared from the front until a larger or equal element appears.

## Quicksort

Quicksort chooses an element, the pivot. All smaller elements form the left part, all others the right part. Both parts are sorted in the same way, and then left part, pivot and right part are joined.

## Comparing the effort

The effort is measured by the number of comparisons for a list with $n$ elements:

| Algorithm | Best case | Average | Worst case |
| Insertion sort | $n$ | $n^2$ | $n^2$ |
| Quicksort | $n\cdot\log n$ | $n\cdot\log n$ | $n^2$ |

Constant factors are left out here, only the growth matters. For $n=1000$ the value of $n^2$ is a million, while $n\cdot\log_2 n$ is about ten thousand.
''', example: (r'''
Carry out one step of quicksort for `[4,7,1,9]` with the first element as pivot.
''', r'''
The pivot is 4. Going through the rest from left to right, 1 is smaller, 7 and 9 are not.

```text
[1]  4  [7,9]
```

The left part has one element and is finished. The right part is sorted next, with pivot 7.
'''), targeted: r'''
For insertion sort by hand, write one line per inserted element. The rest of the input can stand next to it so that you do not forget an element.

For quicksort by hand, note three things in every step: the pivot, the smaller elements, and the larger or equal elements. Keep the elements of each part in their original order, because the first one becomes the next pivot. Parts with no or one element are finished.

To judge a list for insertion sort, find out how many comparisons each insertion needs. This depends on where the search begins. The usual implementation on arrays starts at the right end of the sorted part: then a rising list is the best case and a falling list the worst case. The Haskell function `insert` from the lecture starts at the front. There it matters whether the elements are taken from the left or, as with `foldr`, from the right.

With `foldr` the last element is inserted first. For a rising input each new element is then smaller than all the others and goes to the front immediately: the best case. A falling input is the worst case, because every new element has to move to the end.

State the assumption in your answer, then count.
''', approach: r'''
Insertion sort: take one element after the other and write down the sorted part each time. Quicksort: write down the pivot, the smaller elements on the left and the others on the right, and do the same with both parts. To judge the effort, count the comparisons for a short list.
''', workedVersion: 'b', worked: (r'''
a) Sort the list `[3,6,1,5,2]` with insertion sort by inserting step by step. Insert the elements from left to right into a sorted list that is empty at first. Write down the list after every insertion step.

b) Sort the list `[3,5,1,4,2,6]` with quicksort. Always use the first element of the current sublist as the pivot. For every step, give the pivot and the two resulting sublists. Smaller values stand on the left, larger or equal values on the right.

c) Look at the lists `[1,2,3,4]`, `[4,3,2,1]` and `[2,4,1,3]`. Which of these lists is particularly good or bad for insertion sort? Give reasons for your answer. How many comparisons does quicksort need for `[1,2,3,4]` with the first element as the pivot?
''', r'''
a) Insert 3, 6, 1, 5 and 2 one after the other.

```text
insert   sorted list
  -      []
  3      [3]
  6      [3,6]
  1      [1,3,6]
  5      [1,3,5,6]
  2      [1,2,3,5,6]
```

b) First level: the pivot is 3. The smaller elements are 1 and 2, the others 5, 4 and 6.

```text
pivot 3:  [1,2]  3  [5,4,6]
```

Second level: both parts are sorted in the same way.

```text
[1,2]    pivot 1:  []   1  [2]
[5,4,6]  pivot 5:  [4]  5  [6]
```

All remaining parts have at most one element. Join them from the inside to the outside.

```text
[1,2] ++ [3] ++ [4,5,6]
= [1,2,3,4,5,6]
```

c) Here each new element is compared from the right end of the sorted part, as in the usual version on arrays. The table shows the comparisons for the second, third and fourth element.

| List | Comparisons | Sum |
| `[1,2,3,4]` | 1, 1, 1 | 3 |
| `[4,3,2,1]` | 1, 2, 3 | 6 |
| `[2,4,1,3]` | 1, 2, 2 | 5 |

`[1,2,3,4]` is the best case: every element stays at the end. `[4,3,2,1]` is the worst case: every element moves through the whole sorted part. `[2,4,1,3]` lies in between. If the search begins at the front, as in the Haskell function `insert`, the rising list and the falling list change their roles.

Quicksort compares the pivot 1 with three elements, 2 with two and 3 with one. The left part is always empty, so the list only gets shorter by one element in each step.

$$ 3+2+1=6=\frac{4\cdot 3}{2} $$
'''), english: r'''
a) Sort the list `[5,2,4,1,3]` with insertion sort by inserting step by step. Insert the elements from left to right into a sorted list that is empty at first. Write down the list after every insertion step.

b) Sort the list `[4,1,6,2,5,3]` with quicksort. Always use the first element of the current sublist as the pivot. For every step, give the pivot and the two resulting sublists. Smaller values stand on the left, larger or equal values on the right.

c) Look at the lists `[1,2,3,4,5]`, `[5,4,3,2,1]` and `[3,1,5,2,4]`. Which of these lists is particularly good or bad for insertion sort? Give reasons for your answer. Why are lists that are already sorted bad for quicksort with the first element as the pivot?
''', worksheet: ('Aufgabe 2', r'''
a) Sortieren Sie die Liste `[5,2,4,1,3]` mit Insertion-Sort durch schrittweises Einfügen. Fügen Sie die Elemente von links nach rechts in eine anfangs leere, sortierte Liste ein. Geben Sie nach jedem Einfügeschritt die Liste an.

b) Sortieren Sie die Liste `[4,1,6,2,5,3]` mit Quicksort. Verwenden Sie stets das erste Element der aktuellen Teilliste als Pivot. Geben Sie bei jedem Schritt das Pivot und die beiden entstehenden Teillisten an. Kleinere Werte stehen links, größere oder gleiche rechts.

c) Betrachten Sie die Listen `[1,2,3,4,5]`, `[5,4,3,2,1]` und `[3,1,5,2,4]`. Welche dieser Listen ist für Insertion-Sort besonders günstig bzw. ungünstig? Begründen Sie Ihre Antwort. Weshalb sind bereits sortierte Listen für Quicksort mit dem jeweils ersten Element als Pivot ungünstig?
''')),

  lesson('4.3', 'Implementing sorting algorithms', general: r'''
## Insertion sort

Insertion sort needs two functions. `insert` puts one element into a list that is already sorted, `insertionSort` applies it to all elements.

```hs
insert :: Ord a => a -> [a] -> [a]
insert x [] = [x]
insert x (y:ys)
  | x <= y    = x : y : ys
  | otherwise = y : insert x ys

insertionSort :: Ord a => [a] -> [a]
insertionSort []     = []
insertionSort (x:xs) =
  insert x (insertionSort xs)
```

The class `Ord a` is needed because the elements are compared. `insert` relies on a condition: the given list must already be sorted.

## Quicksort

Quicksort can be written with two list comprehensions, almost exactly as it is described in words:

```hs
quickSort :: Ord a => [a] -> [a]
quickSort []     = []
quickSort (p:xs) =
  quickSort smaller ++ [p] ++ quickSort larger
  where
    smaller = [x | x <- xs, x < p]
    larger  = [x | x <- xs, x >= p]
```

```ghci
ghci> insertionSort [3,1,2]
[1,2,3]
ghci> quickSort "haskell"
"aehklls"
```

## Local names with `where`

With `where` you give names to intermediate results. They may use the parameters of the equation, here `p` and `xs`.
''', example: (r'''
Follow `insert 3 [1,2,4]` step by step.
''', r'''
```eval
  insert 3 [1,2,4]
= 1 : insert 3 [2,4]
= 1 : 2 : insert 3 [4]
= 1 : 2 : 3 : 4 : []
= [1,2,3,4]
```

The element moves to the right until it meets a larger or equal one.
'''), targeted: r'''
To change the order from ascending to descending, ask where the new element has to stop. In a descending list it stops in front of the first element that is smaller or equal. The rest of the insertion stays the same.

The sorting function itself does not know the order. It only calls the insertion function, so just the name of the call changes. It can also be written as `foldr insert []`.

A pattern can only take the first element of a list. To reach the last element, use the functions `last` and `init`:

```ghci
ghci> last [4,2,5]
5
ghci> init [4,2,5]
[4,2]
```

Both are undefined for the empty list, so the case `[]` must be handled first. If the pivot is taken from the end, the two comprehensions must run over the list without the pivot. Otherwise the pivot would be contained twice, and the recursion would not become smaller.
''', approach: r'''
Start from the known version and ask which single thing changes. In insertion sort it is the comparison. In quicksort it is the choice of the pivot or the order of the parts. Make sure that the pivot is removed from the rest and that equal elements are in exactly one part.
''', worked: (r'''
(1) Write `insertByLen` and `sortByLen`, which sort texts by length, the shortest first. (2) Write `quickSortDesc`, which sorts in descending order with the first element as pivot. (3) Write `quickSortMid`, which uses the element in the middle as pivot.
''', r'''
Step 1 — The insertion stops in front of the first text that is at least as long. Only the comparison is new.

```hs
insertByLen :: String -> [String] -> [String]
insertByLen x [] = [x]
insertByLen x (y:ys)
  | length x <= length y = x : y : ys
  | otherwise = y : insertByLen x ys
```

Step 2 — The sorting function starts with the empty list and inserts all texts.

```hs
sortByLen :: [String] -> [String]
sortByLen = foldr insertByLen []
```

Step 3 — For descending quicksort the parts change places: the larger or equal elements come first. The conditions still cover every element exactly once.

```hs
quickSortDesc :: Ord a => [a] -> [a]
quickSortDesc []     = []
quickSortDesc (p:xs) =
  quickSortDesc [x | x <- xs, x >= p]
  ++ [p]
  ++ quickSortDesc [x | x <- xs, x < p]
```

Step 4 — For the middle element, cut the list with `splitAt`. The second part begins with the pivot, and the remaining elements are `ls ++ rs`.

```hs
quickSortMid :: Ord a => [a] -> [a]
quickSortMid [] = []
quickSortMid xs =
  quickSortMid [x | x <- rest, x < p]
  ++ [p]
  ++ quickSortMid [x | x <- rest, x >= p]
  where
    (ls, p:rs) = splitAt (length xs `div` 2) xs
    rest       = ls ++ rs
```

Step 5 — Test with repeated values and with an empty list.

```ghci
ghci> sortByLen ["abc", "a", "", "xy"]
["","a","xy","abc"]
ghci> quickSortDesc [2,5,2,9]
[9,5,2,2]
ghci> quickSortMid [4,2,5,1,3]
[1,2,3,4,5]
ghci> quickSortMid ([] :: [Int])
[]
```

Conclusion: the order is decided by one comparison in insertion sort and by the arrangement of the parts in quicksort. The pivot may be any element, as long as it is removed from the rest.
'''), english: r'''
a) Implement `insertDesc` and `insertionSortDesc`, which return their results in descending order.

```given
insertDesc :: Ord a => a -> [a] -> [a]
insertionSortDesc :: Ord a => [a] -> [a]
insertionSortDesc [3,1,5,2,4]
  -- [5,4,3,2,1]
```

b) Implement `quickSortLastPivot` so that the last element of a nonempty input list is always the pivot.

```given
quickSortLastPivot :: Ord a => [a] -> [a]
quickSortLastPivot [4,2,5,1,3]
  -- [1,2,3,4,5]
```
''', worksheet: ('Aufgabe 3', r'''
a) Implementieren Sie `insertDesc` und `insertionSortDesc`, die ihre Ergebnisse in absteigender Reihenfolge liefern.

```given
insertDesc :: Ord a => a -> [a] -> [a]
insertionSortDesc :: Ord a => [a] -> [a]
insertionSortDesc [3,1,5,2,4]
  -- [5,4,3,2,1]
```

b) Implementieren Sie `quickSortLastPivot` so, dass jeweils das letzte Element einer nichtleeren Eingabeliste das Pivot bildet.

```given
quickSortLastPivot :: Ord a => [a] -> [a]
quickSortLastPivot [4,2,5,1,3]
  -- [1,2,3,4,5]
```
''')),

  lesson('4.4', 'Tree sort', general: r'''
## The idea

A binary search tree can be used for sorting. First all elements are inserted into the tree. Then an in-order traversal returns them in ascending order, because it visits smaller values before the node and larger values after it.

## A tree with leaves

A tree type can have a separate constructor for leaves:

```hs
data Baum a
  = Blatt a
  | Knoten (Baum a) a (Baum a)
  deriving (Show)
```

This type has no empty tree, and every `Knoten` needs two subtrees. A node with only one child cannot be written. For inserting step by step this is a problem, because the sorting starts with an empty tree.

## Inserting a value

Inserting follows one path from the root downwards. At each node the comparison decides whether the new value goes to the left or to the right. The rest of the tree stays unchanged.

## Effort

If the tree is balanced, a path has about $\log_2 n$ steps, and tree sort needs about $n\cdot\log n$ comparisons. If the values arrive in sorted order, every node has only one child, the tree looks like a list, and the effort grows with $n^2$.
''', example: (r'''
Insert 5, 2, 8 and 6 in this order into an empty search tree.
''', r'''
5 becomes the root, 2 goes to the left, 8 to the right. 6 is larger than 5 and smaller than 8, so it becomes the left child of 8.

```text
    5
   / \
  2   8
     /
    6
```

The in-order traversal is 2, 5, 6, 8.
'''), targeted: r'''
If a type has one constructor for the empty tree, one for leaves and one for nodes, every function on it needs three equations.

Think through the three cases of inserting. The empty tree becomes a leaf. In a node, the recursion replaces one subtree, and the other parts are copied: the result is a complete new node, because values in Haskell never change.

The case of a leaf is the most interesting one. A leaf has no space for a child, so it must become a node with the old value in it. The new value becomes a leaf on the left or on the right, and the other side is empty.

For the traversal, the empty tree gives `[]` and a leaf gives a list with one element.

To insert a whole list, use `foldr`. Its operation takes an element and the tree built so far, and this is exactly the type of an insertion function: `a -> Tree a -> Tree a`. The start value is the empty tree. Note that `foldr` inserts the last element of the list first, so this one becomes the root.
''', approach: r'''
Write one equation of the insertion for each constructor: empty tree, leaf, node. A leaf becomes a node when a second value arrives. At a node, compare and go to one side. The traversal then only has to join the lists, and `foldr` inserts all elements.
''', workedVersion: 'b', worked: (r'''
The values of a list are to be sorted in descending order with a tree. The type `Tree` only knows trees with at least one value:

```given
data Tree a = Leaf a
            | Fork (Tree a) a (Tree a)
            deriving (Show)
```

a) Define a new data type `TreeExt a` that also allows empty trees. Use the constructors `Nil`, `LeafExt` and `ForkExt` for this.

b) Implement `insertT` so that larger or equal values are inserted on the left and smaller values on the right. If the tree is empty, a new leaf is created. Also consider the case in which an existing leaf is extended by a new value.

c) Implement `toList`, which returns a list. Process the left subtree, then the value at the node and finally the right subtree.

d) Now implement the function `sortDown`: build a tree from the input list with `foldr` and `insertT`, and then traverse it with `toList`.
''', r'''
a) The two old constructors get new names, and one constructor without a value is added.

```hs
data TreeExt a
  = Nil
  | LeafExt a
  | ForkExt (TreeExt a) a (TreeExt a)
  deriving (Show)
```

b) One equation for each constructor. The leaf becomes a node with one new leaf and one empty side.

```hs
insertT :: Ord a => a -> TreeExt a -> TreeExt a
insertT x Nil = LeafExt x
insertT x (LeafExt y)
  | x >= y    = ForkExt (LeafExt x) y Nil
  | otherwise = ForkExt Nil y (LeafExt x)
insertT x (ForkExt l y r)
  | x >= y    = ForkExt (insertT x l) y r
  | otherwise = ForkExt l y (insertT x r)
```

c) Left, node, right. The empty tree gives the empty list, and a leaf gives a list with one element.

```hs
toList :: TreeExt a -> [a]
toList Nil             = []
toList (LeafExt x)     = [x]
toList (ForkExt l x r) =
  toList l ++ [x] ++ toList r
```

d) `foldr` inserts all elements, beginning at the end of the list.

```hs
sortDown :: Ord a => [a] -> [a]
sortDown xs = toList (foldr insertT Nil xs)
```

```ghci
ghci> insertT 7 (LeafExt 4)
ForkExt (LeafExt 7) 4 Nil
ghci> sortDown [4,2,5,1,3,2]
[5,4,3,2,2,1]
```

The large values are on the left, so the traversal gives a descending list. Only the comparison in `insertT` decides about the order.
'''), english: r'''
The values of a list can be sorted with a binary search tree: first all elements are inserted into a search tree; then an in-order traversal returns a list sorted in ascending order. From the lecture you know the data type `Baum`:

```given
data Baum a = Blatt a
            | Knoten (Baum a) a (Baum a)
            deriving (Show)
```

a) Define a new data type `BaumExt a` that also allows empty trees. Use the constructors `Leer`, `BlattExt` and `KnotenExt` for this.

b) Implement `insertBST` so that smaller or equal values are inserted on the left and larger values on the right. If the tree is empty, a new leaf is created. Also consider the case in which an existing leaf is extended by a new value.

```given
insertBST :: Ord a => a -> BaumExt a
          -> BaumExt a
```

c) Implement `inOrder`, which returns a list. Process the left subtree, then the value at the node and finally the right subtree.

```given
inOrder :: BaumExt a -> [a]
```

d) Now implement the function `treeSort`: build a search tree from the input list with `foldr` and `insertBST`, and then traverse it with `inOrder`.

```given
treeSort :: Ord a => [a] -> [a]
treeSort [4,2,5,1,3,2]  -- [1,2,2,3,4,5]
```
''', worksheet: ('Aufgabe 4', r'''
Die Werte einer Liste können mit einem binären Suchbaum sortiert werden: Zunächst werden alle Elemente in einen Suchbaum eingefügt; anschließend liefert eine In-Order-Traversierung eine aufsteigend sortierte Liste. Aus der Vorlesung kennen Sie den Datentyp `Baum`:

```given
data Baum a = Blatt a
            | Knoten (Baum a) a (Baum a)
            deriving (Show)
```

a) Definieren Sie einen neuen Datentyp `BaumExt a`, der zusätzlich leere Bäume erlaubt. Verwenden Sie hierfür die Konstruktoren `Leer`, `BlattExt` und `KnotenExt`.

b) Implementieren Sie `insertBST`, sodass kleinere oder gleiche Werte links und größere Werte rechts eingefügt werden. Falls der Baum leer ist, entsteht ein neues Blatt. Berücksichtigen Sie auch den Fall, dass ein vorhandenes Blatt um einen neuen Wert erweitert wird.

```given
insertBST :: Ord a => a -> BaumExt a
          -> BaumExt a
```

c) Implementieren Sie `inOrder` mit dem Ergebnis einer Liste. Verarbeiten Sie den linken Teilbaum, den Wert am Knoten und zuletzt den rechten Teilbaum.

```given
inOrder :: BaumExt a -> [a]
```

d) Implementieren Sie nun die Funktion `treeSort`: Bauen Sie aus der Eingabeliste mithilfe von `foldr` und `insertBST` einen Suchbaum auf und traversieren Sie ihn anschließend mit `inOrder`.

```given
treeSort :: Ord a => [a] -> [a]
treeSort [4,2,5,1,3,2]  -- [1,2,2,3,4,5]
```
''')),
]);
