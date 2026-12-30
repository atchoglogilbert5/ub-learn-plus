// Test questions for Functional Programming. The format is described at parseQuestions.
const functionalProgrammingQuestions = r'''
# 1.1.1
? Which set equals $\{1,2,2\}$?
+ $\{2,1\}$
- $\{1,2,3\}$
- $\{(1,2)\}$
- $\{2,2\}$
! Order and repetition do not matter in a set.

# 1.1.3
? $R = \{(1,2),(2,3)\}$. Which pair is missing for $R$ to be transitive?
+ $(1,3)$
- $(3,1)$
- $(2,1)$
- $(1,1)$
! From $(1,2)$ and $(2,3)$ transitivity demands $(1,3)$.

# 1.2.1
? Which lambda expression describes $f(x) = 3x$?
+ `\x -> 3 * x`
- `\3 -> x`
- `x -> 3 * x`
- `\x = 3 * x`
! The backslash stands for $\lambda$, the parameter comes before the arrow and the body after it.

# 1.2.4
? Which variable is free in $\lambda x \to x + a$?
+ $a$
- $x$
- Both
- Neither
! $x$ is introduced by the $\lambda$ and is bound. The value of $a$ must come from outside.

# 1.3.2
? What does this print?
```
ghci> (\x -> (\y -> x - y)) 9 4
```
= 5
! The outer lambda takes 9 and the inner one takes 4, so the result is $9 - 4$.

# 1.3.3
? How does Haskell read `f 1 2`?
+ `(f 1) 2`
- `f (1 2)`
- `f (1, 2)`
- `f 1, f 2`
! Application binds to the left. `f 1` is a new function that receives 2.

# 1.4.3
? What is the type of this function?
```
isLonger text n = length text > n
```
+ `[a] -> Int -> Bool`
- `[a] -> Bool -> Int`
- `Int -> [a] -> Bool`
- `[a] -> Int`
! First the list, then the number, and the comparison gives a `Bool`.

# 1.4.3
? Which signature fits a function that swaps the two parts of any pair?
+ `(a, b) -> (b, a)`
- `(a, a) -> (a, a)`
- `a -> b -> (b, a)`
- `(a, b) -> (a, b)`
! The parts may have different types, so there are two type variables, and the result has them in the other order.

# 1.5.3
? What does `f 0` return?
```
f :: Int -> String
f _ = "many"
f 0 = "zero"
```
+ `"many"`
- `"zero"`
- An error
- Both texts
! The equations are tried from top to bottom, and `_` already fits 0.

# 1.5.4
? What is `otherwise`?
+ Another name for `True`
- A keyword that ends the function
- Another name for `False`
- A pattern that fits every value
! A guard with `otherwise` always succeeds, so it belongs at the end.

# 1.6.5
? What does this print?
```
ghci> False && (1 `div` 0 == 1)
```
+ `False`
- `True`
- An error, because of the division by 0
- Nothing, it runs forever
! `False && x` never looks at `x`. This is lazy evaluation.

# 1.6.2
? For which inputs do "or" and "exclusive or" differ?
+ Both are `True`
- Both are `False`
- Only the first is `True`
- Only the second is `True`
! "Or" gives `True` there, exclusive or gives `False`.

# 2.1.2
? What is the value of `p 4`?
```
p :: Integer -> Integer
p 0 = 1
p n = 2 * p (n - 1)
```
= 16
! The function doubles 1 four times: $2^{4} = 16$.

# 2.1.2
? What does every recursion that ends need?
+ A base case that the calls reach
- An `if`
- At least two parameters
- A list as its input
! Without a reachable base case the calls go on forever.

# 2.1.2
? What happens with `p (-1)`, if `p 0 = 1` and `p n = 2 * p (n - 1)`?
+ The evaluation does not end
- It returns 0
- It returns 1
- It returns `-2`
! The input becomes $-2$, $-3$ and so on, and never reaches 0.

# 2.2.1
? What does this print?
```
ghci> 1 : 2 : 3 : []
```
+ `[1,2,3]`
- `[3,2,1]`
- `[[1],[2],[3]]`
- `(1,2,3)`
! Each `:` puts one element in front of a list.

# 2.2.2
? Which lists does the pattern `(x:xs)` fit?
+ All lists with at least one element
- Lists with exactly two elements
- All lists
- Lists with exactly one element
! `xs` may be empty, but there must be a first element `x`.

# 2.2.3
? What does `f [1,2,3]` return?
```
f :: [Int] -> [Int]
f []     = []
f (x:xs) = x * x : f xs
```
+ `[1,4,9]`
- `14`
- `[2,4,6]`
- `[9,4,1]`
! Each element is replaced by its square, and the order stays.

# 2.3.3
? Which function is partial?
+ `head`
- `length`
- `not`
- `reverse`
! `head []` has no result. The others return a value for every input of their type.

# 2.3.5
? What is a good result type for a "last element" function that never fails?
+ `Maybe a`
- `a`
- `Bool`
- `[a] -> a`
! `Nothing` shows a missing result, `Just x` contains a value.

# 2.4.3
? What does this print?
```
ghci> foldr (-) 0 [1,2,3]
```
= 2
! `foldr` closes the brackets on the right: $1 - (2 - (3 - 0)) = 2$.

# 2.4.4
? What does this print?
```
ghci> foldl (-) 0 [1,2,3]
```
= -6
! `foldl` closes the brackets on the left: $((0 - 1) - 2) - 3 = -6$.

# 2.4.1
? What does this print?
```
ghci> filter odd [1,2,3,4,5]
```
+ `[1,3,5]`
- `[2,4]`
- `[True,False,True,False,True]`
- `3`
! `filter` keeps the elements that satisfy the predicate. `map odd` would return the list of `True` and `False`.

# 2.4.3
? Which function does `foldr (+) 0` describe?
+ The sum of a list
- The length of a list
- The largest element of a list
- The list itself
! Every `:` becomes `+` and `[]` becomes 0.

# 3.1.1
? What is the difference between `type` and `data`?
+ `type` gives an existing type a second name, `data` defines a new type
- `type` defines a new type, `data` gives an existing type a second name
- There is no difference
- `type` is for numbers, `data` is for texts
! The compiler treats an alias and its original as the same type.

# 3.1.2
? How many constructors does this type have?
```
data Shape
  = Circle Double
  | Rectangle Double Double
```
= 2
! `Circle` and `Rectangle` are constructors. `Double` is the type of the stored values.

# 3.1.4
? Why does GHCi fail to display a value of your own type?
+ The type has no `Show` instance
- The type has no `Eq` instance
- The type has too many constructors
- Own types can never be displayed
! Add `deriving (Show)` to let Haskell generate a text form.

# 3.2.3
? What does an in-order traversal of a binary search tree give?
+ The values in ascending order
- The values in descending order
- The values in the order of insertion
- The root first
! It visits the smaller values on the left, then the node, then the larger values on the right.

# 3.2.3
? In which order does a pre-order traversal work?
+ Node, left, right
- Left, node, right
- Left, right, node
- Right, node, left
! "Pre" means that the node comes before its subtrees.

# 3.2.4
? The root of a tree is 5, its right child is 7, and 7 has the left child 3. Is it a binary search tree?
+ No, 3 is in the right subtree of 5
- Yes, 3 is smaller than 7
- No, 7 must not have only one child
- Yes, every tree is a search tree
! The rule is about whole subtrees: everything to the right of 5 must be larger than 5.

# 3.3.2
? What does this print?
```
ghci> [2*x | x <- [1..4], x > 2]
```
+ `[6,8]`
- `[2,4,6,8]`
- `[3,4]`
- `[4,6,8]`
! The guard tests `x`, not `2*x`. Only 3 and 4 pass and are then doubled.

# 3.3.4
? How many elements does this list have?
```
[(x,y) | x <- [1..3], y <- [1..4]]
```
= 12
! The second generator runs completely for each value of the first: $3 \cdot 4 = 12$.

# 3.3.3
? What is `[1,3..9]`?
+ `[1,3,5,7,9]`
- `[1,3,9]`
- `[1,2,3,4,5,6,7,8,9]`
- `[3,6,9]`
! The first two values set the step size, here 2.

# 3.4.2
? What does this print?
```
ghci> zip [1,2,3] "ab"
```
+ `[(1,'a'),(2,'b')]`
- `[(1,'a'),(2,'b'),(3,' ')]`
- `[1,2,3,'a','b']`
- An error
! `zip` stops at the end of the shorter list.

# 3.4.1
? Which expression is the same as `map f xs`?
+ `[f x | x <- xs]`
- `[x | x <- xs, f x]`
- `[f | x <- xs]`
- `f [x | x <- xs]`
! `[x | x <- xs, f x]` is `filter f xs`.

# 3.4.1
? What happens with `[x | x <- [1..], x < 4]`?
+ It shows 1, 2, 3 and then never finishes
- It returns `[1,2,3]`
- It returns `[]`
- It is a type error
! A guard rejects values but does not stop the generator. `takeWhile (< 4) [1..]` does stop.

# 4.1.6
? In the countdown program, what does `eval` return for an expression that is not allowed?
+ `[]`
- `[0]`
- `Nothing`
- An error
! The empty list plays the role of a failure, `[n]` is the value of a valid expression.

# 4.1.6
? What does this print?
```
ghci> eval (App Sub (Val 2) (Val 3))
```
+ `[]`
- `[-1]`
- `[1]`
- `-1`
! Every intermediate result must be positive, so subtraction needs $x > y$.

# 4.1.p
? You add an operation to the countdown program but leave `combine` unchanged. What happens?
+ `solutions` never tries the new operation
- The program does not compile
- `eval` cannot calculate it
- Every solution uses the new operation
! `combine` generates the expressions. What it does not offer never appears.

# 4.2.4
? How many comparisons does insertion sort need in the worst case, in terms of growth?
+ $n^{2}$
- $n$
- $n \cdot \log n$
- $\log n$
! Each new element may have to move past all elements that are already sorted.

# 4.2.4
? When is quicksort with the first element as pivot slow?
+ When the list is already sorted
- When the list is in random order
- When the list has an even length
- When all parts are equally large
! One part is always empty, so the problem shrinks by only one element per step.

# 4.2.3
? The pivot is 4. Which elements of `[4,7,1,9]` go into the smaller part?
+ `[1]`
- `[1,4]`
- `[7,9]`
- `[4,1]`
! Only 1 is smaller than 4. The pivot itself stands between the two parts.

# 4.3.1
? What does this print?
```
ghci> insert 3 [1,2,4]
```
+ `[1,2,3,4]`
- `[3,1,2,4]`
- `[1,2,4,3]`
- `[4,3,2,1]`
! The element moves right until it meets a larger or equal one.

# 4.3.p
? What goes wrong if quicksort uses `x < p` and `x > p` for its two parts?
+ Elements equal to the pivot get lost
- The result is in descending order
- It never ends
- Nothing
! The two conditions must cover every case exactly once, so one of them needs `<=` or `>=`.

# 4.3.p
? What does this print?
```
ghci> splitAt 2 [4,2,5,1]
```
+ `([4,2],[5,1])`
- `([4],[2,5,1])`
- `([4,2,5],[1])`
- `[[4,2],[5,1]]`
! `splitAt 2` returns a pair: the first two elements and the rest.

# 4.4.3
? Which value is the root after inserting 5, 2, 8 and 6 one after the other into an empty search tree?
= 5
! The first inserted value becomes the root and stays there.

# 4.4.4
? Which order of insertion makes tree sort slow?
+ Values that are already sorted
- Values in random order
- The middle value first
- The order never matters
! Every node then has only one child, and the tree looks like a list.

# 4.4.p
? `foldr insertT Nil [4,2,5]` builds a tree. Which value is inserted first?
= 5
! `foldr` starts at the right end of the list, so the last element is inserted first.

# 5.1.3
? What does this print?
```
ghci> [if c == ' ' then '_' else c | c <- "a b"]
```
+ `"a_b"`
- `"ab"`
- `"_"`
- `"a b"`
! An `if` in front of the bar replaces characters and removes none.

# 5.1.2
? What is the difference between `'-'` and `"-"`?
+ The first is a `Char`, the second a `String`
- The first is a `String`, the second a `Char`
- There is none
- Only the second is allowed
! Single quotes mean one character, double quotes mean a list of characters.

# 5.2.1
? What does this print?
```
ghci> all even []
```
+ `True`
- `False`
- `[]`
- An error
! No element violates the condition. `any even []` is `False`.

# 5.2.2
? What does `(> 3)` mean?
+ The function $\lambda x \to x > 3$
- The function $\lambda x \to 3 > x$
- The value `True`
- A syntax error
! A section is an operator with one missing argument.

# 5.3.1
? What is the type of `getLine`?
+ `IO String`
- `String`
- `String -> IO ()`
- `IO ()`
! It is an action that produces a text, not a text itself.

# 5.3.3
? What does `return x` do inside a `do` block?
+ It is an action without effect whose result is `x`
- It leaves the block at once
- It prints `x`
- It ends the program
! Lines after it are still carried out.

# 5.3.1
? How do you get the length of a line that the user types?
+ `line <- getLine`, then `length line`
- `length getLine`
- `let line = getLine`, then `length line`
- `getLine length`
! The arrow names the result of the action. With `let` the name would stand for the action itself.

# 5.4.1
? What does `hSetEcho stdin False` do?
+ Typed characters are no longer shown
- The program stops reading input
- The sound is switched off
- The input is deleted
! It is used to read a secret word or a password.

# 5.4.2
? Why is `return (c : myGetLine)` a type error?
+ `myGetLine` is an action, not a list
- `c` is not a character
- `:` needs two lists
- `return` takes no argument
! First name its result with `cs <- myGetLine`, then use `return (c : cs)`.

# 5.5.2
? Why does `getNat` test `text /= ""` in addition to `all isDigit text`?
+ `all` is `True` for the empty text, and `read ""` would fail
- `all` is `False` for the empty text
- The test makes the program faster
- `isDigit` does not accept 0
! No character of an empty text violates the condition.

# 5.6.2
? What does this print?
```
ghci> concat ["ab", "c", "de"]
```
+ `"abcde"`
- `["abcde"]`
- `3`
- `"ab c de"`
! `concat` joins the inner lists into one list.
''';
