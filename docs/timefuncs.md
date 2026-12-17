# timefuncs.f08

This module contains the time data type and subroutines and functions for processing and handling times.

## Private Constants

| Constant Name | Type                           | Description                                                                                 |
| ------------- | ------------------------------ | ------------------------------------------------------------------------------------------- |
| MABR          | CHARACTER(LEN=3),DIMENSION(12) | Contains the first 3 letter month name abrieviations.                                       |
| MNAME         | CHARACTER(LEN=9),DIMENSION(12) | Contains the month names. Months with a name less than 9 characters are padded with spaces. |

## TIME Data Type

TIME - variables and functions for times.

### List of Variables Contained in TIME Data Type

| Variable Name | Type                                        | PUBLIC | Description      |
| ------------- | ------------------------------------------- | ------ | ---------------- |
| JD            | DOUBLE PRECISION                            | YES    | The Julian Date. |

### List of Public Procedures Contained in TIME Data Type

| Binding Name | Procedure Name | Description                                                                        |
| ------------ | -------------- | ---------------------------------------------------------------------------------- |
| J2000        | GET_J2000      | Returns Julian Date as DOUBLE PRECISION                                            |
| MJD          | GET_MJD        | Returns Modified Julian Date as DOUBLE PRECISION                                   |
| UNIX         | GET_UNIX       | Returns Unix Time Stamp as DOUBLE PRECISION                                        |
| VALUES       | GET_TMVALUES   | Returns year, month, day, hour, minute, second and millisecond in an INTEGER array |
| ISO          | GET_ISO        | Returns the time in a CHARACTER(LEN=19): 'YYYY-MM-DD HH:MM:SS'                     | 
| TO_STR       | TIME_TO_FMT    | Returns the time in a CHARACTER(LEN=:)                                             |
| FLOOR        | TIME_FLOOR     | Returns the time rounded down to the nearest UT Day as a TIME                      |  
| CEILING      | TIME_CEILING   | Returns the time rounded up to the nearest UT Day as a TIME                        |
| DAYSINMONTH  |                | Returns the number of days in a month as INTEGER                                   |

Note that the Binding name is accessable from outside the module, but the procedure name is not.


### List of Time Data Type Overloaded Operators

| Operator | Procedure Name         | Description                                                                       |
| -------- | ---------------------- | --------------------------------------------------------------------------------- |
|    +     | TIME_PLUS_DBLE         | Adds a DOUBLE PRECISION number to a TIME object                                   |
|    +     | DBLE_PLUS_TIME         | Adds a TIME object to a DOUBLE PRECISION number                                   |
|    -     | TIME_MINUS_DBLE        | Subtracts a DOUBLE PRECISION number from a TIME object                            |
|    -     | TIME_MINUS_TIME        | Subtracts a TIME object from a TIME object                                        |
|    >     | TIME_GREATER_THAN      | Returns TRUE if first TIME object greater than the second TIME object             |
|    >=    | TIME_GREATEREQUAL_THAN | Returns TRUE if first TIME object greater than or equal to the second TIME object |
|    <     | TIME_LESS_THAN         | Returns TRUE if first TIME object less than the second TIME object                |
|    <=    | TIME_LESSEQUAL_THAN    | Returns TRUE if first TIME object less than or equal to the second TIME object    |
|    ==    | TIME_EQUALTO_THAN      | Returns TRUE if first TIME object is equal to the second TIME object              |
|    /=    | TIME_NOTEQUALTO_THAN   | Returns TRUE if first TIME object is not equal to the second TIME object          |

Note that the Operator is accessable from outside the module, but the procedure name is not.

### The TIME Object Constructor

#### TIME

*Description:*

> TIME(JD, J2000, MJD, UNIX_INT, UNIX_DBLE, ISO, VALUES, STR, FORMAT) Constructor for a TIME object. All arguments are optional but at least one must be present. If STR is present then FORMAT must also be present. If more than one argument is present (excepting STR and FORMAT) then the first one is used.

> VALUES array definition

> | RESULT Index | Description |
> |--------------|-------------|
> | 1            | YEAR        |
> | 2            | MONTH       |
> | 3            | DAY         |
> | 4            | HOUR        |
> | 5            | MINUTE      |
> | 6            | SECOND      |
> | 7            | MILLISECOND |

> ISO Format: 'YYYY-mm-dd HH:MM:SS' The space delimiter can be replaced with any other character.

> | Specifier| Description |
> |----------|-------------|
> | YYYY     | YEAR        |
> | mm       | MONTH       |
> | dd       | DAY         |
> | HH       | HOUR        |
> | MM       | MINUTE      |
> | SS       | SECOND      |
> | MSS      | MILLISECOND |

> STR Format Specifiers

> | Specifier | Description                               |
> | --------- | ----------------------------------------- |
> | %Y        | 4 digit year (5 digit for negative years) |
> | %m        | 2 digit month (01-12)                     |
> | %b        | 3 character month abrievation             |
> | %B        | Full month name                           |
> | %d        | 2 digit day (01-31)                       |
> | %H        | 2 digit hour (00-23)                      |
> | %M        | 2 digit minute (00-59)                    |
> | %S        | 2 digit second (00-59)                    |
> | %f        | 3 digit millisconds (000-999)             |
> | %%        | literal % character                       |

> All other characters are literals

*Syntax:*

> RESULT = TIME(JD, J2000, MJD, UNIX_INT, UNIX_DBLE, ISO, VALUES, STR, FORMAT)

*Arguments*:

> | Argument | Type                                  | Intent| Optional| Description                                                           |
> | -------- | ------------------------------------- | ----- | ------- | --------------------------------------------------------------------- |
> | JD       | DOUBLE PRECISION                      | IN    | YES     | The Julian Date.                                                      |
> | J2000    | DOUBLE PRECISION                      | IN    | YES     | THE J2000 Date.                                                       |
> | MJD      | DOUBLE PRECISION                      | IN    | YES     | The Modified Julian Date.                                             |
> | UNIX_INT | INTEGER                               | IN    | YES     | The UNIX timestamp as an INTEGER.                                     |
> | UNIX_DBLE| DOUBLE PRECISION                      | IN    | YES     | The UNIX timestamp as a DOUBLE PRECISION.                             |
> | ISO      | CHARACTER(LEN=19) or CHARACTER(LEN=23)| IN    | YES     | The time in ISO or ISOT format.                                       |
> | VALUES   | INTEGER(LEN=7)                        | IN    | YES     | Each time field expressed as an integer.                              |
> | STR      | CHARACTER(LEN=:)                      | IN    | YES     | The time represented as a string formated by FMT. FMT must be present.|
> | FMT      | CHARACTER(LEN=:)                      | IN    | YES     | The format specifiers for STR. STR must be present.                   |

*Return value:*

> The return value is TIME.

### Public TIME Data Type Procedures

In the following procedures, THIS is the TIME object.

#### J2000

*Description:*

> J2000(THIS) Computes the J2000 date.

*Syntax:*

> RESULT = THIS%J2000()

*Return value:*

> The return value is DOUBLE PRECISION.

*Notes:*

> GET_J2000 is the procedure name for J2000.

#### MJD

*Description:*

> MJD(THIS) Computes the Modified Julian Date.

*Syntax:*

> RESULT = THIS%MJD()

*Return value:*

> The return value is DOUBLE PRECISION.

*Notes:*

> GET_MJD is the procedure name for MJD.

#### UNIX

*Description:*

> UNIX(THIS) Computes the UNIX Timestamp.

*Syntax:*

> RESULT = THIS%UNIX()

*Return value:*

> The return value is DOUBLE PRECISION.

*Notes:*

> GET_UNIX is the procedure name for UNIX.

#### VALUES

*Description:*

> VALUES(THIS) Extracts the time values in an INTEGER array. The time values ares shown in the table below.

> | RESULT Index | Description |
> |--------------|-------------|
> | 1            | YEAR        |
> | 2            | MONTH       |
> | 3            | DAY         |
> | 4            | HOUR        |
> | 5            | MINUTE      |
> | 6            | SECOND      |
> | 7            | MILLISECOND |

*Syntax:*

> RESULT = THIS%VALUES()

*Return value:*

> The return value is INTEGER,DIMENSION(7).

*Notes:*

> GET_TMVALUES is the procedure name for VALUES.

#### ISO

*Description:*

> ISO(THIS) Gives a CHARACTER string represention of the time in ISO Format: 'YYYY-mm-dd HH:MM:SS.MSS', where:

> | Specifier| Description |
> |----------|-------------|
> | YYYY     | YEAR        |
> | mm       | MONTH       |
> | dd       | DAY         |
> | HH       | HOUR        |
> | MM       | MINUTE      |
> | SS       | SECOND      |
> | MSS      | MILLISECOND |

*Syntax:*

> RESULT = THIS%ISO()

*Return value:*

> The return value is CHARCTER(LEN=23).

*Notes:*

> GET_ISO is the procedure name for ISO.

#### TO_STR

*Description:*

> TO_STR(THIS, FMT) Gives a CHARACTER string represention of the time in a specified format. Format specifiers are given in the table below.

> | Specifier | Description                               |
> | --------- | ----------------------------------------- |
> | %Y        | 4 digit year (5 digit for negative years) |
> | %m        | 2 digit month (01-12)                     |
> | %b        | 3 character month abrievation             |
> | %B        | Full month name                           |
> | %d        | 2 digit day (01-31)                       |
> | %H        | 2 digit hour (00-23)                      |
> | %M        | 2 digit minute (00-59)                    |
> | %S        | 2 digit second (00-59)                    |
> | %f        | 3 digit millisconds (000-999)             |
> | %%        | literal % character                       |

> All other characters are literals

*Syntax:*

> RESULT = THIS%TO_STR(FMT)

*Arguments:*

> | Argument| Type            | Intent| Optional| Description                       |
> | ------- | --------------- | ----- | ------- | --------------------------------- |
> | FMT     | CHARCTER(LEN=*) | IN    | NO      | The format to express the time in.|

*Return value:*

> The return value is CHARCTER(LEN=:),ALLOCATBLE. Ensure the RESULT is either allocatable or is large enough to hold the specified format.

*Notes:*

> TIME_TO_FORMAT is the procedure name for TO_STR.

#### FLOOR

*Description:*

> FLOOR() Rounds the time down to the nearest UT day.

*Syntax:*

> RESULT = THIS%FLOOR()

*Return value:*

> The return value is TIME.

*Notes:*

> TIME_FLOOR is the procedure name for FLOOR.

#### CEILING

*Description:*

> CEILING() Rounds the time up to the nearest UT day.

*Syntax:*

> RESULT = THIS%CEILING()

*Return value:*

> The return value is TIME.

*Notes:*

> TIME_CEILING is the procedure name for CEILING.


### DAYSINMONTH

*Description:*

> DAYSINMONTH(THIS) Computes the maximum days in the month.

*Syntax:*

> RESULT = THIS%DAYSINMONTH()

*Return value:*

> The return value is INTEGER.


### TIME Data Type Overloaded Operators

These are the valid operators for the TIME data type.

#### Addition (+)

*Description:*

> Addition (+) Adds a DOUBLE PRECISION number (TD) TIME object (T). TD is the number of days to add to T. It can include a fractional part. For exmple, TD=3.85d0 would be valid.

*Class:*

> Private Module Procedure.

*Syntax:*

> RESULT = T + TD

> RESULT = TD + T

*Arguments*:

> | Argument| Type             | Description                       |
> | ------- | ---------------- | --------------------------------- |
> | T       | TIME             | The TIME that TD will be added to.|
> | TD      | DOUBLE PRECISION | Number of days subtracted from T. |

*Return value:*

> The return value is TIME.

*Notes: *

(+) is an interface for TIME_PLUS_DOUBLE and DOUBLE_PLUS_TIME.

#### Subtraction (-)

*Description:*

> Addition (-) Subtracts a DOUBLE PRECISION number or TIME (TD) from a TIME object (T). IF TD is  DOUBLE PRECISION, it is the number of days to subtract from to T. It can include a fractional part. For exmple, TD=3.85d0 would be valid. If TD is a TIME object then the result is the difference between the two times.

*Syntax:*

> RESULT = T - TD

*Arguments*:

> | Argument| Type                    | Description                                                                   |
> | ------- | ----------------------- | ----------------------------------------------------------------------------- |
> | T       | TIME                    | The TIME that TD will be subtracted from.                                     |
> | TD      | TIME or DOUBLE PRECISION| Either the number of days subtracted from T or a TIME to be subtracted from T.|

*Return value:*

> If TD is DOUBLE PRECISION then the return value is TIME. If TD is TIME then the return type is DOUBLE PRECISION.

*Notes: *

(-) is an interface for TIME_MINUS_DOUBLE and TIME_MINUS_TIME.


#### Greater Than (>)

*Description:*

> Greater Than (>) Compares two TIME objects and returns TRUE if T1 > T2, false otherwise.

*Syntax:*

> RESULT = T1 > T2

*Arguments*:

> | Argument| Type | Description                 |
> | ------- | ---- | --------------------------- |
> | T1      | TIME | The first TIME to compare.  |
> | T2      | TIME | The second TIME to compare. |

*Return value:*

> The return value is LOGICAL.

*Notes: *

(>) is an interface for TIME_GREATER_THAN.

#### Greater Than or Equal To (>=)

*Description:*

> Greater Than or Equal To (>=) Compares two TIME objects and returns TRUE if T1 >= T2, false otherwise.

*Syntax:*

> RESULT = T1 >= T2

*Arguments*:

> | Argument| Type | Description                 |
> | ------- | ---- | --------------------------- |
> | T1      | TIME | The first TIME to compare.  |
> | T2      | TIME | The second TIME to compare. |

*Return value:*

> The return value is LOGICAL.

*Notes: *

(>=) is an interface for TIME_GREATEREQUAL_THAN.

#### Less Than (<)

*Description:*

> Less Than (<) Compares two TIME objects and returns TRUE if T1 < T2, false otherwise.

*Syntax:*

> RESULT = T1 < T2

*Arguments*:

> | Argument| Type | Description                 |
> | ------- | ---- | --------------------------- |
> | T1      | TIME | The first TIME to compare.  |
> | T2      | TIME | The second TIME to compare. |

*Return value:*

> The return value is LOGICAL.

*Notes: *

(>) is an interface for TIME_LESS_THAN.

#### Less Than or Equal To (<=)

*Description:*

> Less Than or Equal To (<=) Compares two TIME objects and returns TRUE if T1 <= T2, false otherwise.

*Syntax:*

> RESULT = T1 <= T2

*Arguments*:

> | Argument| Type | Description                 |
> | ------- | ---- | --------------------------- |
> | T1      | TIME | The first TIME to compare.  |
> | T2      | TIME | The second TIME to compare. |

*Return value:*

> The return value is LOGICAL.

*Notes: *

(<=) is an interface for TIME_LESSEQUAL_THAN.

#### Equal To (==)

*Description:*

> Equal To (==) Compares two TIME objects and returns TRUE if T1 == T2, false otherwise.

*Syntax:*

> RESULT = T1 <= T2

*Arguments*:

> | Argument| Type | Description                 |
> | ------- | ---- | --------------------------- |
> | T1      | TIME | The first TIME to compare.  |
> | T2      | TIME | The second TIME to compare. |

*Return value:*

> The return value is LOGICAL.

*Notes: *

(=) is an interface for TIME_EQUALTO_THAN.

#### Not Equal To (/=)

*Description:*

> Equal To (/=) Compares two TIME objects and returns TRUE if T1 /= T2, false otherwise.

*Syntax:*

> RESULT = T1 /= T2

*Arguments*:

> | Argument| Type | Description                 |
> | ------- | ---- | --------------------------- |
> | T1      | TIME | The first TIME to compare.  |
> | T2      | TIME | The second TIME to compare. |

*Return value:*

> The return value is LOGICAL.

*Notes: *

(/=) is an interface for TIME_NOTEQUALTO_THAN.

## Public Procedures in TIMEFUNCS MODULE

#### MONTHINDEX2NAME

*Description:*

> MONTHINDEX2NAME(I) - Converts I (1 - 12) to its corresponding month name. It should be in the range 1 to 12 inclusive. If I is outside this range then an empty string is returned, otherwise the corresponding month name is returned.


*Syntax:*

> RESULT = MONTHINDEX2NAME(I)

*Arguments*:

> | Argument| Type    | Intent| Optional| Description                                 |
> | ------- | --------|-------|-------- | ------------------------------------------- |
> | I       | INTEGER | IN    | NO      | The month number to convert to a month name.|

*Return value:*

> The return value is CHARACTER(LEN=:), a variable length string. The value that the result is stored in should be large enough to hold the largest result (9 characters).

#### MONTHNAME2INDEX

*Description:*

> MONTHINDEX2NAME(M) - Converts a valid month name to its index. If M is not a valid month name then 0 is returned, otherwise the corresponding month index is returned. M can be any combination of upper and lower case letters.

*Syntax:*

> RESULT = MONTHNAME2INDEX(M)

*Arguments*:

> | Argument| Type             | Intent| Optional| Description                                |
> | ------- | -----------------|-------|-------- | ------------------------------------------ |
> | M       | CHARACTER(LEN=:) | IN    | NO      | The month name to convert to a month index.|

*Return value:*

> The return value is INTEGER.

#### MONTHINDEX2ABR

*Description:*

> MONTHINDEX2ABR(I) - Converts I (1 - 12) to its corresponding month abrieviaation (first three letters of the  month). It should be in the range 1 to 12 inclusive. If I is outside this range then an empty string is returned, otherwise the corresponding month abrieviation is returned.


*Syntax:*

> RESULT = MONTHINDEX2ABR(I)

*Arguments*:

> | Argument| Type    | Intent| Optional| Description                                 |
> | ------- | --------|-------|-------- | ------------------------------------------- |
> | I       | INTEGER | IN    | NO      | The month number to convert to a month name.|

*Return value:*

> The return value is CHARACTER(LEN=3).

#### MONTHABR2INDEX

*Description:*

> MONTHABR2NAME(M) - Converts a valid month abrieviation (first three letters of a month) to its index. If M is not a valid month abrieviation then 0 is returned, otherwise the corresponding month index is returned. M can be any combination of upper and lower case letters.

*Syntax:*

> RESULT = MONTHABR2INDEX(M)

*Arguments*:

> | Argument| Type            | Intent| Optional| Description                                        |
> | ------- | ----------------|-------|-------- | -------------------------------------------------- |
> | M       | CHARACTER(LEN=3)| IN    | NO      | The month abrieviation to convert to a month index.|

*Return value:*

> The return value is INTEGER.


#### TIME_DIFF
*Description:*

> TIME_DIFF(T1,T2 [,UNIT]) Computes T1 - T2 and returns the value in the unit specified by UNIT. If unit is omitted then the result is returned in days. The valid units are given below.

> | Unit | Description  |
> | ---- | -----------  |
> | msec | milliseconds |
> | sec  | seconds      |
> | min  | minutes      |
> | hour | hours        |
> | day  | days         |

Any other unit is treated as days.

> RESULT = TIME_DIFF(T1,T2 [,UNIT])

*Arguments*:

> | Argument| Type             | Intent| Optional| Description                                             |
> | ------- | -----------------|-------|-------- | ------------------------------------------------------- |
> | T1      | TIME             | IN    | NO      | The first TIME object.                                  |
> | T2      | TIME             | IN    | NO      | The second TIME object. It is to be subtracted from T1. |
> | UNIT    | CHARACTER(LEN=:) | IN    | NO      | The unit that the result is to be expressed in.         |

> The return value is DOUBLE PRECISION.



### NOW

*Description:*

> NOW() Retrieves the current time.

*Syntax:*

> RESULT = NOW()

*Return value:*

> The return value is TIME.

### WALL_TIME - Get system wall time 

*Description:*

> WALL_TIME() Retrieves the system wall time. The result is in seconds.

*Syntax:*

> RESULT = WALL_TIME()

*Return value:*

> The return value is DOUBLE PRECISION.

## Private Procedures in TIMEFUNCS Module

These are private procedures that are only called from within the TIME module. They are added for completion.

#### FROM_J2000

*Description:*

> FROM_J0000(J2000) Converts a J2000 Date to Julian Date.

*Syntax:*

> RESULT = FROM_J2000(J2000)

*Arguments*:

> | Argument| Type             | Intent | Optional | Description                               |
> | ------- | -----------------|--------|--------- | ----------------------------------------- |
> | J2000   | DOUBLE PRECISION | IN     | NO       | The J2000 value to convert to Julian Date.|

*Return value:*

> The return value is DOUBLE PRECISION.

#### FROM_MJD

*Description:*

> FROM_MJD Converts a Modified Julian Date to Julian Date.

*Syntax:*

> RESULT = FROM_MJD(MJD)

*Arguments*:

> | Argument| Type             | Intent | Optional | Description                                              |
> | ------- | -----------------|--------|--------- | -------------------------------------------------------- |
> | MJD     | DOUBLE PRECISION | IN     | NO       | The Modified Julian Date value to convert to Julian Date.|

*Return value:*

> The return value is DOUBLE PRECISION.

#### FROM_UNIX_INT

*Description:*

> FROM_UNIX_INT Converts a UNIX INTEGER timestamp to Julian Date.

*Syntax:*

> RESULT = FROM_UNIX_INT(UNIX)

*Arguments*:

> | Argument| Type    | Intent | Optional | Description                                  |
> | ------- | ------- |--------|--------- | -------------------------------------------- |
> | UNIX    | INTEGER | IN     | NO       | The UNIX timestamp to convert to Julian Date.|

*Return value:*

> The return value is DOUBLE PRECISION.

#### FROM_UNIX_DBLE

*Description:*

> FROM_UNIX_DBLE Converts a UNIX DOUBLE PRECISION timestamp to Julian Date.

*Syntax:*

> RESULT = FROM_UNIX_DBLE(UNIX)

*Arguments*:

> | Argument| Type             | Intent | Optional | Description                                  |
> | ------- | -----------------|--------|--------- | -------------------------------------------- |
> | UNIX    | DOUBLE PRECISION | IN     | NO       | The UNIX timestamp to convert to Julian Date.|

*Return value:*

> The return value is DOUBLE PRECISION.

#### FROM_VALUES - Converts an array to Julian Date.

*Description:*

> FROM_UNIX(VALUES) Converts an INTEGER array to Julian Date. The array elements are:

> | VALUES Index| Description |
> |-------------|-------------|
> | 1           | YEAR        |
> | 2           | MONTH       |
> | 3           | DAY         |
> | 4           | HOUR        |
> | 5           | MINUTE      |
> | 6           | SECOND      |
> | 7           | MILLISECOND |

*Syntax:*

> RESULT = FROM_VALUES(VALUES)

*Arguments*:

> | Argument| Type                | Intent | Optional | Description                               |
> | ------- | --------------------|------------------ | ----------------------------------------- |
> | VALUES  | INTEGER,DIMENSION(7)| IN     | NO       | The time values to convert to Julian Date.|

*Return value:*

> The return value is DOUBLE PRECISION.

#### FROM_ISO

*Description:*

> FROM_ISO(ISO) Converts a time in ISO or ISOT format to Julian Date. The time format is 'YYYY-mm-dd HH:MM:SS.mss'. The field descriptions are given in the table below. '.mss' is optional. The space delimiter can be any character. For example '2026-04-13T20:30:14' would be a valid string.

> | Specifier| Description |
> |----------|-------------|
> | YYYY     | YEAR        |
> | mm       | MONTH       |
> | dd       | DAY         |
> | HH       | HOUR        |
> | MM       | MINUTE      |
> | SS       | SECOND      |
> | MSS      | MILLISECOND |

*Syntax:*

> RESULT = FROM_ISO(ISO)
 
*Arguments*:

> | Argument| Type                                  | Intent | Optional | Description                             |
> | ------- | ------------------------------------- | -------|----------|---------------------------------------- |
> | ISO     | CHARACTER(LEN=19) or CHARACTER(LEN=23)| IN     | NO       |The ISO string to convert to Julian Date.|

*Return value:*

> The return value is DOUBLE PRECISION.

#### FROM_FORMAT

*Description:*

> FROM_FORMAT(STR, FMT) - Converts a character string to a Julian Date based on a supplied format. The format specifiers are given below. Any invalid specifier is ignored.

> | Specifier | Description |
> | --------- | ----------- |
> | %Y        | 4 digit year (5 digit for negative years) |
> | %m        | 2 digit month (01-12) |
> | %b        | 3 character month abrievation |
> | %B        | Full month name |
> | %d        | 2 digit day (01-31) |
> | %H        | 2 digit hour (00-23) |
> | %M        | 2 digit minute (00-59) |
> | %S        | 2 digit second (00-59) |
> | %f        | 3 digit millisconds (000-999) |
> | %%        | literal % character |

All other characters are literals.

*Syntax:*

> RESULT = FROM_FORMAT(STR, FMT)

*Arguments*:

> | Argument| Type            | Intent | Optional | Description                             |
> | ------- | ----------------|--------| -------- | --------------------------------------- |
> | STR     | CHARACTER(LEN=:)| IN     | NO       | The string to convert to Julian Date.   |
> | FMT     | CHARACTER(LEN=:)| IN     | NO       | The format string that should match STR.|

*Return value:*

> The return value is DOUBLE PRECISION.

#### MONTHIDXFROMFMTSTR

*Description:*

> MONTHIDXFROMFMTSTR(STR,P) Retrieves the month index from a supplied string given the starting position, P, in the string. If a valid month is not in STR, 0 is RETURNED, otherwise the month index is returned.

*Syntax:*

> RESULT = MONTHIDXFROMFMTSTR(STR,P)

*Arguments*:

> | Argument| Type            | Intent | Optional | Description                                           |
> | ------- | ----------------|--------|--------- | ----------------------------------------------------- |
> | STR     | CHARACTER(LEN=:)|        |          | The string containing the month name.                 |
> | P       | INTEGER         | IN     | NO       | The starting position of the month name in the string.|

*Return value:*

> The return value is INTEGER.
