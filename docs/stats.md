# stats.f08

This module contains functions and subroutines for various statistical tests. gammq, gser, gammln, gcf, betai, betacf, probks and kolmogorov_smirnov were taken and slightly modified to Fortran 2008 from: William H. Press, Saul A. Teukolsky, William T. Vetterling, Brian P. Flannery (1992). Numerical Recipes in Fortran 77 2nd(ed). Cambridge [u.a.]: Cambridge University Press.

## List of Procedures

| Procedure            | Description                                                                                          |
| -------------------- | ---------------------------------------------------------------------------------------------------- |
| gammln               | Computes logarithm of the gamma function.                                                            |
| gser                 | Series used by gammp and gammq.                                                                      |
| gcf                  | Continued fraction used by gammp and gammq.                                                          |
| gammq                | Complement of incomplete gamma function.                                                             |
| betai                | Incomplete beta function.                                                                            |
| betacf               | Continued fraction used by betai.                                                                    |
| normalcdf            | Compute the normal distribution cumulative ditribution function up to value of x.                    |
| diffnormal           | Derivative of the normal cdf at x.                                                                   |
| invnormalcdf         | Computes the inverse normal cdf using the newton-raphson method.                                     |
| sort                 | Sort an array in element range first, last.                                                          |
| sort2                | Sort an two arrays a, b on element a in element range first, last.                                   |
| search_sorted_array  | Search a sorted array.                                                                               |
| find_nearest         | Find the nearest element in an array that to a value (does not need to be sorted).                   |
| rebinchi2data        | Rebins data for a chi-squared test ensuring both data sets have at least 5 counts in each category.  |
| chi2test             | Commpute the chi-squared statistic, degrees of freedom and p-value for two categorized distributions.|
| normal_qq_plot       | Compute normal quantile-quantile plot a distribution                                                 |
| wilcoxon_signed_rank | Compute Wilcoxon statistic and p-value for paired data.                                              |
| probks               | Kolmogorov-Smirnov probability function                                                              |
| kolmogorov_smirnov   | Kolmogorov-Smirnov test between two data sets                                                        |

## Procedure Descriptions

#### GAMMLN

*Description:*

> GAMMLN(XX) Computes the logarithm of the Gamma function.

*Syntax:*

> RESULT = GAMMLN(XX)

*Arguments*:

> | Argument | Type             | Intent| Optional| Description                        |
> | -------- | ---------------- | ----- | ------- | ---------------------------------- |
> | XX       | DOUBLE PRECISION | IN    | NO      | Argument of the log gamma function.|

*Return value:*

> The return value is DOUBLE PRECISION.

#### GSER

*Description:*

> GSER(GAMSER, A, X, GLN) Returns the incomplete gamma function P(A, X) evaluated by its series representation as GAMSER. Also returns log(Gamma(A)) as GLN.

*Syntax:*

> CALL GSER(GAMSER, A, X, GLN)

*Arguments*:

> | Argument| Type             | Intent| Optional| Description                           |
> | ------- | ---------------- | ----- | ------- | ------------------------------------- |
> | GAMSER  | DOUBLE PRECISION | OUT   | NO      | Result of the function.               |
> | A       | DOUBLE PRECISION | IN    | NO      | First argument of the Gamma function. |
> | X       | DOUBLE PRECISION | IN    | NO      | Second argument of the Gamma function.|
> | GLN     | DOUBLE PRECISION | OUT   | NO      | Restult of GAMMLN.                    |

#### GCF

*Description:*

> GCF(GAMMCF, A, X, GLN) Returns the incomplete gamma function Q(A, X) evaluated by its continued fraction representation as GAMMCF. Also returns log(Gamma(A)) as gln.

*Syntax:*

> CALL GCF(GAMMCF, A, X, GLN)

*Arguments*:

> | Argument| Type             | Intent| Optional| Description                     |
> | ------- | ---------------- | ----- | ------- | ------------------------------- |
> | GAMMCF  | DOUBLE PRECISION | OUT   | NO      | Result of the function.         |
> | A       | DOUBLE PRECISION | IN    | NO      | First argument of the function. |
> | X       | DOUBLE PRECISION | IN    | NO      | Second argument of the function.|
> | GLN     | DOUBLE PRECISION | OUT   | NO      | Restult of GAMMLN.              |

#### GAMMQ

*Description:*

> GAMMQ(A, X) Returns the incomplete gamma function Q(a, x) = 1 − P (a, x)

*Syntax:*

> RESULT = GAMMQ(A, X)

*Arguments*:

> | Argument| Type             | Intent| Optional| Description                     |
> | ------- | ---------------- | ----- | ------- | ------------------------------- |
> | A       | DOUBLE PRECISION | IN    | NO      | First argument of the function. |
> | X       | DOUBLE PRECISION | IN    | NO      | Second argument of the function.|

*Return value:*

> The return value is DOUBLE PRECISION.

#### BETAI

*Description:*

> BETAI(A, B, X) Returns the incomplete beta function Ix (a, b)

*Syntax:*

> RESULT = BETAI(A, B, X)

*Arguments*:

> | Argument| Type             | Intent| Optional| Description                     |
> | ------- | ---------------- | ----- | ------- | ------------------------------- |
> | A       | DOUBLE PRECISION | IN    | NO      | First argument of the function. |
> | B       | DOUBLE PRECISION | IN    | NO      | Second argument of the function.|
> | X       | DOUBLE PRECISION | IN    | NO      | Third argument of the function. |

*Return value:*

> The return value is DOUBLE PRECISION.

#### BETACF

*Description:*

> BETACF(A, B, X) Evaluates continued fraction for incomplete beta function by modified Lentz’s method

*Syntax:*

> RESULT = BETACF(A, B, X)

*Arguments*:

> | Argument| Type             | Intent| Optional| Description                     |
> | ------- | ---------------- | ----- | ------- | ------------------------------- |
> | A       | DOUBLE PRECISION | IN    | NO      | First argument of the function. |
> | B       | DOUBLE PRECISION | IN    | NO      | Second argument of the function.|
> | X       | DOUBLE PRECISION | IN    | NO      | Third argument of the function. |

*Return value:*

> The return value is DOUBLE PRECISION.

#### NORMALCDF

*Description:*

> NORMALCDF(X) Computes the normal distribution cumulative ditribution function up to value of x.

*Syntax:*

> RESULT = NORMALCDF(X)

*Arguments*:

> | Argument| Type             | Intent| Optional| Description                                             |
> | ------- | ---------------- | ----- | ------- | ------------------------------------------------------- |
> | X       | DOUBLE PRECISION | IN    | NO      | Value up to which the area under the curve is computed. |

*Return value:*

> The return value is DOUBLE PRECISION.

#### DIFFNORMALCDF

*Description:*

> DIFFNORMALCDF(X) Computes the derivative of the normal cdf at x.

*Syntax:*

> RESULT = DIFFNORMALCDF(X)

*Arguments*:

> | Argument| Type             | Intent| Optional| Description                                             |
> | ------- | ---------------- | ----- | ------- | ------------------------------------------------------- |
> | X       | DOUBLE PRECISION | IN    | NO      | Value up to which the area under the curve is computed. |

*Return value:*

> The return value is DOUBLE PRECISION.

#### INVNORMALCDF

*Description:*

> INVNORMALCDF(P) Computes the inverse normal cdf using the newton-raphson method.

*Syntax:*

> RESULT = INVNORMALCDF(P)

*Arguments*:

> | Argument| Type             | Intent| Optional| Description          |
> | ------- | ---------------- | ----- | ------- | -------------------- |
> | P       | DOUBLE PRECISION | IN    | NO      | Probability argument.|

*Return value:*

> The return value is DOUBLE PRECISION.

#### SORT

*Description:*

> SORT(A, FIRST, LAST) Sorts an array using the quicksort algorithm between elements first and last inclusive. Note that the input array, A, is changed and contains the sorted values. If the entire array is to be sorted then FIRST should be 1 and LAST should be the length of the array.

*Syntax:*

> CALL SORT(A, FIRST, LAST)

*Arguments*:

> | Argument| Type                         | Intent| Optional| Description                                                    |
> | ------- | ---------------------------- | ----- | ------- | -------------------------------------------------------------- |
> | A       | DOUBLE PRECISION,DIMENSION(:)| INOUT | NO      | Array of values to be sorted. It will contain the sorted value.|
> | FIRST   | INTEGER                      | IN    | NO      | The location of the element where the sort is to begin.        |
> | LAST    | INTEGER                      | IN    | NO      | The location of the element where the sort is to end.          |

*NOTES:*

> The subroutine is RECURSIVE.

#### SORT2

*Description:*

> SORT2(A, FIRST, LAST) Sorts paired data array using the quicksort algorithm between elements first and last inclusive. Note that the input arrays, A and B, are changed and contains the sorted values. If the entire array is to be sorted then FIRST should be 1 and LAST should be the length of the array. Only A is sorted, the corresponding values of B are moved with values in A so that the pairs remain together.

*Syntax:*

> CALL SORT2(A, B, FIRST, LAST)

*Arguments*:

> | Argument| Type                         | Intent| Optional| Description                                                     |
> | ------- | ---------------------------- | ----- | ------- | --------------------------------------------------------------- |
> | A       | DOUBLE PRECISION,DIMENSION(:)| INOUT | NO      | Array of values to be sorted. It will contain the sorted values.|
> | B       | DOUBLE PRECISION,DIMENSION(:)| INOUT | NO      | Array of values paired with A. This Array will be modified      |
> | FIRST   | INTEGER                      | IN    | NO      | The location of the element where the sort is to begin.         |
> | LAST    | INTEGER                      | IN    | NO      | The location of the element where the sort is to end.           |

*NOTES:*

> The subroutine is RECURSIVE.

#### SEARCH_SORTED_ARRAY

*Description:*

> SEARCH_SORTED_ARRAY(A, X) Searches a sorted array for the value X. If X is not found, 0 is returned, otherwise the index of the element where X occurs will be returned.

*Syntax:*

> RESULT = SEARCH_SORTED_ARRAY(A, X)

*Arguments*:

> | Argument| Type                         | Intent| Optional| Description                                            |
> | ------- | ---------------------------- | ----- | ------- | ------------------------------------------------------ |
> | A       | DOUBLE PRECISION,DIMENSION(:)| IN    | NO      | Array of sorted values to search.                      |
> | X       | DOUBLE PRECISION             | IN    | NO      | The value to find in A.                                |

*Return value:*

> The return value is INTEGER.

#### FIND_NEAREST

*Description:*

> FIND_NEAREST(A, X) Searches an array that does not need to be sorted for the first occurence of the nearest value to X. The return value is the index of the nearest element to X.

*Syntax:*

> RESULT = FIND_NEAREST(A, X)

*Arguments*:

> | Argument| Type                         | Intent| Optional| Description                                  |
> | ------- | ---------------------------- | ----- | ------- | -------------------------------------------- |
> | A       | DOUBLE PRECISION,DIMENSION(:)| IN    | NO      | Array of values to search.                   |
> | X       | DOUBLE PRECISION             | IN    | NO      | The value to find the nearest value to in A. |

*Return value:*

> The return value is INTEGER.

#### REBINCHI2DATA

*Description:*

> REBINCHI2DATA(IN1, IN2, OUT1,OUT2) Rebins data for a chi-squared test ensuring both data sets have at least 5 counts in each category.

*Syntax:*

> CALL REBINCHI2DATA(IN1, IN2, OUT1,OUT2)

*Arguments*:

> | Argument| Type                                     | Intent| Optional| Description                                           |
> | ------- | ---------------------------------------- | ----- | ------- | ----------------------------------------------------- |
> | IN1     | DOUBLE PRECISION,DIMENSION(:)            | IN    | NO      | First distribution for the Chi squared test.          |
> | IN2     | DOUBLE PRECISION,DIMENSION(:)            | IN    | NO      | Second distribution for the Chi squared test.         |
> | OUT1    | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:)| OUT   | NO      | First rebiined distribution for the Chi squared test. |
> | OUT2    | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:)| OUT   | NO      | Second rebinned distribution for the Chi squared test.|

#### CHI2TEST(CONSTRAINTS, OBSERVED, EXPECTED, CHI2, DF, PROB)

*Description:*

> CHI2TEST(CONSTRAINTS, OBSERVED, EXPECTED, CHI2, DF, PROB) Commpute the chi-squared statistic, degrees of freedom and p-value for two categorized distributions

*Syntax:*

> CALL CHI2TEST(CONSTRAINTS, OBSERVED, EXPECTED, CHI2, DF, PROB)

*Arguments*:

> | Argument   | Type                         | Intent| Optional| Description                                    |
> | ---------- | ---------------------------- | ----- | ------- | ---------------------------------------------- |
> | CONSTRAINTS| INTEGER                      | IN    | NO      | The number of constraints on the distributions.|
> | OBSERVED   | DOUBLE PRECISION,DIMENSION(:)| IN    | NO      | The first catagorized distribution.            |
> | EXPECTED   | DOUBLE PRECISION,DIMENSION(:)| IN    | NO      | The second catagorized distribution.           |
> | CHI2       | DOUBLE PRECISION             | OUT   | NO      | The Chi-squared statistic.                     |
> | DF         | DOUBLE PRECISION             | OUT   | NO      | The degrees of freedom.                        |
> | PROB       | DOUBLE PRECISION             | OUT   | NO      | The p-value.                                   |

#### NORMAL_QQ_PLOT

*Description:*

> NORMAL_QQ_PLOT(X,OBSZ,EXPZ) Compute normal quantile-quantile plot for distribution X

*Syntax:*

> CALL NORMAL_QQ_PLOT(X,OBSZ,EXPZ)

*Arguments*:

> | Argument| Type                                     | Intent| Optional| Description                                                   |
> | ------- | ---------------------------------------- | ----- | ------- | ------------------------------------------------------------- |
> | X       | DOUBLE PRECISION,DIMENSION(:)            | IN    | NO      | The distribution to check                                     |
> | OBSZ    | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:)| OUT   | NO      | The Normalized distribution for the observed distribution (X).|
> | EXPECTED| DOUBLE PRECISION,DIMENSION(:)            | OUT   | NO      | The Expected distribution.                                    |


#### WILCOXON_SIGNED_RANK

*Description:*

> WILCOXON_SIGNED_RANK(A, B, W, PROB) Computes the Wilcoxon Statistic and p-value for a paired data set.
> 
*Syntax:*

> CALL WILCOXON_SIGNED_RANK(A, B, W, PROB)

*Arguments*:

> | Argument| Type                         | Intent| Optional| Description                       |
> | ------- | ---------------------------- | ----- | ------- | --------------------------------- |
> | A       | DOUBLE PRECISION,DIMENSION(:)| IN    | NO      | The first of the paired data set. |
> | B       | DOUBLE PRECISION,DIMENSION(:)| IN    | NO      | The second of the paired data set.|
> | W       | DOUBLE PRECISION             | OUT   | NO      | The Wilcoxon statistic.           |
> | PROB    | DOUBLE PRECISION             | OUT   | NO      | The p-value.                      |

#### PROBKS

*Description:*

> PROBKS(ALAM) Computes the Probability for the Kolmogorov Smirnov Statistic.
> 
*Syntax:*

> RESULT = PROBKS(ALAM)

*Arguments*:

> | Argument| Type                         | Intent| Optional| Description                       |
> | ------- | ---------------------------- | ----- | ------- | --------------------------------- |
> | ALAM    | DOUBLE PRECISION             | IN    | NO      | The Kolmogorov Smirnov statistic. |

*Return value:*

> The return value is DOUBLE PRECISION.

#### KOLMOGOROV_SMIRNOV

*Description:*

> KOLMOGOROV_SMIRNOV(A, B, D, PROB) Computes the Kolmogorov Smirnov static and the p-value for a paired data set.
> 
*Syntax:*

> CALL KOLMOGOROV_SMIRNOV(A, B, D, PROB)

*Arguments*:

> | Argument| Type                         | Intent| Optional| Description                       |
> | ------- | ---------------------------- | ----- | ------- | --------------------------------- |
> | A       | DOUBLE PRECISION,DIMENSION(:)| IN    | NO      | The first of the paired data set. |
> | B       | DOUBLE PRECISION,DIMENSION(:)| IN    | NO      | The second of the paired data set.|
> | D       | DOUBLE PRECISION             | OUT   | NO      | The Kolmogorov Smirnov statistic. |
> | PROB    | DOUBLE PRECISION             | OUT   | NO      | The p-value.                      |






