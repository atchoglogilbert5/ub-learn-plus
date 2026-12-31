/// The general theory of each exercise: the terms, properties and methods that it needs, each under its own title.
const functionalTheory = <String, String>{
  '1.1': r'''
## Set
### Elements of a set
A set (Menge) is a collection of different objects, called elements (Elemente). $x\in M$ means that $x$ belongs to $M$.

@ inout

### Properties of a set
- The order does not matter: $\{1,2\}=\{2,1\}$.
- An element is in the set or not. Repeating it changes nothing: $\{1,1,2\}=\{1,2\}$.

@ noorder

### Listing the elements
A small set is written by listing its elements in braces, for example the vowels $\{a,e,i,o,u\}$. If the pattern is clear, dots may continue it: $\{2,4,6,\ldots\}$.

### Description by a rule
A large or infinite set is described by a rule. Left of the bar stands the form of the elements, right of it the condition.

$$! \{\text{form}\mid\text{condition}\} $$

There are two typical ways. A condition selects elements: $\{n\in\mathbb{N}\mid n<100\}$. A form creates them: $\{2n\mid n\in\mathbb{N}\}$ is the set of all even numbers.

@ rule

## Cartesian product
### All ordered pairs
The Cartesian product (kartesisches Produkt) $A\times B$ contains all ordered pairs with the first part from $A$ and the second part from $B$.

$$! A\times B=\{(a,b)\mid a\in A,\ b\in B\} $$

In a pair the order matters: $(1,2)\ne(2,1)$.

@ t2

### Set of pairs with a condition
A set of pairs is a part of a product. Name both parts, their number set and the condition between them, such as $\{(x,y)\in\mathbb{Z}\times\mathbb{Z}\mid x+y=10\}$.

A distance between two numbers has no direction. $|x-y|=2$ contains both $(5,3)$ and $(3,5)$, but $x-y=2$ contains only $(5,3)$.

@ sumten

## Relation
### Set of related pairs
A relation (Relation) $R$ is a set of pairs, $R\subseteq A\times B$. $(x,y)\in R$ means that $x$ is related to $y$.

@ somepairs

### Relation and function
A function (Funktion) is a special relation: every input has exactly one partner.

@ t3

### Transitivity
A relation is transitive (transitiv) if two steps can always be replaced by one direct step.

$$! (x,y)\in R\land(y,z)\in R\Rightarrow(x,z)\in R $$

@ transitive

The three elements need not be different. In particular $z$ may be equal to $x$. This case is easily forgotten.

### Divisibility
A number $x$ is divisible (teilbar) by $y$ if $x=k\cdot y$ for a whole number $k$. Writing a relation as an equation like this makes it possible to calculate with it.

@ parts

## Checking transitivity
Decide first whether you believe the statement, then prove it or refute it.

#1. Write the definition with the given condition instead of $R$.
#2. For a proof, assume $(x,y)\in R$ and $(y,z)\in R$ for any $x,y,z$.
#3. Combine both conditions, for example by inserting one equation into the other, until $(x,z)\in R$ appears.
#4. For a refutation, give one example with numbers. Try $z=x$ first.
''',
  '1.2': r'''
## Lambda expression
### Function without a name
A lambda expression (Lambda-Ausdruck) is a function without a name. It only says what happens to the input.

@ machine

### Parts of a lambda expression
Behind $\lambda$ stands the parameter (Parameter). Behind the arrow stands the body (Rumpf), which gives the result.

$$! \lambda\,\text{parameter}\to\text{body} $$

@ parts

The function $f(x)=5x$ becomes $\lambda x\to 5x$. The name $f$ disappears, the parameter and the calculation stay.

### Notation in Haskell
Haskell writes a backslash instead of $\lambda$. The arrow is `->`.

```ghci
ghci> (\x -> 5 * x) 2
10
```

## Variables in the body
### Two roles of a variable
A variable in the body can have two different roles.

### Bound variable
A bound variable (gebundene Variable) belongs to a parameter of the lambda. It gets its value when the function is applied. Its name is not important: $\lambda x\to 5x$ and $\lambda z\to 5z$ are the same function.

@ samename

### Free variable
A free variable (freie Variable) has no lambda of its own. Its value comes from outside. In $\lambda x\to x+a$ the variable $x$ is bound and $a$ is free.

Only the letters in the brackets of $f(\ldots)$ are parameters. All other letters in the formula stay free, even if they are called $x$.

@ roles

## Several parameters
### Lambdas inside each other
A lambda expression takes one parameter. Several parameters are handled by putting lambdas inside each other.

@ oneafterother

### Currying
Currying (Currying) turns a function with several inputs into a chain of functions with one input each. After the first argument the result is again a function.

$$! f(x,y)=\ldots\quad\text{becomes}\quad\lambda x\to(\lambda y\to\ldots) $$

@ t3

### Short form in Haskell
`\x y -> x * y` is a short form of `\x -> \y -> x * y`. Both have the same type.

### Order of the parameters
The parameters stand in the order of the definition, not in the order in which they appear in the formula. For $g(a,b)=b-a$ the lambda starts with $a$: $\lambda a\to(\lambda b\to b-a)$.

## Writing a function as a lambda expression
Translate from the left to the right.

#1. List the parameters in the brackets of the function in their order.
#2. Write one $\lambda$ for each parameter.
#3. Copy the formula without changes as the body. Set brackets where the product or difference needs them.
#4. Mark every variable of the body as bound or free. A free variable gets no lambda.
''',
  '1.3': r'''
## Function application
### Function and argument
In an application (Funktionsanwendung) the argument (Argument) stands directly behind the function, without brackets or a comma: $f\,x$.

@ behind

### Order of application
Application groups to the left. In $f\,x\,y$ the function $f$ first gets $x$, and the result gets $y$.

$$! f\,x\,y=(f\,x)\,y $$

@ left

### Matching function and argument
The brackets show how far a lambda reaches. Its body goes as far to the right as possible. In $(\lambda x\to\ldots)\,4$ the argument 4 belongs to $\lambda x$.

@ bodybox

## Beta reduction
### One step of the calculation
A beta reduction (Beta-Reduktion) is one step of the calculation. The lambda and the argument disappear, and the argument takes the place of the parameter everywhere in the body.

$$! (\lambda x\to M)\,N\;=\;M\text{ with }N\text{ instead of }x $$

@ t2

### Several arguments
With nested lambdas one step is done after the other. Each step removes one lambda.

@ t3

### Inner application
An application can also stand inside a body: $\lambda y\to((\lambda x\to x-y)\,7)$. You may reduce the inner or the outer application first. The final result is the same.

@ twoways

## Name conflict
### Same name twice
Sometimes the argument itself contains a variable with the same name as an inner parameter.

### Variable capture
Take $(\lambda b\to(\lambda a\to a\cdot b))\,a$. The $a$ outside is free. If you put it into the body without thinking, you get $\lambda a\to a\cdot a$. Now the free $a$ is suddenly bound. This error is called variable capture (Variablenbindung).

@ capture

### Renaming
Alpha conversion (Alpha-Konversion) renames a bound variable and its lambda. The function stays the same.

$$! \lambda a\to a\cdot b\;=\;\lambda c\to c\cdot b $$

After renaming the application is safe and gives $\lambda c\to c\cdot a$.

## Normal form
An expression is in normal form (Normalform) if no further application is possible. This can be a number, but also a function that still waits for an argument.

@ finished

## Evaluating step by step
Write every intermediate step on its own line.

#1. Find an application: a lambda in brackets with an argument behind it.
#2. Check whether a free variable of the argument is also an inner parameter. If so, rename the inner parameter first.
#3. Replace all bound occurrences by the argument. Put the argument in brackets if it is not a single value.
#4. Repeat until no application is left.
#5. Do the arithmetic at the end.

@ lines
''',
  '1.4': r'''
## Type signature
### Type behind two colons
Every Haskell expression has a type (Typ). A type signature (Typsignatur) states it behind `::`, which is read as "has the type".

```text
name :: input -> input -> result
```

@ arrows

### Reading the arrows
The last type is the result. All types before it are the inputs, in their order.

@ t3

### Basic types
The usual types are `Int` for whole numbers, `Double` for decimal numbers, `Bool` for truth values, `Char` for one character and `String` for texts.

## Types for several values
### Lists and tuples compared
Two structures collect values. They differ in length and in the types they allow.

@ tuplelist

### List type
A list (Liste) contains any number of values of the same type. `[Bool]` is a list of truth values. The length is not part of the type.

@ samekind

### Tuple type
A tuple (Tupel) has a fixed number of parts, and every part may have its own type. `(Int, Bool)` is a pair of a number and a truth value.

@ forms

## Precise and general types
### As general as possible
A good signature is as general as possible, but it promises nothing that the function cannot do.

@ wide

### Type variable
A type variable (Typvariable) is a small letter such as `a`. It stands for any type. The same letter always means the same type, different letters may be different types.

```hs
second :: (a, b) -> b
second (_, y) = y
```

This function never looks inside the values, so it works for all types. This is called polymorphism (Polymorphie).

@ letters

### Type class
A type class (Typklasse) is a group of types that share certain operations. If a function uses such an operation, the signature needs a condition before `=>`.

| Class | Operations |
| `Eq` | `==`, `/=` |
| `Ord` | `<`, `<=`, `max` |
| `Num` | `+`, `-`, `*` |

```hs
triple :: Num a => a -> a
triple x = 3 * x
```

### Choosing between them
A text like "whole number" fixes the type `Int`. A text like "any values" needs type variables. If the function calculates with values of an open type, add the class.

## From signature to definition
### Shape of the definition
The signature already shows the shape of the definition.

### Equation
A function is defined by an equation (Gleichung). The name and the parameters stand on the left, the result on the right.

### Head of a list
The pattern `(x:_)` takes the first element of a list. An empty list has no first element. Then a function that returns an element of type `a` can only stop with an error.

@ first

### Finding the signature
Use this order for a function that is given in words.

#1. List the inputs and decide for each one: single value, list or tuple.
#2. Do the same for the result.
#3. Replace every type that does not matter by a type variable. Use the same letter only if the types must agree.
#4. Look at the operations. Comparing or calculating needs a type class.
#5. Join everything with arrows and write the equation below.
''',
  '1.5': r'''
## Case distinction
### Three ways in Haskell
A case distinction (Fallunterscheidung) chooses one of several results. Haskell offers three ways that can express the same function.

### Complete and ordered cases
The cases must cover every possible input. If two cases overlap, the order decides, because the first match wins. So special cases come before general ones.

@ firstwins

## Conditional expression
### If, then and else
The expression `if c then a else b` gives `a` if the condition `c` is true, and otherwise `b`. The `else` part is never left out, because every expression needs a value. Both results have the same type.

@ fork

### Nested conditions
More than two cases need another `if` in the `else` part.

```hs
signIf :: Int -> String
signIf n =
  if n < 0 then "minus"
  else if n == 0 then "zero"
  else "plus"
```

@ nestedif

### Joining conditions
`&&` means "and", `||` means "or". A test for equality is written with `==`.

## Pattern matching
### One equation for each case
Pattern matching (Musterabgleich, Mustererkennung) compares the shape of the input with a pattern (Muster). There is one equation for each case.

### Kinds of patterns
| Pattern | Matches |
| `0`, `True` | Only this value |
| `x` | Every value and names it |
| `_` | Every value without a name |
| `(x, y)` | A pair and names its parts |

A tuple pattern can contain other patterns. `(7, _)` matches every pair with first part 7.

@ patterns

```hs
lucky :: (Int, Int) -> Bool
lucky (7, _) = True
lucky (_, 7) = True
lucky _      = False
```

### Limits of patterns
A pattern can test for a fixed value, but not for a comparison like `x > 10`. For this you need `if` or a guard.

## Guards
Guards (Wächter) are conditions behind a vertical bar. They are tested from top to bottom, and the first true one decides. `otherwise` is always true and catches the rest.

```hs
sign :: Int -> String
sign n
  | n < 0     = "minus"
  | n == 0    = "zero"
  | otherwise = "plus"
```

@ t2

## Writing the same function in three ways
Think about the cases before you write any code.

#1. Make a list of the cases and mark which ones overlap.
#2. Put the case with the most conditions first and the remaining case last.
#3. For `if`, write one condition after the other. A later test may use the fact that the earlier ones were false.
#4. For patterns, write fixed values where the case demands them and `_` everywhere else.
#5. For guards, name the parts of the input on the left and write the conditions below each other.
#6. Test one input for every case.
''',
  '1.6': r'''
## Boolean operator
### Combining truth values
A Boolean operator (boolescher Operator) combines truth values to a new truth value. The type `Bool` has only two values, `True` and `False`.

@ gate

### Known operators
| Operator | Is true if |
| `not a` | `a` is false |
| `a && b` | both are true |
| `a \|\| b` | at least one is true |

### Exclusive or
The exclusive or (exklusives Oder, XOR) is true if exactly one of two values is true. In other words, the values are different. The usual "or" is also true if both are true, the exclusive one is not.

@ differ

## Truth table
### Number of rows
A truth table (Wahrheitstabelle) lists the result for every combination of inputs. With two inputs there are $2\cdot2=4$ rows, with $n$ inputs $2^n$ rows.

@ rowsgrow

### Function and table
Two Boolean functions are equal if their tables are equal. So a table defines a function completely, and each row can become one equation.

@ rowequation

## Truth values as patterns
### True and False as patterns
`True` and `False` are the values of the type `Bool`, so they can be used as patterns. The function tests both arguments at the same time.

```hs
nand :: Bool -> Bool -> Bool
nand True True = False
nand _    _    = True
```

### Merging rows
Rows with the same result can often share one equation with `_`. The exception must stand above it, because the first match wins.

@ merge

### Variable on the right side
A pattern may also fix only one argument and use the other one in the result. For "and" the equation `and2 True b = b` covers two rows: with a true first value, the second value decides.

## From the table to the function
Work directly with the rows.

#1. Write the type: one `Bool` for each input and one for the result.
#2. Write one equation for each row and copy the result.
#3. Look for the result that occurs less often. Its rows stay as exact patterns at the top.
#4. Replace the other rows by one equation with `_`.
#5. Compare all four inputs with the table again.
''',
  '2.1': r'''
## Recursion
### Function that uses itself
A recursive function (rekursive Funktion) uses itself in its own definition. It solves a problem with the solution of a smaller problem of the same kind.

@ smaller

### Base case
The base case (Basisfall) gives a result without a further call. Without it the calculation would never end.

@ endless

### Recursive case
The recursive case (Rekursionsfall) calls the function with a smaller input. Each call must come closer to the base case.

```hs
power2 :: Int -> Int
power2 0 = 1
power2 n = 2 * power2 (n - 1)
```

@ down

### Waiting operations
The multiplication cannot be done before the inner call has a result. So the operations wait. They are carried out on the way back from the base case.

@ t2

## Factorial
The factorial (Fakultät) $n!$ is the product of all whole numbers from 1 to $n$.

$$! n!=n\cdot(n-1)\cdot\ldots\cdot2\cdot1,\qquad 0!=1 $$

The product for $n$ contains the product for $n-1$. This gives the recursive form $n!=n\cdot(n-1)!$.

@ nested

## Recursion as a lambda expression
### Right side as a lambda
The right side of the recursive case can be written as a lambda expression. For `power2` it is $\lambda n\to2\cdot p(n-1)$. The name $p$ inside stands for the same function again.

### Function application
Applying the lambda to a number replaces $n$ by this number. This is a beta reduction as in 1.3.

$$ (\lambda n\to2\cdot p(n-1))\,3=2\cdot p(2) $$

### Unfolding the call
To continue, the name $p$ is replaced by the lambda expression again. This step is called unfolding (Auffalten).

$$ 2\cdot p(2)=2\cdot(\lambda n\to2\cdot p(n-1))\,2 $$

@ unfold

### Number of applications
One application is one replacement of the parameter by a number. After $k$ applications, $k$ factors stand in front and the inner call has become smaller by $k$. The calculation may be stopped before the base case. Then a recursive call remains in the result.

@ factors

## Carrying out the steps
Keep replacing and calculating apart.

#1. Mark the lambda expression and its argument.
#2. Replace the parameter everywhere by the argument and simplify $n-1$. This is one application.
#3. Copy the waiting factors in front without changing them.
#4. Replace the recursive call by the lambda expression with its new argument.
#5. Repeat until the demanded number of applications is reached. Number them.
''',
  '2.2': r'''
## Structure of a list
### Empty list or head and tail
A list (Liste) is either empty or has a first element and a rest. Every recursion on lists uses these two cases.

@ twocases

### Constructors of a list
The empty list is `[]`. The operator `:` (Cons) puts one element in front of a list. So `[4,7]` is a short form of `4 : (7 : [])`.

@ t0

### Pattern for a list
The pattern `(x:xs)` separates the head (Kopf) `x` from the tail (Rest) `xs`. The head is one element, the tail is again a list. The brackets are necessary.

@ headtail

## Recursion on a list
### Head and shorter tail
The empty list is the base case. The recursive case deals with the head and calls the function with the tail. The list gets shorter by one with each call.

```text
f []     = result for the empty list
f (x:xs) = combine x with f xs
```

@ shrink

### Keeping or skipping an element
If the result is a list, there are two choices for the head. `x : f xs` keeps it, `f xs` alone skips it. A guard decides between the two.

```hs
withoutZero :: [Int] -> [Int]
withoutZero [] = []
withoutZero (x:xs)
  | x == 0    = withoutZero xs
  | otherwise = x : withoutZero xs
```

The recursion also continues after a skipped element. That is why all occurrences are found, not only the first.

@ skip

### Counting
If the result is a number, the empty list gives 0. A hit adds 1 to the result of the rest, anything else adds nothing.

@ hits

## Recursion on two lists
### Two patterns at the same time
Two lists can be taken apart at the same time with the patterns `(x:xs)` and `(y:ys)`. The heads always have the same position (Position).

@ aligned

### Different lengths
The recursion ends as soon as one of the lists is empty. The extra elements of the longer list are never reached. One equation with `_` for all remaining cases is enough.

```hs
sumPairs :: [Int] -> [Int] -> [Int]
sumPairs (x:xs) (y:ys) =
  x + y : sumPairs xs ys
sumPairs _      _      = []
```

@ shorter

## Condition in the signature
Functions that compare elements with `==` need `Eq a =>` in the signature. The elements may then have any type that can be compared.

## Developing a list function
The same five questions fit almost every task.

#1. What are the inputs and the result? Write the signature with the necessary class.
#2. What is the result for the empty list?
#3. What must be checked for the head?
#4. What happens to the head in each case: keep, skip, count or change it?
#5. How is it combined with the recursive call for the tail?
''',
  '2.3': r'''
## Total and partial functions
### Result for every input
A function is total (total) if it gives a result for every input of its type. It is partial (partiell) if there is an input without a result.

@ t0

### Missing pattern
If no equation matches the input, the program stops with the error "Non-exhaustive patterns". The type checker does not prevent this. The error appears only when the calculation reaches this input.

### Endless recursion
A function can also be partial because a recursion never reaches its base case.

@ past

## Filter
### Keeping elements with a condition
The function `filter` keeps the elements of a list that fulfil a condition. The original list is not changed, and the order stays the same.

```ghci
ghci> filter (> 3) [5,1,4,2]
[5,4]
```

@ keep

### Predicate
A predicate (Prädikat) is a function with the result `Bool`, such as `even` or `(> 3)`. It is passed to `filter` as an argument.

@ testone

### Type of filter
The type `(a -> Bool) -> [a] -> [a]` says: a predicate, a list and a new list with elements of the same type.

@ sieve

## Recursion and the empty list
### Every recursion reaches the empty list
Every recursion that removes the head finally reaches the empty list, no matter which elements were kept. So the missing case for `[]` is not a rare exception. It is reached by every finite list.

@ missing

### Late error
The equation for `(x:xs)` works for all steps before. The first elements of the result may even be printed already. Haskell calculates lazily (Bedarfsauswertung), which means only as much as needed. The error comes when the end of the list is needed.

@ late

### Completing the definition
The new equation must have the right type and a sensible result. A list function that keeps elements returns `[]`, because nothing can be kept from an empty list.

## Tracing a call
A trace (schrittweise Auswertung) shows every call with its current argument.

#1. Write the call with the whole list.
#2. Calculate the predicate for the head and choose the guard.
#3. Write the kept element in front, or nothing, and then the call with the tail.
#4. Repeat until the list is empty.
#5. Look for an equation that matches this last call. If there is none, this is the place of the error.
#6. Add the missing equation and follow the last step again.
''',
  '2.4': r'''
## Higher-order function
A higher-order function (Funktion höherer Ordnung) takes a function as an argument or returns one. Common examples are `map`, which changes each element, and `filter`, which selects elements.

@ t1

## Common pattern of list recursion
### Value and operation
Many list functions differ in only two things: the value for the empty list and the operation for the head.

```text
f []     = v
f (x:xs) = op x (f xs)
```

@ twoholes

### Base value
The base value (Basiswert) `v` is the result for the empty list. It should not disturb the operation: 0 for a sum, 1 for a product, `True` for "and", `[]` for a list. Such a value is called a neutral element (neutrales Element).

@ neutral

### Combining operation
The operation (Verknüpfung) `op` takes two arguments: the head and the finished result for the tail. It can be a known operator or a lambda expression.

| Function | `v` | `op` |
| Product | `1` | `(*)` |
| Length | `0` | `\_ n -> n + 1` |
| Number of zeros | `0` | `\x n -> if x == 0 then n + 1 else n` |

## Right fold
### Function foldr
`foldr` contains this pattern once for all functions. It gets the operation, the base value and the list.

```hs
productR :: [Int] -> Int
productR = foldr (*) 1
```

@ brackets

### Meaning of foldr
The right fold (Rechtsfaltung) replaces every `:` by the operation and `[]` by the base value. The brackets lie on the right.

@ replace

$$! \text{foldr}\;(\oplus)\;v\;[a,b,c]=a\oplus(b\oplus(c\oplus v)) $$

### Building a list with foldr
The result of a fold can be a list too. Then `v` is `[]`, and the operation decides what happens to the head. With `\x ys -> x : ys` it is kept, with `\x ys -> ys` it is dropped. An `if` can choose between the two.

@ keepdrop

## Left fold
### Function foldl
The left fold (Linksfaltung) `foldl` starts at the left with the base value. The intermediate result is called the accumulator (Akkumulator). The brackets lie on the left.

$$! \text{foldl}\;(\oplus)\;v\;[a,b,c]=((v\oplus a)\oplus b)\oplus c $$

@ t2

### When both folds agree
An operation is associative (assoziativ) if brackets do not matter: $(a\oplus b)\oplus c=a\oplus(b\oplus c)$. If it is associative and `v` is its neutral element, both folds give the same result. This holds for `+` and `*`.

### When they differ
Division and subtraction are not associative. For `[8,2]` and the base value 1, `foldr (/)` calculates $8:(2:1)=4$, but `foldl (/)` calculates $(1:8):2=0.0625$.

@ divide

## Finding a fold
Start from the recursive definition.

#1. Write the function with one equation for `[]` and one for `(x:xs)`.
#2. Read off `v` from the first equation.
#3. In the second equation, name the recursive call `r`. The rest is `op x r`.
#4. Write `foldr op v`.
#5. To evaluate it, first write all brackets and then calculate from the inside to the outside.
''',
  '3.1': r'''
## Type alias
A type alias (Typalias, Typsynonym) gives an existing type a second name. It makes signatures easier to read, but no new type is created.

```hs
type Price = Int
```

A value of type `Price` can be used everywhere where an `Int` is allowed.

@ alias

## Algebraic data type
### Defining a new type with data
`data` defines a really new type (algebraischer Datentyp). It lists all forms that a value can have, separated by a vertical bar.

```hs
data Vehicle
  = Bike String Int
  | Car String Int Bool
  deriving (Show)
```

A vehicle is either a bike with a brand and gears, or a car with a brand, seats and a truth value for "electric".

@ forms

### Value constructor
`Bike` and `Car` are value constructors (Datenkonstruktoren). A constructor works like a function: it takes its fields and gives a value of the new type. Its name begins with a capital letter.

```ghci
ghci> Bike "Volt" 7
Bike "Volt" 7
```

@ buildvalue

### Fields
The fields (Felder) have a type and a fixed position. Their meaning is not stored, so the order must always be the same. Different constructors may have different numbers of fields.

@ t3

### Printable values
`deriving (Show)` lets Haskell print the values. Without it GHCi reports an error when it should show a value.

## Functions on own types
### One equation for each constructor
A function on a new type usually has one equation for each constructor.

### Pattern of a constructor
The pattern takes a value apart. It names the constructor and one variable for each field. Fields that are not needed get `_`.

```hs
brand :: Vehicle -> String
brand (Bike b _)  = b
brand (Car b _ _) = b
```

@ apart

### Different rules for the forms
Each form can have its own rule. The equations still have the same result type.

```hs
isLarge :: Vehicle -> Bool
isLarge (Bike _ gears)  = gears > 20
isLarge (Car _ seats _) = seats > 5
```

@ rules

The comparison already has the type `Bool`. An additional `if ... then True else False` is not necessary. For the number of characters of a text use `length`.

## Lists of own values
A list may contain values of all constructors, because they have the same type. A recursive function as in 2.2 can test each element with a function like `isLarge`.

```hs
largeOnes :: [Vehicle] -> [Vehicle]
largeOnes [] = []
largeOnes (v:vs)
  | isLarge v = v : largeOnes vs
  | otherwise = largeOnes vs
```

@ mixed

## Modelling step by step
Go from the text to the type and then to the functions.

#1. Give important simple types a name with `type`.
#2. Write one constructor for each kind of thing and list its fields with types in the given order.
#3. Add `deriving (Show)`.
#4. For each function, write one equation for each constructor.
#5. Name only the fields that the rule needs.
#6. Test one value of each form and values directly at the limit. "More than 20" does not include 20.
''',
  '3.2': r'''
## Binary tree
### Empty tree or node
A binary tree (Binärbaum) is either empty or a node (Knoten) with a value and two subtrees (Teilbäume). The definition is recursive, because the subtrees are trees again.

```hs
data Tree a
  = Empty
  | Node (Tree a) a (Tree a)
  deriving (Show)
```

@ node

### Parts of a tree
The top node is the root (Wurzel). The nodes directly below are its children (Kinder). A node without children is a leaf (Blatt).

@ t2

### Tree as a value
In Haskell a leaf is a node with two empty subtrees, for example `Node Empty 8 Empty`. A missing child must be written as `Empty`. Write the leaves first and then put them into their parent.

@ empty

## Tree traversal
### Three orders
A traversal (Traversierung) visits every node once and gives a list. The three orders differ only in when the root is visited. The left subtree always comes before the right one.

| Order | Sequence |
| Pre-order | root, left, right |
| In-order | left, root, right |
| Post-order | left, right, root |

The same rule applies again inside each subtree.

@ traversals

### Traversal as a recursion
An empty tree gives `[]`. For a node, the lists of both subtrees and the list with only the root are joined with `++`. The place of the root gives the order. For pre-order:

```hs
preOrder :: Tree a -> [a]
preOrder Empty        = []
preOrder (Node l x r) =
  [x] ++ preOrder l ++ preOrder r
```

## Binary search tree
### Smaller on the left, larger on the right
A binary search tree (binärer Suchbaum) is a sorted binary tree. For every node, all values in the left subtree are smaller and all values in the right subtree are larger.

@ t3

### Common mistake
It is not enough to compare each node with its children. The condition concerns the whole subtree.

@ trap

### Search tree and in-order list
In-order visits first all smaller values, then the root, then all larger ones. So a tree is a search tree exactly if its in-order list is strictly increasing.

$$! \text{search tree}\iff\text{in-order list strictly increasing} $$

@ flatten

## Sorted list
A list is strictly increasing (strikt aufsteigend) if each element is smaller than the next one. It is enough to compare neighbours. The pattern `(x:y:rest)` names the first two elements.

- An empty list and a list with one element are always sorted.
- Otherwise check the first pair and continue with the list that starts at the second element. If you removed both, the comparison between the pairs would be missing.

@ neighbours

## Function composition
The composition (Komposition) `f . g` joins two functions to a new one. First `g` is applied, then `f` to its result.

$$! (f\circ g)(x)=f(g(x)) $$

@ compose

The result type of `g` must fit the input type of `f`. The definition can be written without a parameter:

```hs
countNodes :: Tree a -> Int
countNodes = length . preOrder
```

## Working with a tree
Follow the structure of the type.

#1. Translate a drawing from the leaves to the root. Check that each node has exactly two subtrees.
#2. For a traversal, write the lists of the subtrees first and put them together in the given order.
#3. Check the search tree property with the in-order list, not only with the children.
#4. For a function on trees, write one equation for the empty tree and one for the node.
#5. Combine small functions with `.` and read the chain from right to left.
''',
  '3.3': r'''
## List comprehension
### Output, sources and conditions
A list comprehension (Listenkomprehension, Listenbeschreibung) describes a list like a set in mathematics. In front of the bar stands the output, behind it stand the sources and the conditions.

```text
[ output | generator, generator, guard ]
```

The set $\{2n\mid n\in\{1,2,3\}\}$ becomes `[2*n | n <- [1..3]]`. A list keeps the order and repeated values, a set does not.

@ parts

### Generator
A generator (Generator) `x <- list` takes the values from a list one after the other. For each value the output is calculated once.

@ one

### Range
`[a..b]` is the list of all whole numbers from `a` to `b`, with both ends. `[2,4..10]` has a step of 2. If the start is larger than the end, `[5..3]` is empty.

@ stepsof

## Several generators
### Every value meets every other
With two generators every value of the first meets every value of the second. The number of results is the product of both lengths.

@ allpairs

### Order of the generators
The last generator changes fastest. The first value stays fixed until the second list is finished. So swapping the generators gives the same elements in another order.

```ghci
ghci> [(x,y) | x <- [1,2], y <- "ab"]
[(1,'a'),(1,'b'),(2,'a'),(2,'b')]
ghci> [(x,y) | y <- "ab", x <- [1,2]]
[(1,'a'),(2,'a'),(1,'b'),(2,'b')]
```

@ generators

### Dependent generator
A later generator may use a variable of an earlier one. `y <- [1..x]` gives a list that grows with `x`. An earlier generator cannot use a later variable.

```ghci
ghci> [(x,y) | x <- [1..3], y <- [1..x]]
[(1,1),(2,1),(2,2),(3,1),(3,2),(3,3)]
```

@ triangle

## Guard in a list comprehension
### Letting values pass
A guard (Bedingung) lets only those values pass for which it is true. Several guards must all be true.

@ t2

### Remainder and divisibility
`mod a b` gives the remainder (Rest) of the division `a : b`. The number `a` is divisible by `b` exactly if the remainder is 0.

$$! b\text{ divides }a\iff a\;\text{mod}\;b=0 $$

```ghci
ghci> [n | n <- [1..20], n `mod` 7 == 0]
[7,14]
```

@ pattern

## Reading and writing a comprehension
For a given expression, work through the values. For a given list, look for its pattern.

#1. Let the first variable have its first value and run through the second generator completely.
#2. Drop the combinations that fail a guard.
#3. Calculate the output for each remaining one and keep the order.
#4. To write a comprehension, first decide what one element looks like: a number, a product or a pair.
#5. In a list of pairs, look at which part changes slowly. It belongs to the first generator.
#6. If the second part starts or ends at a different place each time, use a dependent generator.
''',
  '3.4': r'''
## Tasks for list comprehensions
### Change, select or combine
A list comprehension can change, select or combine values. Decide first which of these the task needs.

| Task | Tool |
| Change each element | Output expression |
| Select elements | Guard |
| Build pairs | Two generators |
| Find positions | `zip` with indices |

### Changing the elements
The generator takes the values from the parameter, and the output contains the calculation. The length stays the same.

```hs
halves :: [Int] -> [Int]
halves xs = [x `div` 2 | x <- xs]
```

@ half

### Selecting before changing
A guard tests the variable, not the output. So `[x + 1 | x <- xs, even x]` tests the old value `x`. If the condition concerns the new value, the calculation must appear in the guard too.

@ before

### Limits of a range
Every generator needs a finite range. Think about which numbers can lead to a permitted result. For squares below 50 the numbers up to 7 are enough, because $7^2=49$ and $8^2=64$.

$$! x^2\le m\iff x\le\sqrt{m}\quad(x\ge0) $$

A number with at most two digits is at most 99.

@ upto

## Divisor
A divisor (Teiler) of $n$ divides $n$ without a remainder. All positive divisors lie between 1 and $n$. Two conditions for the same number are written as two guards.

```hs
evenDivisors :: Int -> [Int]
evenDivisors n =
  [d | d <- [1..n], n `mod` d == 0, even d]
```

Be careful with the direction: `mod n d` asks whether `d` divides `n`, `mod d 2` asks something about `d` itself.

@ divisors

## Pairs with an order
Pairs with $x<y$ contain each combination only once. There are two equal ways.

- Take all pairs and add the guard `x < y`.
- Let the second generator begin behind the first value: `y <- [x+1..n]`.

The first number changes slowly, so its generator stands first.

@ smaller

## Position in a list
### Counting from 0
The position (Index) of an element is its distance from the beginning. Counting starts at 0.

@ positions

### Function zip
`zip` puts two lists together to a list of pairs. It ends with the shorter list.

@ t1

### Numbering the elements
`[0..]` is the infinite list of all indices. Because `zip` stops at the end of the shorter list, this is no problem.

```ghci
ghci> zip [0..] "cab"
[(0,'c'),(1,'a'),(2,'b')]
```

@ zipper

### Tuple pattern in a generator
A generator may take pairs apart: `(i, y) <- zip [0..] ys`. Then the guard can test the element and the output can return the index.

```hs
bigPositions :: [Int] -> [Int]
bigPositions xs =
  [i | (i, x) <- zip [0..] xs, x > 9]
```

Comparing with an element of any type needs `Eq a =>`.

@ index

## Writing the function
Fill in the three places one after the other.

#1. What does one element of the result look like? This is the output.
#2. Where do the values come from? These are the generators with suitable limits.
#3. Which values are allowed? These are the guards.
#4. Compare the order with the example of the task.
#5. Test an empty list or a small number.
''',
  '4.1': r'''
## Countdown problem
### Numbers and a target
Given are some numbers and a target. The countdown problem (Countdown-Problem) asks for all expressions that use these numbers and have the target as their value. The program tries out all possibilities (Brute Force).

@ search

### Types of the program
`Op` lists the arithmetic operations. `Expr` is a number or an operation with two expressions. The `Show` instances say how they are printed.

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

### Expression tree
An expression is a tree (Ausdrucksbaum). The numbers are leaves (`Val`), the operations are inner nodes (`App`).

@ t3

## Validity and evaluation
### Allowed operations
Not every operation is allowed for all numbers. Intermediate results must be positive whole numbers.

@ allowed

### Two separate functions
`valid` says whether an operation is allowed. `apply` calculates it. Because both have one equation for each operation, a new constructor needs a new equation in both.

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

### Evaluation with a list
`eval` returns a list. It contains the value if everything is valid, and it is empty if one step is not allowed. So the empty list means "no result".

```hs
eval :: Expr -> [Int]
eval (Val n) = [n | n > 0]
eval (App o l r) =
  [apply o x y | x <- eval l, y <- eval r,
                 valid o x y]
```

@ emptymeans

## Generating all expressions
### Choices of numbers, then trees
The program first makes all choices of numbers and then all trees for each choice.

@ splits

### Subsequences and permutations
`subs` gives all subsequences (Teilfolgen): each number is taken or left out. `perms` gives all permutations (Permutationen): all numbers in every order. `choices` combines both, so it gives every selection in every order.

@ choices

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

For $n$ numbers there are $n!$ permutations and $2^n$ subsequences. Only the permutations use every number exactly once.

### Splitting and combining
`split` cuts a list into two nonempty parts in all possible ways. `exprs` builds all expressions for both parts, and `combine` joins two of them with every operation in its list.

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

The result of `solutions` passes through this chain: `choices`, then `exprs`, then the test with `eval`. A change of the input lists changes which numbers are used.

@ cuts

## Adding an operation
### Places that must change
A new operation (neue Operation) affects every function that lists the operations.

| Place | Question |
| `Op` | What is the constructor called? |
| `Show` | Which sign is printed? |
| `valid` | For which numbers is it allowed? |
| `apply` | How is it calculated? |
| `combine` | Is it in the list of operations? |

If `combine` is forgotten, the program compiles, but the operation is never tried.

### Conditions for a power
In a power (Potenz) $x^y$ the number $x$ is the base (Basis) and $y$ the exponent (Exponent). Limits keep the numbers small. A condition "$y$ lies in $[a,b]$" includes both ends:

$$! a\le y\land y\le b $$

Order matters, because $2^3=8$ but $3^2=9$. So each order is an expression of its own.

## Changing a given program
Find the smallest place at which the change is possible.

#1. Follow the data through the program and note the type after each function.
#2. Decide which function makes the wrong selection. Replace only this one in a new function.
#3. For a new constructor, look for all functions with one equation for each constructor.
#4. Translate the words of the condition into comparisons joined with `&&`.
#5. Test a value at each limit and one directly outside.
''',
  '4.2': r'''
## Sorting
A sorting algorithm (Sortieralgorithmus) brings the elements of a list into order. The result contains the same elements, also repeated ones. Two methods are compared here.

## Insertion sort
### Sorting like cards in the hand
Insertion sort (Sortieren durch Einfügen) works like sorting cards in the hand. It takes one element after the other and puts it into the right place of a sorted list.

@ t4

### Sorted part
At any moment the sorted part (sortierter Teil) contains all elements taken so far. They are in order among each other, but later elements can still come between them.

@ partly

### Carrying out insertion sort
Write the sorted list after every step.

#1. Start with the empty list.
#2. Take the next element of the input from the left.
#3. Compare it with the sorted elements until the right place is found.
#4. Insert it there and write the whole sorted list.
#5. Stop when the input is empty. A list with $n$ elements needs $n$ insertions.

## Quicksort
### Smaller and larger than the pivot
Quicksort (Quicksort) divides the problem. It chooses one element, the pivot (Pivotelement), and separates the other ones into smaller and larger.

@ pivot

### Partition
In the partition (Aufteilung) each remaining element is compared once with the pivot. Smaller elements go to the left, larger or equal ones to the right. Inside both parts the old order stays.

@ partition

After the partition the pivot stands at its final place.

### Carrying out quicksort
Both parts are sorted in the same way.

#1. Choose the pivot by the given rule and remove it once.
#2. Write the left and the right list without sorting them.
#3. Repeat this for each part with more than one element.
#4. An empty list or a list with one element is finished.
#5. Join: sorted left part, pivot, sorted right part.

@ levels

## Effort
### Number of comparisons
The effort (Aufwand) is the number of comparisons. It depends not only on the length $n$, but also on the order of the input.

@ work

### Effort of insertion sort
The number of comparisons depends on how far each new element must move. This depends on the end at which the search begins. If it starts at the right end of the sorted part, an element that is larger than all others stays there after one comparison.

- Best case (günstigster Fall): about $n$ comparisons, because each element is already at its place.
- Worst case (ungünstigster Fall): each element passes all earlier ones.

$$! 1+2+\ldots+(n-1)=\frac{n(n-1)}{2} $$

A search from the left end turns the two cases around. So always say where the search begins.

@ passes

### Effort of quicksort
Quicksort is good if the pivot divides the list into two halves. Then there are only about $\log_2n$ levels with at most $n$ comparisons each.

It is bad if one side is always empty. Then the list becomes shorter by only one element, and there are $n$ levels.

@ balance

This happens if the pivot is always the smallest or the largest element of its part.

## Judging an input
Do not judge by feeling, but follow the first two steps.

#1. For insertion sort, count how many earlier elements each new element must pass.
#2. For quicksort, find the pivot by the rule and compare the sizes of both parts.
#3. Check whether the same thing happens again in the next step.
#4. Name the best and the worst list and give the reason.
''',
  '4.3': r'''
## Insertion sort in Haskell
### Two functions of insertion sort
Insertion sort consists of two functions. `insert` puts one element into a sorted list. `insertionSort` uses it for all elements.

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

### Function insert
The function relies on a list that is already sorted. It compares the new element with the head. If the element belongs in front, it stops. Otherwise it keeps the head and continues with the tail.

@ insert

### Function insertionSort
The tail is sorted first by the recursive call. Then the head is inserted. So the last element of the input is inserted first.

@ fromtheend

### Condition Ord
The comparisons need `Ord a =>` in the signature. Then numbers, characters and texts can be sorted with the same function.

## Order of the result
### Ascending and descending
In ascending order (aufsteigend) smaller elements come first. In descending order (absteigend) larger elements come first.

### Turning the order around
Only the comparison in `insert` decides about the order. If the new element should stand before a smaller one, the comparison sign must be turned around. The rest of the recursion stays the same.

@ turn

### Consistent functions
`insert` and `insertionSort` must use the same order. An `insert` for descending lists gives a wrong result on an ascending list, because it stops too early.

@ sameorder

### Equal elements
With `<=` or `>=` an equal element is placed in front of the other one. Both are kept, because every equation returns all elements.

@ equalkept

## Quicksort in Haskell
### Two comprehensions around the pivot
Quicksort needs a pivot, two list comprehensions and the operator `++`.

```hs
quickSort :: Ord a => [a] -> [a]
quickSort []     = []
quickSort (p:xs) =
  quickSort [x | x <- xs, x < p]
  ++ [p] ++
  quickSort [x | x <- xs, x >= p]
```

### Each element exactly once
The guards `x < p` and `x >= p` exclude each other and cover all cases. The pivot itself is not in `xs`. If it were tested again, the recursion would never end, because one part would not become smaller.

@ sides

### Another pivot
Any element may be the pivot (Pivotelement). Two things must change together: the pivot, and the list of the other elements.

@ lastpivot

### Last element of a list
`last` gives the last element and `init` everything before it. Both work only for a nonempty list.

@ last

```ghci
ghci> last [6,2,9]
9
ghci> init [6,2,9]
[6,2]
```

### Local names with where
`where` gives names to intermediate results. They can be used in the whole equation.

```hs
ends :: [Int] -> Int
ends xs = first + final
  where
    first = head xs
    final = last xs
```

## Changing a sorting function
Change one property and keep all others.

#1. Write the equation for the empty list first.
#2. Decide which part contains the property: the comparison, the pivot or the joining.
#3. Change it and check that the types still fit.
#4. Make sure that every element goes into exactly one part.
#5. Test with an unsorted list, a repeated element and the empty list.
''',
  '4.4': r'''
## Tree sort
### Insert, then read in order
Tree sort (Baumsortierung) sorts with the help of a binary search tree. All values are inserted into the tree. Then the in-order traversal reads them in ascending order.

@ steps

### Why it works
In a search tree all values on the left are smaller and all on the right are larger. In-order visits left, root, right, so it meets the values in their order.

@ leftrootright

## Tree with leaves
### Constructor for a leaf
A type can have a separate constructor for a leaf (Blatt). A leaf then needs no two empty subtrees. But without a constructor for the empty tree, there is no value to start with and no way to write a node with only one child.

@ leafnode

### Extended type
An extended type (erweiterter Datentyp) has three constructors: one for the empty tree, one for a leaf with a value and one for a node with a left tree, a value and a right tree. The names of constructors must be new, because one name can belong to only one type in a module.

### Three cases
Every function on this type needs three equations. If one is missing, the function is partial.

@ threeforms

## Inserting into a search tree
### Going down from the root
The insertion (Einfügen) goes down from the root and compares at each node. It returns a new tree.

### Insertion into an empty tree
The new value becomes a leaf.

@ newleaf

### Insertion into a leaf
A leaf has no place for a child. So it becomes a node. The old value stays at the node, the new value becomes a leaf on one side, and the other side is empty.

@ leaf

### Insertion into a node
Only one subtree changes. The value and the other subtree are copied unchanged into the new node.

@ onlyoneway

### Repeated values
Repeated values (doppelte Werte) must be kept when sorting. The task decides on which side equal values go. This side needs `<=` or `>=` in the condition. The same rule must hold in a leaf and in a node.

@ twice

## In-order traversal
The traversal has one equation for each constructor. The empty tree gives `[]`, a leaf gives a list with one value, and a node joins three lists with `++`.

@ reading

## Building the tree with foldr
### Fold with insert
`foldr f start list` applies `f` to each element and the result so far. If the start value is the empty tree and `f` inserts an element, the result is a tree with all values.

$$! \text{foldr}\;\text{insert}\;\text{empty}\;[a,b,c]=\text{insert}\,a\,(\text{insert}\,b\,(\text{insert}\,c\,\text{empty})) $$

The last element is inserted first and becomes the root. The shape of the tree depends on this, the sorted list does not.

@ fold

### Shape and effort
The shape (Form) of the tree depends on the order of the values. If they are already sorted, the tree becomes a chain, and each insertion passes all earlier values.

@ t0

## Writing tree sort
Build the program from small functions.

#1. Define the type with all three constructors.
#2. Write the insertion with one equation for each constructor.
#3. In the leaf and node cases, compare with the stored value and choose the side.
#4. Write the traversal for all three constructors.
#5. Fold the list with the insertion and the empty tree, then traverse the result.
#6. Test with a repeated value. The length of the list must stay the same.
''',
  '5.1': r'''
## String as a list
### List of characters
A string (Zeichenkette) is a list of characters: `String` is the same type as `[Char]`. So every list function and every list comprehension works for texts too.

@ letters

### Characters and strings
A single character stands in single quotes, `'a'`. A text stands in double quotes, `"a"`. `"no"` is a short form of `['n','o']`.

@ quotes

## Replacing characters
### Looking at each character
A new text can be made from an old one by looking at each character. A generator takes the characters in their order, and the output decides what appears.

@ starred

### Condition in the output
An `if` in the output (Ausgabe) replaces a character. A guard behind the generator would remove it. The text must keep its length here, so the condition belongs in the output.

@ mask

```hs
hideDigits :: String -> String
hideDigits text =
  [if c `elem` "0123456789" then '#' else c | c <- text]
```

```ghci
ghci> hideDigits "Room 12"
"Room ##"
```

@ replace

### Same type in both branches
Both results of the `if` are characters. So the replacement stands in single quotes. A string in double quotes would give a list of texts.

## Membership test
### Function elem
`elem x xs` checks whether `x` occurs in the list `xs` (Elementtest). The result is `True` or `False`. With backticks it can stand between both values:

```ghci
ghci> 'b' `elem` "abc"
True
```

@ search

### Order and repetitions
The test does not depend on the order or on repetitions in `xs`. If a letter occurs several times in the text, each of its positions is tested on its own. So all of them get the same answer.

@ eachplace

### Capital letters
`'A'` and `'a'` are different characters for Haskell.

## Writing a display function
A display function (Anzeigefunktion) shows only a part of the information.

#1. Decide which list gives the positions. The result has as many characters as this list.
#2. Write its generator behind the bar.
#3. Decide which test shows a character, and in which second list it searches.
#4. Write `if` test `then` character `else` replacement in front of the bar.
#5. Test the empty second list, a repeated letter and a complete text.
''',
  '5.2': r'''
## Testing a whole list
### One truth value for the whole list
Two predefined functions apply a predicate (Prädikat) to every element and combine the answers to a single truth value.

### Function all
`all p xs` is true if `p` is true for every element of `xs`. One failure is enough for the result `False`.

$$! \text{all}\;p\;xs\iff\forall x\in xs:\;p(x) $$

@ every

### Function any
`any p xs` is true if `p` is true for at least one element.

@ t1

```ghci
ghci> all even [2,4,7]
False
ghci> any even [1,3,4]
True
```

### Empty list
For the empty list `all` gives `True`, because there is no element that fails. `any` gives `False`, because there is no element that succeeds.

@ nothing

## Inclusion of two lists
### Condition for the first list
"All elements of the first list occur in the second" is a condition for each element of the first list. So `all` runs through the first list, and the predicate searches in the second.

@ inclusion

### Direction of the test
The two lists have different roles. If they are exchanged, the function asks another question: do all elements of the second list occur in the first? Additional elements of the second list must not disturb.

@ inside

### Repeated elements
A repeated element is tested several times against the same list. One occurrence in the second list is enough. Order and number do not matter.

## Function as an argument
### Predicate with one argument
The predicate for `all` must take exactly one argument. There are two short ways to write it.

### Lambda expression
`\x -> x > 5` is a function that is written directly at its place.

### Operator section
A section (Operatorabschnitt) fixes one side of an operator and leaves the other side open. `(> 5)` is the same as `\x -> x > 5`. The side matters: `(2 ^)` calculates $2^x$, `(^ 2)` calculates $x^2$.

A function in backticks can be used like an operator. Its section below divides the argument by 10.

```ghci
ghci> map (`div` 10) [37,52]
[3,5]
```

@ sections

## Finding the right test
Say the condition as a sentence that begins with "for all" or "there is".

#1. Choose `all` or `any`.
#2. Name the list whose elements are tested.
#3. Write the condition for one element `x`.
#4. Turn it into a predicate with a lambda expression or a section.
#5. Test a complete case, a case with one missing element and the empty list.
''',
  '5.3': r'''
## Interactive program
### Pure functions and actions
A normal Haskell function is pure (rein): the same input always gives the same result, and nothing else happens. Reading from the keyboard and printing are different. They are called actions (Aktionen).

@ pure

### IO action
A value of type `IO a` is an action. When it is carried out, it does something and then returns a value of type `a`.

| Action | Type | Effect |
| `getLine` | `IO String` | Reads one line |
| `putStrLn s` | `IO ()` | Prints a text and a new line |
| `putStr s` | `IO ()` | Prints a text without a new line |
| `return x` | `IO a` | Does nothing and returns `x` |

### Unit type
The unit type (Einheitstyp) `()` has only one value. `IO ()` means that only the effect matters.

## Sequence of actions
### Block with do
A `do` block carries out several actions one after the other. All lines begin in the same column.

@ lines

### Using the result of an action
`name <- action` carries out the action and gives its result a name. `let name = value` names a pure value without an action.

```hs
greet :: IO ()
greet = do
  name <- getLine
  putStrLn ("Hello " ++ name)
```

### Printing numbers
`putStrLn` accepts only a string. `show` turns a number into a text, and `++` joins the parts.

@ showit

### Choice between actions
In an `if` both branches must have the same type, here `IO ()`. If a branch has several actions, it needs its own `do`.

@ branch

## Loop by recursion
### Action that calls itself
Haskell has no loop command. An action calls itself again at the end (rekursive Schleife). The values that change are given as parameters.

@ again

### State
The state (Zustand) is everything that the next round must know. Variables cannot be changed in Haskell. So the next call simply gets new arguments, for example a longer list or a smaller number.

@ rounds

### Derived values
Not everything needs its own parameter. The number of rounds so far is the length of the list of inputs. The remaining number is the maximum minus this length. This works only if the maximum itself is not reduced.

$$! \text{remaining}=\text{maximum}-\text{length of the inputs} $$

@ length

### Order of the checks
Each round first tests whether the loop has to end. The order matters if both ends are possible at the same time. If somebody succeeds with the last attempt, success must be tested before the limit.

@ loop

## Writing a loop with a state
Plan one single round and assume that the next one works.

#1. List the values of the state and write the signature with the result `IO ()`.
#2. Print the current state with a pure function.
#3. Write the end conditions as nested `if` expressions, success first.
#4. In the last branch, read the input with `<-`.
#5. Call the action again with the changed state.
#6. Test the end in the first round, in the last round and after the limit.
''',
  '5.4': r'''
## Reading a line character by character
### Function getLine from getChar
The predefined `getLine` can be built from `getChar`, which reads one character (zeichenweises Einlesen). The line is read recursively.

```hs
myGetLine :: IO String
myGetLine = do
  c <- getChar
  if c == '\n'
    then return []
    else do
      cs <- myGetLine
      return (c : cs)
```

@ onebyone

### End of the input
The Enter key gives the character `'\n'` (Zeilenumbruch). It ends the input and is not part of the text. This is the base case: `return []` gives the empty text.

### Recursive case
For every other character, the rest of the line is read first. Then `c : cs` puts the character in front.

### Return in an action
`c : cs` is a pure list, but the block needs an action of type `IO String`. `return` turns the value into an action. It does not end the function as in other languages.

@ wrap

## Hidden input
### Switching off the echo
Normally the terminal shows each typed character at once. This is called echo (Echo). For a secret text it must be switched off.

@ echo

### Helper getCh
The given function reads one character without showing it. It switches the echo off, reads and switches it on again.

```hs
import System.IO

getCh :: IO Char
getCh = do
  hSetEcho stdin False
  c <- getChar
  hSetEcho stdin True
  return c
```

### Replacement on the screen
If the echo is off, the program itself decides what appears. After each character it can print another sign with `putStr`. The Enter key is not shown either, so the program must begin the new line itself.

@ stars

### Screen and result
What is printed and what is returned are two different things. The screen shows the replacement, the result contains the real characters.

@ screen

## Changing the reading function
Start from the recursive version and add the output.

#1. Replace the reading action by the one without echo.
#2. Treat the end first: print the line break and return the empty list.
#3. In the other case, print the replacement before the next character is read.
#4. Read the rest recursively and name it with `<-`.
#5. Return the character in front of the rest.
#6. Test an empty input and check the returned text, not only the screen.
''',
  '5.5': r'''
## Main action of a program
### Reading and handing over
A larger program consists of small functions. One main action (Hauptaktion) starts it. It reads the inputs and hands them over to the other functions.

@ start

### Tasks of the main action
- It prints what the user should enter.
- It reads the values one after the other and gives them names.
- It calls the loop with the start values.

It contains no rules of the game itself. So every part can be tested alone.

@ threejobs

## Reading a checked number
### Text before number
An input is always a text. Before it is used as a number it must be checked (Eingabeprüfung).

@ checkfirst

### Function read
`read` turns a text into a value. The type must be known, for example from the signature. A text that is not a number leads to an error.

```ghci
ghci> read "25" + 1
26
```

@ read

### Helper getNat
The given action `getNat` prints a text, reads a line and tests whether it contains only digits. If not, it asks again. Its type is `String -> IO Int`: the text is a parameter, the number is the result of the action.

@ t0

### Result of an action
The number is only available after `n <- getNat "..."`. `getNat "..."` itself is an action and not a number, so you cannot calculate with it directly.

## Start state
### Entered and fixed values
The start state (Anfangszustand) contains the values before the first round. Ask for each parameter of the loop whether the user enters it or whether it is fixed.

- An entered value comes from an action with `<-`.
- A fixed value stands directly in the call. If nothing has been entered yet, a list starts as `[]`.

@ where

### Order of the arguments
The arguments must have the order and the types of the signature of the loop. A swapped order is often found by the type checker, but not if two parameters have the same type.

## Writing the main action
Read the signatures of the finished parts first.

#1. Write the signature `IO ()`, because only the effect matters.
#2. Print a prompt before each input.
#3. Read the values with the suitable action and name them with `<-`.
#4. Call the loop as the last action with the start values.
#5. Test a normal run and an invalid number.
''',
  '5.6': r'''
## Changing the state
### Groups instead of characters
If the user may enter several characters in one round, the state must store groups instead of single characters. The type of the state changes from `[Char]` to `[String]`.

@ groups

### List of texts
A list of texts (Liste von Zeichenketten) has the type `[String]`, which is the same as `[[Char]]`. Each element is one input. Its length is the number of rounds, no matter how long the inputs are.

@ rounds

### Effect on other functions
Functions that expect a simple list of characters stay unchanged. The state is converted before they are called.

@ convert

## Joining lists
`concat` removes one level of brackets. It joins all inner lists (Verkettung) in their order.

$$! \text{concat}\;[xs,ys,zs]=xs\,{+\!\!+}\,ys\,{+\!\!+}\,zs $$

@ t1

```ghci
ghci> concat ["ab", "", "c"]
"abc"
```

## Accepting a whole group
### One wrong character is enough
A group is accepted only if every character fulfils the condition. One wrong character rejects the complete group. This is a test with `all` from 5.2.

@ group

### Accepted groups and all groups
Two different questions need two different lists.

- How many rounds were played? All inputs count, also the rejected ones.
- What is visible? Only the accepted inputs count.

So the state keeps every input, and a filter selects the accepted ones when they are needed. If rejected inputs were simply thrown away, the rounds could no longer be counted.

@ twolists

### Filtering whole texts
A predicate for a group has the type `String -> Bool`. In a list comprehension the guard tests the group `g`, not a single character.

```hs
shortOnes :: [String] -> [String]
shortOnes gs = [g | g <- gs, length g <= 3]
```

@ short

### Empty input
`all` is true for an empty text. An empty input is accepted, shows nothing new and still counts as a round.

## Extending the loop
Change only what the new type requires.

#1. Write the new signature and mark every place where the state is used.
#2. Define with `let` or `where` the list of accepted characters: filter the groups, then join them.
#3. Use this list for the display and for the test of completeness.
#4. Use the length of the complete state for the number of rounds.
#5. Read a whole line and add it as one element.
#6. Test an accepted group, a group with one wrong character and the whole word at once.
''',
};
