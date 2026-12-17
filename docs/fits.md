# fits.f08

This module contains functions for processing a simple fits image file. The image file should only have one HDU.

## Procedures

### EXTRACTKEYVALUE

*Description:*

> EXTRACTKEYVALUE(LINE, KEY, VALUE) Extracts the key name and its value from a character string. This procedure is private to the FITS module.

*Syntax:*

> CALL EXTRACTKEYVALUE(LINE, KEY, VALUE)
    
*Arguments*:

> | Argument | Type             | Intent | Optional | Description |
> | -------- | ---------------- | ------ | -------- | ----------- |
> | LINE     | CHARACTER(LEN=*) | IN     | NO       | String that holds a line of text containg the a FITS header key and value. |
> | KEY      | CHARACTER(LEN=*) | OUT    | NO       | String that contains the extracted FITS key name. The length must be at least 8 characters. |
> | VALUE    | CHARACTER(LEN=*) | OUT    | NO       | String that contains the corresponding value for the key name. The maximum length of a FITS value is 71 characters, so the string should be that length. |

*Notes:*

> EXTRACTKEYVALUE is a private procedure and is only called from within the FITS module.

### READFITSFILE 

*Description:*

> READFITSFILE(INFILE,NKEYS,HDRKEY,HDRVALUE,ARR) Reads a simple fits file. The full path to the file is INFILE. The number of keys read is given by NKEYS. HDRKEY holds the key names, must be an allocatable character array of at least LEN=8 and is INTENT(OUT). VALUE holds the key values, should be an allocatable character array of at least LEN=71 and is INTENT(OUT).  

*Syntax:*

> CALL READFITSFILE(INFILE,NKEYS,HDRKEY,HDRVALUE,ARR)
    
*Arguments*:

> | Argument | Type                                      | Intent | Optional | Description |
> | -------- | ----------------------------------------- | ------ | -------- | ----------- |
> | INFILE   | CHARACTER(LEN=*)                          | IN     | NO       | The full path to the FITS file. |
> | NKEYS    | INTEGER                                   | OUT    | NO       | Number of FITS header keys found. |
> | KEY      | CHARACTER(LEN=*),ALLOCATABLE,DIMENSION(:) | OUT    | NO       | Character string array thay contains the list of FITS header keys. The character length should be at least 8. |
> | VALUE    | CHARACTER(LEN=*),ALLOCATABLE,DIMENSION(:) | OUT    | NO       | Character string array thay contains the list of FITS header values. The character length should be at least 71.|


### GETKEYVALUE

*Description:*

> GETKEYVALUE(HDRKEY,HDRVALUE,KEYNAME,VALUE,SUCCESS) - Extracts the value for the key specified by KEYNAME. It is empty if the KEYNAME was not found. SUCCESS is TRUE if KEYNAME was found and FALSE otherwise.

*Syntax:*

> CALL GETKEYVALUE(HDRKEY,HDRVALUE,KEYNAME,VALUE,SUCCESS)
    
*Arguments*:

> | Argument | Type                                            | Intent | Optional | Description |
> | -------- | ----------------------------------------------- | ------ | -------- | ----------- |
> | HDRKEY   | CHARACTER(LEN=*),DIMENSION(:)                   | IN     | NO       | The list of FITS key names. |
> | HDRVALUE | CHARACTER(LEN=*),DIMENSION(:)                   | IN     | NO       | The list of FITS key values corresponding to ecah FITS keyname. |
> | KEYNAME  | CHARACTER(LEN=*)                                | IN     | NO       | The key name to search for. |
> | VALUE    | CHARACTER(LEN=*) or INTEGER or DOUBLE PRECISION | OUT    | NO       | The value in the key name in one of the types specified. |

*Notes:*

> GETKEYVALUE is an interface for the following subroutines: GETKEYVALUE_STR, GETKEYVALUE_INT and GETKEYVALUE_DBLE. These procedures are private and not accessable outdide the FITS module.
