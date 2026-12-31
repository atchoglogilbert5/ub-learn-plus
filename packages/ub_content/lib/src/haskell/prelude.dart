// The functions that every program can use. Those with a body are written in Haskell itself.

/// Types of the functions that machine.dart runs.
const nativeTypes = r'''
seq :: a -> b -> b
($!) :: (a -> b) -> a -> b
error :: String -> a
undefined :: a
(+), (-), (*) :: Num a => a -> a -> a
negate, abs, signum :: Num a => a -> a
fromInteger :: Num a => Integer -> a
fromIntegral :: (Integral a, Num b) => a -> b
toInteger :: Integral a => a -> Integer
realToFrac :: (Real a, Fractional b) => a -> b
div, mod, quot, rem :: Integral a => a -> a -> a
(/) :: Fractional a => a -> a -> a
(^) :: (Num a, Integral b) => a -> b -> a
(^^) :: (Fractional a, Integral b) => a -> b -> a
(**), logBase :: Floating a => a -> a -> a
pi :: Floating a => a
sqrt, exp, log, sin, cos, tan :: Floating a => a -> a
truncate, round, floor, ceiling :: (RealFrac a, Integral b) => a -> b
(==), (/=) :: Eq a => a -> a -> Bool
(<), (<=), (>), (>=) :: Ord a => a -> a -> Bool
compare :: Ord a => a -> a -> Ordering
(&&), (||) :: Bool -> Bool -> Bool
length :: [a] -> Int
foldl, foldl' :: (b -> a -> b) -> b -> [a] -> b
sum, product :: Num a => [a] -> a
show :: Show a => a -> String
read :: Read a => String -> a
readMaybe :: Read a => String -> Maybe a
minBound, maxBound :: Bounded a => a
succ, pred :: Enum a => a -> a
fromEnum :: Enum a => a -> Int
toEnum :: Enum a => Int -> a
ord, digitToInt :: Char -> Int
chr, intToDigit :: Int -> Char
toUpper, toLower :: Char -> Char
isAlpha, isLetter, isUpper, isLower :: Char -> Bool
sortBy :: (a -> a -> Ordering) -> [a] -> [a]
fmap, (<$>) :: Functor f => (a -> b) -> f a -> f b
pure, return :: Monad m => a -> m a
(<*>) :: Applicative f => f (a -> b) -> f a -> f b
(>>=) :: Monad m => m a -> (a -> m b) -> m b
(<>) :: Semigroup a => a -> a -> a
mempty :: Monoid a => a
putStr, putStrLn :: String -> IO ()
putChar :: Char -> IO ()
print :: Show a => a -> IO ()
getLine, getContents :: IO String
getChar :: IO Char
stdin, stdout, stderr :: Handle
hFlush :: Handle -> IO ()
hSetBuffering :: Handle -> BufferMode -> IO ()
hSetEcho :: Handle -> Bool -> IO ()
''';

const preludeSource = r'''
data Bool = False | True deriving (Eq, Ord, Show, Read, Enum, Bounded)
data Ordering = LT | EQ | GT deriving (Eq, Ord, Show, Read, Enum, Bounded)
data Maybe a = Nothing | Just a deriving (Eq, Ord, Show, Read)
data Either a b = Left a | Right b deriving (Eq, Ord, Show, Read)
data Handle = Handle Int
data BufferMode = NoBuffering | LineBuffering | BlockBuffering (Maybe Int)
type String = [Char]
type FilePath = String
type Rational = Double

id :: a -> a
id x = x
const :: a -> b -> a
const x _ = x
(.) :: (b -> c) -> (a -> b) -> a -> c
f . g = \x -> f (g x)
flip :: (a -> b -> c) -> b -> a -> c
flip f x y = f y x
($) :: (a -> b) -> a -> b
f $ x = f x
(&) :: a -> (a -> b) -> b
x & f = f x
on :: (b -> b -> c) -> (a -> b) -> a -> a -> c
on op f x y = f x `op` f y
until :: (a -> Bool) -> (a -> a) -> a -> a
until p f x = if p x then x else until p f (f x)
asTypeOf :: a -> a -> a
asTypeOf x _ = x
not :: Bool -> Bool
not True = False
not False = True
otherwise :: Bool
otherwise = True
bool :: a -> a -> Bool -> a
bool no yes b = if b then yes else no
fst :: (a, b) -> a
fst (x, _) = x
snd :: (a, b) -> b
snd (_, y) = y
swap :: (a, b) -> (b, a)
swap (x, y) = (y, x)
curry :: ((a, b) -> c) -> a -> b -> c
curry f x y = f (x, y)
uncurry :: (a -> b -> c) -> (a, b) -> c
uncurry f (x, y) = f x y
max, min :: Ord a => a -> a -> a
max x y = if x <= y then y else x
min x y = if x <= y then x else y
comparing :: Ord b => (a -> b) -> a -> a -> Ordering
comparing f x y = compare (f x) (f y)
subtract :: Num a => a -> a -> a
subtract x y = y - x
even, odd :: Integral a => a -> Bool
even n = n `mod` 2 == 0
odd n = n `mod` 2 /= 0
gcd, lcm :: Integral a => a -> a -> a
gcd x y = go (abs x) (abs y) where { go a b = if b == 0 then a else go b (a `mod` b) }
lcm x y = if x == 0 || y == 0 then 0 else abs ((x `quot` gcd x y) * y)
divMod, quotRem :: Integral a => a -> a -> (a, a)
divMod x y = (x `div` y, x `mod` y)
quotRem x y = (x `quot` y, x `rem` y)
recip :: Fractional a => a -> a
recip x = 1 / x

maybe :: b -> (a -> b) -> Maybe a -> b
maybe d _ Nothing = d
maybe _ f (Just x) = f x
either :: (a -> c) -> (b -> c) -> Either a b -> c
either f _ (Left x) = f x
either _ g (Right y) = g y
fromMaybe :: a -> Maybe a -> a
fromMaybe d Nothing = d
fromMaybe _ (Just x) = x
fromJust :: Maybe a -> a
fromJust (Just x) = x
fromJust Nothing = error "Maybe.fromJust: Nothing"
isJust, isNothing :: Maybe a -> Bool
isJust (Just _) = True
isJust Nothing = False
isNothing = not . isJust
catMaybes :: [Maybe a] -> [a]
catMaybes ms = [x | Just x <- ms]
mapMaybe :: (a -> Maybe b) -> [a] -> [b]
mapMaybe f = catMaybes . map f
listToMaybe :: [a] -> Maybe a
listToMaybe [] = Nothing
listToMaybe (x:_) = Just x
maybeToList :: Maybe a -> [a]
maybeToList Nothing = []
maybeToList (Just x) = [x]

map :: (a -> b) -> [a] -> [b]
map _ [] = []
map f (x:xs) = f x : map f xs
(++) :: [a] -> [a] -> [a]
[] ++ ys = ys
(x:xs) ++ ys = x : (xs ++ ys)
filter :: (a -> Bool) -> [a] -> [a]
filter _ [] = []
filter p (x:xs) = if p x then x : filter p xs else filter p xs
head :: [a] -> a
head (x:_) = x
head [] = error "Prelude.head: empty list"
last :: [a] -> a
last [x] = x
last (_:xs) = last xs
last [] = error "Prelude.last: empty list"
tail :: [a] -> [a]
tail (_:xs) = xs
tail [] = error "Prelude.tail: empty list"
init :: [a] -> [a]
init [_] = []
init (x:xs) = x : init xs
init [] = error "Prelude.init: empty list"
uncons :: [a] -> Maybe (a, [a])
uncons [] = Nothing
uncons (x:xs) = Just (x, xs)
null :: [a] -> Bool
null [] = True
null _ = False
(!!) :: [a] -> Int -> a
xs !! n = if n < 0 then error "Prelude.!!: negative index" else go xs n
  where go [] _ = error "Prelude.!!: index too large"
        go (y:ys) i = if i == 0 then y else go ys (i - 1)
reverse :: [a] -> [a]
reverse = foldl (flip (:)) []
foldr :: (a -> b -> b) -> b -> [a] -> b
foldr _ v [] = v
foldr f v (x:xs) = f x (foldr f v xs)
foldr1, foldl1 :: (a -> a -> a) -> [a] -> a
foldr1 _ [x] = x
foldr1 f (x:xs) = f x (foldr1 f xs)
foldr1 _ [] = error "Prelude.foldr1: empty list"
foldl1 f (x:xs) = foldl f x xs
foldl1 _ [] = error "Prelude.foldl1: empty list"
and, or :: [Bool] -> Bool
and = foldr (&&) True
or = foldr (||) False
any, all :: (a -> Bool) -> [a] -> Bool
any p = or . map p
all p = and . map p
concat :: [[a]] -> [a]
concat = foldr (++) []
concatMap :: (a -> [b]) -> [a] -> [b]
concatMap f = concat . map f
maximum, minimum :: Ord a => [a] -> a
maximum [] = error "Prelude.maximum: empty list"
maximum xs = foldl1 max xs
minimum [] = error "Prelude.minimum: empty list"
minimum xs = foldl1 min xs
maximumBy, minimumBy :: (a -> a -> Ordering) -> [a] -> a
maximumBy cmp = foldl1 (\x y -> if cmp x y == GT then x else y)
minimumBy cmp = foldl1 (\x y -> if cmp x y == GT then y else x)
scanl :: (b -> a -> b) -> b -> [a] -> [b]
scanl f v xs = v : (case xs of { [] -> []; (y:ys) -> scanl f (f v y) ys })
scanl1 :: (a -> a -> a) -> [a] -> [a]
scanl1 _ [] = []
scanl1 f (x:xs) = scanl f x xs
scanr :: (a -> b -> b) -> b -> [a] -> [b]
scanr _ v [] = [v]
scanr f v (x:xs) = case scanr f v xs of { rs -> f x (head rs) : rs }
iterate :: (a -> a) -> a -> [a]
iterate f x = x : iterate f (f x)
repeat :: a -> [a]
repeat x = x : repeat x
replicate :: Int -> a -> [a]
replicate n x = if n <= 0 then [] else x : replicate (n - 1) x
cycle :: [a] -> [a]
cycle [] = error "Prelude.cycle: empty list"
cycle xs = xs ++ cycle xs
take, drop :: Int -> [a] -> [a]
take n xs = if n <= 0 then [] else case xs of { [] -> []; (y:ys) -> y : take (n - 1) ys }
drop n xs = if n <= 0 then xs else case xs of { [] -> []; (_:ys) -> drop (n - 1) ys }
splitAt :: Int -> [a] -> ([a], [a])
splitAt n xs = (take n xs, drop n xs)
takeWhile, dropWhile, dropWhileEnd :: (a -> Bool) -> [a] -> [a]
takeWhile _ [] = []
takeWhile p (x:xs) = if p x then x : takeWhile p xs else []
dropWhile _ [] = []
dropWhile p (x:xs) = if p x then dropWhile p xs else x : xs
dropWhileEnd p = foldr (\x xs -> if p x && null xs then [] else x : xs) []
span, break, partition :: (a -> Bool) -> [a] -> ([a], [a])
span _ [] = ([], [])
span p (x:xs) = if p x then (let (a, b) = span p xs in (x : a, b)) else ([], x : xs)
break p = span (not . p)
partition p xs = (filter p xs, filter (not . p) xs)
elem, notElem :: Eq a => a -> [a] -> Bool
elem _ [] = False
elem x (y:ys) = x == y || elem x ys
notElem x ys = not (elem x ys)
lookup :: Eq a => a -> [(a, b)] -> Maybe b
lookup _ [] = Nothing
lookup k ((a, b):rest) = if k == a then Just b else lookup k rest
zip :: [a] -> [b] -> [(a, b)]
zip = zipWith (,)
zip3 :: [a] -> [b] -> [c] -> [(a, b, c)]
zip3 = zipWith3 (,,)
zipWith :: (a -> b -> c) -> [a] -> [b] -> [c]
zipWith f (x:xs) (y:ys) = f x y : zipWith f xs ys
zipWith _ _ _ = []
zipWith3 :: (a -> b -> c -> d) -> [a] -> [b] -> [c] -> [d]
zipWith3 f (x:xs) (y:ys) (z:zs) = f x y z : zipWith3 f xs ys zs
zipWith3 _ _ _ _ = []
unzip :: [(a, b)] -> ([a], [b])
unzip ps = (map fst ps, map snd ps)
unzip3 :: [(a, b, c)] -> ([a], [b], [c])
unzip3 ps = ([x | (x, _, _) <- ps], [y | (_, y, _) <- ps], [z | (_, _, z) <- ps])
lines, words :: String -> [String]
lines "" = []
lines s = case break (== '\n') s of { (l, rest) -> l : (case rest of { [] -> []; (_:r) -> lines r }) }
words s = case dropWhile isSpace s of { "" -> []; t -> case break isSpace t of { (w, rest) -> w : words rest } }
unlines, unwords :: [String] -> String
unlines = concatMap (++ "\n")
unwords = intercalate " "

nub :: Eq a => [a] -> [a]
nub = nubBy (==)
nubBy :: (a -> a -> Bool) -> [a] -> [a]
nubBy _ [] = []
nubBy eq (x:xs) = x : nubBy eq (filter (not . eq x) xs)
delete :: Eq a => a -> [a] -> [a]
delete _ [] = []
delete x (y:ys) = if x == y then ys else y : delete x ys
(\\), union, intersect :: Eq a => [a] -> [a] -> [a]
xs \\ ys = foldl (flip delete) xs ys
union xs ys = xs ++ foldl (flip delete) (nub ys) xs
intersect xs ys = [x | x <- xs, x `elem` ys]
insert :: Ord a => a -> [a] -> [a]
insert = insertBy compare
insertBy :: (a -> a -> Ordering) -> a -> [a] -> [a]
insertBy _ x [] = [x]
insertBy cmp x (y:ys) = if cmp x y == GT then y : insertBy cmp x ys else x : y : ys
sort :: Ord a => [a] -> [a]
sort = sortBy compare
sortOn :: Ord b => (a -> b) -> [a] -> [a]
sortOn f = sortBy (comparing f)
group :: Eq a => [a] -> [[a]]
group = groupBy (==)
groupBy :: (a -> a -> Bool) -> [a] -> [[a]]
groupBy _ [] = []
groupBy eq (x:xs) = case span (eq x) xs of { (a, b) -> (x : a) : groupBy eq b }
intersperse :: a -> [a] -> [a]
intersperse _ [] = []
intersperse s (x:xs) = x : concatMap (\y -> [s, y]) xs
intercalate :: [a] -> [[a]] -> [a]
intercalate s = concat . intersperse s
transpose :: [[a]] -> [[a]]
transpose rows = case filter (not . null) rows of { [] -> []; rs -> map head rs : transpose (map tail rs) }
isPrefixOf, isSuffixOf, isInfixOf :: Eq a => [a] -> [a] -> Bool
isPrefixOf [] _ = True
isPrefixOf _ [] = False
isPrefixOf (x:xs) (y:ys) = x == y && isPrefixOf xs ys
isSuffixOf xs ys = isPrefixOf (reverse xs) (reverse ys)
isInfixOf xs ys = any (isPrefixOf xs) (tails ys)
inits, tails, subsequences, permutations :: [a] -> [[a]]
inits xs = [] : (case xs of { [] -> []; (y:ys) -> map (y :) (inits ys) })
tails xs = xs : (case xs of { [] -> []; (_:ys) -> tails ys })
subsequences [] = [[]]
subsequences xs = [] : go xs
  where go [] = []
        go (y:ys) = [y] : foldr (\s r -> s : (y : s) : r) [] (go ys)
permutations xs0 = xs0 : perms xs0 []
  where perms [] _ = []
        perms (t:ts) is = foldr interleave (perms ts (t:is)) (permutations is)
          where interleave xs r = let (_, zs) = interleave' id xs r in zs
                interleave' _ [] r = (ts, r)
                interleave' f (y:ys) r = let (us, zs) = interleave' (f . (y:)) ys r
                                         in (y:us, f (t:y:us) : zs)
find :: (a -> Bool) -> [a] -> Maybe a
find p = listToMaybe . filter p
findIndex :: (a -> Bool) -> [a] -> Maybe Int
findIndex p xs = listToMaybe [i | (i, x) <- zip [0..] xs, p x]
elemIndex :: Eq a => a -> [a] -> Maybe Int
elemIndex x = findIndex (== x)
elemIndices :: Eq a => a -> [a] -> [Int]
elemIndices x xs = [i | (i, y) <- zip [0..] xs, x == y]

isDigit, isSpace, isAlphaNum, isPunctuation :: Char -> Bool
isDigit c = c >= '0' && c <= '9'
isSpace c = c `elem` " \t\n\r\f\v"
isAlphaNum c = isAlpha c || isDigit c
isPunctuation c = c `elem` "!\"#%&'()*,-./:;?@[\\]_{}"

mconcat :: Monoid a => [a] -> a
mconcat [] = mempty
mconcat xs = foldr1 (<>) xs
(=<<) :: Monad m => (a -> m b) -> m a -> m b
f =<< m = m >>= f
(>>) :: Monad m => m a -> m b -> m b
m >> n = m >>= \_ -> n
(<$) :: Functor f => a -> f b -> f a
x <$ m = fmap (const x) m
void :: Functor f => f a -> f ()
void = fmap (const ())
mapM_, traverse_ :: Monad m => (a -> m b) -> [a] -> m ()
mapM_ f = foldr (\x r -> f x >> r) (return ())
traverse_ = mapM_
forM_, for_ :: Monad m => [a] -> (a -> m b) -> m ()
forM_ = flip mapM_
for_ = flip mapM_
mapM, traverse :: Monad m => (a -> m b) -> [a] -> m [b]
mapM _ [] = return []
mapM f (x:xs) = f x >>= \y -> mapM f xs >>= \ys -> return (y : ys)
traverse = mapM
forM :: Monad m => [a] -> (a -> m b) -> m [b]
forM = flip mapM
sequence :: Monad m => [m a] -> m [a]
sequence = mapM id
sequence_ :: Monad m => [m a] -> m ()
sequence_ = mapM_ id
when, unless :: Monad m => Bool -> m () -> m ()
when b m = if b then m else return ()
unless b m = if b then return () else m
forever :: Monad m => m a -> m b
forever m = m >> forever m
replicateM :: Monad m => Int -> m a -> m [a]
replicateM n m = sequence (replicate n m)
replicateM_ :: Monad m => Int -> m a -> m ()
replicateM_ n m = sequence_ (replicate n m)
foldM :: Monad m => (b -> a -> m b) -> b -> [a] -> m b
foldM _ v [] = return v
foldM f v (x:xs) = f v x >>= \w -> foldM f w xs
interact :: (String -> String) -> IO ()
interact f = getContents >>= \s -> putStr (f s)
readLn :: Read a => IO a
readLn = getLine >>= \s -> return (read s)
hPutStr, hPutStrLn :: Handle -> String -> IO ()
hPutStr _ = putStr
hPutStrLn _ = putStrLn
''';

/// The names that need an import, by module.
const moduleNames = {
  'Data.List': 'sort sortBy sortOn insert insertBy nub nubBy delete \\\\ union intersect group groupBy intersperse intercalate transpose '
    'isPrefixOf isSuffixOf isInfixOf inits tails subsequences permutations find findIndex elemIndex elemIndices partition foldl\' '
    'maximumBy minimumBy dropWhileEnd uncons',
  'Data.Char': 'ord chr digitToInt intToDigit toUpper toLower isAlpha isLetter isUpper isLower isDigit isSpace isAlphaNum isPunctuation',
  'Data.Maybe': 'fromMaybe fromJust isJust isNothing catMaybes mapMaybe listToMaybe maybeToList',
  'Data.Function': 'on &', 'Data.Ord': 'comparing', 'Data.Tuple': 'swap', 'Data.Bool': 'bool', 'Text.Read': 'readMaybe',
  'Data.Foldable': 'traverse_ for_',
  'Control.Monad': 'void forM forM_ when unless forever replicateM replicateM_ foldM',
  'System.IO': 'stdin stdout stderr hFlush hSetBuffering hSetEcho hPutStr hPutStrLn',
};
