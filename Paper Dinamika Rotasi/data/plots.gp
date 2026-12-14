# Run from this folder: gnuplot plots.gp
# Output folder must exist; create it before running if missing.
reset
set datafile separator ','
set datafile columnheaders
set encoding utf8
set grid back lc rgb '#dddddd'
set border lw 1
set key opaque
set style line 1 lc rgb '#222222' dt 2 lw 2.3
set style line 2 lc rgb '#0072B2' dt 1 lw 2.2
set style line 3 lc rgb '#D55E00' dt 1 lw 2.2
set style line 4 lc rgb '#009E73' dt 2 lw 1.7
set style line 5 lc rgb '#CC79A7' dt 3 lw 1.7
set xlabel 'Model time (s)'
set xrange [0:16]
set autoscale y
set terminal pngcairo size 1600,1000 enhanced font 'Arial,16'
# speed
set ylabel 'Angular velocity (rad/s)'
set output 'grafik/speed_gnuplot.png'
plot 'm1.csv' using 1:2 with lines ls 1 title 'Setpoint', \
         'm1.csv' using 1:3 with lines ls 2 title 'PI', \
         'm2.csv' using 1:3 with lines ls 3 title 'PI + observer'
unset output
# torque
set ylabel 'Disturbance torque (N m)'
set output 'grafik/torque_gnuplot.png'
plot 'm2.csv' using 1:7 with lines ls 1 title 'Model disturbance', \
         'm2.csv' using 1:8 with lines ls 3 title 'Estimated disturbance'
unset output
# voltage
set ylabel 'Control voltage (V)'
set output 'grafik/voltage_gnuplot.png'
plot 'm1.csv' using 1:6 with lines ls 2 title 'PI', \
         'm2.csv' using 1:6 with lines ls 3 title 'PI + observer'
unset output
# energy
set ylabel 'Rotational kinetic energy (J)'
set output 'grafik/energy_gnuplot.png'
plot 'm1.csv' using 1:10 with lines ls 2 title 'PI', \
         'm2.csv' using 1:10 with lines ls 3 title 'PI + observer'
unset output
# power
set ylabel 'Mechanical motor power (W)'
set output 'grafik/power_gnuplot.png'
plot 'm1.csv' using 1:11 with lines ls 2 title 'PI', \
         'm2.csv' using 1:11 with lines ls 3 title 'PI + observer'
unset output
# sampling
set autoscale x
set logscale x 2
set xlabel 'Encoder resolution (counts/rev)'
set xtics (128,256,512,1024,2048)
set ylabel 'Speed RMSE (rad/s), disturbance interval'
set output 'grafik/sampling_gnuplot.png'
plot for [i=0:3] 'sweep.csv' using ((abs($2-0.01*2**i)<1e-9 && $3==2)?$1:1/0):4 with linespoints lw 2 title sprintf('Ts = %.2f s',0.01*2**i)
unset output
unset logscale x
set xtics autofreq
set xrange [0:16]
set xlabel 'Model time (s)'
# wokwi_speed
set ylabel 'Encoder angular velocity (rad/s)'
set output 'grafik/wokwi_speed_gnuplot.png'
plot 'wokwi.csv' using 1:2 with lines ls 1 title 'Setpoint', \
         'wokwi.csv' using 1:8 with lines ls 2 title 'Wokwi PI', \
         'wokwi.csv' using 1:9 with lines ls 3 title 'Wokwi PI + observer'
unset output
# wokwi_torque
set ylabel 'Disturbance torque (N m)'
set output 'grafik/wokwi_torque_gnuplot.png'
plot 'wokwi.csv' using 1:5 with lines ls 1 title 'Model disturbance', \
         'wokwi.csv' using 1:6 with lines ls 3 title 'Wokwi estimate'
unset output
# wokwi_voltage
set ylabel 'Control voltage (V)'
set output 'grafik/wokwi_voltage_gnuplot.png'
plot 'wokwi.csv' using 1:10 with lines ls 2 title 'Wokwi PI', \
         'wokwi.csv' using 1:7 with lines ls 3 title 'Wokwi PI + observer'
unset output
# compare_m1
set ylabel 'Encoder angular velocity (rad/s)'
set output 'grafik/compare_m1_gnuplot.png'
plot 'perbandingan_sampel.csv' using 1:11 with lines ls 2 title 'Python M1', \
         'perbandingan_sampel.csv' using 1:12 with lines ls 4 title 'Wokwi M1'
unset output
# compare_m2
set ylabel 'Encoder angular velocity (rad/s)'
set output 'grafik/compare_m2_gnuplot.png'
plot 'perbandingan_sampel.csv' using 1:14 with lines ls 3 title 'Python M2', \
         'perbandingan_sampel.csv' using 1:15 with lines ls 4 title 'Wokwi M2'
unset output
# compare_torque
set ylabel 'Estimated disturbance torque (N m)'
set output 'grafik/compare_torque_gnuplot.png'
plot 'perbandingan_sampel.csv' using 1:17 with lines ls 3 title 'Python M2', \
         'perbandingan_sampel.csv' using 1:18 with lines ls 4 title 'Wokwi M2'
unset output
# compare_voltage
set ylabel 'Control voltage (V)'
set output 'grafik/compare_voltage_gnuplot.png'
plot 'perbandingan_sampel.csv' using 1:20 with lines ls 2 title 'Python M1', \
         'perbandingan_sampel.csv' using 1:21 with lines ls 4 title 'Wokwi M1', \
         'perbandingan_sampel.csv' using 1:23 with lines ls 3 title 'Python M2', \
         'perbandingan_sampel.csv' using 1:24 with lines ls 5 title 'Wokwi M2'
unset output
# speed_error
set ylabel 'Encoder difference: Wokwi - Python (rad/s)'
set output 'grafik/speed_error_gnuplot.png'
plot 'perbandingan_sampel.csv' using 1:($12-$11) with lines ls 2 title 'M1', \
         'perbandingan_sampel.csv' using 1:($15-$14) with lines ls 3 title 'M2'
unset output
set terminal pdfcairo size 5.6in,3.5in enhanced color font 'Arial,10'
# speed
set ylabel 'Angular velocity (rad/s)'
set output 'grafik/speed_gnuplot.pdf'
plot 'm1.csv' using 1:2 with lines ls 1 title 'Setpoint', \
         'm1.csv' using 1:3 with lines ls 2 title 'PI', \
         'm2.csv' using 1:3 with lines ls 3 title 'PI + observer'
unset output
# torque
set ylabel 'Disturbance torque (N m)'
set output 'grafik/torque_gnuplot.pdf'
plot 'm2.csv' using 1:7 with lines ls 1 title 'Model disturbance', \
         'm2.csv' using 1:8 with lines ls 3 title 'Estimated disturbance'
unset output
# voltage
set ylabel 'Control voltage (V)'
set output 'grafik/voltage_gnuplot.pdf'
plot 'm1.csv' using 1:6 with lines ls 2 title 'PI', \
         'm2.csv' using 1:6 with lines ls 3 title 'PI + observer'
unset output
# energy
set ylabel 'Rotational kinetic energy (J)'
set output 'grafik/energy_gnuplot.pdf'
plot 'm1.csv' using 1:10 with lines ls 2 title 'PI', \
         'm2.csv' using 1:10 with lines ls 3 title 'PI + observer'
unset output
# power
set ylabel 'Mechanical motor power (W)'
set output 'grafik/power_gnuplot.pdf'
plot 'm1.csv' using 1:11 with lines ls 2 title 'PI', \
         'm2.csv' using 1:11 with lines ls 3 title 'PI + observer'
unset output
# sampling
set autoscale x
set logscale x 2
set xlabel 'Encoder resolution (counts/rev)'
set xtics (128,256,512,1024,2048)
set ylabel 'Speed RMSE (rad/s), disturbance interval'
set output 'grafik/sampling_gnuplot.pdf'
plot for [i=0:3] 'sweep.csv' using ((abs($2-0.01*2**i)<1e-9 && $3==2)?$1:1/0):4 with linespoints lw 2 title sprintf('Ts = %.2f s',0.01*2**i)
unset output
unset logscale x
set xtics autofreq
set xrange [0:16]
set xlabel 'Model time (s)'
# wokwi_speed
set ylabel 'Encoder angular velocity (rad/s)'
set output 'grafik/wokwi_speed_gnuplot.pdf'
plot 'wokwi.csv' using 1:2 with lines ls 1 title 'Setpoint', \
         'wokwi.csv' using 1:8 with lines ls 2 title 'Wokwi PI', \
         'wokwi.csv' using 1:9 with lines ls 3 title 'Wokwi PI + observer'
unset output
# wokwi_torque
set ylabel 'Disturbance torque (N m)'
set output 'grafik/wokwi_torque_gnuplot.pdf'
plot 'wokwi.csv' using 1:5 with lines ls 1 title 'Model disturbance', \
         'wokwi.csv' using 1:6 with lines ls 3 title 'Wokwi estimate'
unset output
# wokwi_voltage
set ylabel 'Control voltage (V)'
set output 'grafik/wokwi_voltage_gnuplot.pdf'
plot 'wokwi.csv' using 1:10 with lines ls 2 title 'Wokwi PI', \
         'wokwi.csv' using 1:7 with lines ls 3 title 'Wokwi PI + observer'
unset output
# compare_m1
set ylabel 'Encoder angular velocity (rad/s)'
set output 'grafik/compare_m1_gnuplot.pdf'
plot 'perbandingan_sampel.csv' using 1:11 with lines ls 2 title 'Python M1', \
         'perbandingan_sampel.csv' using 1:12 with lines ls 4 title 'Wokwi M1'
unset output
# compare_m2
set ylabel 'Encoder angular velocity (rad/s)'
set output 'grafik/compare_m2_gnuplot.pdf'
plot 'perbandingan_sampel.csv' using 1:14 with lines ls 3 title 'Python M2', \
         'perbandingan_sampel.csv' using 1:15 with lines ls 4 title 'Wokwi M2'
unset output
# compare_torque
set ylabel 'Estimated disturbance torque (N m)'
set output 'grafik/compare_torque_gnuplot.pdf'
plot 'perbandingan_sampel.csv' using 1:17 with lines ls 3 title 'Python M2', \
         'perbandingan_sampel.csv' using 1:18 with lines ls 4 title 'Wokwi M2'
unset output
# compare_voltage
set ylabel 'Control voltage (V)'
set output 'grafik/compare_voltage_gnuplot.pdf'
plot 'perbandingan_sampel.csv' using 1:20 with lines ls 2 title 'Python M1', \
         'perbandingan_sampel.csv' using 1:21 with lines ls 4 title 'Wokwi M1', \
         'perbandingan_sampel.csv' using 1:23 with lines ls 3 title 'Python M2', \
         'perbandingan_sampel.csv' using 1:24 with lines ls 5 title 'Wokwi M2'
unset output
# speed_error
set ylabel 'Encoder difference: Wokwi - Python (rad/s)'
set output 'grafik/speed_error_gnuplot.pdf'
plot 'perbandingan_sampel.csv' using 1:($12-$11) with lines ls 2 title 'M1', \
         'perbandingan_sampel.csv' using 1:($15-$14) with lines ls 3 title 'M2'
unset output
print 'Selesai: 14 grafik PNG dan 14 grafik PDF di folder grafik.'
