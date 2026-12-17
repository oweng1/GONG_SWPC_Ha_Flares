# anglefuncs.f08

This module contains functions for angle conversions and computing angular distances.

## Public Constants

| Constant | Type             | Description |
| -------- | ---------------- | ----------- |
| RPD      | DOUBLE PRECISION | Radians per degree |
| PI       | DOUBLE PRECISION | Value of pi |

## Procedures

### HAV

*Description:*

> HAV(X) computes the haversine of X.

*Syntax:*

> RESULT = HAV(THETA)

*Arguments:*

> | Argument | Type             | Intent | Optional | Description |
> | -------- | ---------------- | ------ | -------- | ----------- |
> | THETA    | DOUBLE PRECISION | IN     | NO       | Number of degrees |

*Return value:*

> The return value is DOUBLE PRECISION.

### AHAV

*Description:*

> AHAV(X) computes the arc haversine of X.

*Syntax:*

> RESULT = AHAV(X)

*Arguments:*

> | Argument | Type             | Intent | Optional | Description |
> | -------- | ---------------- | ------ | -------- | ----------- |
> | X        | DOUBLE PRECISION | IN     | NO       | |

*Return value:*

> The return value is DOUBLE PRECISION.

### ANGULARDISTANCE

*Description:*

> ANGULARDISTANCE(B1, L1, B2, L2) computes the angular distance in radians between two points on a sphere. 

*Syntax:*

> RESULT = ANGULARDISTANCE(B1, L1, B2, L2)

*Arguments*:

> | Argument | Type             | Intent | Optional | Description |
> | -------- | ---------------- | ------ | -------- | ----------- |
> | B1       | DOUBLE PRECISION | IN     | NO       | Latitude in radians of the first point |
> | L1       | DOUBLE PRECISION | IN     | NO       | Longitude in radians of the first point |
> | B2       | DOUBLE PRECISION | IN     | NO       | Latitude in radians of the second point |
> | L2       | DOUBLE PRECISION | IN     | NO       | Longitude in radians of the second point |

*Return value:*

> The return value is DOUBLE PRECISION.

### RADIANS

*Description:*

> RADIANS(A) converts A from degrees to radians.

*Syntax:*

> RESULT = RADIANS(A)

*Arguments*:

> | Argument | Type             | Intent | Optional | Description |
> | -------- | ---------------- | ------ | -------- | ----------- |
> | A        | DOUBLE PRECISION | IN     | NO       | Angle in degrees |

*Return value:*

> The return value is DOUBLE PRECISION.

### DEGREES

*Description:*

> DEGREES(A) converts A from radians to degrees.

*Syntax:*

> RESULT = DEGREES(A)

*Arguments*:

> | Argument | Type             | Intent | Optional | Description |
> | -------- | ---------------- | ------ | -------- | ----------- |
> | A        | DOUBLE PRECISION | IN     | NO       | Angle in radians |

*Return value:*

> The return value is DOUBLE PRECISION.

### PUTINRANGE

*Description:*

> PUTINRANGE(A, UNIT, TWOTAIL) Returns a value in the range of 0 to UNIT or -UNIT/2 to UNIT/2 if TWOTAIL is present and TRUE by calculating MOD(A, UNIT).

*Syntax:*

> RESULT = PUTINRANGE(A, UNIT, TWOTAIL)

*Arguments*:

> | Argument | Type             | Intent | Optional | Description |
> | -------- | ---------------- | ------ | -------- |----------- |
> | A        | DOUBLE PRECISION | IN     | NO       | Value to place in the range spcified by UNIT |
> | UNIT     | DOUBLE PRECISION | IN     | NO       | A will be placed in the range zero to UNIT if TWOTAIL is FALSE, otherwise A will be placed in the range -UNIT/2 to UNIT/2 |
> | TWOTAIL  | DOUBLE PRECISION | IN     | YES      | If FALSE or not present then A will be placed in the range 0 to UNIT. If pesent and TRUE then A will be placed in the range -UNIT/2 to UNIT/2 |

*Return value:*

> The return value is DOUBLE PRECISION.


