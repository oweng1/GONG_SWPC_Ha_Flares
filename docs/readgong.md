# readgong.f08

This module contains the GONG data type and subroutines and functions for processing and handling GONG intensity maps, magnetograms and H-alpha images.

## Required Modules

[anglefuncs.f08](anglefuncs.md) - Handles angle conversion and distance calculations.

[timefuncs.f08](timefuncs.md) - Handles time arithmetic, conversion and formatting.

[fits.f08](fits.md) - Processes simple FITS image files.

[quickselectfuncs.f08](quickselect.md) - Routines for the Quick Select algorithm.

## GONG Data Type

GONG - User defined type for handling and processing GONG FITS files

### List of Variables Contained in GONG Data Type

| Variable Name | Type                                        | PUBLIC | Description |
| ------------- | ------------------------------------------- | ------ |----------- |
| IMGTYPE       | CHARACTER                                   | YES    | Designates type of image |
| XSIZE         | INTEGER                                     | YES    | Size of the X-dimension of the image in pixels |
| YSIZE         | INTEGER                                     | YES    | Size of the Y-dimension of the image in pixels |
| DATEOBS       | TIME                                        | YES    | Date and time of image observation |
| SITENAME      | CHARACTER(LEN=:),ALLOCATABLE                | YES    | Full site name where the image was taken |
| SITEABR       | CHARACTER(LEN=:),ALLOCATABLE                | YES    | Site abrieviation where the image was taken |
| IM_XC         | DOUBLE PRECISION                            | YES    | The centre along the X-axis of the disk in the image in pixels |
| IM_YC         | DOUBLE PRECISION                            | YES    | The centre along the Y-axis of the disk in the image in pixels |
| IM_R          | DOUBLE PRECISION                            | YES    | The radius of the disk in the image in pixels |
| IM_DR         | DOUBLE PRECISION                            | YES    | The uncertainty in the radius of the disk in the image in pixels |
| SOLAR_B0      | DOUBLE PRECISION                            | YES    | The solar B-Angle in radians |
| SOLAR_R       | DOUBLE PRECISION                            | YES    | The solar radius in the sky in radians |
| INIMG         | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:,:) | YES    | The image read in from file |
| LCIMG         | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:,:) | YES    | The limb darkening corrected image (only used for H-alpha and Intensity images) |
| LC_N          | INTEGER                                     | YES    | Number of points used in the limb darkenning correction curve |
| LC_RV         | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:)   | YES    | The solar radii of each point in the limb darkenning correction curve |
| LC_PIX        | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:)   | YES    | The pixel value of each point in the limb darkenning correction curve |
| RVPIX         | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:,:) | YES    | The solar radii of each pixel on the disk          |
| LATPIX        | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:,:) | YES    | The heliographic latitude of each pixel on the disk |
| LONPIX        | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:,:) | YES    | The heliographic longitude of each pixel on the disk |
| AREAPIX       | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:,:) | YES    | The area of each pixel on the disk in microhemispheres |
| DAREAPIX      | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:,:) | YES    | The uncertainty of the area of each pixel on the disk in microhemispheres |

### List of Procedure Names Contained in GONG Data Type

| Binding Name   | Procedure Name     | Description |
| ------------   | ------------------ | ----------- |
| COMPUTE_BANGLE |                    | Computes SOLAR_B0 |
| GETPIXPARAM    |                    | Computes RVPIX, LATPIX, LONPIX, AREAPIX and DAREAPIX
| GETHALPHA      |                    | Reads a GONG H-Alpha file |
| GETINTENSITY   |                    | Reads a GONG Intensity file |
| GETMAGNETOGRAM |                    | Reads a GONG Magnetogram file |
| CLEANUP        | GONG_CLEANUP       | Deallocates all arrays |
| LIMBCORRECTION |                    | Performs a limb darkening correction and stores the result in LCIMG (only for Intensity and H-Alpha images) |
| SHOWIMG        | GONG_SHOWIMG       | Creates an image using gnuplot. gnuplot must be installed to use this procedure |
| SHOWLIMBCURVE  | GONG_SHOWLIMBCURVE | Creates a plot showing the results of the limb darkenning correction. gnuplot must be installed to use this procedure |

Note that the Binding name is accessable from outside the module, but the procedure name is not. If the procedure name is not specified then it is the same as the binding name.

### GONG Data Type Procedures

In the following procedures, THIS is the GONG object.

#### COMPUTE_BANGLE

*Description:*

> COMPUTE_BANGLE(THIS) Computes the solar B-angle. The result is stored in THIS%SOLAR_B0

*Syntax:*

> CALL THIS%COMPUTE_BANGLE()

#### GETPIXPARAM

*Description:*

> GETPIXPARAM(THIS) Gets pixel parameters in a GONG Image. The results are stored in THIS%RVPIX, THIS%LATPIX, THIS%LONPIX, THIS%AREAPIX, THIS%AREAPIX, THIS%DAREAPIX

*Syntax:*

> CALL THIS%GETPIXPARAM()

#### LIMBCORRECTION

*Description:*

>LIMBCORRECTION(THIS) Performs a limb darkenning correction on THIS%INIMG. The limb darkenning curve is stored in THIS%LC_N, THIS%LC_RV and THIS%LC_PIX. The limb darkenning corrected image is stored in THIS%LCIMG.

*Syntax:*

> CALL THIS%LIMBCORRECTION

#### GETHALPHA

*Description:*

> GETHALPHA(THIS, HDRKEY, HDRVALUE, ARR, SUCCESS) Processes the values in HDRKEY, HDRVALUE and ARR for a GONG H-Alpha image. Image centre and radius are found, the image is limb darkenning corrected and latitude, longitude, Rv and areas of each pixel on the disk are calculated.

*Syntax:*

> CALL THIS%(HDRKEY, HDRVALUE, ARR, SUCCESS)

*Arguments:*

> | Argument | Type                            | Intent | Optional | Description |
> | -------- | ------------------------------- | ------ | -------- | ----------- |
> | HDRKEY   | CHARACTER(LEN=*),DIMENSION(:)   | IN     | NO       | The list of FITS key names. |
> | HDRVALUE | CHARACTER(LEN=*),DIMENSION(:)   | IN     | NO       | The list of FITS key values corresponding to ecah FITS keyname. |
> | ARR      | DOUBLE PRECISION,DIMENSION(:,:) | IN     | NO       | The two dimensional array holding the image pixel values. |
> | SUCCESS  | LOGICAL                         | OUT    | NO       | TRUE if the arguments were successfully converted fields in the GONG data type, FALSE otherwise. |

#### GETINTENSITY

*Description:*

> GETINTENSITY(THIS, HDRKEY, HDRVALUE, ARR, SUCCESS) Processes the values in HDRKEY, HDRVALUE and ARR for a GONG Intensity image. Image centre and radius are found, the image is limb darkenning corrected and latitude, longitude, Rv and areas of each pixel on the disk are calculated.

*Syntax:*

> CALL THIS%INTENSITY(HDRKEY, HDRVALUE, ARR, SUCCESS)

*Arguments:*

> | Argument | Type                            | Intent | Optional | Description |
> | -------- | --------------------------------| ------ | -------- | ----------- |
> | HDRKEY   | CHARACTER(LEN=*),DIMENSION(:)   | IN     | NO       | The list of FITS key names. |
> | HDRVALUE | CHARACTER(LEN=*),DIMENSION(:)   | IN     | NO       | The list of FITS key values corresponding to ecah FITS keyname. |
> | ARR      | DOUBLE PRECISION,DIMENSION(:,:) | IN     | NO       | The two dimensional array holding the image pixel values. |
> | SUCCESS  | LOGICAL                         | OUT    | NO       | TRUE if the arguments were successfully converted fields in the GONG data type, FALSE otherwise. |

#### GETMAGNETOGRAM

*Description:*

> GETMAGNETOGRAM(THIS, HDRKEY, HDRVALUE, ARR, SUCCESS) Processes the values in HDRKEY, HDRVALUE and ARR for a GONG Magnetogram image. Image centre and radius are found. The latitude, longitude, Rv and areas of each pixel on the disk are calculated. NOte the limb darkenning correction is not needed for the Magnetogram, therefore THIS%LC_RV, THIS%LC_PIX and THIS%LCIMG will remain unallocated.

*Syntax:*

> CALL THIS%GETMAGNETOGRAM(HDRKEY, HDRVALUE, ARR, SUCCESS)

*Arguments:*

> | Argument | Type                            | Intent | Optional | Description |
> | -------- | ------------------------------- | ------ | -------- | ----------- |
> | HDRKEY   | CHARACTER(LEN=*),DIMENSION(:)   | IN     | NO       | The list of FITS key names. |
> | HDRVALUE | CHARACTER(LEN=*),DIMENSION(:)   | IN     | NO       | The list of FITS key values corresponding to ecah FITS keyname. |
> | ARR      | DOUBLE PRECISION,DIMENSION(:,:) | IN     | NO       | The two dimensional array holding the image pixel values. |
> | SUCCESS  | LOGICAL                         | OUT    | NO       | TRUE if the arguments were successfully converted fields in the GONG data type, FALSE otherwise. |

#### SHOWIMG

*Description:*

> SHOWIMG(THIS, FILENAME, XSIZE, YSIZE, MINPIX, MAXPIX, IMTYPE, TEMPPATH) Produces a gnuplot image of the GONG image. To use this routine gnuplot must be installed. FILENAME is the full path for the output image file. It must end in either '.pdf' or '.png'. (XSIZE, YSIZE) is the size of the image (pixels for png and inches for pdf). (MINPIX, MAXPIX) is the minimum and maximum pixel values. IMTYPE can have values of 'inimg' for plotting the original image or 'lcimg' for plotting the limb darkenning corrected image. TEMPPATH is the path to where temporary files are to be stored. This procedure is mostly used for testing.

*Syntax:*

> CALL SHOWIMG(FILENAME, XSIZE, YSIZE, MINPIX, MAXPIX, IMTYPE, TEMPPATH)

*Arguments:*

> | Argument | Type             | Intent | Optional | Description |
> | -------- | ---------------- | ------ | -------- | ----------- |
> | FILENAME | CHARACTER(LEN=*) | IN     | NO       | The full path of the output image. It must end '.png' or .pdf'. |
> | XSIZE    | DOUBLE PRECISION | IN     | NO       | The size along the X axis of the output image. |
> | YSIZE    | DOUBLE PRECISION | IN     | NO       | The size along the Y axis of the output image. |
> | MINPIX   | DOUBLE PRECISION | IN     | NO       | The minimum pixel brightness to be displayed. Pixels darker than MINPIX will be set to MINPIX. |
> | MINPIX   | DOUBLE PRECISION | IN     | NO       | The maximum pixel brightness to be displayed. Pixels brighter than MAXPIX will be set to MAXPIX. |
> | IMTYPE   | CHARACTER(LEN=*) | IN     | NO       | The image type to plot: 'inimg' for the original image, 'lcimg' for the limb darkenning corrected image. |
> | TEMPPATH | CHARACTER(LEN=*) | IN     | NO       | The path where temporary files are stored. |

*Notes:*

> gnuplot must be install to use this procedure.

> GONG_SHOWIMG is the procedure name for SHOWIMG.

#### SHOWLIMBCURVE

*Description:*

> SHOWLIMBCURVE(THIS, FILENAME, XSIZE, YSIZE, TEMPPATH, SHOWTITLE) Produces a gnuplot plot of the limb darkenning curve. To use this routine gnuplot must be installed. FILENAME is the full path for the output image file. It must end in either '.pdf' or '.png'. (XSIZE, YSIZE) is the size of the image (pixels for png and inches for pdf). TEMPPATH is the path to where temporary files are to be stored. SHOWTITLE is TRUE if the title is to be displayed, FALSE itherwise. This procedure is mostly used for testing.

*Syntax:*

> CALL THIS%SHOWIMG(FILENAME, XSIZE, YSIZE, MINPIX, MAXPIX, IMTYPE, TEMPPATH)

*Arguments:*

> | Argument  | Type             | Intent | Optional | Description |
> | --------- | ---------------- | ------ | -------- | ----------- |
> | FILENAME  | CHARACTER(LEN=*) | IN     | NO       | The full path of the output plot. It must end '.png' or .pdf'. |
> | XSIZE     | DOUBLE PRECISION | IN     | NO       | The size along the X axis of the output image. |
> | YSIZE     | DOUBLE PRECISION | IN     | NO       | The size along the Y axis of the output image. |
> | TEMPPATH  | CHARACTER(LEN=*) | IN     | NO       | The path where temporary files are stored. |
> | SHOWTITLE | LOGICAL          | IN     | NO       | If TRUE a title is placed on the plot, otherwise the title is omitted. |

*Notes:*

> gnuplot must be install to use this procedure.

> GONG_SHOWIMG is the procedure name for SHOWIMG.

#### CLEANUP

*Description:*

> CLEANUP() Deallocates all array and sets all variobale to 0, 0.d0 or '' depending on type.

*Syntax:*

> CALL THIS%CLEANUP()

## Other Module Procedures

#### GONG

*Description:*

> GONG(FILE) Is the GONG type constructor. FILE is the full path to a valid GONG FITS file. This constructor reads the file, finds all of the image parameters and performs limb darkenning corrections. If THIS%INIMG is not allocated then the image could not be successfully extracted from the file.

*Syntax:*

> THIS = GONG(FILE)

*Arguments*:

> | Argument | Type             | Intent | Optional | Description |
> | -------- | ---------------- | ------ | -------- | ----------- |
> | FILE     | CHARACTER(LEN=*) | IN     | NO       | The full path to a valid GONG FITS file. |

*Return value:*

> The return value is GONG.

*Notes:*
GONG is the interface for GONG_CONSTRUCTOR. GONG_CONSTRUCTOR is a private procedure.


#### GETSITENAME

*Description:*

> GETSITENAME(SITEABR) Gets the GONG site name from a site abrieviation. The valid site abrieviations and names are given below.

> | Abrieviation | Site Name   |
> | ------------ | ----------- |
> | BB           | Big Bear    |
> | CT           | Cera Tololo |
> | LM           | Learmonth   |
> | ML           | Mauna Loa   |
> | TD           | Teide       |
> | UD           | Udaipur     |

If an invalid abrieviation is given the return value is an empty string, otherwise the corresponding site name is returned.

> RESULT = GETSITENAME(SITEABR)

*Arguments*:

> | Argument | Type             | Intent | Optional | Description |
> | -------- | ---------------- | ------ | -------- | ----------- |
> | SITEABR  | CHARACTER(LEN=*) | IN     | NO       | Two letter GONG site abrieviation. |

*Return value:*

> The return value is CHARACTER(LEN=:),ALLOCATBLE.
