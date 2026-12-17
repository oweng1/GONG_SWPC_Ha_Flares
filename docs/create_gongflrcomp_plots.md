# create_gongflrcomp_plots.f08

## Overview

The create_gongflrcomp_plots.f08 program reads the data read processed by the [ha_afwa_gong_pk_comp.f08](ha_afwa_gong_pk_comp.md) program to generate plots and tables for comparisons between GONG sites. It uses the same configuration file.


## Programming Language

All code was written in GNU Fortran 2008 and has only been run on Ubuntu.

## Required Modules

| Module                  | Documentation                             | Description                                                                               |
|-------------------------|-------------------------------------------| ----------------------------------------------------------------------------------------- |
| stats.f08               | [stats.md](stats.md)                      | Procedures for performing significance testing.                                           |
| linalg.f08              | [linalg.md](linalg.md)                    | Procedures for linear regression.                                                         |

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

    gfortran -g -fcheck=all -o create_gongflrcomp_plots.exe stats.f08 linalg.f08 create_gongflrcomp_plots.f08

## Executing the Program

To run ha_afwa_gong_pk_comp.exe, change to the executable's directory:

    cd /path/to/exectable/

and then enter the command:

    ./create_gongflrcomp_plots.exe /path/to/configfile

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

### Output Data Files

The output data files are given below. The S1 and S2 are the GONG site abrieviations.

| File Name                       | Description                                                                                         |
| ------------------------------- | --------------------------------------------------------------------------------------------------- |
| gongflrareacmp_S1_vs_S2.txt     | Contains flare area data for comparisons between two site. Used to create the comparison plots.     |
| gongflrintensitycmp_S1_vs_S2.txt| Contains flare intensity data for comparisons between two site. Used to create the comparison plots.|

The gongflrareacmp files comprise data lines which have format of 'F8.2 F8.2'. The first column (X) is S2 area values and the second column (Y) is S1 area values.

The gongflrintensitycmp files comprise data lines which have format of 'I2 I2'. The first column (X) is S2 intensity values and the second column (Y) is S1 intensity values.

### Text and LaTeX tables

These files contain the regression statistic for the plots.

| File Name                               | Description                                                                              |
| --------------------------------------- | ---------------------------------------------------------------------------------------- |
| gongflareareacomplin_texttable.txt      | Contains linear fit statistics for the flare area comparisons in a plain text format.    |
| gongflareareacomplin_latextable.txt     | Contains linear fit statistics for the flare area comparisons in a LaTeX format.         |
| gongflareareacomppower_texttable.txt    | Contains power law fit statistics for the flare area comparisons in a plain text format. |
| gongflareareacomppower_latextable.txt   | Contains power law fit statistics for the flare area comparisons in a LaTeX format.      |
| gongflareintensitycomplin_texttable.txt | Contains linear fit statistics for the flare itensity comparisons in a plain text format.|
| gongflareintensitycomplin_latextable.txt| Contains linear fit statistics for the flare intensity comparisons in a LaTeX format.    |

The description of the columns in the LaTeX tables is given in the caption.

The text file column headers are given below. Each column is space delimited.

| Column        | Format| Description                                                                                   |
| ------------- | ------| --------------------------------------------------------------------------------------------- |
| sites_compared| A8    | The sites specified their abrieviations: S1_vs_S2 where S1 is the Y-data and S2 is the X-data.|
| n             | I4    | Number of points in the comparison.                                                           |
| m             | F5.3  | The gradient.                                                                                 |
| Sm            | F5.3  | Standard error in the gradient.                                                               |
| tm            | F7.2  | t-score for m=1.                                                                              |
| pm            | F6.1  | p-value for m=1.                                                                              |
| b             | F8.3  | The intercept.                                                                                |
| Sb            | F7.3  | Standard error in the intercept.                                                              |
| tb            | F7.2  | t-score for b=0.                                                                              |
| pb            | F6.1  | p-value for b=0.                                                                              |
| Se            | F7.3  | Standard error of the fit.                                                                    |
| r             | F5.3  | Correlation coefficient.                                                                      |

### Charts

The GONG flare site comparison plots are as follows:

| File Name                 | Description                                                                  |
| ------------------------- | ---------------------------------------------------------------------------- |
| gongflrareacmplin.png     | Plots showing the flare area comparison using linear fits in png format.     |
| gongflrareacmplin.pdf     | Plots showing the flare area comparison using linear fits in pdf format.     |
| gongflrareacmppower.png   | Plots showing the flare area comparison using power law fits in png format.  |
| gongflrareacmppower.pdf   | Plots showing the flare area comparison using power law fits in pdf format.  |
| gongflrintensitycmplin.png| Plots showing the flare intensity comparison using linear fits in png format.|
| gongflrintensitycmplin.pdf| Plots showing the flare intensity comparison using linear fits in pdf format.|


## Program Description

### DATASET Data Type

Contains parameters comparing two GONG sites, either flare areas or flare intensities.

#### List of Variables Contained in FLARE Data Type

| Variable Name| Type                                      | PUBLIC| Description                                                                                                      |
| ------------ | ----------------------------------------- | ----- |----------------------------------------------------------------------------------------------------------------- |
| XSITE        | CHARACTER(LEN=2)                          | YES   | First GONG site where the flare was observed (site abrieviation) to be compared.                                 |
| YSITE        | CHARACTER(LEN=2)                          | YES   | Second GONG site where the flare was observed (site abrieviation) to be compared.                                |
| XSITENAME    | CHARACTER(LEN=:),ALLOCATABLE              | YES   | XSITE full site name.                                                                                            |
| YSITENAME    | CHARACTER(LEN=:),ALLOCATABLE              | YES   | YSITE full site name.                                                                                            |
| DATAFILE     | CHARACTER(LEN=:),ALLOCATABLE              | YES   | Name of the data file that data was read from.                                                                   |
| N            | INTEGER                                   | YES   | Number of points in the data set.                                                                                |
| X            | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:) | YES   | List of X-values itn the data set.                                                                               |
| Y            | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:) | YES   | List of Y-values itn the data set.                                                                               |

#### Procedures

There are no public or private procedures or operators associated with this data type.

## Program Variables, Constants and Procedures

### Program Variables and Constants

These variables are accessable to any procedure in the ha_afwa_gong_pk_comp.f08 program file.

| Variable Name| Type                                     | Constant| Description                                                                                     |
|--------------|------------------------------------------|---------|-------------------------------------------------------------------------------------------------|
| SITEABR      | CHARACTER(LEN=2),DIMENSION(6)            | YES     | GONG site abrieviations.                                                                        |
| SITENAME     | CHARACTER(LEN=12),DIMENSION(6)           | YES     | GONG site names.                                                                                |
| XSITE        | CHARACTER(LEN=2),DIMENSION(6)            | YES     | GONG site abrieviations for the site's to be plotted on the X-Axis.                             |
| YSITE        | CHARACTER(LEN=2),DIMENSION(6)            | YES     | GONG site abrieviations for the site's to be plotted on the Y-Axis.                             |
| NAREA        | INTEGER                                  | NO      | Total number of flare area lines in the area data file.                                         |
| NINTENSITY   | INTEGER                                  | NO      | Total number of intensity lines in the intensity data file.                                     |
| AREADATA     | DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:)| NO      | The flare area data for all 6 GONG sites.                                                       |
| INTENSITYDATA| DOUBLE PRECISION,ALLOCATABLE,DIMENSION(:)| NO      | The flare intensity data for all 6 GONG sites.                                                  |
| AREAFILE     | CHARACTER(LEN=1024)                      | NO      | The name of the file where the GONG flare area data is stored.                                  |
| INTENSITYFILE| CHARACTER(LEN=1024)                      | NO      | The name of the file where the GONG flare intensity data is stored.                             |
| RESULTSPATH  | CHARACTER(LEN=1024)                      | NO      | Location where results from from [ha_afwa_gong_pk_comp.f08](ha_afwa_gong_pk_comp.md) are stored.|
| PLOTPATH     | CHARACTER(LEN=1024)                      | NO      | Location where the charts and tables are to be stored.                                          |

### Program Procedure Descriptions

The table below gives the names and descriptions of the procedures in the ha_afwa_gong_pk_comp.f08 program file.

| Procedure Name              | Procedure Type    | Description                                                               |
|-----------------------------|-------------------|---------------------------------------------------------------------------|
| LOADCONFIG                  | SUBROUTINE        | Loads parameters from a configuration file.                               |
| GETSITEINDEX                | FUNCTION          | Returns the index of a given site abrieviation.                           |
| PSTRING                     | FUNCTION          | Formats a p-value into a string.                                          |
| LOAD_GONG_AREAS             | FUNCTION          | Loads GONG flare areas from a data file.                                  |
| CREATE_GONG_AREA_DATA       | SUBROUTINE        | Creates the AREADATA array and popultes with appropiate values.           |
| PLOT_GONG_AREAS_LINFIT      | FUNCTION          | Creates plots for the GONG flare area comparisons using a linear fit.     |
| LOAD_GONG_INTENSITIES       | FUNCTION          | Loads GONG intensity areas from a data file.                              |
| CREATE_GONG_INTENSITY_DATA  | SUBROUTINE        | Creates the INTENSITYDATA array and popultes with appropiate values.      |
| PLOT_GONG_INTENSITIES_LINFIT| FUNCTION          | Creates plots for the GONG flare intensity comparisons using a linear fit.|

#### LOADCONFIG

*Description:*

> LOADCONFIG() Gets the configuration parameters from the supplied config file given at the command line.

*Syntax:*

> CALL LOADCONFIG()

#### GETSITEINDEX

*Description:*

> GETSITEINDEX(S) Gets the GONG site designation index from a GONG site abrieviation. If an invalid abrieviation is given the return value is 0, otherwise the corresponding index is returned.

*Syntax:*

> RESULT = GETSITEINDEX(S)

*Arguments*:

> | Argument| Type            | Intent| Optional | Description                        |
> | ------- | --------------- | ----- | -------- | ---------------------------------- |
> | S       | CHARACTER(LEN=2)| IN    | NO       | Two letter GONG site abrieviation. |

*Return value:*

> The return value is INTEGER.

#### PSTRING

*Description:*

> PSTRING(V) Formats a p-value into a string. If the p-value, V, is greater than or equal to 0.0001 then the string returned has format F6.4, Otherwise it will return the literal string '$<0.0001$'.

*Syntax:*

> RESULT = PSTRING(V)

*Arguments*:

> | Argument| Type            | Intent| Optional| Description                        |
> | ------- | --------------- | ----- | ------- | ---------------------------------- |
> | V       | DOUBLE PRECISION| IN    | NO      | The p-value to format              |

*Return value:*

> The return value is CHARACTER(LEN=:),ALLOCATABLE. The length will be either 6 or 9

#### LOAD_GONG_AREAS

*Description:*

> LOAD_GONG_AREAS() Loads the flare areas from the GONG area file created by [ha_afwa_gong_pk_comp.f08](ha_afwa_gong_pk_comp.md). The values are stored in AREADATA and will have DIMENSION(6:NAREA) where NAREA is the number of data lines.

*Syntax:*

> CALL LOAD_GONG_AREAS()


#### CREATE_GONG_AREA_DATA()

*Description:*

> Creates the flare area data sets that are to be plotted and analysed. The datasets are stored in text files named as 'gongflrareacmp_S1_vs_S2.txt' where S1 and S2 are the two site abrieviations that are being compared. The files are stored in the folder specified in PLOTPATH.

*Syntax:*

> CALL CREATE_GONG_AREA_DATA()

#### PLOT_GONG_AREAS_LINFIT

*Description:*

> PLOT_GONG_AREAS_LINFIT() Creates tables and plots for the comparison of flare area between GONG sites. These are linear fits of the area data. The text files show the fit statistics and are saved in plain text and LaTeX table format.

*Syntax:*

> CALL PLOT_GONG_AREAS_LINFIT()

#### PLOT_GONG_AREAS_POWERFIT

*Description:*

> PLOT_GONG_AREAS_POWERFIT() Creates tables and plots for the comparison of flare area between GONG sites. These are power law fits of the area data. The text files show the fit statistics and are saved in plain text and LaTeX table format.

*Syntax:*

> CALL PLOT_GONG_AREAS_POWERFIT()

#### LOAD_GONG_INTENSITIES

*Description:*

> LOAD_GONG_INTENSITIES() Loads the flare intensities from the GONG intensity file created by [ha_afwa_gong_pk_comp.f08](ha_afwa_gong_pk_comp.md). The values are stored in INTENSITYDATA and will have DIMENSION(6:NINTENSITY) where NINTENSITY is the number of data lines.

*Syntax:*

> CALL LOAD_GONG_INTENSITIIES()


#### CREATE_GONG_INTENSITY_DATA()

*Description:*

> Creates the flare intensity data sets that are to be plotted and analysed. The datasets are stored in text files named as 'gongflrintensitycmp_S1_vs_S2.txt' where S1 and S2 are the two site abrieviations that are being compared. The files are stored in the folder specified in PLOTPATH.

*Syntax:*

> CALL CREATE_GONG_INTENSITY_DATA()

#### PLOT_GONG_INTENSITIES_LINFIT

*Description:*

> PLOT_GONG_INTENSITIES_LINFIT() Creates tables and plots for the comparison of flare intenity between GONG sites. These are linear fits of the intensity data. The text files show the fit statistics and are saved in plain text and LaTeX table format.

*Syntax:*

> CALL PLOT_GONG_INTENSITIES_LINFIT()




