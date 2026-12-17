reset
set term pngcairo size 1000,1200 enhanced
set output '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrareacmplin.png'
set multiplot layout 3,2 title 'GONG H_α flare area site comparisons for 2010 to 2025 with linear fit
set logscale x
set logscale y
set yrange [10:10000]
set xrange [10:10000]
set title 'Big Bear vs Cerro Tololo'
set xlabel 'Big Bear Area (µh)'
set ylabel 'Cerro Tololo Area (µh)'
y(x)=1.065*x+51.789
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrareacmp_CT_vs_BB.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=1.065x+51.789' lc rgb 'black'
set title 'Cerro Tololo vs Teide'
set xlabel 'Cerro Tololo Area (µh)'
set ylabel 'Teide Area (µh)'
y(x)=0.485*x+4.581
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrareacmp_TD_vs_CT.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.485x+4.581' lc rgb 'black'
set title 'Teide vs Udaipur'
set xlabel 'Teide Area (µh)'
set ylabel 'Udaipur Area (µh)'
y(x)=0.882*x+15.146
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrareacmp_UD_vs_TD.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.882x+15.146' lc rgb 'black'
set title 'Udaipur vs Learmonth'
set xlabel 'Udaipur Area (µh)'
set ylabel 'Learmonth Area (µh)'
y(x)=1.151*x+47.346
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrareacmp_LE_vs_UD.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=1.151x+47.346' lc rgb 'black'
set title 'Learmonth vs Mauna Loa'
set xlabel 'Learmonth Area (µh)'
set ylabel 'Mauna Loa Area (µh)'
y(x)=0.805*x+6.831
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrareacmp_ML_vs_LE.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.805x+6.831' lc rgb 'black'
set title 'Mauna Loa vs Big Bear'
set xlabel 'Mauna Loa Area (µh)'
set ylabel 'Big Bear Area (µh)'
y(x)=0.650*x+28.588
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrareacmp_BB_vs_ML.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.650x+28.588' lc rgb 'black'
unset multiplot
reset
set term pdfcairo size 7.5,9 enhanced
set output '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrareacmplin.pdf'
set pointsize 0.5
set multiplot layout 3,2 title 'GONG H_α flare area site comparisons for 2010 to 2025 with linear fit
set logscale x
set logscale y
set yrange [10:10000]
set xrange [10:10000]
set title 'Big Bear vs Cerro Tololo'
set xlabel 'Big Bear Area (µh)'
set ylabel 'Cerro Tololo Area (µh)'
y(x)=1.065*x+51.789
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrareacmp_CT_vs_BB.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=1.065x+51.789' lc rgb 'black'
set title 'Cerro Tololo vs Teide'
set xlabel 'Cerro Tololo Area (µh)'
set ylabel 'Teide Area (µh)'
y(x)=0.485*x+4.581
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrareacmp_TD_vs_CT.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.485x+4.581' lc rgb 'black'
set title 'Teide vs Udaipur'
set xlabel 'Teide Area (µh)'
set ylabel 'Udaipur Area (µh)'
y(x)=0.882*x+15.146
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrareacmp_UD_vs_TD.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.882x+15.146' lc rgb 'black'
set title 'Udaipur vs Learmonth'
set xlabel 'Udaipur Area (µh)'
set ylabel 'Learmonth Area (µh)'
y(x)=1.151*x+47.346
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrareacmp_LE_vs_UD.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=1.151x+47.346' lc rgb 'black'
set title 'Learmonth vs Mauna Loa'
set xlabel 'Learmonth Area (µh)'
set ylabel 'Mauna Loa Area (µh)'
y(x)=0.805*x+6.831
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrareacmp_ML_vs_LE.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.805x+6.831' lc rgb 'black'
set title 'Mauna Loa vs Big Bear'
set xlabel 'Mauna Loa Area (µh)'
set ylabel 'Big Bear Area (µh)'
y(x)=0.650*x+28.588
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrareacmp_BB_vs_ML.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.650x+28.588' lc rgb 'black'
unset multiplot
