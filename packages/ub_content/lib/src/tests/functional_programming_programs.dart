// Programs to write, like the ones on the exercise sheets, with other names and values.
// The lines with = are what the Haskell compiler prints for the model solution. See parseCodeTasks.
const functionalProgrammingPrograms = r'''
# 1.4 b); c); d) > 1.4.4.1 | 4
? Write three small functions.
. `subTen` takes an integer and returns it reduced by ten.
. `secondElement` returns the second element of a list. The list has at least two elements.
. `putBetween` takes two values of any types and returns the triple of the first, the second and again the first value.
```start
subTen :: Int -> Int

secondElement :: [a] -> a

putBetween :: a -> b -> (a, b, a)
```
```solution
subTen :: Int -> Int
subTen x = x - 10

secondElement :: [a] -> a
secondElement (_:y:_) = y

putBetween :: a -> b -> (a, b, a)
putBetween x y = (x, y, x)
```
> subTen 25
= 15
> subTen 3
= -7
> secondElement [4,8,15]
= 8
> secondElement "ab"
= 'b'
> putBetween 1 'x'
= (1,'x',1)
> putBetween "a" True
= ("a",True,"a")
! The types `a` and `b` stand for any type, so the functions may only move the values. The pattern `(_:y:_)` takes the second element out of the list.

# 1.5 (1); (2); (3) > 1.5.5 | 7
? A football match ended with `(home, away)` goals. Describe it in three different ways.
. All three functions return `"goalless"` if both numbers are 0, `"only home"` if only the second number is 0, `"only away"` if only the first number is 0, and `"both"` in all other cases.
. `matchIf` uses if-then-else, `matchPattern` uses patterns, `matchGuard` uses guards.
```start
matchIf :: (Int, Int) -> String

matchPattern :: (Int, Int) -> String

matchGuard :: (Int, Int) -> String
```
```solution
matchIf :: (Int, Int) -> String
matchIf (h, a) =
  if h == 0 && a == 0 then "goalless"
  else if a == 0 then "only home"
  else if h == 0 then "only away"
  else "both"

matchPattern :: (Int, Int) -> String
matchPattern (0, 0) = "goalless"
matchPattern (_, 0) = "only home"
matchPattern (0, _) = "only away"
matchPattern _      = "both"

matchGuard :: (Int, Int) -> String
matchGuard (h, a)
  | h == 0 && a == 0 = "goalless"
  | a == 0           = "only home"
  | h == 0           = "only away"
  | otherwise        = "both"
```
> map matchIf [(0,0),(2,0),(0,1),(3,3)]
= ["goalless","only home","only away","both"]
> map matchPattern [(0,0),(2,0),(0,1),(3,3)]
= ["goalless","only home","only away","both"]
> map matchGuard [(0,0),(2,0),(0,1),(3,3)]
= ["goalless","only home","only away","both"]
+ matchIf #if | `matchIf` must use if-then-else.
- matchPattern #if | `matchPattern` must not use if.
- matchPattern #guards | `matchPattern` must not use guards.
+ matchGuard #guards | `matchGuard` must use guards.
! The special case `(0, 0)` must come first in all three functions, because it also fits the next two cases.

# 1.6 > 1.6.4 | 3
? Define the Boolean operator `same` using only patterns.
. It returns `True` exactly when the two inputs are equal, otherwise `False`. So `same True True` and `same False False` are `True`.
. Do not use `==`, `not`, if or guards.
```start
same :: Bool -> Bool -> Bool
```
```solution
same :: Bool -> Bool -> Bool
same True  True  = True
same False False = True
same _     _     = False
```
> same True True
= True
> same True False
= False
> same False True
= False
> same False False
= True
+ same #patterns | `same` must use patterns.
- same #if | `same` must not use if.
- same #guards | `same` must not use guards.
- same == | `same` must not use `==`.
- same not | `same` must not use `not`.
! Every row of the truth table can become one equation. The two rows with `False` can be joined with `_` at the end.

# 2.2 (1) > 2.2.5 | 4
? Implement `replaceElem` with recursion and pattern matching.
. It takes an old element, a new element and a list. Every occurrence of the old element is replaced by the new one.
. Give a suitable type signature. Example: `replaceElem 1 9 [1,2,1]` gives `[9,2,9]`.
```start
replaceElem ::
```
```solution
replaceElem :: Eq a => a -> a -> [a] -> [a]
replaceElem _ _ [] = []
replaceElem old new (x:xs)
  | x == old  = new : replaceElem old new xs
  | otherwise = x : replaceElem old new xs
```
> replaceElem 1 9 [1,2,1]
= [9,2,9]
> replaceElem 'a' 'o' "banana"
= "bonono"
> replaceElem 5 0 [1,2]
= [1,2]
> replaceElem True False []
= []
+ replaceElem #recursion | `replaceElem` must call itself.
! The elements are compared, so the type needs `Eq a`. Both guards continue with the rest of the list and differ only in the element in front.

# 2.2 (2) > 2.2.3.1 | 4
? Implement `countGreater` with recursion and pattern matching.
. It takes two lists and counts the positions at which the element of the first list is greater. Extra elements of the longer list are ignored.
. Give a suitable type signature. Example: `countGreater [3,1,5] [2,4,4]` gives `2`.
```start
countGreater ::
```
```solution
countGreater :: Ord a => [a] -> [a] -> Int
countGreater (x:xs) (y:ys)
  | x > y     = 1 + countGreater xs ys
  | otherwise = countGreater xs ys
countGreater _ _ = 0
```
> countGreater [3,1,5] [2,4,4]
= 2
> countGreater [1,2] [1,2]
= 0
> countGreater [9,9,9] [1]
= 1
> countGreater [] [1,2]
= 0
> countGreater "zb" "ac"
= 1
+ countGreater #recursion | `countGreater` must call itself.
! The last equation catches every case in which one list is empty. The elements are ordered, so the type needs `Ord a`.

# 2.3 > 2.3.3.3 | 3
? This function counts the elements that satisfy a condition, but every call ends with an error. Fix it.
. Change only what is necessary. Example: `countIf even [1,2,4]` must give `2`.
```start
countIf :: (a -> Bool) -> [a] -> Int
countIf p (x:xs)
  | p x       = 1 + countIf p xs
  | otherwise = countIf p xs
```
```solution
countIf :: (a -> Bool) -> [a] -> Int
countIf _ [] = 0
countIf p (x:xs)
  | p x       = 1 + countIf p xs
  | otherwise = countIf p xs
```
> countIf even [1,2,4]
= 2
> countIf even []
= 0
> countIf (> 3) [1,2,3]
= 0
> countIf (== 'a') "banana"
= 3
+ countIf #recursion | `countIf` must call itself.
! Every recursion ends with the empty list, but no equation fits `[]`. The missing base case is `countIf _ [] = 0`.

# 2.4 1. (a); 1. (b) > 2.4.2.1 | 4
? Implement both functions with the recursion pattern `f [] = v` and `f (x:xs) = op x (f xs)`.
. `sumSquares` calculates the sum of the squares of a list of integers.
. `allEven` checks whether all numbers of a list are even.
. Give type signatures. Do not use `foldr` yet.
```start
sumSquares ::

allEven ::
```
```solution
sumSquares :: [Int] -> Int
sumSquares []     = 0
sumSquares (x:xs) = x * x + sumSquares xs

allEven :: [Int] -> Bool
allEven []     = True
allEven (x:xs) = even x && allEven xs
```
> sumSquares [1,2,3]
= 14
> sumSquares []
= 0
> sumSquares [-4]
= 16
> allEven [2,4,6]
= True
> allEven [2,3,6]
= False
> allEven []
= True
+ sumSquares #recursion | `sumSquares` must call itself.
+ allEven #recursion | `allEven` must call itself.
! The base value must not change the result: 0 for a sum, `True` for `&&`.

# 2.4 2. > 2.4.5 | 3
? Implement the same two functions with `foldr`.
. `sumSquares` calculates the sum of the squares of a list of integers. `allEven` checks whether all numbers of a list are even.
```start
sumSquares :: [Int] -> Int

allEven :: [Int] -> Bool
```
```solution
sumSquares :: [Int] -> Int
sumSquares = foldr (\x r -> x * x + r) 0

allEven :: [Int] -> Bool
allEven = foldr (\x r -> even x && r) True
```
> sumSquares [1,2,3]
= 14
> sumSquares []
= 0
> allEven [2,4,6]
= True
> allEven [2,3,6]
= False
> allEven []
= True
+ sumSquares foldr | `sumSquares` must use `foldr`.
+ allEven foldr | `allEven` must use `foldr`.
- sumSquares #recursion | `sumSquares` must not call itself.
- allEven #recursion | `allEven` must not call itself.
! In the lambda `x` is the current element and `r` the result of the rest. The base value stands behind the lambda.

# 2.4 4. > 2.4.3.3 | 3
? Use `foldr` to implement `mapF`, which applies a function to every element of a list.
. Do not use `map`. Example: `mapF (+1) [1,2]` gives `[2,3]`.
```start
mapF :: (a -> b) -> [a] -> [b]
```
```solution
mapF :: (a -> b) -> [a] -> [b]
mapF f = foldr (\x r -> f x : r) []
```
> mapF (+1) [1,2]
= [2,3]
> mapF even [1,2,3]
= [False,True,False]
> mapF negate []
= []
> mapF length ["a","","abc"]
= [1,0,3]
+ mapF foldr | `mapF` must use `foldr`.
- mapF map | `mapF` must not use `map`.
- mapF #recursion | `mapF` must not call itself.
! The result is a list, so the base value is `[]`. The operation puts the changed element in front of the finished rest.

# 3.1 1.; 2.; 3.; 4.; 5. > 3.1.5 | 8
? Model a music app with your own data types.
. Define a type alias `SongId` for `Int`.
. Define a data type `Track` with the constructors `Song` (song ID, name, artist) and `Podcast` (podcast ID, name, running time in minutes). Use `SongId` for the song ID, `Int` for the other numbers and `String` for texts. The values can be shown.
. `trackName` returns the name of a track.
. `isLong` checks whether a track is long: a song if its name has more than 12 characters, a podcast if it runs more than 60 minutes.
. `onlyLong` returns only the long tracks of a list. Use recursion and not `filter`.
```start
type SongId =

data Track =

trackName :: Track -> String

isLong :: Track -> Bool

onlyLong :: [Track] -> [Track]
```
```solution
type SongId = Int

data Track
  = Song SongId String String
  | Podcast Int String Int
  deriving (Show)

trackName :: Track -> String
trackName (Song _ n _)    = n
trackName (Podcast _ n _) = n

isLong :: Track -> Bool
isLong (Song _ n _)    = length n > 12
isLong (Podcast _ _ m) = m > 60

onlyLong :: [Track] -> [Track]
onlyLong [] = []
onlyLong (t:ts)
  | isLong t  = t : onlyLong ts
  | otherwise = onlyLong ts
```
> (3 :: SongId)
= 3
> Song 1 "Sky" "Ada"
= Song 1 "Sky" "Ada"
> trackName (Song 1 "Sky" "Ada")
= "Sky"
> trackName (Podcast 2 "News" 30)
= "News"
> isLong (Song 1 "Twelve chars" "Ada")
= False
> isLong (Song 1 "Thirteen char" "Ada")
= True
> isLong (Podcast 2 "News" 60)
= False
> isLong (Podcast 2 "News" 61)
= True
> onlyLong [Podcast 1 "A" 90, Song 2 "B" "C", Podcast 3 "" 10]
= [Podcast 1 "A" 90]
> onlyLong []
= []
+ onlyLong #recursion | `onlyLong` must call itself.
- onlyLong filter | `onlyLong` must not use `filter`.
! Each constructor needs its own equation, because its values mean different things. `deriving (Show)` makes the values visible.

# 3.2 1.; 3.; 4.; 5. > 3.2.6 | 8
? Work with the binary trees below and test for a search tree.
. `tree` is this tree: 6 is the root. Its left child is 3 with the right child 5. Its right child is 9 with the left child 8.
. `inOrder` turns a tree into a list by in-order traversal.
. `isRising` checks whether a list is sorted in strictly ascending order.
. `isBST` checks whether a tree is a binary search tree. Combine the two functions with `(.)`.
```given
data Tree a
  = Empty
  | Node (Tree a) a (Tree a)
  deriving (Show)
```
```start
tree :: Tree Int

inOrder :: Tree a -> [a]

isRising :: Ord a => [a] -> Bool

isBST :: Ord a => Tree a -> Bool
```
```solution
tree :: Tree Int
tree = Node
  (Node Empty 3 (Node Empty 5 Empty))
  6
  (Node (Node Empty 8 Empty) 9 Empty)

inOrder :: Tree a -> [a]
inOrder Empty        = []
inOrder (Node l x r) = inOrder l ++ [x] ++ inOrder r

isRising :: Ord a => [a] -> Bool
isRising (x:y:rest) = x < y && isRising (y:rest)
isRising _          = True

isBST :: Ord a => Tree a -> Bool
isBST = isRising . inOrder
```
> tree
= Node (Node Empty 3 (Node Empty 5 Empty)) 6 (Node (Node Empty 8 Empty) 9 Empty)
> inOrder tree
= [3,5,6,8,9]
> inOrder (Node (Node Empty 'b' Empty) 'a' Empty)
= "ba"
> isRising [1,2,5]
= True
> isRising [1,1]
= False
> isRising [3,1,2]
= False
> isRising ([] :: [Int])
= True
> isBST tree
= True
> isBST (Node (Node Empty 4 Empty) 3 Empty)
= False
> isBST (Node (Node Empty 1 (Node Empty 7 Empty)) 5 Empty)
= False
+ isBST . | `isBST` must use the operator `(.)`.
! Every missing child is written as `Empty`. A tree is a search tree exactly when its in-order list is strictly ascending.

# 3.3 3.; 4. > 3.3.4 | 3
? Write two lists as list comprehensions.
. `fives` has all numbers from 1 to 60 that are divisible by 5 without remainder.
. `pairs` is the list `[(1,1),(2,1),(2,2),(3,1),(3,2),(3,3)]`.
```start
fives :: [Int]
fives =

pairs :: [(Int, Int)]
pairs =
```
```solution
fives :: [Int]
fives = [x | x <- [1..60], x `mod` 5 == 0]

pairs :: [(Int, Int)]
pairs = [(x, y) | x <- [1..3], y <- [1..x]]
```
> fives
= [5,10,15,20,25,30,35,40,45,50,55,60]
> pairs
= [(1,1),(2,1),(2,2),(3,1),(3,2),(3,3)]
+ fives #comprehension | `fives` must be a list comprehension.
+ pairs #comprehension | `pairs` must be a list comprehension.
! In `pairs` the second generator depends on the first one: `y` runs from 1 to `x`.

# 3.4 1. > 3.4.1.2 | 2
? Implement `squareAll` with a list comprehension.
. It takes a list of integers and squares every element.
```start
squareAll :: [Int] -> [Int]
```
```solution
squareAll :: [Int] -> [Int]
squareAll xs = [x * x | x <- xs]
```
> squareAll [1,2,3]
= [1,4,9]
> squareAll [-5,0]
= [25,0]
> squareAll []
= []
+ squareAll #comprehension | `squareAll` must use a list comprehension.
! The generator `x <- xs` takes the elements one by one. In front of the bar stands what happens to each.

# 3.4 2. > 3.4.1.3 | 2
? Implement `evenSquares` with a list comprehension.
. It is the list of all even square numbers from 1 upwards with at most three digits.
```start
evenSquares :: [Int]
```
```solution
evenSquares :: [Int]
evenSquares = [x * x | x <- [1..31], even x]
```
> evenSquares
= [4,16,36,64,100,144,196,256,324,400,484,576,676,784,900]
> length evenSquares
= 15
+ evenSquares #comprehension | `evenSquares` must use a list comprehension.
! The largest number with a square of at most three digits is 31, because $32^2=1024$. A square is even exactly when its number is even.

# 3.4 3. > 3.4.2 | 2
? Implement `oddDivisors` with a list comprehension.
. It takes a positive integer and returns all its positive divisors that are odd. Example: `oddDivisors 12` gives `[1,3]`.
```start
oddDivisors :: Int -> [Int]
```
```solution
oddDivisors :: Int -> [Int]
oddDivisors n = [d | d <- [1..n], n `mod` d == 0, odd d]
```
> oddDivisors 12
= [1,3]
> oddDivisors 45
= [1,3,5,9,15,45]
> oddDivisors 1
= [1]
> oddDivisors 8
= [1]
+ oddDivisors #comprehension | `oddDivisors` must use a list comprehension.
! Two conditions stand behind the generator: `d` divides `n`, and `d` is odd. Both must hold.

# 3.4 4. > 3.4.3 | 2
? Implement `pairsDecreasing` with a list comprehension.
. It takes an integer `n` and creates all pairs $(x,y)$ with $1\le y<x\le n$. Example: `pairsDecreasing 3` gives `[(2,1),(3,1),(3,2)]`.
```start
pairsDecreasing :: Int -> [(Int, Int)]
```
```solution
pairsDecreasing :: Int -> [(Int, Int)]
pairsDecreasing n = [(x, y) | x <- [1..n], y <- [1..x-1]]
```
> pairsDecreasing 3
= [(2,1),(3,1),(3,2)]
> pairsDecreasing 1
= []
> pairsDecreasing 4
= [(2,1),(3,1),(3,2),(4,1),(4,2),(4,3)]
+ pairsDecreasing #comprehension | `pairsDecreasing` must use a list comprehension.
! The example shows that `x` changes slowly, so it is the first generator. `y` ends just before `x`.

# 3.4 5. > 3.4.4.4 | 2
? Implement `otherPositions` with a list comprehension.
. It takes an element and a list and returns all indices at which another element stands. Example: `otherPositions 0 [1,0,0,1]` gives `[0,3]`.
```start
otherPositions :: Eq a => a -> [a] -> [Int]
```
```solution
otherPositions :: Eq a => a -> [a] -> [Int]
otherPositions e xs = [i | (i, x) <- zip [0..] xs, x /= e]
```
> otherPositions 0 [1,0,0,1]
= [0,3]
> otherPositions 'a' "banana"
= [0,2,4]
> otherPositions 1 []
= []
> otherPositions 2 [2,2]
= []
+ otherPositions #comprehension | `otherPositions` must use a list comprehension.
! `zip [0..] xs` gives every element its index. The condition then looks at the element and keeps the index.

# 4.1 a) > 4.1.5 | 5
? Extend the countdown program by `solutionsSkipOne`.
. It returns all expressions with the wanted value that leave out exactly one of the input numbers. Do not change the other functions.
. Example: `solutionsSkipOne [1,2,3] 5` gives `[(2+3),(3+2)]`.
```given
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

eval :: Expr -> [Int]
eval (Val n) = [n | n > 0]
eval (App o l r) =
  [apply o x y | x <- eval l, y <- eval r,
                 valid o x y]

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
```start
solutionsSkipOne :: [Int] -> Int -> [Expr]
```
```solution
solutionsSkipOne :: [Int] -> Int -> [Expr]
solutionsSkipOne ns n =
  [e | ns' <- choices ns, length ns' == length ns - 1,
       e <- exprs ns', eval e == [n]]
```
> solutionsSkipOne [1,2,3] 5
= [(2+3),(3+2)]
> solutionsSkipOne [2,3] 5
= []
> solutionsSkipOne [2,3] 3
= [3]
> solutionsSkipOne [4,6,2] 12
= [(6*2),(2*6)]
! `choices` gives every selection in every order. The condition on the length keeps those in which one number is missing.

# 4.1 b) > 4.1.4.1 | 7
? Extend the countdown program by the operation `Avg` for the average of two numbers.
. `Avg` is shown with the character `~`. It is allowed if the first number is larger and the sum of both is even. The value is half of the sum.
. Adapt the type `Op`, the Show instance and the functions `valid`, `apply` and `combine`.
```given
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

eval :: Expr -> [Int]
eval (Val n) = [n | n > 0]
eval (App o l r) =
  [apply o x y | x <- eval l, y <- eval r,
                 valid o x y]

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
data Op = Add | Sub | Mul | Div | Avg

instance Show Op where
  show Add = "+"
  show Sub = "-"
  show Mul = "*"
  show Div = "/"
  show Avg = "~"

valid :: Op -> Int -> Int -> Bool
valid Add _ _ = True
valid Sub x y = x > y
valid Mul _ _ = True
valid Div x y = x `mod` y == 0
valid Avg x y = x > y && even (x + y)

apply :: Op -> Int -> Int -> Int
apply Add x y = x + y
apply Sub x y = x - y
apply Mul x y = x * y
apply Div x y = x `div` y
apply Avg x y = (x + y) `div` 2

combine :: Expr -> Expr -> [Expr]
combine l r = [App o l r | o <- [Add, Sub, Mul, Div, Avg]]
```
> App Avg (Val 9) (Val 5)
= (9~5)
> eval (App Avg (Val 9) (Val 5))
= [7]
> eval (App Avg (Val 5) (Val 9))
= []
> eval (App Avg (Val 8) (Val 5))
= []
> eval (App Sub (Val 8) (Val 5))
= [3]
> solutions [3,11] 7
= [(11~3)]
! A new operation needs one place in each of the five parts. Without the change in `combine` the operation exists, but `solutions` never tries it.

# 4.3 a) > 4.3.4 | 5
? Implement insertion sort by absolute value.
. `insertAbs` inserts a number into a list that is already sorted by absolute value. `insertionSortAbs` sorts a whole list this way.
. Example: `insertionSortAbs [3,-1,-4,2]` gives `[-1,2,3,-4]`.
```start
insertAbs :: Int -> [Int] -> [Int]

insertionSortAbs :: [Int] -> [Int]
```
```solution
insertAbs :: Int -> [Int] -> [Int]
insertAbs x [] = [x]
insertAbs x (y:ys)
  | abs x <= abs y = x : y : ys
  | otherwise      = y : insertAbs x ys

insertionSortAbs :: [Int] -> [Int]
insertionSortAbs = foldr insertAbs []
```
> insertAbs 3 [1,-2,5]
= [1,-2,3,5]
> insertAbs (-9) [1,-2,5]
= [1,-2,5,-9]
> insertAbs 4 []
= [4]
> insertionSortAbs [3,-1,-4,2]
= [-1,2,3,-4]
> insertionSortAbs []
= []
> insertionSortAbs [-7,6,-5,0]
= [0,-5,6,-7]
+ insertAbs #recursion | `insertAbs` must call itself.
+ insertionSortAbs insertAbs | `insertionSortAbs` must use `insertAbs`.
! Only the comparison differs from the normal insertion sort: it uses `abs` on both sides. `foldr` inserts all elements into the empty list.

# 4.3 b) > 4.3.4 | 5
? Implement `quickSortDown`, which sorts in descending order with quicksort.
. The last element of a nonempty list is always the pivot. Equal elements stay in the result.
. Example: `quickSortDown [4,2,5,2,3]` gives `[5,4,3,2,2]`.
```start
quickSortDown :: Ord a => [a] -> [a]
```
```solution
quickSortDown :: Ord a => [a] -> [a]
quickSortDown [] = []
quickSortDown xs =
  quickSortDown [x | x <- rest, x >= p]
  ++ [p]
  ++ quickSortDown [x | x <- rest, x < p]
  where
    p    = last xs
    rest = init xs
```
> quickSortDown [4,2,5,2,3]
= [5,4,3,2,2]
> quickSortDown "haskell"
= "sllkhea"
> quickSortDown ([] :: [Int])
= []
> quickSortDown [1,1,1]
= [1,1,1]
> quickSortDown [1..6]
= [6,5,4,3,2,1]
+ quickSortDown #recursion | `quickSortDown` must call itself.
! `last` gives the pivot and `init` the rest. For a descending order the larger values stand on the left, and `>=` keeps equal values.

# 4.4 a); b); c); d) > 4.4.6 | 10
? Sort a list with a search tree that can also be empty.
. Define the data type `STree a` with the constructors `None`, `One` (one value) and `Fork` (left tree, value, right tree). The trees can be shown.
. `insertS` inserts smaller values on the left, and equal or larger values on the right. An empty tree becomes a `One`, and a `One` becomes a `Fork` with one new `One` and one `None`.
. `toList` returns the in-order list. `sortUp` inserts all elements with `foldr` and `insertS`, and then uses `toList`.
```start
data STree a =

insertS :: Ord a => a -> STree a -> STree a

toList :: STree a -> [a]

sortUp :: Ord a => [a] -> [a]
```
```solution
data STree a
  = None
  | One a
  | Fork (STree a) a (STree a)
  deriving (Show)

insertS :: Ord a => a -> STree a -> STree a
insertS x None = One x
insertS x (One y)
  | x < y     = Fork (One x) y None
  | otherwise = Fork None y (One x)
insertS x (Fork l y r)
  | x < y     = Fork (insertS x l) y r
  | otherwise = Fork l y (insertS x r)

toList :: STree a -> [a]
toList None         = []
toList (One x)      = [x]
toList (Fork l x r) = toList l ++ [x] ++ toList r

sortUp :: Ord a => [a] -> [a]
sortUp xs = toList (foldr insertS None xs)
```
> insertS 5 None
= One 5
> insertS 3 (One 5)
= Fork (One 3) 5 None
> insertS 5 (One 5)
= Fork None 5 (One 5)
> insertS 6 (Fork (One 3) 5 None)
= Fork (One 3) 5 (One 6)
> insertS 1 (Fork (One 3) 5 (One 6))
= Fork (Fork (One 1) 3 None) 5 (One 6)
> toList (Fork (One 'a') 'b' (One 'c'))
= "abc"
> sortUp [4,2,5,1,3,2]
= [1,2,2,3,4,5]
> sortUp ""
= ""
+ sortUp foldr | `sortUp` must use `foldr`.
+ sortUp insertS | `sortUp` must use `insertS`.
! `insertS` needs one equation for each constructor. In a `Fork` only one side changes, and the other side is copied as it is.

# 5.1 > 5.1.4 | 3
? Implement `hint`, which partly uncovers a secret sentence.
. Guessed letters are shown and spaces stay visible. All other characters are replaced by `*`. Use a list comprehension.
. Example: `hint "big dog" ['g']` gives `"**g **g"`.
```start
hint :: String -> [Char] -> String
```
```solution
hint :: String -> [Char] -> String
hint secret guessed =
  [if c == ' ' || c `elem` guessed then c else '*' | c <- secret]
```
> hint "big dog" ['g']
= "**g **g"
> hint "haskell" []
= "*******"
> hint "abc" "cab"
= "abc"
> hint "" ['x']
= ""
+ hint #comprehension | `hint` must use a list comprehension.
! Every character stays in the list, so the choice stands in front of the bar as if-then-else, and not as a condition behind it.

# 5.2 > 5.2.1.3 | 2
? Implement `isHidden`, which checks whether at least one letter of the secret word has not been guessed yet.
. Use a predefined list function such as `any` or `all`. Example: `isHidden "test" ['t','e']` gives `True`.
```start
isHidden :: String -> [Char] -> Bool
```
```solution
isHidden :: String -> [Char] -> Bool
isHidden secret guessed = any (`notElem` guessed) secret
```
> isHidden "test" ['t','e']
= True
> isHidden "test" ['t','e','s']
= False
> isHidden "" []
= False
> isHidden "a" []
= True
- isHidden #recursion | `isHidden` must not call itself. Use a predefined list function.
! `any` is `True` as soon as one letter is missing. The same result comes from `not (all ...)`.

# 5.3 (1); (2); (3); (4) > 5.3.4 | 9
? Implement the recursive game loop `play` for the word game.
. It gets the secret word, the letters guessed so far and the maximum number of attempts. In every call it first prints the state of the game with `hint` on its own line.
. If the whole word is guessed, it prints `Won after 3 attempts!` with the right number and stops.
. If the limit is reached, it prints `Lost! The word was cat` with the secret word and stops.
. Otherwise it prints the text `Letter (2 left): ` without a new line, reads a line with `getLine`, takes its first letter and continues with it. Every guessed letter counts as one attempt.
```given
hint :: String -> [Char] -> String
hint secret guessed =
  [if c `elem` guessed then c else '*' | c <- secret]

done :: String -> [Char] -> Bool
done secret guessed = all (`elem` guessed) secret
```
```start
play :: String -> [Char] -> Int -> IO ()
play secret guessed limit = do
```
```solution
play :: String -> [Char] -> Int -> IO ()
play secret guessed limit = do
  putStrLn (hint secret guessed)
  let used = length guessed
  if done secret guessed
    then putStrLn ("Won after " ++ show used ++ " attempts!")
    else if used >= limit
      then putStrLn ("Lost! The word was " ++ secret)
      else do
        putStr ("Letter (" ++ show (limit - used) ++ " left): ")
        line <- getLine
        play secret (guessed ++ [head line]) limit
```
> play "cat" "cat" 5
= cat
= Won after 3 attempts!
> play "cat" "xy" 2
= ***
= Lost! The word was cat
> play "cat" [] 4
< t|a|c
= ***
= Letter (4 left): **t
= Letter (3 left): *at
= Letter (2 left): cat
= Won after 3 attempts!
> play "dog" [] 2
< x|d
= ***
= Letter (2 left): ***
= Letter (1 left): d**
= Lost! The word was dog
> play "aa" [] 1
< a
= **
= Letter (1 left): aa
= Won after 1 attempts!
+ play #recursion | `play` must call itself.
! The test for victory stands before the test for the limit. So a word that is completed with the last attempt still wins.

# 5.4 > 5.4.3 | 6
? Implement `getPin`, which reads a line without showing the characters that are typed.
. For every character it prints a `*`. The input ends with the Enter key `'\n'`. Then it prints a new line and returns the text without the `'\n'`.
. Use the given function `getCh`, which reads one character without showing it.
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
getPin :: IO String
getPin = do
```
```solution
getPin :: IO String
getPin = do
  c <- getCh
  if c == '\n'
    then do
      putChar '\n'
      return []
    else do
      putChar '*'
      cs <- getPin
      return (c : cs)
```
> getPin >>= putStrLn . reverse
< 1234
= ****
= 4321
> getPin >>= print . length
< a b
= ***
= 3
> getPin >>= print
< 
= 
= ""
+ getPin getCh | `getPin` must use `getCh`.
! The rest of the line is read by the function itself. `return (c : cs)` puts the character in front of the rest, and `return []` ends the text.

# 5.5 (1); (2); (3) > 5.5.4 | 5
? Implement `startGame`, which starts the word game.
. It prints `Secret word: ` without a new line and reads the word with `getPin`.
. It reads the maximum number of attempts with `getNat "Attempts: "`.
. It prints the line `The game begins!` and starts the game with `play`, with no guessed letters.
```given
import System.IO
import Data.Char (isDigit)

getCh :: IO Char
getCh = do
  hSetEcho stdin False
  c <- getChar
  hSetEcho stdin True
  return c

getPin :: IO String
getPin = do
  c <- getCh
  if c == '\n'
    then do { putChar '\n'; return [] }
    else do { putChar '*'; cs <- getPin; return (c : cs) }

getNat :: String -> IO Int
getNat prompt = do
  putStr prompt
  line <- getLine
  if line /= "" && all isDigit line
    then return (read line)
    else do
      putStrLn "Please enter a number."
      getNat prompt

hint :: String -> [Char] -> String
hint secret guessed =
  [if c `elem` guessed then c else '*' | c <- secret]

play :: String -> [Char] -> Int -> IO ()
play secret guessed limit = do
  putStrLn (hint secret guessed)
  if all (`elem` guessed) secret
    then putStrLn "Won!"
    else if length guessed >= limit
      then putStrLn "Lost!"
      else do
        putStr "Letter: "
        line <- getLine
        play secret (guessed ++ take 1 line) limit
```
```start
startGame :: IO ()
startGame = do
```
```solution
startGame :: IO ()
startGame = do
  putStr "Secret word: "
  secret <- getPin
  limit  <- getNat "Attempts: "
  putStrLn "The game begins!"
  play secret [] limit
```
> startGame
< ab|3|a|b
= Secret word: **
= Attempts: The game begins!
= **
= Letter: a*
= Letter: ab
= Won!
> startGame
< x|no|1|y
= Secret word: *
= Attempts: Please enter a number.
= Attempts: The game begins!
= *
= Letter: *
= Lost!
+ startGame getPin | `startGame` must use `getPin`.
+ startGame getNat | `startGame` must use `getNat`.
+ startGame play | `startGame` must use `play`.
! `<-` takes the result out of an action. `secret` is then a normal `String` and `limit` a normal `Int`, so `play` can use them.

# 5.6 > 5.6.4 | 10
? Change `play` so that several letters can be guessed in one attempt.
. The inputs so far are now a list of strings. The letters of an input only count if all of them occur in the secret word. Otherwise the state stays unchanged. Every input counts as exactly one attempt.
. The texts are the same as before: the state with `hint`, then `Won after 2 attempts!`, `Lost! The word was cat`, or `Letters (3 left): ` without a new line. The input is read with `getLine`.
```given
hint :: String -> [Char] -> String
hint secret guessed =
  [if c `elem` guessed then c else '*' | c <- secret]

done :: String -> [Char] -> Bool
done secret guessed = all (`elem` guessed) secret
```
```start
play :: String -> [String] -> Int -> IO ()
play secret inputs limit = do
```
```solution
play :: String -> [String] -> Int -> IO ()
play secret inputs limit = do
  let found = concat (filter (all (`elem` secret)) inputs)
      used  = length inputs
  putStrLn (hint secret found)
  if done secret found
    then putStrLn ("Won after " ++ show used ++ " attempts!")
    else if used >= limit
      then putStrLn ("Lost! The word was " ++ secret)
      else do
        putStr ("Letters (" ++ show (limit - used) ++ " left): ")
        line <- getLine
        play secret (inputs ++ [line]) limit
```
> play "haskell" [] 7
< has|kil|kel
= *******
= Letters (7 left): has****
= Letters (6 left): has****
= Letters (5 left): haskell
= Won after 3 attempts!
> play "cat" [] 2
< cat
= ***
= Letters (2 left): cat
= Won after 1 attempts!
> play "cat" [] 2
< cx|ta
= ***
= Letters (2 left): ***
= Letters (1 left): *at
= Lost! The word was cat
> play "dog" ["do","x"] 2
= do*
= Lost! The word was dog
+ play #recursion | `play` must call itself.
! `filter` keeps the inputs whose letters all occur in the word, and `concat` joins them. The number of attempts still counts all inputs.
''';
