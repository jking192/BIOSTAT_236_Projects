libname dap "%sysfunc(pathname(work))";

data dap.gcc;
	input id time GCC base_age;
	datalines;
1 0 94 75
1 0.6707734 93 75
1 1.6673511 95 75
1 2.6639288 92 75
2 0 68 76
2 0.5722108 68 76
2 1.0704997 67 76
2 2.0862423 62 76
2 2.4503765 61 76
2 3.1403149 65 76
2 3.6769336 61 76
3 0 69 74
3 0.495551 69 74
3 1.0349076 68 74
3 1.8562628 69 74
3 2.3572895 68 74
3 2.8364134 69 74
3 3.3264887 68 74
3 3.8302533 67 74
4 0 98 65
4 0.678987 94 65
4 1.4948665 92 65
4 2.1273101 95 65
4 2.5297741 95 65
4 3.028063 95 65
4 3.5263518 92 65
4 4.1013005 90 65
5 0 80 64
5 0.7474333 75 64
5 1.284052 74 64
5 1.7823409 72 64
5 2.255989 76 64
5 2.7597536 72 64
5 3.5263518 76 64
5 4.0438056 73 64
6 0 113 48
6 0.4599589 109 48
6 0.9582478 114 48
6 1.3990418 113 48
6 1.9548255 114 48
6 2.6447639 114 48
6 3.1430527 114 48
6 3.6221766 114 48
6 4.1204654 115 48
;
run;

proc sort data = dap.gcc;
	by id time;
run;
PROC CONTENTS DATA=dap.gcc; RUN;
data dap.gcc_binned;
	set dap.gcc;
	if time = 0 then adjusted_time = 0; 
	do i = 0.5 to 4 by 0.5;
		if time < i +.255 AND time > i -.255 then adjusted_time = i;
	end;
run;
data gcc_binned_updated;
	set dap.gcc_binned;
	by id adjusted_time;
	if lag1(adjusted_time) = adjusted_time then adjusted_time = adjusted_time+0.5;
	if lag1(adjusted_time) = adjusted_time then adjusted_time = adjusted_time+0.5;
	if lag1(adjusted_time) = adjusted_time then adjusted_time = adjusted_time+0.5;
	if lag1(adjusted_time) = adjusted_time then adjusted_time = adjusted_time+0.5;
	if lag1(adjusted_time) = adjusted_time then adjusted_time = adjusted_time+0.5;
	if adjusted_time = 4.5 then delete;
run;
proc print data = gcc_binned_updated;
run;

data gcc_age;
	set dap.gcc;
	if base_age <= 65 then age_bin = 1;
	else age_bin = 2;
run;
proc format;
	value bin
	1 = "<= 65 years"
	2 = "> 65 years";
run;
proc freq data = gcc_age;
	table age_bin;
	format age_bin bin.;
run;

proc means data = dap.gcc NWAY;
	class id;
	var gcc;
	output OUT = means  (drop = _TYPE_ _FREQ_) mean = mean_thickness;
run;
proc sort data = dap.gcc;
	by id;
run;
data gcc_plot;
	merge dap.gcc means;
	by id;
	residual = gcc - mean_thickness;
run;
proc print data = gcc_plot;
run;

*Time Trend Test;
proc mixed data = dap.gcc method = reml covtest;
	class id;
	model gcc = time/s;
	random intercept/ type = un sub = id;
run;
proc mixed data = dap.gcc method = reml;
	class id;
	model gcc = time time*time/s;
	random intercept/ type = un sub = id;
run;
data gcc_bent_line;
	set dap.gcc;
	month18 = max(0, time -1.5);
run;
proc mixed data = gcc_bent_line method = reml covtest;
	class id;
	model gcc = time time*time month18;
	random intercept time/ type = un sub = id;
	ods output fitstatistics = test;
run;
proc print data = test;
run;
