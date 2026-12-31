/// The general theory: for each exercise only the concepts that are new in it, and all of them.
/// What an earlier exercise has already introduced is not explained again.
const mathsTheory = <String, String>{
  '5.4': r'''
## Ring
A ring (Ring) $(R,+,\cdot)$ is a set with two operations. The first one is called addition and the second one multiplication, even if they are really other operations, such as $\max$ and $+$. Three things must hold:
- $(R,+)$ is an abelian group (abelsche Gruppe). That is a group in which $a+b=b+a$.
- Multiplication is associative: $(a\cdot b)\cdot c=a\cdot (b\cdot c)$.
- The distributive laws (Distributivgesetze) hold:

$$ a\cdot(b+c)=a\cdot b+a\cdot c,\quad (a+b)\cdot c=a\cdot c+b\cdot c $$

## Neutral elements and additive inverse
The additive neutral element is called $0$. The additive inverse of $a$ is called $-a$.

$$ a+0=a,\quad a+(-a)=0 $$

The multiplicative neutral element is called $1$. A ring does not need to have one.

$$ a\cdot 1=1\cdot a=a $$

## Field
A field (Körper) is a ring in which you can also divide. Its multiplication is commutative, it has a $1\ne 0$, and every element except $0$ has a multiplicative inverse:

$$ a\ne 0\Rightarrow a\cdot a^{-1}=1 $$

| You need | Ring | Field |
| $+$ is an abelian group | yes | yes |
| $\cdot$ is associative | yes | yes |
| Distributive laws | yes | yes |
| $a\cdot b=b\cdot a$ | no | yes |
| There is a $1$ | no | yes |
| $a^{-1}$ for all $a\ne 0$ | no | yes |
''',
  '9.4': r'''
## Change-of-basis matrix
The change-of-basis matrix (Basiswechselmatrix) $P$ from $B$ to $E$ has the vectors of $B$ as its columns. It turns the coordinates of $u$ in $B$ into its standard coordinates:

$$ u=P\,[u]_B $$

## Identity matrix
The identity matrix (Einheitsmatrix) $I$ has $1$ on the diagonal and $0$ everywhere else. It changes nothing: $Iu=u$.

$$ I=\begin{pmatrix}1&0\\0&1\end{pmatrix} $$

## Inverse matrix
The inverse matrix (inverse Matrix) $A^{-1}$ undoes what $A$ does. Together they give the identity matrix:

$$ A^{-1}A=AA^{-1}=I $$

## Determinant
The determinant (Determinante) of a $2\times 2$ matrix is one number:

$$ \det\begin{pmatrix}a&b\\c&d\end{pmatrix}=ad-bc $$

The matrix has an inverse exactly when this number is not $0$.

## Method: invert a 2×2 matrix
#1. Calculate the determinant $ad-bc$. If it is $0$, stop: there is no inverse.
#2. Swap $a$ and $d$.
#3. Change the signs of $b$ and $c$.
#4. Divide every entry by the determinant.

$$ \begin{pmatrix}a&b\\c&d\end{pmatrix}^{-1}=\frac{1}{ad-bc}\begin{pmatrix}d&-b\\-c&a\end{pmatrix} $$

## Inverse change-of-basis matrix
The inverse change-of-basis matrix (inverse Basiswechselmatrix) is $P^{-1}$. It goes the other way, from $E$ to $B$. So it turns standard coordinates into coordinates in $B$:

$$ [u]_B=P^{-1}u $$

## Method: find the coordinates of a vector in a basis
#1. Write the basis vectors as the columns of $P$.
#2. Invert $P$.
#3. Multiply $P^{-1}$ by the vector $u$. The result is $[u]_B$.
#4. Check: add up the basis vectors with these coordinates. You must get $u$.
''',
};
