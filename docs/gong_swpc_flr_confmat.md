# gong_swpc_flr_confmat.f08

## Overview

The gong_swpc_flr_confmat.f08 program reads the data processed by the [ha_afwa_gong_pk_comp.f08](ha_afwa_gong_pk_comp.md) program to generate normalised confusion plots and tables for comparisons between GONG sites ans SWPC H-alpha flare classes.


## Programming Language

All code was written in GNU Fortran 2008 and has only been run on Ubuntu.

## Required  External Programs

### GNU Fortran

The GNU Fortran compiler is required for compiling the code. To install:

    sudo apt-get install gfortran

### GNU Plot

Gnuplot is required in order to produce images. On Debian systems use the following command to install Gnuplot:

    sudo apt-get install gnuplot

## Compilation

These instructions apply to linux.

All modules should be placed into the same folder.

Change to the location where the modules are stored:

    cd /path/to/modules/

Compile the modules as follows:

    gfortran -g -fcheck=all -o gong_swpc_flr_confmat.exe gong_swpc_flr_confmat.f08

## Executing the Program

To run gong_swpc_flr_confmat.f08, change to the executable's directory:

    cd /path/to/exectable/

and then enter the command:

    gong_swpc_flr_confmat.f08 /path/to/configfile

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

## Output Files

The results of the program and stored in several different files and file types.

The GONG two letter site designations are as follows:

|Site Designation|Site Name  |
|----------------|-----------|
|BB              |Big Bear   |
|CT              |Cera Tololo|
|LE              |Learmonth  |
|ML              |Mauna Loa  |
|TD              |Teide      |
|UD              |Udaipur    |

All output files are placed in folder specified by plotpath in the configuration file.

### Output Files

The output data files are given below. The S1 and S2 are the GONG site abrieviations.

| File Name                                 | Description                                                                                                   |
| ----------------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| swpc_gong_flr_match_numbers_texttable.txt | Contains the number of GONG flare matches for each site with SWPC reports in plain text format.               |
| swpc_gong_flr_match_numbers_latextable.txt| Contains the number of GONG flare matches for each site with SWPC reports in LaTeX format.                    |
| SWPC_SS_confmat.txt                       | Contains the data to plot a confusion matrix for GONG site - SWPC comparison. SS is the GONG site designation.|
| swpc_gong_confmat.png                     | The confusion matrices in a png format.                                                                       |
| swpc_gong_confmat.pdf                     | The confusion matrices in a pdf format.                                                                       |

The swpc_gong_flr_match_numbers_texttable.txt file columns are space delimited and are described below. The first line in the file are the column headers.

| Header     | Format| Description                                                                                                 |
| ---------- | ----- | ----------------------------------------------------------------------------------------------------------- |
| Site       | A2    | The GONG site designator for the site compared with SWPC file.                                              |
| SWPC_Flares| I4    | The number of SWPC flares found for which there was a matching valid GONG fits file for the GONG site.      |
| GONG_Flares| I4    | The number of GONG flares found for the GONG site that were within 5 heliographic degrees of the SWPC flare.|
| %_Matches  | F5.1  | The percentage matches for flares between the GONG site and SWPC                                            |

The LaTeX table description is given in the table caption.

The SWPC_SS_confmat.txt files (SS is the two GONG letter site designation) contains the data for the confusion matrices. There are 15 possible flare classes: 0F, 0N, 0B, 1F, 1N, 1B, 2F, 2N, 2B, 3F, 3N, 3B, 4F, 4N, 4B. Each row in the table is the SWPC flare class and each column is the GONG flare class. Each cell is the number of flare matches between GONG to SWPC, normalized to so that each row has a value of 1. The format is of each cell is F5.3 and the columns are space delimited.
 
## Program Description

### SWPCGONGFC Data Type

Contains parameters comparing a GONG site's flare class with a matching SWPC flare class.

#### List of Variables Contained in SWPCGONGFC Data Type

| Variable Name| Type                                      | PUBLIC| Description                                                           |
| ------------ | ----------------------------------------- | ----- |---------------------------------------------------------------------- |
| SITEABR      | CHARACTER(LEN=2)                          | YES   | GONG site where the flare was observed (site abrieviation).           |
| SITENAME     | CHARACTER(LEN=:),ALLOCATABLE              | YES   | GONG SITE full site name.                                             |
| N            | INTEGER                                   | YES   | Number of points in the data set.                                     |
| SWPCCLASS    | CHARACTER(LEN=:),ALLOCATABLE,DIMENSION(:) | YES   | SWPC flare classes that were observed at the same time as GONG flares.|
| GONGCLASS    | CHARACTER(LEN=:),ALLOCATABLE,DIMENSION(:) | YES   | GONG flare classes that were observed at the same time as SWPC flares.|

Not the the paired data for SWPCCLASS and GONGCLASS are for flares that were observed with 5 heliograph*ic degrees of the GONG and SWPC reported locations.

#### Procedures

There are no public or private procedures or operators associated with this data type.

## Program Variables, Constants and Procedures

### Program Variables and Constants

These variables are accessable to any procedure in the ha_afwa_gong_pk_comp.f08 program file.

| Variable Name| Type                                     | Constant| Description                                                                                                      |
|--------------|------------------------------------------|---------|------------------------------------------------------------------------------------------------------------------|
| SITEABR      | CHARACTER(LEN=2),DIMENSION(6)            | YES     | GONG site abrieviations.                                                                                         |
| SITENAME     | CHARACTER(LEN=12),DIMENSION(6)           | YES     | GONG site names.                                                                                                 |
| RESULTSPATH  | CHARACTER(LEN=1024)                      | NO      | Location where results from from [ha_afwa_gong_pk_comp.f08](ha_afwa_gong_pk_comp.md) are stored.                 |
| PLOTPATH     | CHARACTER(LEN=1024)                      | NO      | Location where the charts and tables are to be stored.                                                           |
| NSWPC        | INTEGER                                  | NO      | Number of SWPC flares matched with GONG flares.                                                                  |
| SGFC         | SWPCGONGFC,ALLOCATBLE,DIMENSION(:)       | NO      | The matched SWPC - GONG flare classes for a particular GONG site. Note the dimension is set to 6 in this program.|
| AREADATA     | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:)| NO      | The flare area data for all 6 GONG sites.                                                                        |
| CLS          | CHARACTER(LEN=2),DIMENSION(15)           | YES     | The flare list of flare classes: '0F','0N','0B','1F','1N','1B','2F','2N','2B','3F','3N','3B','4F','4N','4B'.     |

### Program Procedure Descriptions

The table below gives the names and descriptions of the procedures in the ha_afwa_gong_pk_comp.f08 program file.

| Procedure Name              | Procedure Type| Description                                                                                                 |
|-----------------------------|---------------|-------------------------------------------------------------------------------------------------------------|
| LOADCONFIG                  | SUBROUTINE    | Loads parameters from a configuration file.                                                                 |
| GETCLASSINDEX               | FUNCTION      | Returns the index of a given flare class (1-15).                                                            |
| LOADDATA                    | SUBROUITNE    | Loads data from the appropriate result file generated by [ha_afwa_gong_pk_comp.f08](ha_afwa_gong_pk_comp.md)|
| SWPC_GONG_FLR_MATCH_NUMBERS | SUBROUTINE    | Generates the number of flare matches between GONG sites and SWPC, saving them to file.                     |
| CONFUSION_MATRIX            | SUBROUTINE    | Generates the confusion matrix data for SWPC vs GONG site flare classes and plots it.                       |

#### LOADCONFIG

*Description:*

> LOADCONFIG() Gets the configuration parameters from the supplied config file given at the command line.

*Syntax:*

> CALL LOADCONFIG()

#### GETCLASSINDEX

*Description:*

> GETCLASSINDEX(C) Gets the flare class index for a supplied flare class. The return result is from 1 to 5 if it is a valid flare class, zero otherwise.

*Syntax:*

> RESULT = GETCLASSINDEX(C)

*Arguments*:

> | Argument| Type            | Intent| Optional | Description               |
> | ------- | --------------- | ----- | -------- | ------------------------- |
> | C       | CHARACTER(LEN=2)| IN    | NO       | Two character flare class.|

*Return value:*

> The return value is INTEGER.

#### LOADDATA

*Description:*

> LOADDATA() Reads the results file that were created by [ha_afwa_gong_pk_comp.f08](ha_afwa_gong_pk_comp.md). The program looks for the files in the path specified by resultspath in the configuration file.

*Syntax:*

> CALL LOADDATA()

#### SWPC_GONG_FLR_MATCH_NUMBERS

*Description:*

> SWPC_GONG_FLR_MATCH_NUMBERS() Creates the table showing how many GONG flares were matched to SWPC flares for each GONG site.

*Syntax:*

> CALL SWPC_GONG_FLR_MATCH_NUMBERS()


#### CONFUSION_MATRIX

*Description:*

> CONFUSION_MATRIX() Creates the flare comparison confusion matrices for SWPC vs GONG flare classes. The data is stored in text files and both png and pdf charts are created. The files are stored in the folder specified in PLOTPATH.

*Syntax:*

> CALL CONFUSION_MATRIX()




