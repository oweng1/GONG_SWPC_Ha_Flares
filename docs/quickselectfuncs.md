# quickselectfuncs.f08

This module contains quick selection functions for searching arrays.

## Public Constants

### SWAP

> 
*Description:*

> SWAP(A, B) swaps the value in A with the value in B

*Syntax:*

> CALL SWAP(A, B)

*Arguments*:

> | Argument | Type                        | Intent | Optional | Description |
> | -------- | --------------------------- | ------ | -------- | ----------- |
> | A        | DOUBLE PRECISION or INTEGER | IN     | NO       | The first value to swap. |
> | B        | DOUBLE PRECISION or INTEGER | IN     | NO       | The second value to swap. |

*Notes:*

> Both A and B must be of the same type.

> SWAP is an interface for the following subroutines: DSWAP and ISWAP. These procedures are private and not accessable outdide the QUICKSELECT module.

### QUICKSELECT

*Description:*

> QUICKSELECT(K, ARR) select the K'th element from ARR in order of array values from smallest to largest. The order of elements in ARR is changed in this procedure. The return value is the K'th largest value.

*Syntax:*

> CALL QUICKSELECT(K, ARR)

> | Argument | Type                                                   | Intent | Optional | Description |
> | -------- | ------------------------------------------------------ | ------ | -------- | ----------- |
> | K        | INTEGER                                                | IN     | NO       | The K'th largest element in ARR. |
> | ARR      | DOUBLE PRECISION,DIMENSION(:) or INTEGER,DIMENISION(:) | IN     | NO       | The array of elements to search. |

*Return value:*

> The return value is is a scalar of the same type as ARR.

*Notes:*

> QUICKSELECT is an interface for the following subroutines: DQUICKSELECT and IQUICKSELECT. These procedures are private and not accessable outdide the QUICKSELECTFUNCS module.
