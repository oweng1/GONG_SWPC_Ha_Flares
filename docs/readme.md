
# GONG H-Alpha and SWPC H-Alpha Flare Comparison

This project processes GONG H-Alpha images for flares and compares the results to SWPC H-alpha flare events. The code is written in Fortran 2008. Both code and output files are supplied. 

The GONG images were optained from ftp://gong2.nso.edu/HA/haf/

The SWPC event lists were obtained from ftp://ftp.swpc.noaa.gov/pub/warehouse

## 1. Data file locations

The programs expect the GONG H-alpha data files to be in the following locations:

```text
/Path/to/gongfiles/yyyymm/yyyymmdd/yyyymmddHHMMSSIh.fits.fz
```

and The SWPC event files are to be in the following locations:

```text
/Path/to/eventfiles/yyyy_events/yyyymmddevents.txt
```

where yyyy is the year, mm is the month, dd is the day, HH is the hour, MM is the minute, SS is the second and I is the site identifier.

The site identifiers are as follows:

B - Big Bear

C - Cera Tololo

L - Learmonth

M - Mauna Loa

T - Teide

U - Udaipur

## 2. Modules for processing flares

[Angle Procedures Module](anglefuncs.md) - Handles angle conversion and distance calculations.

[Time Procedures Module](timefuncs.md) - Handles time arithmetic, conversion and formatting.

[FITS Procedures Module](fits.md) - Processes simple FITS image files.

[Quick Select Procedures Module](quickselect.md) - Routines for the Quick Select algorithm.

[GONG Processing Procedures Module](readgong.md) - Handles processing of GONG images.
