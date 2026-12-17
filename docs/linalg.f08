# linalg.f08

This module contains basic matrix operation functions along with linear regression and polynmomial fitting.


## Required Modules

[stats.f08](stats.md) - Required for statistical analyisis ini the linear regression routines.

## List of Procedures

| Interface   | Procedures                                                               | Description                                                     |
| ----------- | ------------------------------------------------------------------------ | --------------------------------------------------------------- |
| MATMULTVEC  | MATMULTVEC_INT, MATMULTVEC_INT8, MATMULTVEC_REAL, MATMULTVEC_DBLE        | Multiplies an N x N matrix with a 1 x N matrix.                 |
| VECMULTMAT  | VECMULTMAT_INT, VECMULTMAT_INT8, VECMULTMAT_REAL, VECMULTMAT_DBLE        | Multiplies an 1 x N matrix with a N x N matrix.                 |
| MATMULT     | MATMULT_INT, MATMULT_INT8, MATMULT_REAL, MATMULT_DBLE                    | Multiplies to matrices together.                                |
| PIVOTINGVEC | PIVOTING_VEC_INT, PIVOTING_VEC_INT8, PIVOTING_VEC_REAL, PIVOTING_VEC_DBLE| Uses Pivoting with a vector augmented matrix.                   |
| PIVOTINGMAT | PIVOTING_MAT_INT, PIVOTING_MAT_INT8, PIVOTING_MAT_REAL, PIVOTING_MAT_DBLE| Uses Pivoting with a matrix augmented matrix.                   |
| INVERSE     | INVERSE_INT, INVERSE_INT8, INVERSE_REAL, INVERSE_DBLE                    | Computes the inverse of a matrix.                               |
| LINREG      | LINREG_INT, LINREG_INT8, LINREG_REAL, LINREG_DBLE                        | Performs a linear regression to a set of points.                |
| POLYNOM_FIT | POLYNOM_FIT_INT, POLYNOM_FIT_INT8, POLYNOM_FIT_REAL, POLYNOM_FIT_DBLE    | Computes the coefficients for a polynial fit to a set of points.|
| POLYNOM_EVAL| POLYNOM_EVAL_INT, POLYNOM_EVAL_INT8, POLYNOM_EVAL_REAL, POLYNOM_EVAL_DBLE| Evaluates the value of a polynomium at a given point.           |

## Procedure Descriptions

#### MATMULTVEC

*Description:*

> MATMULTVEC(A, V) multiplies a 2 dimension array (A) by a 1 dimensional array (V) using matrix multiplication. The second dimension of A must have the same dimension as V.

*Syntax:*

> RESULT = MATMULTVEC(A, V)

*Arguments*:

> | Argument| Type                                                            | Intent| Optional| Description                                                        |
> | ------- | --------------------------------------------------------------- | ----- | ------- | ------------------------------------------------------------------ |
> | A       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The input 2 dimensional matrix.                                    |
> | V       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The input 1 dimensional array (vector). V must have same type as A.|

*Return value:*

> The return value is the same type as A and V.

*Notes:*

> This is the interface for MATMULTVEC_INT, MATMULTVEC_INT8, MATMULTVEC_REAL and MATMULTVEC_DBLE. These procedures cannot be called and must be called by the interface name.

#### VECMULTMAT

*Description:*

> VECMULTMAT(V, A) multiplies a 1 dimension array (V) by a 2 dimensional array (A) using matrix multiplication. The first dimension of A must have the same dimension as V.

*Syntax:*

> RESULT = MATMULTVEC(V, A)

*Arguments*:

> | Argument| Type                                                            | Intent| Optional| Description                                                |
> | ------- | --------------------------------------------------------------- | ----- | ------- | ---------------------------------------------------------- |
> | V       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The input 1 dimensional array (vector).                    |
> | A       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The input 2 dimensional matrix. A must have same type as V.|

*Return value:*

> The return value is the same type as V and A.

*Notes:*

> This is the interface for VECMULTMAT_INT, VECMULTMAT_INT8, VECMULTMAT_REAL, VECMULTMAT_DBLE. These procedures cannot be called and must be called by the interface name.

#### MULTMAT

*Description:*

> MULTMAT(A, B) multiplies a two 2 dimensional arrays together (A, B) using matrix multiplication. The second dimension of A must have the same dimension as the first dimension of B.

*Syntax:*

> RESULT = MATMULT(A, B)

*Arguments*:

> | Argument| Type                                                            | Intent| Optional| Description                                  |
> | ------- | --------------------------------------------------------------- | ----- | ------- | -------------------------------------------- |
> | A       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The first array.                             |
> | B       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The second array. A must have same type as B.|

*Return value:*

> The return value is the same type as A and B.

*Notes:*

> This is the interface for MATMULT_INT, MATMULT_INT8, MATMULT_REAL and MATMULT_DBLE. These procedures cannot be called and must be called by the interface name.

#### PIVOTING_VEC

*Description:*

> PIVOTING_VEC(A, V) Solves a systemn of equations by pivoting. A is a square matrix that has the same dimensions as V for both rows and columns. The result is a DOUBLE PRECISION array with the same dimension as V. 

*Syntax:*

> RESULT = PIVOTING_VEC(A, V)

*Arguments*:

> | Argument| Type                                                            | Intent| Optional| Description                                         |
> | ------- | --------------------------------------------------------------- | ----- | ------- | --------------------------------------------------- |
> | A       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The first array.                                    |
> | V       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The vector to augment A. A must have same type as V.|

*Return value:*

> The return value is DOUBLE PRECISION,DIMENSION(:).

*Notes:*

> This is the interface for PIVOTING_VEC_INT, PIVOTING_VEC_INT8 and  PIVOTING_VEC_REAL, PIVOTING_VEC_DBLE. These procedures cannot be called and must be called by the interface name.

#### PIVOTING_MAT

*Description:*

> PIVOTING_MAT(A, B) Pivoting with two matrices (required for inverse). A and B are square matrices that have the same dimensions. The result is a DOUBLE PRECISION array with the same dimension as A and B. 

*Syntax:*

> RESULT = PIVOTING_MAT(A, V)

*Arguments*:

> | Argument| Type                                                            | Intent| Optional| Description                                  |
> | ------- | --------------------------------------------------------------- | ----- | ------- | -------------------------------------------- |
> | A       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The first array.                             |
> | B       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The second array. A must have same type as B.|

*Return value:*

> The return value is DOUBLE PRECISION,DIMENSION(:).

*Notes:*

> This is the interface for PIVOTING_MAT_INT, PIVOTING_MAT_INT8, PIVOTING_MAT_REAL AND PIVOTING_MAT_DBLE. These procedures cannot be called and must be called by the interface name.

#### INVERSE

*Description:*

> INVERSE(A) Computes the inverse of a matrix. The result is a DOUBLE PRECISION array with the same dimensions as A.

*Syntax:*

> RESULT = INVERSE(A)

*Arguments*:

> | Argument| Type                                                            | Intent| Optional| Description          |
> | ------- | --------------------------------------------------------------- | ----- | ------- | -------------------- |
> | A       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The array to invert. |

*Return value:*

> The return value is DOUBLE PRECISION,DIMENSION(:, :).

*Notes:*

> This is the interface for INVERSE_INT, INVERSE_INT8, INVERSE_REAL AND INVERSE_DBLE. These procedures cannot be called and must be called by the interface name.

#### LINREG

*Description:*

> LINREG(X, Y [, MASK] [, MTARG] [, BTARG]) Compute the linear fit and associated statistics for a data set. If MASK is present then elements that are TRUE are included in the fit. If mask is omitted then all points are included. If MTARG is not present it is assigned a value of 1.d0. If BTARG is not present it is assigned a value of 0.d0. These are used in statistical tests to determine if the gradient and intercept differ significantly from these values. The retur value is a 16 element DOUBLE PRECISION array with the values assigned as follows:

> | Element| Description                                          |
> | ------ | ---------------------------------------------------- |
> | 1      | The number of points in the fit.                     |
> | 2      | The degrees of freedom (N-2).                        |
> | 3      | Gradient (M).                                        |
> | 4      | Standard error in the gradient.                      |
> | 5      | Target for the value in the gradient (MT).           |
> | 6      | t-Score for gradient being equal to MT.              |
> | 7      | p-value for gradient being equal to MT.              |
> | 8      | Intercept (B).                                       |
> | 9      | Standard error in the intercept.                     |
> | 10     | Target for the value in the intercept (BT).          |
> | 11     | t-Score for intercept being equal to BT.             |
> | 12     | p-value for intercept being equal to BT.             |
> | 13     | Standard error of the fit.                           |
> | 14     | Correlation coefficient.                             |
> | 15     | t-Score for correlation coefficient being equal to 0.|
> | 16     | p-value for correlation coefficient being equal to 0.|

*Syntax:*

> RESULT = LINREG(X, Y [, MASK] [, MTARG] [, BTARG])

*Arguments*:

> | Argument| Type                                                            | Intent| Optional| Description                                           |
> | ------- | --------------------------------------------------------------- | ----- | ------- | ----------------------------------------------------- |
> | X       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The X points in the dataset.                          |
> | Y       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The Y points in the dataset.                          |
> | MASK    | LOGICAL, DIMENSION(:)                                           | IN    | YES     | Elements that are TRUE are included in the linear fit.|
> | MTARG   | DOUBLE PRECISION                                                | IN    | YES     | Target value for the gradient in statistical tests.   |
> | BTARG   | DOUBLE PRECISION                                                | IN    | YES     | Target value for the intercept in statistical tests.  |

*Return value:*

> The return value is DOUBLE PRECISION,DIMENSION(16).

*Notes:*

> This is the interface for LINREG_INT, LINREG_INT8, LINREG_REAL and LINREG_DBLE. These procedures cannot be called and must be called by the interface name.

#### POLYNOM_FIT

*Description:*

> POLYNOM_FIT_INT(X, Y, ORDER, C [, MASK] [, SE]) Computes a polynomial fit for the data set X, Y. ORDER is the order of the polynomial. MASK is a logical array that if present holds which values to to include in the fit. If it is not included then all points are included in the fit.

*Syntax:*

> CALL POLYNOM_FIT_INT(X, Y, ORDER, C [, MASK] [, SE])

*Arguments*:

> | Argument| Type                                                            | Intent| Optional| Description                          |
> | ------- | --------------------------------------------------------------- | ----- | ------- | -------------------------------------|
> | X       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The X points in the dataset.         |
> | Y       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The Y points in the dataset.         |
> | ORDER   | INTEGER                                                         | IN    | NO      | Order of the polynomial to be fitted.|
> | C       | DOUBLE PRECISION,DIMENSION(ORDER)                               | OUT   | NO      | Coefficients of the polynomial.      |
> | MASK    | LOGICAL,DIMENSION(:)                                            | IN    | YES     | Values to include in the fit.        |
> | SE      | DOUBLE PRECISION                                                | OUT   | YES     | Standard Error of the fit.           |

*Notes:*

> This is the interface for POLYNOM_FIT_INT, POLYNOM_FIT_INT8, POLYNOM_FIT_REAL AND POLYNOM_FIT_DBLE . These procedures cannot be called and must be called by the interface name.

#### POLYNOM_EVAL

*Description:*

> POLYNOM_EVAL(X, C) Evaluates a polynomial with coefficients C at value X.

*Syntax:*

> RESULT = POLYNOM_EVAL(X, C)

*Arguments:*

> | Argument| Type                                                            | Intent| Optional| Description                                                                              |
> | ------- | --------------------------------------------------------------- | ----- | ------- | -----------------------------------------------------------------------------------------|
> | X       | INTEGER\*4, INTEGER\*8, REAL OR DOUBLE PRECISION of DIMENSION(:)| IN    | NO      | The X points to evaluate the plolynomial at.                                             |
> | C       | DOUBLE PRECISION,DIMENSION(:)                                   | IN    | NO      | The coefficients for the polynomial generated by POLYNOM_FIT and has dimension of ORDER+1|

*Return value:*

> The return value is DOUBLE PRECISION.

*Notes:*

> This is the interface for POLYNOM_EVAL_INT, POLYNOM_EVAL_INT8, POLYNOM_EVAL_REAL and POLYNOM_EVAL_DBLE. These procedures cannot be called and must be called by the interface name.

