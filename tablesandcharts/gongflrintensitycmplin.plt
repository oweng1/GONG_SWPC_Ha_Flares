reset
set term pngcairo size 1000,1200 enhanced
set output '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrintensitycmplin.png'
set multiplot layout 3,2 title 'GONG H_α flare intensity site comparisons for 2010 to 2025 with linear fit
set yrange [15:63]
set xrange [15:63]
set title 'Big Bear vs Cerro Tololo'
set xlabel 'Big Bear Intensity'
set ylabel 'Cerro Tololo Intensity'
y(x)=0.674*x+7.191
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrintensitycmp_CT_vs_BB.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.674x+7.191' lc rgb 'black'
set title 'Cerro Tololo vs Teide'
set xlabel 'Cerro Tololo Intensity'
set ylabel 'Teide Intensity'
y(x)=0.500*x+7.649
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrintensitycmp_TD_vs_CT.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.500x+7.649' lc rgb 'black'
set title 'Teide vs Udaipur'
set xlabel 'Teide Intensity'
set ylabel 'Udaipur Intensity'
y(x)=0.616*x+6.902
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrintensitycmp_UD_vs_TD.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.616x+6.902' lc rgb 'black'
set title 'Udaipur vs Learmonth'
set xlabel 'Udaipur Intensity'
set ylabel 'Learmonth Intensity'
y(x)=0.932*x+3.008
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrintensitycmp_LE_vs_UD.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.932x+3.008' lc rgb 'black'
set title 'Learmonth vs Mauna Loa'
set xlabel 'Learmonth Intensity'
set ylabel 'Mauna Loa Intensity'
y(x)=0.804*x+2.944
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrintensitycmp_ML_vs_LE.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.804x+2.944' lc rgb 'black'
set title 'Mauna Loa vs Big Bear'
set xlabel 'Mauna Loa Intensity'
set ylabel 'Big Bear Intensity'
y(x)=0.910*x+2.275
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrintensitycmp_BB_vs_ML.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.910x+2.275' lc rgb 'black'
unset multiplot
reset
set term pdfcairo size 7.5,9 enhanced
set output '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrintensitycmplin.pdf'
set pointsize 0.5
set multiplot layout 3,2 title 'GONG H_α flare intensity site comparisons for 2010 to 2025 with linear fit
set yrange [15:63]
set xrange [15:63]
set title 'Big Bear vs Cerro Tololo'
set xlabel 'Big Bear Intensity'
set ylabel 'Cerro Tololo Intensity'
y(x)=0.674*x+7.191
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrintensitycmp_CT_vs_BB.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.674x+7.191' lc rgb 'black'
set title 'Cerro Tololo vs Teide'
set xlabel 'Cerro Tololo Intensity'
set ylabel 'Teide Intensity'
y(x)=0.500*x+7.649
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrintensitycmp_TD_vs_CT.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.500x+7.649' lc rgb 'black'
set title 'Teide vs Udaipur'
set xlabel 'Teide Intensity'
set ylabel 'Udaipur Intensity'
y(x)=0.616*x+6.902
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrintensitycmp_UD_vs_TD.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.616x+6.902' lc rgb 'black'
set title 'Udaipur vs Learmonth'
set xlabel 'Udaipur Intensity'
set ylabel 'Learmonth Intensity'
y(x)=0.932*x+3.008
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrintensitycmp_LE_vs_UD.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.932x+3.008' lc rgb 'black'
set title 'Learmonth vs Mauna Loa'
set xlabel 'Learmonth Intensity'
set ylabel 'Mauna Loa Intensity'
y(x)=0.804*x+2.944
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrintensitycmp_ML_vs_LE.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.804x+2.944' lc rgb 'black'
set title 'Mauna Loa vs Big Bear'
set xlabel 'Mauna Loa Intensity'
set ylabel 'Big Bear Intensity'
y(x)=0.910*x+2.275
plot '/home/owen/pidisk/fortran/gong/halpha/tablesandcharts/gongflrintensitycmp_BB_vs_ML.txt' using 1:2 with points notitle lc rgb 'red',y(x) with lines title 'y(x)=0.910x+2.275' lc rgb 'black'
unset multiplot
