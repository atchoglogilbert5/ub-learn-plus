// Tasks like the ones on the exercise sheets, with other values and names.
const functionalProgrammingSheetQuestions = r'''
# 1.1
? Which set contains exactly the pairs of integers whose sum is 7?
+ $\{(x,y)\in\mathbb{Z}\times\mathbb{Z} : x+y=7\}$
- $\{x+y : x+y=7\}$
- $\{(x,y)\in\mathbb{Z}\times\mathbb{Z} : x=7\land y=7\}$
- $\{x,y\in\mathbb{Z} : (x+y,7)\}$
! The elements are pairs from $\mathbb{Z}\times\mathbb{Z}$. The condition after the colon keeps the pairs with $x+y=7$.

# 1.1
? $(x,y)\in R$ holds exactly when $|x-y|=2$, on $\mathbb{Z}$. Is $R$ transitive?
+ No, because of 1, 3 and 5
- Yes, because distances add up
- Yes, because $|x-y|=|y-x|$
- No, because $(1,1)\notin R$
! $(1,3)$ and $(3,5)$ are in $R$, but $|1-5|=4$. A missing pair $(1,1)$ only shows that $R$ is not reflexive.

# 1.2
? Which lambda expression describes $f(x,y)=x-4y$?
+ $\lambda x\to(\lambda y\to x-4y)$
- $\lambda y\to(\lambda x\to x-4y)$
- $\lambda x\to x-4y$
- $\lambda x\to(\lambda y\to y-4x)$
! The names in the brackets become lambdas in the same order: $x$ outside, then $y$.

# 1.2
? Which lambda expression describes $f(z)=z\cdot b+1$?
+ $\lambda z\to z\cdot b+1$
- $\lambda z\to(\lambda b\to z\cdot b+1)$
- $\lambda b\to z\cdot b+1$
- $\lambda b\to(\lambda z\to z\cdot b+1)$
! Only $z$ is a parameter. $b$ is a free variable and gets no lambda.

# 1.3
? What is the value of $(\lambda y\to(\lambda x\to 2x-y)\,6)\,5$?
= 7
! $y$ becomes 5 and $x$ becomes 6, so the value is $2\cdot 6-5=7$.

# 1.3
? What is $(\lambda y\to(\lambda x\to x\cdot y))\,x$?
+ $\lambda z\to z\cdot x$
- $\lambda x\to x\cdot x$
- $x\cdot x$
- $\lambda z\to z\cdot z$
! The argument $x$ is free, so the bound $x$ must be renamed before $y$ is replaced. Otherwise the free $x$ would be captured.

# 1.4
? `negateAll` changes the sign of every number in a list of integers. Which signature is as precise as possible?
+ `[Int] -> [Int]`
- `[a] -> [a]`
- `Int -> Int`
- `[Int] -> Int`
! It takes a list of integers and returns one. It calculates with the elements, so a type variable would be too general.

# 1.4
? `twice` takes one value of any type and returns a pair that contains it two times. Which signature is as precise as possible?
+ `a -> (a, a)`
- `a -> (a, b)`
- `a -> [a]`
- `a -> a -> (a, a)`
! Both parts of the pair are the same value, so they have the same type `a`. There is only one input.

# 1.5
? `sign2 (x, y)` returns "both" if both numbers are 1, "left" if only `x` is 1, and "none" otherwise. In which order must the patterns stand?
+ `(1, 1)`, then `(1, _)`, then `_`
- `(1, _)`, then `(1, 1)`, then `_`
- `_`, then `(1, 1)`, then `(1, _)`
- The order does not matter
! Haskell takes the first pattern that fits. `(1, _)` also fits the pair `(1, 1)`, so the special case must come before it.

# 1.5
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

# 1.6
? `nand a b` is `False` only if both inputs are `True`. Which definition is correct?
+ `nand True True = False` and `nand _ _ = True`
- `nand True _ = False` and `nand _ _ = True`
- `nand False False = True` and `nand _ _ = False`
- `nand _ _ = True` and `nand True True = False`
! The special case stands first and the wildcards cover the other three rows. In the opposite order the special case would never be reached.

# 1.6
? `same a b` is `True` exactly when both inputs are equal. The definition begins with `same True b = b`. What is the second equation?
+ `same False b = not b`
- `same False b = b`
- `same False _ = False`
- `same False _ = True`
! For `False` the result is `True` exactly when `b` is `False` too, and that is `not b`.

# 2.1
? Let $g(0)=2$ and $g(n)=3+g(n-1)$ for $n>0$. What is $(\lambda n\to 3+g(n-1))\,4$ after two function applications?
+ $3+(3+g(2))$
- $3+(3+g(3))$
- $3+g(3)$
- $6\cdot g(2)$
! The first application gives $3+g(3)$. Replacing $g(3)$ by the lambda applied to 3 gives $3+(3+g(2))$.

# 2.1
? Let $g(0)=2$ and $g(n)=n\cdot g(n-1)$ for $n>0$. What is $g(4)$?
= 48
! $4\cdot 3\cdot 2\cdot 1\cdot g(0)=24\cdot 2=48$.

# 2.2
? `replaceZero` replaces every 0 in a list by 1. Which equation is right for a list that begins with 0?
+ `replaceZero (0:xs) = 1 : replaceZero xs`
- `replaceZero (0:xs) = replaceZero xs`
- `replaceZero (0:xs) = 1 : xs`
- `replaceZero (0:xs) = [1]`
! The new element 1 goes in front of the processed rest. Without the recursive call, later zeros would stay.

# 2.2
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

# 2.3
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

# 2.3
? `total (x:xs) = x + total xs` is the only equation of a function that adds numbers. Which equation repairs it?
+ `total [] = 0`
- `total [] = []`
- `total [x] = x`
- `total _ = 1`
! The call always ends at the empty list, and its sum is 0. With `[x]` alone, `total []` would still fail.

# 2.4
? `longest` returns the length of the longest text in a list, and 0 for the empty list. Which definition is correct?
+ `longest = foldr (\t r -> max (length t) r) 0`
- `longest = foldr (\t r -> length t + r) 0`
- `longest = foldr max 0`
- `longest = foldr (\t r -> max t r) 0`
! The operation compares the length of the element `t` with the result `r` of the rest. The base value is 0.

# 2.4
? What does this print?
```
ghci> foldl (\r x -> 2 * r + x) 0 [1,0,1]
```
= 5
! From the left: $2\cdot 0+1=1$, then $2\cdot 1+0=2$, then $2\cdot 2+1=5$.

# 3.1
? A `Ticket` is either a `Single` with a price in cents or a `Monthly` with a name and a price in cents. Which definition is right?
+ `data Ticket = Single Int | Monthly String Int`
- `type Ticket = Single Int | Monthly String Int`
- `data Ticket = Single Int Monthly String Int`
- `data Ticket = Int | String Int`
! Two variants mean two constructors with a bar between them. `type` can only give a second name to an existing type.

# 3.1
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

# 3.2
? The root is 8. Its left child is 3, its right child is 9, and 3 has the right child 5. What is the post-order traversal?
+ `[5,3,9,8]`
- `[3,5,8,9]`
- `[8,3,5,9]`
- `[3,5,9,8]`
! Post-order means left, right, node. The left part gives 5, 3, the right part 9, and the root comes last.

# 3.2
? The in-order traversal of a tree is `[2,4,4,7]`. Is it a search tree, if left values must be smaller and right values larger?
+ No, the list is not strictly ascending
- Yes, the list is sorted
- Yes, every tree with four nodes is one
- No, 7 must stand first
! The value 4 appears twice, so for one of the two nodes the strict condition fails.

# 3.3
? What does this print?
```
ghci> [x - y | x <- [5,6], y <- [1..3]]
```
+ `[4,3,2,5,4,3]`
- `[4,5,3,4,2,3]`
- `[4,3,2]`
- `[5,4,3,4,3,2]`
! For each `x`, `y` runs completely from 1 to 3: first $5-1,5-2,5-3$, then $6-1,6-2,6-3$.

# 3.3
? Which comprehension creates `[(1,1),(2,1),(2,2),(3,1),(3,2),(3,3)]`?
+ `[(x,y) | x <- [1..3], y <- [1..x]]`
- `[(x,y) | x <- [1..3], y <- [x..3]]`
- `[(x,y) | y <- [1..3], x <- [1..y]]`
- `[(x,y) | x <- [1..3], y <- [1..3]]`
! The left number changes slowly, so it belongs to the generator on the left. The other number goes from 1 up to `x`.

# 3.4
? `evenDivisors n` returns all divisors of `n` that are even. Which comprehension is right?
+ `[d | d <- [1..n], n `mod` d == 0, even d]`
- `[d | d <- [1..n], d `mod` n == 0, even d]`
- `[d | d <- [1..n], even n]`
- `[2*d | d <- [1..n], n `mod` d == 0]`
! Two conditions belong together: `d` divides `n` without remainder, and `d` is even.

# 3.4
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

# 4.1
? `solutions` may leave out input numbers, because `choices` returns all permutations of all partial lists. What does a version need that must use every number exactly once?
+ Permutations of the whole list instead of `choices`
- A new constructor in `Op`
- A different `eval`
- Partial lists without the permutations
! Each permutation of the whole list contains every number once. The other helper functions can stay as they are.

# 4.1
? `Avg` gives the average and is allowed only if the sum is even. Which line belongs to `valid`?
+ `valid Avg x y = even (x + y)`
- `valid Avg x y = (x + y) `div` 2`
- `valid Avg x y = even x && even y`
- `valid Avg _ _ = True`
! `valid` returns a `Bool`, the calculation belongs to `apply`. The sum $1+3$ is even although both numbers are odd.

# 4.2
? `[6,2,5,1]` is sorted with insertion sort from left to right. What is the sorted part after three insertions?
+ `[2,5,6]`
- `[1,2,5]`
- `[2,6]`
- `[6,2,5]`
! 6, then 2 and then 5 are inserted. 1 has not been looked at yet.

# 4.2
? Quicksort takes the first element of `[5,8,2,5,1]` as pivot. Equal values go to the right. Which two parts result?
+ `[2,1]` and `[8,5]`
- `[2,1]` and `[8]`
- `[1,2]` and `[5,8]`
- `[2,5,1]` and `[8]`
! The smaller values 2 and 1 go to the left. 8 and the second 5 go to the right, and the order inside the parts stays.

# 4.3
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

# 4.3
? In a quicksort the pivot is `p = head xs`, and `rest` contains the other elements. Which list is right for descending order?
+ `sortD [x | x <- rest, x >= p] ++ [p] ++ sortD [x | x <- rest, x < p]`
- `sortD [x | x <- rest, x < p] ++ [p] ++ sortD [x | x <- rest, x >= p]`
- `sortD [x | x <- rest, x > p] ++ [p] ++ sortD [x | x <- rest, x < p]`
- `sortD [x | x <- xs, x >= p] ++ [p] ++ sortD [x | x <- xs, x < p]`
! Large values come first, and values equal to the pivot must be in one of the parts. With `xs` the pivot would stay in its own part, and the recursion would not end.

# 4.4
? Smaller or equal values go to the left. The tree is a single leaf with 6, and 6 is inserted again. What is the result?
+ `KnotenExt (BlattExt 6) 6 Leer`
- `KnotenExt Leer 6 (BlattExt 6)`
- `BlattExt 6`
- `KnotenExt Leer 6 Leer`
! The leaf becomes a node. The new value is equal, so it becomes the left subtree, and the right one stays empty.

# 4.4
? `foldr insertBST Leer [3,1,2]` builds a search tree. Which value is at the root?
= 2
! `foldr` begins at the end of the list. 2 is inserted into the empty tree and stays the root.

# 5.1
? `reveal word known` shows the known letters and a `?` for all others. Which comprehension is right?
+ `[if c `elem` known then c else '?' | c <- word]`
- `[c | c <- word, c `elem` known]`
- `[if c `elem` word then c else '?' | c <- known]`
- `[if c `elem` known then '?' else c | c <- word]`
! The generator runs over the word, so length and order stay. A guard would drop the unknown letters.

# 5.1
? `anzeige` shows guessed letters and `-` for all others. What does `anzeige "banana" ['n']` return?
+ `"--n-n-"`
- `"nn"`
- `"-n-n-n"`
- `"ba-a-a"`
! Every letter `n` is shown, here at the third and fifth place. The other four letters become `-`.

# 5.2
? `complete` checks whether every room in `rooms` is contained in the list `cleaned`. Which definition is right?
+ `complete rooms cleaned = all (`elem` cleaned) rooms`
- `complete rooms cleaned = all (`elem` rooms) cleaned`
- `complete rooms cleaned = any (`elem` cleaned) rooms`
- `complete rooms cleaned = rooms == cleaned`
! The list that must be complete stands behind `all`. Order and additional rooms do not matter.

# 5.2
? What does this print?
```
ghci> all (`elem` ['a','n']) "banana"
```
+ `False`
- `True`
- `"anana"`
- An error
! The letter `b` is not in the list, so not all letters are found.

# 5.3
? In a game loop the last allowed attempt wins. Why must the test for victory stand before the test for the limit?
+ Otherwise the game would report a loss
- Otherwise the program would not compile
- Otherwise the loop would never end
- Otherwise the word would not be shown
! After the last attempt both conditions are true. The test that stands first decides.

# 5.3
? The state of a loop is the list `tries`. Which call continues the loop after the new character `c` was read?
```
loop :: String -> [Char] -> Int -> IO ()
```
+ `loop word (c : tries) limit`
- `loop word tries (limit - 1)`
- `loop word (tries ++ c) limit`
- `loop (c : word) tries limit`
! The list of attempts grows by one element. `tries ++ c` is a type error, because `c` is not a list.

# 5.4
? `starLine` reads a line without echo and prints `*` for every character. What does it do for a character that is not Enter?
+ Print `*`, read the rest, return the character in front of the rest
- Print `*`, read the rest, return `*` in front of the rest
- Read the rest, print the character, return the rest
- Print the character and return the empty text
! Only the screen shows `*`. The result must contain the characters that were typed.

# 5.4
? A function reads characters until Enter is pressed. What must it return in the case of Enter?
+ `return []`
- `return '\n'`
- `return ()`
- `[]`
! Enter ends the text, so nothing follows. `[]` alone would not be an action, and `return ()` has the wrong type.

# 5.5
? A starting action reads a word with `sgetLine` and then calls `spiel`. Which line reads the word?
+ `word <- sgetLine`
- `let word = sgetLine`
- `word = sgetLine`
- `sgetLine word`
! `<-` runs the action and names its result. With `let`, `word` would be the action itself and not a text.

# 5.5
? `spiel` takes the secret word, the letters guessed so far and the limit. How is it called at the start of the game?
+ `spiel word [] limit`
- `spiel word limit`
- `spiel word word limit`
- `spiel [] word limit`
! At the beginning no letter has been guessed, so the list is empty.

# 5.6
? Only inputs whose letters all occur in `word` count. Which expression gives the letters found so far?
+ `concat (filter (all (`elem` word)) inputs)`
- `filter (`elem` word) (concat inputs)`
- `concat (filter (any (`elem` word)) inputs)`
- `filter (all (`elem` inputs)) word`
! First whole inputs are accepted or rejected, then the accepted ones are joined. If you join first, single letters of a rejected input would count.

# 5.6
? The secret word is `lambda`. The inputs so far are `"lab"`, `"mx"` and `"d"`. How many attempts have been used?
= 3
! Every input counts as one attempt, also the rejected input `"mx"`.
''';
