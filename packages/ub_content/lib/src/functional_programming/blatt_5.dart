import '../script.dart';

final blatt5 = ScriptSheet('Interactive programs: Hangman', [
  lesson('5.1', 'Showing a text partly', general: r'''
## Pure and interactive functions

A larger program becomes simple if it is divided into two kinds of functions. Pure functions only calculate: the same input always gives the same output. Interactive functions read input and print text. This sheet builds the pure parts of a game first and connects them later.

## Strings are lists

A `String` is a list of characters, `[Char]`. Everything that works on lists works on texts too: `length`, `map`, `filter` and list comprehensions.

```ghci
ghci> ['h','i'] == "hi"
True
ghci> [c | c <- "a1b2", c > '9']
"ab"
```

## `if` inside a comprehension

Since `if` is an expression, it may stand in front of the bar of a comprehension. Then every element is replaced by one of two values, and the length of the list stays the same.

```ghci
ghci> [if x < 0 then 0 else x | x <- [3,-1,4]]
[3,0,4]
```

## Testing with `elem`

The function `elem` tests whether a value is contained in a list. In backquotes it reads like a sentence.

```ghci
ghci> 'a' `elem` "haskell"
True
```
''', example: (r'''
Replace every space in a text by an underscore.
''', r'''
```hs
underline :: String -> String
underline text =
  [if c == ' ' then '_' else c | c <- text]
```

```ghci
ghci> underline "a b c"
"a_b_c"
```
'''), targeted: r'''
A partly hidden word must keep its length, so that the player sees how many letters are missing. This is why a replacement is needed here and not a selection.

Go through the hidden word, not through the guessed letters. For each letter of the word, ask whether it is contained in the known letters. A letter that occurs twice is then uncovered at both places automatically.

Pay attention to the quotation marks: `'-'` is one character, `"-"` is a text with one character. All elements of a `String` must have the type `Char`, and so must both branches of the `if`.
''', approach: r'''
The result has as many characters as the word, so go through the word and replace, do not select. The decision for each character is an `if` in front of the bar, and `elem` tests whether it is in the list.
''', worked: (r'''
A phone number is to be shown partly. `mask :: String -> [Char] -> String` takes a text and a list of characters that must stay secret. It replaces the secret characters by `*` and leaves all others unchanged.
''', r'''
Step 1 — The result has the same length as the text, so the function replaces and does not select.

Step 2 — The generator runs over the text. One character of it is called `c`.

Step 3 — For each `c`, test whether it belongs to the secret characters. If it does, the star is used, otherwise the character itself.

Step 4 — Write this as a comprehension with `if` in front of the bar.

```hs
mask :: String -> [Char] -> String
mask text secret =
  [if c `elem` secret then '*' else c
    | c <- text]
```

Step 5 — Test a normal case, an empty list of secrets and an empty text.

```ghci
ghci> mask "0521-106" ['1','5']
"0*2*-*06"
ghci> mask "0521" []
"0521"
ghci> mask "" ['1']
""
```

Conclusion: running over the text guarantees the correct length and order. The second argument is only used for the test with `elem`.
'''), english: r'''
Implement the word-guessing game Hangman in Haskell. At the beginning a secret word and the maximum number of attempts are set. In every attempt one letter is guessed. Letters guessed correctly are uncovered, all others stay hidden. The game ends as soon as the whole word has been guessed or the maximum number of attempts has been reached.

Note: Use the attached file `uebung_05.hs` as your starting point. The helper functions `getCh` and `getNat` are already implemented. Add the missing functions and test your implementation in GHCi.

The following sample run shows one possible game.

```text
ghci> :load uebung_05.hs
[1 of 2] Compiling Main ( uebung_05.hs, interpreted )
Ok, one module loaded.
ghci> hangman
Gib ein geheimes Wort ein:
-------
Maximale Anzahl an Versuchen: 7

Spiel startet!
-------
Rate einen Buchstaben (7 Versuche uebrig): u
-------
Rate einen Buchstaben (6 Versuche uebrig): k
---k---
Rate einen Buchstaben (5 Versuche uebrig): l
---k-ll
Rate einen Buchstaben (4 Versuche uebrig): h
h--k-ll
Rate einen Buchstaben (3 Versuche uebrig): a
ha-k-ll
Rate einen Buchstaben (2 Versuche uebrig): s
hask-ll
Rate einen Buchstaben (1 Versuche uebrig): e
haskell
Gewonnen nach 7 Versuchen!
```

a) Implement the function `anzeige` that partly uncovers a secret word. Letters that have already been guessed are shown, all others are replaced by `-`. Use a list comprehension.

```given
anzeige :: String -> [Char] -> String
anzeige "haskell" ['s', 'l']  -- "--s--ll"
```
''', worksheet: ('Aufgabe 1 a)', r'''
Implementieren Sie das Wortratespiel Hangman in Haskell. Zu Beginn werden ein geheimes Wort und die maximale Anzahl an Versuchen festgelegt. In jedem Versuch wird ein Buchstabe geraten. Korrekt geratene Buchstaben werden aufgedeckt, alle anderen bleiben verdeckt. Das Spiel endet, sobald das Wort vollständig erraten oder die maximale Anzahl an Versuchen erreicht wurde.

Bearbeitungshinweis: Verwenden Sie die beigefügte Datei `uebung_05.hs` als Ausgangspunkt. Die Hilfsfunktionen `getCh` und `getNat` sind bereits implementiert. Ergänzen Sie die fehlenden Funktionen und testen Sie Ihre Implementierung in GHCi.

Der folgende Beispielablauf zeigt einen möglichen Spieldurchgang.

```text
ghci> :load uebung_05.hs
[1 of 2] Compiling Main ( uebung_05.hs, interpreted )
Ok, one module loaded.
ghci> hangman
Gib ein geheimes Wort ein:
-------
Maximale Anzahl an Versuchen: 7

Spiel startet!
-------
Rate einen Buchstaben (7 Versuche uebrig): u
-------
Rate einen Buchstaben (6 Versuche uebrig): k
---k---
Rate einen Buchstaben (5 Versuche uebrig): l
---k-ll
Rate einen Buchstaben (4 Versuche uebrig): h
h--k-ll
Rate einen Buchstaben (3 Versuche uebrig): a
ha-k-ll
Rate einen Buchstaben (2 Versuche uebrig): s
hask-ll
Rate einen Buchstaben (1 Versuche uebrig): e
haskell
Gewonnen nach 7 Versuchen!
```

a) Implementieren Sie die Funktion `anzeige`, die ein geheimes Wort teilweise aufdeckt. Bereits geratene Buchstaben werden angezeigt, alle übrigen durch `-` ersetzt. Verwenden Sie eine Listenbeschreibung.

```given
anzeige :: String -> [Char] -> String
anzeige "haskell" ['s', 'l']  -- "--s--ll"
```
''')),

  lesson('5.2', 'Testing all elements', general: r'''
## `all` and `any`

A predicate is a function with the result `Bool`. Two functions of the standard library apply a predicate to a whole list:

```hs
all :: (a -> Bool) -> [a] -> Bool
all p xs = and [p x | x <- xs]

any :: (a -> Bool) -> [a] -> Bool
any p xs = or [p x | x <- xs]
```

`all` corresponds to $\forall$ and `any` to $\exists$. Both are higher-order functions, because their first argument is a function.

```ghci
ghci> all even [2,4,6]
True
ghci> any even [1,3,5]
False
```

## Sections

The predicate is often created on the spot. A section is an operator with one missing argument: `(> 3)` is the function $\lambda x\to x>3$. Backquotes work too: ``(`elem` xs)`` is the function that tests whether its argument is contained in `xs`.

```ghci
ghci> all (> 3) [4,5]
True
ghci> map (`elem` "abc") "cat"
[True,True,False]
```
''', example: (r'''
Check whether a text consists only of digits.
''', r'''
The module `Data.Char` provides the predicate `isDigit`.

```hs
import Data.Char (isDigit)

onlyDigits :: String -> Bool
onlyDigits = all isDigit
```

```ghci
ghci> onlyDigits "2026"
True
ghci> onlyDigits "20a"
False
```
'''), targeted: r'''
"Everything has been found" is a statement about every element of the list that has to be found. So `all` runs over this list, and the predicate asks whether the element is contained in the other list.

Do not exchange the two lists. "All letters of the word have been guessed" is different from "all guessed letters occur in the word". Wrong guesses make the second statement false, even if the word is complete.

A comparison such as `word == guessed` does not work either: the guessed letters have a different order and contain no repetitions.
''', approach: r'''
Say the condition as a sentence that begins with "every" or "at least one". "Every" becomes `all`, "at least one" becomes `any`. Behind it stands the list that the sentence is about, and the test for one element is a function with `elem`.
''', worked: (r'''
For a recipe there is a list of required ingredients. `canCook :: [String] -> [String] -> Bool` checks whether all of them are in the kitchen. Additional things in the kitchen do not matter.
''', r'''
Step 1 — Write the statement precisely: for every required ingredient, it is contained in the kitchen list.

$$ \forall i\in\text{recipe}:\; i\in\text{kitchen} $$

Step 2 — "For every" becomes `all`. The list behind it is the recipe.

Step 3 — The predicate takes one ingredient `i` and tests whether it is in the kitchen: ``\i -> i `elem` kitchen``.

Step 4 — As a section this becomes shorter.

```hs
canCook :: [String] -> [String] -> Bool
canCook recipe kitchen =
  all (`elem` kitchen) recipe
```

Step 5 — Test it with additional things, with a missing ingredient, and with an empty recipe.

```ghci
ghci> canCook ["egg"] ["milk","egg"]
True
ghci> canCook ["egg","salt"] ["milk","egg"]
False
ghci> canCook [] ["milk"]
True
```

Conclusion: the list that must be complete stands behind `all`, the list in which you search stands behind `elem`. Duplicates and order play no role.
'''), english: r'''
b) Implement the function `fertig` that checks whether all letters of the secret word have already been guessed. Use a predefined list function for this.

```given
fertig :: String -> [Char] -> Bool
fertig "test" ['t','e','s']  -- True
```
''', worksheet: ('Aufgabe 1 b)', r'''
b) Implementieren Sie die Funktion `fertig`, die überprüft, ob alle Buchstaben des geheimen Wortes bereits erraten wurden. Verwenden Sie dafür eine vordefinierte Listenfunktion.

```given
fertig :: String -> [Char] -> Bool
fertig "test" ['t','e','s']  -- True
```
''')),

  lesson('5.3', 'IO actions and the game loop', general: r'''
## Actions and their types

A pure function cannot read from the keyboard, because its result would then change from call to call. Haskell separates such actions by their type: a value of type `IO a` is an action that does something and then returns a value of type `a`.

| Action | Type |
| `getLine` | `IO String` |
| `putStrLn text` | `IO ()` |
| `putStr text` | `IO ()` |
| `return x` | `IO a` if `x` has type `a` |

## The type `()`

The type `()` has only one value, also written `()`. `IO ()` therefore means: only the effect is important, there is no interesting result.

## `do` blocks

A `do` block carries out several actions one after the other. With `x <- action` the result of an action gets a name. With `let` you name an ordinary value.

```hs
greet :: IO ()
greet = do
  putStr "Name: "
  name <- getLine
  let n = length name
  putStrLn ("Hello " ++ name)
  putStrLn ("Letters: " ++ show n)
```

```text
ghci> greet
Name: Ada
Hello Ada
Letters: 3
```

All lines of a block must start in the same column. `show` turns a number into text, because `++` only joins lists.
''', example: (r'''
Write an action that keeps reading lines until an empty line is entered, and then prints how many there were.
''', r'''
There is no loop. The action calls itself, and the changing state is passed on as a parameter.

```hs
countLines :: Int -> IO ()
countLines n = do
  line <- getLine
  if line == ""
    then putStrLn (show n ++ " lines")
    else countLines (n + 1)
```
'''), targeted: r'''
A game loop is a recursive action. Its parameters are the state of the game: everything that must be known at the beginning of a round. What changes, such as the list of guesses, is passed on in a new form with the recursive call.

Things that can be calculated do not need their own parameter. If all previous guesses are stored in a list, the number of attempts is its `length`.

Plan one round before writing it: print the state, test for the end, otherwise ask, read and continue. The order of the tests is important. If the last allowed attempt completes the game, the player has won. So test for victory first and only then for the limit.

Every branch of an `if` in a `do` block must be an action of the same type. If a branch consists of several actions, it needs its own `do`.

```text
if won
  then putStrLn "..."
  else if limitReached
    then putStrLn "..."
    else do
      ...
      loop newState
```

One letter can be read as a text with `getLine`; its first character is then taken with a pattern or with `head`. `getChar` reads one character immediately, but the Enter key that follows remains in the input as an additional character.
''', approach: r'''
List what must be remembered between two rounds: these are the parameters. In each round first show the state, then test for victory, then for defeat, and otherwise read an input and call the function again with the changed state.
''', worked: (r'''
Write a guessing game for numbers: `play :: Int -> [Int] -> Int -> IO ()` takes the secret number, the guesses so far and the maximum number of attempts. In each round it shows the previous guesses, checks for victory, checks the limit, and otherwise reads the next guess.
''', r'''
Step 1 — Determine the state. The secret number and the limit stay the same, the list of guesses grows. The number of attempts is `length guesses`.

Step 2 — Start the round with the display. `show` works for whole lists.

Step 3 — Victory: the secret number is in the list of guesses. The message contains the number of attempts.

Step 4 — Defeat: the number of attempts has reached the limit. This test comes second, so that a correct last guess counts.

Step 5 — Otherwise print the remaining attempts, read a line and call `play` again with a longer list. `read` turns the text into a number.

```hs
play :: Int -> [Int] -> Int -> IO ()
play secret guesses limit = do
  putStrLn ("Guesses: " ++ show guesses)
  let used = length guesses
  if secret `elem` guesses
    then putStrLn
      ("Won after " ++ show used ++ " attempts!")
    else if used >= limit
      then putStrLn
        ("Lost! It was " ++ show secret)
      else do
        putStr ("Your guess ("
          ++ show (limit - used) ++ " left): ")
        line <- getLine
        let new = read line
        play secret (guesses ++ [new]) limit
```

Step 6 — Check one run. The third guess is the last one allowed, and it still wins.

```text
ghci> play 7 [] 3
Guesses: []
Your guess (3 left): 4
Guesses: [4]
Your guess (2 left): 9
Guesses: [4,9]
Your guess (1 left): 7
Guesses: [4,9,7]
Won after 3 attempts!
```

Conclusion: the loop is recursion with the state as parameters. Displaying first and testing afterwards means that the final state is always shown before the message.
'''), english: r'''
c) Implement the recursive game loop `spiel`. The function receives the secret word, the letters guessed so far and the maximum number of attempts. In every call:

(1) the current state of the game is printed with `anzeige`,

(2) if the whole word has been guessed, a winning message with the number of attempts appears,

(3) if the limit of attempts has been reached, a losing message with the secret word appears,

(4) otherwise the number of remaining attempts is shown, a letter is read and the game continues recursively.

Every guessed letter counts as one attempt.

```given
spiel :: String -> [Char] -> Int -> IO ()
```
''', worksheet: ('Aufgabe 1 c)', r'''
c) Implementieren Sie die rekursive Spielschleife `spiel`. Die Funktion erhält das geheime Wort, die bisher geratenen Buchstaben und die maximale Anzahl an Versuchen. Bei jedem Aufruf soll:

(1) der aktuelle Spielstand mit `anzeige` ausgegeben werden,

(2) bei vollständig erratenem Wort eine Gewinnmeldung mit der Anzahl der Versuche erscheinen,

(3) bei erreichter Versuchsgrenze eine Verlustmeldung mit dem geheimen Wort erscheinen,

(4) andernfalls die Anzahl verbleibender Versuche angezeigt, ein Buchstabe eingelesen und das Spiel rekursiv fortgesetzt werden.

Jeder geratene Buchstabe zählt als ein Versuch.

```given
spiel :: String -> [Char] -> Int -> IO ()
```
''')),

  lesson('5.4', 'Reading characters one by one', general: r'''
## Switching off the echo

When you type, the terminal shows each character. This is called echo. For a password or a secret word the echo has to be switched off. The module `System.IO` offers `hSetEcho` for the standard input `stdin`.

```hs
import System.IO

getCh :: IO Char
getCh = do
  hSetEcho stdin False
  c <- getChar
  hSetEcho stdin True
  return c
```

`getCh` reads one character without showing it. The last line makes the character the result of the whole action, which is why the type is `IO Char`.

## Reading a line with recursion

A whole line can be read with recursion. It follows the structure of a list: Enter is the empty list, every other character comes in front of the rest of the line.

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

## The Enter key

The character `'\n'` stands for the Enter key. It is one character, although two signs are written.
''', example: (r'''
How is the input "ab" followed by Enter processed by `myGetLine`?
''', r'''
The first call reads `'a'` and calls itself. The second one reads `'b'` and calls itself. The third one reads Enter and returns `[]`.

On the way back the results are put together: `'b' : []` is "b", then `'a' : "b"` is "ab".
'''), targeted: r'''
The recursive structure of `myGetLine` can be used for many variants. Three places can be changed: how a character is read, what happens with it on the screen, and what is returned.

If a character is read without echo, the program itself decides what appears. `putChar` prints a single character, `putStrLn ""` or `putChar '\n'` starts a new line.

The replacement on the screen and the returned text are independent of each other. A printed sign does not have to be the character that is stored.

Do not forget the case of Enter: since the echo is off, not even the line break is shown. It has to be printed by the program, otherwise the next output appears in the same line.
''', approach: r'''
Read one character and distinguish two cases. Enter: print the line break and return the empty text. Every other character: print the replacement, read the rest with the same function, and return the character in front of the rest.
''', worked: (r'''
Write `loudLine :: IO String`. It reads a line without echo and shows every character as a capital letter, but returns the text as it was typed.
''', r'''
Step 1 — Read one character with `getCh`, so that the terminal itself shows nothing.

Step 2 — If it is Enter, print the line break and return the empty text.

Step 3 — Otherwise print the capital letter. `toUpper` from `Data.Char` leaves characters without a capital form unchanged.

Step 4 — Read the rest of the line recursively and name it `cs`.

Step 5 — Return the original character in front of the rest.

```hs
import Data.Char (toUpper)

loudLine :: IO String
loudLine = do
  c <- getCh
  if c == '\n'
    then do
      putChar '\n'
      return []
    else do
      putChar (toUpper c)
      cs <- loudLine
      return (c : cs)
```

```text
ghci> loudLine
HASKELL
"haskell"
```

Conclusion: the screen shows capital letters, the result keeps the small ones. Printing happens before the recursive call, so each character appears immediately after it has been typed.
'''), english: r'''
d) Implement the function `sgetLine` that reads a string without showing the characters that are typed. Instead, a `-` should be printed for every character. Use the helper function `getCh` provided, which reads a character without printing it directly. The input ends with the Enter key.

```given
sgetLine :: IO String
```
''', worksheet: ('Aufgabe 1 d)', r'''
d) Implementieren Sie die Funktion `sgetLine`, die eine Zeichenkette einliest, ohne die eingegebenen Zeichen anzuzeigen. Stattdessen soll für jedes Zeichen ein `-` ausgegeben werden. Verwenden Sie die bereitgestellte Hilfsfunktion `getCh`, die ein Zeichen ohne direkte Ausgabe einliest. Die Eingabe endet mit der Eingabetaste.

```given
sgetLine :: IO String
```
''')),

  lesson('5.5', 'Connecting the parts of a program', general: r'''
## The main function

The last function of an interactive program is usually short. It asks for the settings, prepares the first state and starts the loop.

## Checking the input

Input from a user can be wrong. `read "abc"` stops the program with an error, therefore a careful program checks the text first and asks again if necessary. A helper of this kind is `getNat`, which reads a natural number:

```hs
import Data.Char (isDigit)

getNat :: String -> IO Int
getNat prompt = do
  putStr prompt
  text <- getLine
  if text /= "" && all isDigit text
    then return (read text)
    else do
      putStrLn "Please enter a number."
      getNat prompt
```

This version takes the question as an argument. The version in your exercise file may have a different type, so look at its signature first.

## Buffering

In a compiled program, text printed with `putStr` can stay in a buffer until a line is complete. `hSetBuffering stdout NoBuffering` from `System.IO` switches this off. In GHCi it is usually not necessary.
''', example: (r'''
What does `getNat` do if the user enters `x7`, then an empty line and then `12`?
''', r'''
The first two inputs fail the test, and each time the action calls itself. The third input is converted.

```text
ghci> getNat "Number: "
Number: x7
Please enter a number.
Number: 
Please enter a number.
Number: 12
12
```
'''), targeted: r'''
Look at the types of the parts and decide how the result of each one is used:

| Part | Type | Use |
| read a text | `IO String` | name it with `<-` |
| read a number | `IO Int` | name it with `<-` |
| start the loop | `IO ()` | last line of the block |

The values that were read are passed to the loop as ordinary arguments. The state that grows during the game begins empty: at the start nothing has been guessed yet, so this argument is `[]`.

The last line of a `do` block determines its type. If the loop has the type `IO ()`, the whole action has it too, and no `return` is needed.
''', approach: r'''
Write the steps in the order in which the user sees them. Steps with a result that you need later get a name with `<-`. At the end call the loop with the state at the beginning: nothing has been guessed yet.
''', worked: (r'''
Complete the guessing game for numbers from section 5.3. `startGame :: IO ()` asks for the secret number and for the maximum number of attempts, prints a line and starts `play`.
''', r'''
Step 1 — List the steps: read the secret number, read the limit, print a message, start the loop.

Step 2 — Both numbers come from `getNat`, so both lines use `<-`.

Step 3 — A message is only an effect. It needs no name.

Step 4 — `play` expects the secret number, the guesses so far and the limit. No guess has been made, so the list is `[]`.

Step 5 — Write the block in this order.

```text
startGame :: IO ()
startGame = do
  secret <- getNat "Secret number: "
  limit  <- getNat "Attempts: "
  putStrLn "The game begins!"
  play secret [] limit
```

```text
ghci> startGame
Secret number: 7
Attempts: 3
The game begins!
Guesses: []
Your guess (3 left):
```

Conclusion: the starting action contains no game rules. Those are in `play` and in the pure functions, which can be tested without any input.
'''), english: r'''
e) Implement the function `hangman` that starts the game. It should:

(1) read the secret word with `sgetLine`,

(2) read the maximum number of attempts with `getNat`,

(3) start the game with `spiel`.

```given
hangman :: IO ()
```
''', worksheet: ('Aufgabe 1 e)', r'''
e) Implementieren Sie die Funktion `hangman`, die das Spiel startet. Sie soll:

(1) das geheime Wort mithilfe von `sgetLine` einlesen,

(2) die maximale Anzahl an Versuchen mithilfe von `getNat` einlesen,

(3) das Spiel mit `spiel` starten.

```given
hangman :: IO ()
```
''')),

  lesson('5.6', 'Changing the state of the loop', general: r'''
## What the state must contain

If a program is to be extended, first ask which information the state must contain. Often a different type for the state is enough, and the pure functions can stay as they are.

## A list of inputs

A list of texts, `[String]`, keeps the single inputs separate. If only the characters matter, `concat` joins them into one text:

```ghci
ghci> concat ["ab", "c", "de"]
"abcde"
ghci> length ["ab", "c", "de"]
3
```

So one list answers two questions: its length is the number of inputs, its joined form contains all characters.

## Filtering before joining

A selection can take place before joining. `filter` keeps only those inputs that satisfy a condition:

```ghci
ghci> filter (all (> 'b')) ["cd", "ax", "e"]
["cd","e"]
ghci> concat (filter (all (> 'b')) ["cd", "ax"])
"cd"
```

## Store little, calculate the rest

Because the state is only stored and everything else is calculated from it, no information can contradict another one.
''', example: (r'''
From a list of texts, calculate how many there are and how many different characters occur in them.
''', r'''
`nub` from `Data.List` removes repetitions.

```hs
import Data.List (nub)

summary :: [String] -> (Int, Int)
summary ts =
  (length ts, length (nub (concat ts)))
```

```ghci
ghci> summary ["abc", "ca", "d"]
(3,4)
```
'''), targeted: r'''
Separate the two questions of a round. The number of attempts comes from the complete list of inputs. What is uncovered comes only from the inputs that are accepted.

An input is accepted if all of its characters occur in the hidden word. This is again a statement with `all` and `elem`, this time about the input and not about the word.

From the accepted inputs you get a list of characters with `concat`. This is exactly the form that the existing functions for display and for the final test expect. That is why they do not have to be changed.

The whole word in one attempt is not a special case: it is an input whose characters all occur in the word, and together they uncover everything.

An empty input is accepted by `all`, uncovers nothing and still counts as an attempt. If this is not wanted, test for it separately.
''', approach: r'''
Change the state first: one input is now a text, so the inputs are a list of texts. Then calculate from it which letters are visible: keep only the inputs that are completely correct and join them. The number of attempts stays the length of the list.
''', worked: (r'''
In a number game several numbers may be named in one attempt. They only count if all of them belong to the secret set. Write `hits :: [Int] -> [[Int]] -> [Int]` for the numbers found so far, and `playSet :: [Int] -> [[Int]] -> Int -> IO ()` for the loop.
''', r'''
Step 1 — The state is a list of inputs, and each input is a list of numbers. The type is `[[Int]]`.

Step 2 — One input is accepted if all of its numbers are in the secret set: ``all (`elem` secret)``.

Step 3 — `hits` keeps the accepted inputs and joins them.

```hs
hits :: [Int] -> [[Int]] -> [Int]
hits secret tries =
  concat (filter (all (`elem` secret)) tries)
```

```ghci
ghci> hits [2,5,9] [[2,5],[9,1]]
[2,5]
ghci> hits [2,5,9] [[2,5],[9,1],[9]]
[2,5,9]
```

Step 4 — In the loop, give the found numbers a name. The game is won if every secret number is among them. The number of attempts is the length of the complete list `tries`, including the rejected inputs.

Step 5 — Read the next input and append it as one element. `words` splits a line at the spaces, and `map read` turns the parts into numbers.

```hs
playSet :: [Int] -> [[Int]] -> Int -> IO ()
playSet secret tries limit = do
  let found = hits secret tries
      used  = length tries
  putStrLn ("Found: " ++ show found)
  if all (`elem` found) secret
    then putStrLn
      ("Won after " ++ show used ++ " attempts!")
    else if used >= limit
      then putStrLn
        ("Lost! It was " ++ show secret)
      else do
        putStr (show (limit - used) ++ " left: ")
        line <- getLine
        let new = map read (words line)
        playSet secret (tries ++ [new]) limit
```

```text
ghci> playSet [2,5,9] [] 4
Found: []
4 left: 2 5
Found: [2,5]
3 left: 9 1
Found: [2,5]
2 left: 9
Found: [2,5,9]
Won after 3 attempts!
```

Conclusion: the second input contained a correct number, but because of the 1 nothing was uncovered and an attempt was lost. Only the calculation of `found` is new compared with the simple loop.
'''), english: r'''
f) Bonus task: Extend `spiel` so that several letters can be guessed at the same time in one attempt. The letters are only uncovered if all letters entered occur in the secret word. Otherwise the state of the game stays unchanged.

Letters that are already uncovered stay visible. Every input counts as exactly one attempt, no matter how long it is. It should also be possible to guess the whole word in one attempt.

Change only `spiel` for this. Store the inputs so far as a list of strings and use `getLine` to read them.

```given
spiel :: String -> [String] -> Int -> IO ()
```

Example for the secret word `haskell`:

```text
Eingabe: has    Anzeige: has----
Eingabe: kil    Anzeige: has----
Eingabe: kel    Anzeige: haskell
```
''', worksheet: ('Aufgabe 1 f) – Zusatzaufgabe', r'''
f) Zusatzaufgabe: Erweitern Sie `spiel` so, dass in einem Versuch mehrere Buchstaben gleichzeitig geraten werden können. Die Buchstaben werden nur dann aufgedeckt, wenn alle eingegebenen Buchstaben im geheimen Wort vorkommen. Andernfalls bleibt der Spielstand unverändert.

Bereits aufgedeckte Buchstaben bleiben sichtbar. Jede Eingabe zählt unabhängig von ihrer Länge als genau ein Versuch. Es soll auch möglich sein, das gesamte Wort in einem Versuch zu erraten.

Passen Sie hierfür ausschließlich `spiel` an. Speichern Sie die bisherigen Eingaben als Liste von Zeichenketten und verwenden Sie `getLine` zum Einlesen.

```given
spiel :: String -> [String] -> Int -> IO ()
```

Beispiel für das geheime Wort `haskell`:

```text
Eingabe: has    Anzeige: has----
Eingabe: kil    Anzeige: has----
Eingabe: kel    Anzeige: haskell
```
''')),
]);
