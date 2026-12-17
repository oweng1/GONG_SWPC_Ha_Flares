# ha_afwa_gong_pk_comp.f08

## Overview

The ha_afwa_gong_pk_comp program processes GONG (Global Oscillation Network Group) H-Alpha Images that were taken at the peak H-Alpha flare as reported in SWPC (Space Weather Prediction Center) Event reports. The peak time of the flare, flare location, observing site, flare area, flare intensity, flare importancs class, flare brightness class and difference between SWPC flare location and GONG flare location are all recorded. Images of the flaring region along with the flare histogram are also produced.

The GONG images were optained from ftp://gong2.nso.edu/HA/haf/

The SWPC event lists were obtained from ftp://ftp.swpc.noaa.gov/pub/warehouse

## Programming Language

All code was written in GNU Fortran 2008 and has only been run on Ubuntu.

## Required Modules

| Module                   | Documentation                             | Description                                                                               |
|--------------------------|-------------------------------------------| ----------------------------------------------------------------------------------------- |
| anglefuncs.f08           | [anglefuncs.md](anglefuncs.md)            | Procedures for processing angles.                                                         |
| fits.f08                 | [fits.md](fits.md)                        | Procedures for processing simple FITS files.                                              |
| quickselectfuncs.f08     | [quickselectfuncs.md](quickselectfuncs.md)| Procedures for selecting elements in an array.                                            |
| timefuncs.f08            | [timefuncs.md](timefuncs.md)              | Contains the TIME data type and procedures for working with times.                        |
| readgong.f08             | [readgong.md](readgong.md)                | Contains the GONG data type and procedures for read GONG fits files.                      |
| ha_afwa_gong_pk_comp.f08 | This document.                            | Contains procedures for comparing GONG images with SWPC flare reports at peak flare times.|

## Required  External Programs

### GNU Fortran

The GNU Fortran compiler is required for compiling the code. To install:

    sudo apt-get install gfortran

### GNU Plot

Gnuplot is required in order to produce images. On Debian systems use the following command to install Gnuplot:

    sudo apt-get install gnuplot

### Funpack

Funpack is a compessed FITS file decompression program. It can be downloaded from <a href="https://heasarc.gsfc.nasa.gov/docs/software/fitsio/fpack/fpack.html">HEASARC</a>

## Compilation

These instructions apply to linux.

All modules should be placed into the same folder.

Change to the location where the modules are stored:

    cd /path/to/modules/

Compile the modules as follows:

    gfortran -g -fcheck=all -o /path/to/exectubale/ha_afwa_gong_pk_comp.exe anglefuncs.f08 fits.f08 quickselect.f08 timefuncs.f08 readgong.f08 ha_afwa_gong_pk_comp.f08

## Executing the Program

To run ha_afwa_gong_pk_comp.exe, change to the executable's directory:

    cd /path/to/exectable/

and then enter the command:

    ./ha_afwa_gong_pk_comp.exe /path/to/configfile

The configuration is a plain text file has the format for each line as follows:

    FIELD=VALUE

Valid fields are:

| Field     | Description                                                          |
|-----------|----------------------------------------------------------------------|
|eventpath  | The path to the event data files.                                    |
|gongpath   | The path to the GONG H-Alpha FITS FILES.                             |
|resultspath| The path to the results of processing.                               |
|temppath   | Temporary file path to hold temporary files. These files are deleted.|
|plotpath   | The path to output charts and tables.                                |
|startdt    | Staring date of the files to process in format YYYY-mm-dd.           |
|enddt      | Ending date of the files to process in format YYYY-mm-dd.            |


An example config file is given below:

```
    eventpath=/home/owen/pidisk/data/events/
    gongpath=/home/owen/halpha/
    resultspath=/home/owen/pidisk/fortran/gong/peakflrcomp/
    temppath=/home/owen/ramdrv/
    plotpath=/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/
    startdt=2010-01-01
    enddt=2025-12-31
```


## Input File Directories and Naming Conventions.

### GONG Fits Image Path

The GONG FITS image files must have the following naming structure:

    \path\to\GONGFITS\YYYYmm\YYYYmmdd\YYYYmmddHHMMSSIh.fits.fz

where the specifiers are as follows:

|Specifier|Description     |
|---------|----------------|
|YYYY     |Year            |
|mm       |Month           |
|dd       |Day             |
|HH       |Hour            |
|MM       |Minute          |
|SS       |Second          |
|I        |Site Indentifier|

The Site Identifiers are as follows:

|Site Identifier|Site Name  |
|---------------|-----------|
|B              |Big Bear   |
|C              |Cera Tololo|
|L              |Learmonth  |
|M              |Mauna Loa  |
|T              |Teide      |
|U              |Udaipur    |

The GONG FITS file are on compressed FITS format (.fz) and funpack must be installed to process these files.

### SWPC Event Files Path

The SWPC Event files must have the following naming structure:

    /path/to/events/YYYY_events/YYYYmmddevents.txt

where YYYY, mm, dd are the same fields as for the GONG files.

## Output Files

The results of the program and stored in several different files and file types.

The GONG two letter site designations from the FITS files are as follows:

|Site Designation|Site Name  |
|----------------|-----------|
|BB              |Big Bear   |
|CT              |Cera Tololo|
|LE              |Learmonth  |
|ML              |Mauna Loa  |
|TD              |Teide      |
|UD              |Udaipur    |

### Histogram Files

The histogram files are named as

    /path/to/results/AA/histogram/YYYY/AA_YYYYmmddHHMMSS_HBB.BHLL.L_IB_histogram.txt

where:

|Specifier        |Description                                                                                                                                              |
|-----------------|---------------------------------------------------------------------------------------------------------------------------------------------------------|
|/path/to/results/|The path specified by the resultspath field in the configuatation file.                                                                                  |
|AA               |The two letter site designation from the FITS file header.                                                                                               |
|HBB.B            |The latitude where the flare occured where H is the hemisphere (N or S) and BB.B is the absolute value of the latitude in degrees to one decimal place.  |
|HLL.L            |The longitude where the flare occured where H is the hemisphere (E or W) and LL,L is the absolute value of the longitude in degrees to one decimal place.|                                                                                                                                                      
|YYYY             |The Year of observation.                                                                                                                                 |
|mm               |The Month of observation.                                                                                                                                |
|dd               |The Day of observation.                                                                                                                                  |
|HH               |The Hour of observation.                                                                                                                                 |
|MM               |The Minute of observation.                                                                                                                               |
|SS               |The Second of observation.                                                                                                                               |
|IB               |The Flare Class (Importance, Brightness).                                                                                                                |

The histogram data in each file has the following format:

|Field|Description                |
|-----|---------------------------|
|I2   |Two digit intensity (0-63).|
|A1   |Space Delimiter.           |
|F7.2 |Area in microhemisphers.   |

### Image Files

The image files are named as

    /path/to/results/AA/image/YYYY/AA_YYYYmmddHHMMSS_HBB.BHLL.L_IB_image.txt

where the specifiers are the same as for the histogram files.

These files contain a matrix of 513x513 F5.1 values that are space delimited theat give the intensity of each pixel. The matrix is centred on the flare center. Each line contains 513 values and there are 513 lines.

### Plot Files

The plot files are named as

    /path/to/results/AA/image/YYYY/AA_YYYYmmddHHMMSS_HBB.BHLL.L_IB_plot.pdf

and

    /path/to/results/AA/image/YYYY/AA_YYYYmmddHHMMSS_HBB.BHLL.L_IB_plot.png

These are the same images, just in both pdf and png formats. The specifiers are the same as for the histogram files.

### Text Files

The text files are named as

    /path/to/results/AA/text/AA_results.txt

where AA is the two letter site designation from the FITS file header.

The data format is a follows:

|Field|Description                                                                           |
|-----|--------------------------------------------------------------------------------------|
|A19  |SWPC Date in 'YYYY-mm-ddTHH:MM:SS' format.                                            |
|A1   |' ' Field seperator                                                                   |
|A10  |SWPC Flare location, 5 character latitude then 5 character longitude.                 |
|A1   |' ' Field seperator                                                                   |
|I1   |SWPC Flare importance class (0 to 4)                                                  |
|A1   |SWPC Flare brightness class (F, N, B)                                                 |
|A1   |' ' Field seperator                                                                   |
|I4   |SWPC Region number                                                                    |
|A3   |' \| ' Seperator between SWPC flare data and GONG flare data                          |
|A2   |GONG two letter site designator.                                                      |
|A1   |' ' Field seperator                                                                   |
|A19  |GONG Date in 'YYYY-mm-ddTHH:MM:SS' format.                                            |
|A10  |GONG Flare location, 5 character latitude then 5 character longitude.                 |
|A1   |' ' Field seperator                                                                   |
|F7.2 |GONG Flare area in microhemisphers.                                                   |
|A1   |' ' Field seperator                                                                   |
|I2   |GONG Flare intensity (16-63)                                                          |
|A1   |' ' Field seperator                                                                   |
|I1   |GONG Flare importance class (0 to 4)                                                  |
|A1   |GONG Flare brightness class (F, N, B)                                                 |
|A3   |' \| ' Seperator between GONG flare data and distance between the GONG and SWPC flare.|
|A6.2 |Distance between GONG flare and SWPC flare in degrees.                                |

If the GONG fields are not present then a GONG flare was not detected at the time of the SWPC flare.

### GONG Area Comparison File

The format of the GONG area comparison file is:

    /path/to/results/gongflareareacomp.txt

The first line of this file contains space delimited two letter GONG site designators for each of the 6 sites.

Each subsequent line contains 6 space delimited values of format F8.2, which is the area in microhemispheres of a flare observed at the site for the columns. If a column contains a value of 0.0 then that site did not observe the flare.

### GONG Intensity Comparison File

The format of the GONG area comparison file is:

    /path/to/results/gongflareintensitycomp.txt

The first line of this file contains space delimited two letter GONG site designators for each of the 6 sites.

Each subsequent line contains 6 space delimited values of format I2, which is the intensity relative to the background intensity (background intensity is set to 10) of a flare observed at the site for the columns. If a column contains a value of 0 then that site did not observe the flare.

## Program User Defined Types

### FLARE Data Type

Contains parameters for a flare extracted from a GONG FITS Images.

#### List of Variables Contained in FLARE Data Type

| Variable Name| Type                                        | PUBLIC| Description                                                                                                      |
| ------------ | ------------------------------------------- | ----- |----------------------------------------------------------------------------------------------------------------- |
| SITE         | CHARACTER(LEN=:),ALLOCATBLE                | YES   | GONG site where the flare was observed.                                                                          |
| TM           | TIME                                        | YES   | Time when the flare was observed. TIME is defined in the timefuncs.f08 module ([timefuncs.md](timefuncs.md))     |
| LAT          | DOUBLE PRECISION                            | YES   | Heliographic latitude of the flare.                                                                              |
| LON          | DOUBLE PRECISION                            | YES   | Heliographic longitude of the flare.                                                                             |
| AREA         | DOUBLE PRECISION                            | YES   | Area of the flare in microhemispheres.                                                                           |
| INTENSITY    | INTEGER                                     | YES   | Intensity of the flare relative to the background continuum. The background is set to 10.                        |
| IMPORTANCE   | CHARACTER                                   | YES   | Importance class of the flare (0, 1, 2, 3, 4).                                                                   |
| BRIGHTNESS   | CHARACTER                                   | YES   | Brightness class of the flare (F, N, B).                                                                         |
| HISTOGRAM    | DOUBLE PRECISION,DIMENSION(0:63)            | YES   | The intensity histogram of the flare. Note that the array index starts at 0.                                     |
| IMAGE        | DOUBLE PRECISION<ALLOCATABLE,DIMENSION(:,:) | YES   | Array that contains pixel intensities centred on the flare centre. The array is later allocated to be (513, 513).|

#### Procedures

There are no public or private procedures or operators associated with this data type.

### EVENT Data Type

Contains parameters for a flare read from an SWPC event file.

#### List of Variables Contained in EVENT Data Type

| Variable Name| Type                                       | PUBLIC| Description                                                                                                      |
| ------------ | ------------------------------------------ | ----- |----------------------------------------------------------------------------------------------------------------- |
| TM           | TIME                                       | YES   | Time when the flare was observed. TIME is defined in the timefuncs.f08 module ([timefuncs.md](timefuncs.md))     |
| LAT          | DOUBLE PRECISION                           | YES   | Heliographic latitude of the flare.                                                                              |
| LON          | DOUBLE PRECISION                           | YES   | Heliographic longitude of the flare.                                                                             |
| IMPORTANCE   | CHARACTER                                  | YES   | Importance class of the flare (0, 1, 2, 3, 4).                                                                   |
| BRIGHTNESS   | CHARACTER                                  | YES   | Brightness class of the flare (F, N, B).                                                                         |
| RGN          | CHARACTER(LEN=4)                           | YES   | SWPC region number (usually 4 digits).                                                                           |

## Program Variables, Constants and Procedures

### Program Variables and Constants

These variables are accessable to any procedure in the ha_afwa_gong_pk_comp.f08 program file.

| Variable Name | Type                          | Constant| Description                                                                                                                                   |
|---------------|-------------------------------|---------|-----------------------------------------------------------------------------------------------------------------------------------------------|
| G             | GONG                          | NO      | Data read from the GONG FITS file. The GONG data type and associated procedures can be found in [readgong.f08](readgong.md).                  |
| EVENTPATH     | CHARACTER(LEN=1024)           | NO      | The path to where the SWPC Event files are stored.                                                                                            |
| GONGPATH      | CHARACTER(LEN=1024)           | NO      | The path to where the GONG FITS files are stored.                                                                                             |
| RESULTSPATH   | CHARACTER(LEN=1024)           | NO      | The path where the results of processing are to be stored.                                                                                    |
| TEMPPATH      | CHARACTER(LEN=1024)           | NO      | The path to where temporary files are stored. Temporary files are deleted after use.                                                          |
| AREAFILE      | CHARACTER(LEN=1024)           | NO      | The file where GONG flare areas are to be stored.                                                                                             |
| INTENSITYFILE | CHARACTER(LEN=1024)           | NO      | The file where GONG flare intensities are to be stored.                                                                                       |
| NE            | INETGER                       | NO      | The number of SWPC flare events found in the Event files.                                                                                     |
| EVENTS        | EVENT,ALLOCATBLE,DIMENSION(:) | NO      | The list of SWPC events read from Event files.                                                                                                |
| STARTDT       | TIME                          | NO      | The date of the start of the data to be processed. The TIME data type and associated procedures can be found in [timefuncs.f08](timefuncs.md).|
| ENDDT         | TIME                          | NO      | The date of the end of the data to be processed. The TIME data type and associated procedures can be found in [timefuncs.f08](timefuncs.md).  |
| SITEABR       | CHARACTER(LEN=2),DIMENSION(6) | YES     | The GONG site designators as given in the GONG FITS files.                                                                                    |


### Program Procedure Descriptions

The table below gives the names and descriptions of the procedures in the ha_afwa_gong_pk_comp.f08 program file.

| Procedure Name | Procedure Type      | Description                                                                |
|----------------|---------------------|----------------------------------------------------------------------------|
| LOADCONFIG     | SUBROUTINE          | Loads parameters from a configuration file.                                |
| WRITEAREAINTHDR| SUBROUTINE          | Writes the headers for the GONG flare area file and intensity file.        |
| GETSITEINDEX   | FUNCTION            | Returns the index of a given site abrieviation.                            |
| EVENTFROMLINE  | FUNCTION            | Converts a line read from an Event file to an EVENT object.                |
| LOADEVENTFLARES| SUBROUTINE          | Loads SWPC Events from the Event files.                                    |
| EVENT2STR      | FUNCTION            | Returns a String representation of the given event.                        |
| GETGONGFILES   | SUBROUTINE          | Gets the list of GONG FITS file stored in the GONGPATH for a given UT day. |
| WRITEOUTPUT    | SUBROUTINE          | Creates files and writes output for the supplied SWPC event and GONG flare.|
| PROCESS        | SUBROUTINE          | Processes the GONG FITS files for each SWPC Event.                         |
| GETHAFPACK     | SUBROUTINE          | Extracts and reads a GONG Compressed fits file.                            |
| GROUPFLAREPIX  | RECURSIVE SUBROUTINE| Recursively finds adjacent flaring pixels in a GONG image.                 |
| FINDADJFLARES  | SUBROUTINE          | Groups all flaring regions within 5 degrees of each other.                 |
| FORMATPOS      | FUNCTION            | Formats a latitude or longitude into a string format.                      |
| LATLON2STR     | FUNCTION            | Formats a the position of a flare into a string format.                    |
| FLARE2STR      | FUNCTION            | Formats a GONG flare into a string.                                        |
| FLAREPLOT      | SUBROUTINE          | Creates the histogram plot and flare image.                                |
| FLARECLEANUP   | SUBROUTINE          | Deallocates all arrays in a FLARE object.                                  |
| PROCESSFLARE   | SUBROUTINE          | Processes a flare found in a GONG image.                                   |
| FINDFLARE      | SUBROUTINE          | Finds all flares in a GONG image.                                          |

#### LOADCONFIG

*Description:*

> LOADCONFIG() Gets the configuration parameters from the supplied config file given at the command line.

*Syntax:*

> CALL LOADCONFIG()

#### WRITEAREAINTHDR

*Description:*

> WRITEAREAINTHDR() Creates the GONG flare area file and GONG flare intensity file and place the headers (site designations) at the top of the file.

*Syntax:*

> CALL WRITEAREAINTHDR()

#### GETSITEINDEX

*Description:*

> GETSITEINDEX(S) Gets the GONG site designation index from a GONG FITS File site abrieviation. If an invalid abrieviation is given the return value is 0, otherwise the corresponding index is returned.

*Syntax:*

> RESULT = GETSITEINDEX(S)

*Arguments*:

> | Argument| Type            | Intent| Optional | Description                        |
> | ------- | --------------- | ----- | -------- | ---------------------------------- |
> | S       | CHARACTER(LEN=2)| IN    | NO       | Two letter GONG site abrieviation. |

*Return value:*

> The return value is INTEGER.

#### EVENTFROMLINE

*Description:*

> EVENTFROMLINE(DT, LINE) Converts a line read from an Event file to an EVENT object. 

*Syntax:*

> RESULT = EVENTFROMLINE(DT, LINE)

*Arguments*:

> | Argument| Type             | Intent| Optional| Description                                  |
> | ------- | ---------------- | ----- | ------- | -------------------------------------------- |
> | DT      | TIME             | IN    | NO      | The Date that the SWPC flare was observed on.|
> | LINE    | CHARACTER(LEN=*) | IN    | NO      | The line read in from the SWPC file          |

*Return value:*

> The return value is EVENT.

#### LOADEVENTFLARES

*Description:*

> LOADEVENTFLARES() Loads SWPC Events from the Event files. The number of events are stored in NE and the eventes are stored in the EVENTS array.

*Syntax:*

> CALL LOADEVENTFLARES()

#### EVENT2STR

*Description:*

> EVENT2STR(E) Returns a String representation of the given event.

*Syntax:*

> RESULT = EVENT2STR(E)

*Arguments*:

> | Argument| Type  | Intent| Optional| Description                       |
> | ------- | ----- | ----- | ------- | --------------------------------- |
> | E       | EVENT | IN    | NO      | The event to convert to a string. |

*Return value:*

> The return value is CHARACTER(LEN=38). The string format is given in the table below.

> |Field|Description                                                                           |
> |-----|--------------------------------------------------------------------------------------|
> |A19  |SWPC Date in 'YYYY-mm-ddTHH:MM:SS' format.                                            |
> |A1   |' ' Field seperator                                                                   |
> |A10  |SWPC Flare location, 5 character latitude then 5 character longitude.                 |
> |A1   |' ' Field seperator                                                                   |
> |I1   |SWPC Flare importance class (0 to 4)                                                  |
> |A1   |SWPC Flare brightness class (F, N, B)                                                 |
> |A1   |' ' Field seperator                                                                   |
> |I4   |SWPC Region number                                                                    |

#### GETGONGFILES

*Description:*

> GETGONGFILES(TM, NFILES, FILES) Gets the GONG FITS file names from a specific UT day.

*Syntax:*

> CALL LOADEVENTFLARES()

*Arguments*:

> | Argument | Type                                     | Intent| Optional| Description                                                                                                              |
> | -------  | ---------------------------------------- | ----- | ------- | ------------------------------------------------------------------------------------------------------------------------ |
> | TM       | TIME                                     | IN    | NO      | The UT day to get the GONG FITS file names for.                                                                          |
> | NFILES   | INTEGER                                  | OUT   | NO      | The number of file names retrieved.                                                                                      |
> | FILES    | CHARACTER(LEN=*),ALLOCATBLE,DIMENSION(:) | OUT   | NO      | The list of file names retrieved. The length of the string must be long enough to hold the full path of a GONG FITS file.|

#### WRITEOUTPUT

*Description:*

> WRITEOUTPUT(E, NF, F, AREA, INTENSITY) Writes all output files for the matching GONG flare to an SWPC Event flare. It also updates the AREA and INTENSITY arrays.

*Syntax:*

> CALL WRITEOUTPUT(E, NF, F, AREA, INTENSITY)

*Arguments:*

> | Argument | Type                         | Intent| Optional| Description                                                                           |
> | -------- | ---------------------------- | ----- | ------- | ------------------------------------------------------------------------------------- |
> | E        | EVENT                        | IN    | NO      | The SWPC Event that has been processed.                                               |
> | NF       | INTEGER                      | IN    | NO      | The number of GONG flares that have been found occuring at the same time as EVENT E.  |
> | F        | FLARE,DIMENSION(:)           | IN    | NO      | The list of GONG flares that have been found occuring at the same time as EVENT E.    |
> | AREA     | DOUBLE PRECISION,DIMENSION(6)| INOUT | NO      | 6 element array containing the area of the same flare observed at each GONG site.     |
> | INTENSITY| INTEGER,DIMENSION(6)         | INOUT | NO      | 6 element array containing the intensity of the same flare observed at each GONG site.|

#### WRITEAREAINTDATA

*Description:*

> WRITEAREAINTDATA(AREA, INTENSITY) Writes the areas and intensities for a flare observed at the same time at different GONG sites. This data is aved in the AREAFILE and INTENSITYFILE.

*Syntax:*

> CALL WRITEAREAINTDATA(AREA, INTENSITY)

*Arguments:*

> | Argument | Type                                    | Intent| Optional| Description                                                  |
> | -------- | --------------------------------------- | ----- | ------- | ------------------------------------------------------------ |
> | AREA     | DOUBLE PRECISION,DIMENSION(6)           | IN    | NO      | The flare areas to save to file observed at GONG sites.      |
> | INTENSITY| DOUBLE PRECISION,DIMENSION(6)           | IN    | NO      | The flare intensities to save to file observed at GONG sites.|

#### PROCESS

*Description:*

> PROCESS() processes each SWPC Event finding matching flares in GONG FITS images. Results and images are written to file.

*Syntax:*

> CALL PROCESS()

#### GETHAFPACK

*Description:*

> GETHAFPACK(FPACKFILE, TEMPFILE, SUCCESS) Reads a GONG compressed FITS file (.fz). The fpack file is extracted to TEMPFILE. The extracted GONG image is stored in G. If the file was extracted and read successfully then SUCCESS will be TRUE, otherwise FALSE. TEMPFILE is deleted when the read is completed.

*Syntax:*

> CALL GETHAFPACK(FPACKFILE, TEMPFILE, SUCCESS)

*Arguments:*

> | Argument | Type                                    | Intent| Optional| Description                                                  |
> | -------- | --------------------------------------- | ----- | ------- | ------------------------------------------------------------ |
> | AREA     | DOUBLE PRECISION,DIMENSION(6)           | IN    | NO      | The flare areas to save to file observed at GONG sites.      |
> | INTENSITY| DOUBLE PRECISION,DIMENSION(6)           | IN    | NO      | The flare intensities to save to file observed at GONG sites.|

#### GROUPFLAREPIX

*Description:*

> GROUPFLAREPIX(FPIX, DONE, N, XPIX, YPIX, X, Y) Finds adjacent flaring pixels to other pixels. It uses a floodfill algorithm. FPIX is a LOGICAL 2D array that holds true for pixels that are flaring and false otherwise. DONE is also a logical array that holds true if its corresponding pixel in FPIX has been checked. This subroutine is recursive and calls itself. The recursion will stop if 100000 or more flaring pixels are found in a group or no more adjacent flaring pixels are found.

*Syntax:*

> CALL GROUPFLAREPIX(FPIX, DONE, N, XPIX, YPIX, X, Y)

*Arguments:*

> | Argument| Type                  | Intent| Optional| Description                                                                                                       |
> | ------- | --------------------- | ----- | ------- | ----------------------------------------------------------------------------------------------------------------- |
> | FPIX    | LOGICAL,DIMENSION(:,:)| IN    | NO      | Array the same size as the GONG image that whose values are TRUE if a pixel is flaring and FALSE otherwise.       |
> | DONE    | LOGICAL,DIMENSION(:,:)| INOUT | NO      | Array that holds if a pixel has been checked if it is flaring. Elements of DONE can be changed in this subroutine.|
> | N       | INTEGER               | INOUT | NO      | Number of pixels in the current group. This will be updated in this routine.                                      |
> | XPIX    | INTEGER,DIMENSION(:)  | INOUT | NO      | Array holding the X-axis pixel positions of each flaring pixel in the group.                                      |
> | YPIX    | INTEGER,DIMENSION(:)  | INOUT | NO      | Array holding the Y-axis pixel positions of each flaring pixel in the group.                                      |
> | X       | INTEGER               | IN    | NO      | Value of a X-axis seed of a flaring pixel to start the recursion.                                                 |
> | Y       | INTEGER               | IN    | NO      | Value of a Y-axis seed of a flaring pixel to start the recursion.                                                 |

#### FINDADJFLARES

*Description:*

> FINDADJFLARES(FPIX, DONE, N, XPIX, YPIX) Takes a flare region stored in XPIX and YPIX and finds other flares that are within 5 degrees. DONE, N, XPIX and YPIX are all updated if nearby flare flares are found.

*Syntax:*

> CALL FINDADJFLARES(FPIX, DONE, N, XPIX, YPIX)

*Arguments:*

> | Argument| Type                  | Intent| Optional| Description                                                                                                       |
> | ------- | --------------------- | ----- | ------- | ----------------------------------------------------------------------------------------------------------------- |
> | FPIX    | LOGICAL,DIMENSION(:,:)| IN    | NO      | Array the same size as the GONG image that whose values are TRUE if a pixel is flaring and FALSE otherwise.       |
> | DONE    | LOGICAL,DIMENSION(:,:)| INOUT | NO      | Array that holds if a pixel has been checked if it is flaring. Elements of DONE can be changed in this subroutine.|
> | N       | INTEGER               | INOUT | NO      | Number of pixels in the current group. This will be updated in this routine.                                      |
> | XPIX    | INTEGER,DIMENSION(:)  | INOUT | NO      | Array holding the X-axis pixel positions of each flaring pixel in the group.                                      |
> | YPIX    | INTEGER,DIMENSION(:)  | INOUT | NO      | Array holding the Y-axis pixel positions of each flaring pixel in the group.                                      |

#### FORMATPOS

*Description:*

> FORMATPOS(NUM, HEM) Formats a latitude or longitude into a five character string, with the first character being the hemisphere and the last 4 characters being the numeric value. The NUM argument is the position in radians from -pi/2 to +pi/2 and the HEM argument is either 'ns' for latitude or 'ew' for longitude.

*Syntax:*
> RESULT = FORMAT(NUM, HEM)

*Arguments:*

> | Argument| Type            | Intent| Optional| Description                                                     |
> | ------- | --------------- | ----- | ------- | --------------------------------------------------------------- |
> | NUM     | DOUBLE PRECISION| IN    | NO      | The value of latitude or longitude in radians.                  |
> | HEM     | CHARACTER(LEN=2)| IN    | NO      | The hemisphere, either 'ns' for latitude or 'ew' for longitude. |

*Return value:*

> The return value is CHARACTER(LEN=5). The first character is 'N', 'S', 'E' or 'W' and remaining for characters are formatted as F4.1, with left zero padding.

#### LATLON2STR

*Description:*

> LATLON2STR(LAT, LON) converts a latititude and longitude (in radians) to a string representation using the FORMATPOS function.

*Syntax:*

> RESULT = LATLON2STR(LAT, LON)

*Arguments:*

> | Argument| Type            | Intent| Optional| Description                       |
> | ------- | --------------- | ----- | ------- | --------------------------------- |
> | LAT     | DOUBLE PRECISION| IN    | NO      | The value of latitude in radians. |
> | LON     | DOUBLE PRECISION| IN    | NO      | The value of latitude in radians. |

*Return value:*

> The return value is CHARACTER(LEN=10). The first 5 characters are latitude and the second 5 characters are longitude. The format of each is given by FORMATPOS.

#### FLARE2STR

*Description:*

> FLARE2STR(F) creates a string representation of a FLARE object.

*Syntax:*

> RESULT = FLARE2STR(F)

*Arguments:*

> | Argument| Type | Intent| Optional| Description                              |
> | ------- | ---- | ----- | ------- | ---------------------------------------- |
> | F       | FLARE| IN    | NO      | FLARE object to be converted to a string.|

*Return value:*

> The return value is CHARACTER(LEN=47). The format of the RESULT is given below.

| Field| Description                                                          |
|----- | -----------                                                          |
|A2    |GONG two letter site designator.                                      |
|A1    |' ' Field seperator                                                   |
|A19   |GONG Date in 'YYYY-mm-ddTHH:MM:SS' format.                            |
|A10   |GONG Flare location, 5 character latitude then 5 character longitude. |
|A1    |' ' Field seperator                                                   |
|F7.2  |GONG Flare area in microhemisphers.                                   |
|A1    |' ' Field seperator                                                   |
|I2    |GONG Flare intensity (16-63)                                          |
|A1    |' ' Field seperator                                                   |
|I1    |GONG Flare importance class (0 to 4)                                  |
|A1    |GONG Flare brightness class (F, N, B)                                 |

#### FLAREPLOT

*Description:*

> FLAREPLOT(F) Generates both a histogram and image of the data in F. Two images are created, a pdf and png, of the same data. The histogram and image are displayed on the same plot as a gnuplot multiplot. gnuplot must be installed to use this procedure.

*Syntax:*

> CALL FLAREPLOT(F)

*Arguments:*

> | Argument| Type | Intent| Optional| Description          |
> | ------- | ---- | ----- | ------- | -------------------- |
> | F       | FLARE| IN    | NO      | FLARE object to plot.|

#### FLARECLEANUP

*Description:*

> FLARECLEANUP(F) Deallocates arrays in the FLARE object F.

*Syntax:*

> CALL FLARECLEANUP(F)

*Arguments:*

> | Argument| Type | Intent| Optional| Description                |
> | ------- | ---- | ----- | ------- | -------------------------- |
> | F       | FLARE| IN    | NO      | FLARE object to deallocate.|

#### PROCESSFLARE

*Description:*

> PROCESSFLARE(NF, F, FPIX, N, XPIX, YPIX) Processes flare data. FPIX is a 2d array that holds which pixels are flaring, N is the number of flaring pixels in a single flaring group, and XPIX and YPIX are the positions of the pixels in the flaring group. FPIX is declared as INTENT(INOUT) as it may be manipulated in the routine, but it is reset to its orignal values at the end of the procedure.

*Syntax:*

> CALL PROCESSFLARE(NF, F, FPIX, N, XPIX, YPIX)

*Arguments:*

> | Argument| Type                         | Intent| Optional| Description                                                                                                                                                                                                   |
> | ------- | ---------------------------- | ----- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
> | NF      | INTEGER                      | INOUT | NO      | Number of GONG FLARES found in the current GONG image. It is updated in this procedure.                                                                                                                       |
> | F       | FLARE,ALLOCATBLE,DIMENSION(:)| INOUT | NO      | The list of FLARES found in the current GONG image. It is updated in this procedure.                                                                                                                          |
> | FPIX    | LOGICAL,DIMENSION(:,:)       | INOUT | NO      | Array the same size as the GONG image that whose values are TRUE if a pixel is flaring and FALSE otherwise. The array may be changed in this procedure, but is reset to it's original values at procedure end.|
> | N       | INTEGER                      | INOUT | NO      | Number of pixels in the current group.                                                                                                                                                                        |
> | XPIX    | INTEGER,DIMENSION(:)         | INOUT | NO      | Array holding the X-axis pixel positions of each flaring pixel in the group.                                                                                                                                  |
> | YPIX    | INTEGER,DIMENSION(:)         | INOUT | NO      | Array holding the Y-axis pixel positions of each flaring pixel in the group.                                                                                                                                  |

#### FINDFLARES

*Description:*

> FINDFLARES(NF, F) Finds all FLARES in a GONG image. The GONG object (G) which is being processed is declared in the main part of the program.

*Syntax:*

> CALL FINDFLARES(NF, F)

*Argument:*

> | Argument| Type                          | Intent| Optional| Description                                      |
> | ------- | ----------------------------- | ----- | ------- | ------------------------------------------------ |
> | NF      | INTEGER                       | OUT   | NO      | The number of flares found in the GONG image (G).|
> | F       | FLARE,ALLOCATABLE,DIMENSION(:)| OUT   | NO      | Array in which to store found FLARE objects.     |