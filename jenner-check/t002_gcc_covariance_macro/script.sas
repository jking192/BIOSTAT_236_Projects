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

* Covariance Matrix Test;
%macro model(i,title,rr,what,type);
title "&title";
proc mixed method=reml covtest noclprint data= dap.gcc;
class id;
model gcc= time time*time / s;
&rr &what / type=&type subject=id;
ods output covparms=c&i fitstatistics=f&i dimensions=d&i;
run;

data new&i (keep=descr value type model);
format descr $30.;
set c&i(rename=(covparm=descr estimate=value)) f&i d&i;
if (index(descr,'Res')>0 or index(descr, 'm')>0) and index(descr,'CC')=0 and index(descr,'mm')=0;
type="&title";
model=&i;
run;

proc sort data=new&i; by descr;run;
%mend;

%model(1,RI, random, intercept,un);
%model(2,RIAS, random, intercept time,un);
%model(3, RIASAQ, random, intercept time time*time,un);
%model(4, Spatial-POW, repeated, , SP(POW)(time));
%macro nprme;
%do i = 1 %to 4;
 new&i
 %end;
 %mend nprme;
 
 
 data newtotal;
 format type $10.;
 set %nprme;
 by type;
 if first.type then count=1;
 else count+1;
run;
proc print data=newtotal;run;
proc freq data=newtotal;tables count;run;
proc sort data=newtotal;by model count;run;
proc transpose data=newtotal out=wide prefix=value;
by model type;
var value;
id count;
run;
data temp;
set wide;
parms=sum (of value4-value6);
label parms='# Parameters';
run;
proc sort data=temp;by model;run;
proc print data=temp label;
title 'Table';
var model type value6 value1 value2 value3 value7;
format value6 2.;
label
type = "Cov Model"
value1='REML: -2 Res Log Likelihood'
value2='AIC (smaller is better)'
value3='BIC (smaller is better)'
value4='Columns in X'
value5='Columns in Z'
value6='Covariance Parameters'
value7='Residual';
run;
