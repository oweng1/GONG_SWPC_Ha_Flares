# GONG H-Alpha and SWPC H-Alpha Flare Comparison

All code and results are supplied as is and come with no warranty.

This project processes GONG H-Alpha images for flares and compares the results to SWPC H-alpha flare events. The code is written in Fortran 2008. Both code and output files are supplied.

The GONG images were optained from <a href="ftp://gong2.nso.edu/HA/haf/">ftp://gong2.nso.edu/HA/haf/</a>

The SWPC event lists were obtained from <a href="ftp://ftp.swpc.noaa.gov/pub/warehouse">ftp://ftp.swpc.noaa.gov/pub/warehouse</a>

The following modules are contained in this repository in the code directory:

| Module                                                           | Description                                                                                                                                             |
| ---------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [anglefuncs.f08](docs/anglefuncs.md)                             | Procedures for angle conversion and computing angular distances.                                                                                        |
| [fits.f08](docs/fits.md)                                         | Procedures for reading a simple 2d image from a fits file.                                                                                              |
| [linalg.f08](docs/fits.md)                                       | Basic matrix procedures, polynomial and line fitting procedures.                                                                                        |
| [quickselectfuncs.f08](docs/quickselectfuncs.md)                 | Quick select procedures for searching arrays.                                                                                                           |
| [heliographic_coords.f08](docs/heliographic_coords.md)           | Procedures for working with heliographic coordinates.                                                                                                   |
| [readgong.f08](docs/readgong.md)                                 | Procedures for processing GONG images                                                                                                                   |
| [stats.f08](docs/stats.md)                                       | Procedures for statistics and confidence interval testing.                                                                                              |
| [timefuncs.f08](docs/timefuncs.md)                              | Procedures for working with times in various formats.                                                                                                   |
| [ha_afwa_gong_pk_comp.f08](docs/ha_afwa_gong_pk_comp.md)        | The main program that process GONG H-alpha FITS files that were taken at the same time as H-alpha flares peak times were reported in SWPC event reports.|
| [create_gongflrcomp_plots.f08](docs/create_gongflrcomp_plots.md)| Program that processes the output from ha_afwa_gong_pk_comp.f08 to produce GONG inter-site flare comparison tables and charts.                          |
| [gong_swpc_flr_confmat.f08](docs/gong_swpc_flr_confmat.md)           | Program that creates confusion matrices that compares SWPC event flare reports with the GONG H-alpha flare analysis.                                    |

A configuration file is also supplied in the code directory which can be edited. For a decription of the configuaration file format see [ha_afwa_gong_pk_comp.f08](docs/ha_afwa_gong_pk_comp.f08).

All documentation is contained in the docs folder.

The text file output products and some images are contained in the peakflrcomp and tablesandcharts folder. The images for each flare are not included.
