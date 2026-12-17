reset
set term pngcairo size 1000,1600 enhanced
set output '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/swpc_gong_confmat.png'
set multiplot layout 3,2 margins 0.10, 0.88, 0.08, 0.93 spacing 0.08, 0.08 title 'SWPC vs GONG H_α flare class confusion matrices'
set palette functions 1-gray, 1-gray, 1
set cbrange [0:1]
set size ratio 1
set xrange [-0.5: 14.5]
set yrange [14.5: -0.5]
unset colorbox
do for [i=0:13] {
set arrow from first (i+0.5), graph 0 to first (i+0.5), graph 1 front nohead lc rgb 'black'
}
do for [i=0:13] {
set arrow from graph 0, first (i+0.5) to graph 1, first (i+0.5) front nohead lc rgb 'black'
}
unset key
set xtics ( '0F' 0,'0N' 1,'0B' 2,'1F' 3,'1N' 4,'1B' 5,'2F' 6,'2N' 7,'2B' 8,'3F' 9,'3N' 10,'3B' 11,'4F' 12,'4N' 13,'4B' 14 )
set ytics ( '0F' 0,'0N' 1,'0B' 2,'1F' 3,'1N' 4,'1B' 5,'2F' 6,'2N' 7,'2B' 8,'3F' 9,'3N' 10,'3B' 11,'4F' 12,'4N' 13,'4B' 14 )
set ylabel 'SWPC Flare Class'
set title 'Big Bear'
set xlabel 'Big Bear Flare Class'
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/SWPC_BB_confmat.txt' matrix with image,'' matrix using 1:2:($3 == 0 ? '' : sprintf('%.2f', $3)) with labels rotate by 45 tc rgb 'black' center font ',8'
set title 'Cerro Tololo'
set xlabel 'Cerro Tololo Flare Class'
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/SWPC_CT_confmat.txt' matrix with image,'' matrix using 1:2:($3 == 0 ? '' : sprintf('%.2f', $3)) with labels rotate by 45 tc rgb 'black' center font ',8'
set title 'Learmonth'
set xlabel 'Learmonth Flare Class'
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/SWPC_LE_confmat.txt' matrix with image,'' matrix using 1:2:($3 == 0 ? '' : sprintf('%.2f', $3)) with labels rotate by 45 tc rgb 'black' center font ',8'
set title 'Mauna Loa'
set xlabel 'Mauna Loa Flare Class'
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/SWPC_ML_confmat.txt' matrix with image,'' matrix using 1:2:($3 == 0 ? '' : sprintf('%.2f', $3)) with labels rotate by 45 tc rgb 'black' center font ',8'
set title 'Teide'
set xlabel 'Teide Flare Class'
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/SWPC_TD_confmat.txt' matrix with image,'' matrix using 1:2:($3 == 0 ? '' : sprintf('%.2f', $3)) with labels rotate by 45 tc rgb 'black' center font ',8'
set colorbox user origin 0.91, 0.3 size 0.025, 0.39
set cblabel 'Fraction'
set title 'Udaipur'
set xlabel 'Udaipur Flare Class'
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/SWPC_UD_confmat.txt' matrix with image,'' matrix using 1:2:($3 == 0 ? '' : sprintf('%.2f', $3)) with labels rotate by 45 tc rgb 'black' center font ',8'
unset multiplot
reset
set term pdfcairo size 7.5,9 enhanced
set output '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/swpc_gong_confmat.pdf'
set multiplot layout 3,2 margins 0.10, 0.88, 0.08, 0.93 spacing 0.08, 0.08 title 'SWPC vs GONG H_α flare class confusion matrices'
set palette functions 1-gray, 1-gray, 1
set cbrange [0:1]
set xrange [-0.5: 14.5]
set yrange [14.5: -0.5]
unset colorbox
do for [i=0:13] {
set arrow from first (i+0.5), graph 0 to first (i+0.5), graph 1 front nohead lc rgb 'black'
}
do for [i=0:13] {
set arrow from graph 0, first (i+0.5) to graph 1, first (i+0.5) front nohead lc rgb 'black'
}
unset key
set xtics ( '0F' 0,'0N' 1,'0B' 2,'1F' 3,'1N' 4,'1B' 5,'2F' 6,'2N' 7,'2B' 8,'3F' 9,'3N' 10,'3B' 11,'4F' 12,'4N' 13,'4B' 14 )
set ytics ( '0F' 0,'0N' 1,'0B' 2,'1F' 3,'1N' 4,'1B' 5,'2F' 6,'2N' 7,'2B' 8,'3F' 9,'3N' 10,'3B' 11,'4F' 12,'4N' 13,'4B' 14 )
set ylabel 'SWPC Flare Class'
set title 'Big Bear'
set xlabel 'Big Bear Flare Class'
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/SWPC_BB_confmat.txt' matrix with image,'' matrix using 1:2:($3 == 0 ? '' : sprintf('%.2f', $3)) with labels rotate by 45 tc rgb 'black' center font ',8'
set title 'Cerro Tololo'
set xlabel 'Cerro Tololo Flare Class'
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/SWPC_CT_confmat.txt' matrix with image,'' matrix using 1:2:($3 == 0 ? '' : sprintf('%.2f', $3)) with labels rotate by 45 tc rgb 'black' center font ',8'
set title 'Learmonth'
set xlabel 'Learmonth Flare Class'
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/SWPC_LE_confmat.txt' matrix with image,'' matrix using 1:2:($3 == 0 ? '' : sprintf('%.2f', $3)) with labels rotate by 45 tc rgb 'black' center font ',8'
set title 'Mauna Loa'
set xlabel 'Mauna Loa Flare Class'
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/SWPC_ML_confmat.txt' matrix with image,'' matrix using 1:2:($3 == 0 ? '' : sprintf('%.2f', $3)) with labels rotate by 45 tc rgb 'black' center font ',8'
set title 'Teide'
set xlabel 'Teide Flare Class'
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/SWPC_TD_confmat.txt' matrix with image,'' matrix using 1:2:($3 == 0 ? '' : sprintf('%.2f', $3)) with labels rotate by 45 tc rgb 'black' center font ',8'
set colorbox user origin 0.91, 0.3 size 0.025, 0.39
set cblabel 'Fraction'
set title 'Udaipur'
set xlabel 'Udaipur Flare Class'
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/SWPC_UD_confmat.txt' matrix with image,'' matrix using 1:2:($3 == 0 ? '' : sprintf('%.2f', $3)) with labels rotate by 45 tc rgb 'black' center font ',8'
unset multiplot
