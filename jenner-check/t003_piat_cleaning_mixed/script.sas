options nocenter validvarname=any;

libname fdap "%sysfunc(pathname(work))";

*---Read in space-delimited ascii file (default.dat rows, inlined);
data fdap.new_data;
infile datalines lrecl=63 missover DSD DLM=' ' print;
input
  R0000100
  R0536300
  R0536401
  R0536402
  R0551500
  R1194100
  R1200400
  R1235800
  R1318200
  R1482600
  R3961900
  R3989200
  R5473700
  R5821400
  R7237400
  R9701700
  S1552700
;
array nvarlist _numeric_;

  label R0000100 = "ID";
  label R0536300 = "Sex";
  label R0551500 = "Parent born in US";
  label R1194100 = "Baseline Age";
  label R1200400 = "Region";
  label R1318200 = "CV_PIAT_STANDARD_UPD 1997";
  label R1482600 = "Race/ethnicity";
  label R3961900 = "CV_PIAT_STANDARD_UPD 1999";
  label R3989200 = "CV_PIAT_STANDARD_UPD 1998";
  label R5473700 = "CV_PIAT_STANDARD_SCORE 2000";
  label R7237400 = "CV_PIAT_STANDARD_SCORE 2001";
  label R9701700 = "Primary Reading Language is English";
  label S1552700 = "CV_PIAT_STANDARD_SCORE 2002";

 RENAME
  R0000100 = id
  R0536300 = Sex
  R0551500 = parent_born_in_US
  R1194100 = age_at_baseline
  R1200400 = region
  R1318200 = PIAT_0
  R1482600 = Race_Ethnicity
  R3961900 = PIAT_2
  R3989200 = PIAT_1
  R5473700  = PIAT_3
  R5821400 = born_in_US
  R7237400 = PIAT_4
  R9701700 = English_primary_reading
  S1552700 = PIAT_5
;

keep id
  Sex
   parent_born_in_US
   parent_speak_other_lang
   age_at_baseline
  region
   PIAT_0
   Race_Ethnicity
   PIAT_2
   PIAT_1
   PIAT_3
   born_in_US
   PIAT_4
   English_primary_reading
   PIAT_5;
datalines;
1151 2 11 1984 1 12 1 1 110 4 102 95 108 1 112 1 104
1773 2 12 1984 1 12 2 1 96 4 110 93 110 1 115 1 108
1994 1 12 1984 0 12 4 1 114 4 123 117 122 0 140 1 129
2330 1 9 1984 1 12 1 1 118 4 118 119 131 1 130 1 139
3561 2 10 1984 1 12 3 1 103 4 108 104 107 1 108 1 114
3901 2 11 1984 1 12 3 1 97 4 106 99 107 1 103 1 101
5217 2 9 1984 1 12 2 1 88 4 55 111 93 1 55 1 114
5510 1 8 1984 1 12 2 1 83 4 75 90 90 1 120 1 95
5546 1 9 1984 1 12 2 1 110 4 104 108 116 1 115 1 116
5671 1 10 1984 1 12 3 1 92 4 113 96 109 1 106 1 117
5700 2 5 1984 1 12 3 1 90 4 85 84 93 1 75 2 90
6306 2 9 1984 1 12 4 1 76 4 82 55 77 1 71 1 74
6906 2 1 1984 1 13 2 0 88 1 78 79 76 1 79 1 83
8612 1 8 1984 1 12 3 0 98 2 101 96 94 1 88 1 93
8614 1 10 1984 0 12 3 0 122 2 119 126 111 0 118 2 119
8909 1 12 1984 0 12 4 1 98 2 95 90 90 0 106 1 105
;
run;

data fdap.income;
infile datalines lrecl=31 missover DSD DLM=' ' print;
input
  R0000100
  R02
  R03
  R04
  R1204500
; 
 RENAME
  R0000100 = id
  R1204500 = gross_income;
drop 
 R02
  R03
  R04;
datalines;
1151 2 11 1984 35600
1773 2 12 1984 50000
1994 1 12 1984 44188
2330 1 9 1984 130000
3561 2 10 1984 77610
3901 2 11 1984 17000
5217 2 9 1984 29100
5510 1 8 1984 45100
5546 1 9 1984 87600
5671 1 10 1984 91600
5700 2 5 1984 17500
6306 2 9 1984 5640
6906 2 1 1984 5950
8612 1 8 1984 6300
8614 1 10 1984 30000
8909 1 12 1984 35000
;
run;

proc sort data = fdap.new_data;
by id;
proc sort data = fdap.income;
by id;
data fdap.new_data_final;
merge fdap.new_data fdap.income;
 by id;
keep ID
  Sex
   parent_born_in_US
   age_at_baseline
  region
   PIAT_0
   Race_Ethnicity
   PIAT_2
   PIAT_1
   PIAT_3
   born_in_US
   PIAT_4
   English_primary_reading
   PIAT_5
   gross_income;
   if PIAT_0 < 0 OR PIAT_1 < 0  then delete;
run;
proc sort data = fdap.new_data_final;
by id;
proc print data = fdap.new_data_final;
run;
proc transpose data = fdap.new_data_final out = fdap.analysis_data prefix = PIAT;
by id;
var PIAT_0 PIAT_1 PIAT_2 PIAT_3 PIAT_4 PIAT_5;
run;

data fdap.almost_cleaned;
merge fdap.analysis_data fdap.new_data_final;
by id;
rename PIAT1 = PIAT_score;
years_since_baseline = input(substr(_name_, 6, 1), 1.);
drop _name_ _label_ PIAT_0 PIAT_1 PIAT_2 PIAT_3 PIAT_4 PIAT_5;
run;

data fdap.cleaned;
	set fdap.almost_cleaned;
	if PIAT_score <= 10 then delete;
	if parent_born_in_US < 0 then delete;
	if english_primary_reading <1 then delete;
	if region < 1 then delete;
	if gross_income < 0 then delete;
	if gross_income < 10000 then income_cat = 1;
	if gross_income < 50000 and gross_income >= 10000 then income_cat = 2;
	if gross_income < 100000 and gross_income >= 50000 then income_cat = 3;
	if gross_income >=100000 then income_cat = 4;
	rename years_since_baseline = time;
run;
proc freq data = fdap.cleaned nlevels;
	table id;
	table PIAT_score;
run;
proc sql;
	create table count as select count (*) as Number_of_Observations from fdap.cleaned;
	create table y as select count(unique(ID)) as Number_of_Subjects from fdap.cleaned ;
quit;
proc print data = count; run;
proc print data = y; run;
proc univariate data=fdap.cleaned normal; 
		VAR PIAT_score;
		run;

*Emperical within-residuals;
proc means data = fdap.cleaned NWAY;
	class id;
	var PIAT_score;
	output OUT = means  (drop = _TYPE_ _FREQ_) mean = mean_score;
run;

proc sort data = fdap.cleaned;
	by id;
run;

data fdap_plot;
	merge means fdap.cleaned;
	by id;
	residual = PIAT_score - mean_score;
run;

* Model Selection;

proc mixed data = fdap.cleaned method = reml;
	class id;
	model PIAT_score = time/s;
	random intercept /subject = id type = un;
run;
proc mixed data = fdap.cleaned method = reml;
	class id;
	model PIAT_score = time time*time/s;
	random intercept /subject = id type = un;
run;
proc mixed data = fdap.cleaned method = reml;
	class id sex;
	model PIAT_score = time time*time time*time*time sex sex*time/s;
	random intercept /subject = id type = un;
run;
proc mixed data = fdap.cleaned method = reml;
	class id sex race_ethnicity income_cat;
	model PIAT_score = time time*time time*time*time race_ethnicity income_cat sex  /s;
	random intercept /subject = id type = un;
run;

* Colinearity test;
data multico;
	set fdap.cleaned;
	if sex = 1 then gen_m = 1; else gen_m = 0;
	if income_cat = 2 then income_2 =1; else income_2 = 0;
	if income_cat = 3 then income_3 = 1; else income_3 = 0;
	if income_cat = 4 then income_4 = 1; else income_4 = 0;
	if race_ethnicity = 1 then black = 1; else black = 0;
	if race_ethnicity = 2 then hispanic = 1; else hispanic = 0;
	if race_ethnicity = 3 then mixed = 1; else mixed = 0;
run;
proc reg data = multico;
	var PIAT_score black hispanic mixed income_2 income_3 income_4;
	model PIAT_score = black hispanic mixed income_2 income_3 income_4 /vif;
run;
