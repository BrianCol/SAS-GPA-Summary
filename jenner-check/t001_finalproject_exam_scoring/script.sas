/* FinalProject.sas — adapted for Jenner compatibility bundle.
 * Source: FinalProject.sas (BrianCol/SAS-GPA-Summary), a 150-question,
 * two-form (A/B) exam scoring pipeline: score each student against an
 * answer key, join to a 5-domain classification, roll up total and
 * per-domain percent-correct, pivot to one row per student, and print
 * two sorted report sections plus a question-difficulty breakdown.
 *
 * Substitution applied: the four PROC IMPORTs that read
 * /folders/myfolders/HW124/FinalProject/*.csv (a SAS Studio path that
 * only exists on the author's account) are replaced with inline
 * DATALINES built from a sample of the repo's own FormA.csv / FormB.csv
 * / Domains FormA.csv / Domains FormB.csv (answer key + 8 students per
 * form; full 150-question domain map so the QuestionNum join is exact).
 * The ODS PDF destination path is likewise rewritten relative. Scoring
 * logic, PROC MEANS/SORT steps, array/retain pivot, and report layout
 * are otherwise untouched.
 */

data work.FormA;
  infile datalines dsd dlm=',' missover;
  input Student $ Q1-Q150 $;
  datalines;
AAAAKEY,C,A,C,A,A,B,A,B,A,C,B,B,D,D,A,D,C,D,B,A,A,B,C,A,D,B,C,A,D,B,B,C,A,B,A,D,B,B,A,C,C,C,C,A,C,C,B,C,A,D,B,D,D,B,D,C,B,C,B,D,B,D,A,A,C,D,B,C,D,A,B,C,C,C,A,B,C,B,B,D,B,B,B,C,D,B,D,A,D,D,C,C,C,A,C,A,A,A,B,C,A,D,B,B,C,C,B,C,D,D,D,A,A,A,D,B,C,B,A,B,C,A,B,A,B,B,D,A,A,A,D,A,D,A,A,D,A,C,C,A,C,D,A,D,B,D,C,D,D,A
1,B,A,B,A,A,B,A,B,A,D,C,B,C,D,A,C,A,A,D,A,A,B,C,A,B,B,C,A,D,B,B,C,A,C,B,A,B,B,A,C,C,A,C,D,C,C,B,C,A,C,B,D,D,B,D,C,B,C,A,D,B,D,D,A,C,D,B,C,A,A,B,C,A,D,A,B,C,A,B,D,B,A,B,A,D,B,D,A,D,C,A,C,D,B,C,A,C,B,A,B,A,D,B,A,B,D,B,C,A,D,C,A,A,A,D,B,B,B,A,D,C,A,A,A,C,D,C,B,A,A,D,A,D,C,A,D,A,C,A,A,C,D,A,D,B,D,C,B,D,A
3,A,A,B,A,A,A,A,B,A,D,B,B,D,C,A,C,C,C,A,A,A,B,B,D,D,B,C,A,D,D,B,C,B,B,B,D,C,A,A,B,C,A,C,A,C,C,B,C,A,C,B,D,D,B,D,B,B,C,B,D,B,D,A,A,C,B,B,C,D,A,C,C,C,C,C,B,B,B,B,C,B,C,B,D,D,B,D,A,D,B,C,C,A,C,C,A,A,B,C,C,A,D,B,B,D,B,B,C,D,B,D,B,B,A,A,D,C,B,A,B,B,A,C,A,C,A,A,B,A,A,D,A,D,A,A,D,A,C,A,A,C,D,D,B,B,D,C,A,D,D
5,D,A,C,A,A,B,A,A,A,C,B,B,D,D,A,B,C,D,D,A,A,B,C,A,C,C,C,A,D,D,B,C,A,C,B,D,B,B,A,C,C,A,C,A,C,C,B,C,A,D,B,D,D,C,A,C,A,C,B,D,B,D,C,A,C,D,B,C,A,A,B,C,B,D,A,B,B,B,B,D,B,D,B,D,D,B,D,A,D,D,C,C,C,A,C,A,A,B,A,A,A,D,B,B,C,C,C,C,D,D,D,A,A,B,D,A,A,B,C,B,C,A,B,B,C,A,D,A,A,A,D,A,D,C,A,D,A,B,B,A,C,D,A,B,B,D,C,A,D,A
7,B,A,C,A,A,B,A,B,A,B,D,B,D,D,A,D,C,B,B,A,A,B,C,A,D,B,C,D,D,D,B,C,C,B,A,D,B,B,A,C,C,C,B,C,C,C,B,A,A,D,B,D,D,B,D,D,B,C,B,D,B,D,D,A,C,D,B,C,D,C,B,C,C,C,A,B,C,B,B,D,B,B,B,D,D,B,D,A,D,B,C,C,C,C,C,A,A,A,D,A,A,D,B,D,C,C,B,C,D,D,D,A,A,A,D,C,C,B,A,A,C,A,B,A,D,D,A,A,A,A,D,A,D,A,A,D,A,C,D,A,C,D,A,D,B,D,C,A,D,D
9,D,B,B,A,A,B,A,A,A,D,D,C,D,D,B,D,C,B,A,A,A,B,B,A,C,D,C,C,D,A,B,C,A,C,A,A,B,B,A,C,C,A,C,C,C,C,B,A,A,D,B,B,A,C,A,C,B,C,B,D,B,D,A,A,C,D,B,C,B,A,B,C,C,D,B,B,C,B,B,D,B,D,A,A,D,B,D,A,D,B,C,C,C,C,C,A,A,C,D,C,A,D,B,B,C,D,B,C,D,D,C,A,B,A,D,B,A,B,D,A,C,A,A,A,D,D,C,A,A,A,D,A,D,A,A,D,A,C,A,C,C,D,A,D,B,C,C,B,D,A
11,D,A,C,A,A,B,A,B,A,B,D,A,D,D,A,B,C,B,D,A,C,B,D,A,B,B,D,D,D,D,B,C,B,D,A,D,B,B,A,B,B,C,A,D,C,C,B,A,A,D,B,D,D,B,D,B,B,C,B,D,B,D,A,A,C,D,B,C,C,A,B,C,A,C,A,C,B,A,B,A,B,A,B,B,D,B,D,B,D,B,C,C,C,C,C,A,A,B,D,B,A,D,B,B,A,D,B,C,D,B,D,C,A,B,D,A,B,B,A,B,A,A,B,A,D,D,D,A,A,A,D,A,C,A,A,D,A,C,A,A,B,D,A,D,B,D,C,A,D,A
13,C,B,C,A,A,D,A,B,A,B,B,B,C,D,A,B,B,D,A,A,A,B,C,A,C,D,D,A,A,A,B,C,A,B,A,A,B,B,A,C,C,C,B,C,C,C,B,C,A,D,B,D,D,B,A,B,B,C,B,D,B,B,B,A,C,D,B,C,D,A,B,C,B,C,A,B,C,B,B,D,B,D,B,C,D,B,C,A,D,C,A,C,C,C,C,A,A,A,A,B,A,D,B,C,C,D,B,C,D,D,D,A,A,A,A,C,A,B,A,C,B,A,A,A,D,A,A,A,A,A,D,D,D,A,A,D,A,C,A,A,C,D,A,A,B,C,C,A,D,A
15,B,A,A,A,A,B,C,A,A,C,D,B,D,D,D,D,C,D,B,A,A,B,D,A,A,B,C,A,D,D,B,D,A,B,B,B,B,B,A,C,C,C,D,A,C,C,B,C,C,B,B,D,D,B,D,B,B,C,B,D,B,D,C,A,C,D,B,C,D,A,B,A,C,B,A,B,B,B,B,D,B,D,B,C,D,B,D,D,D,B,C,C,C,C,C,A,A,B,D,C,A,D,B,B,A,D,B,C,D,D,D,A,A,B,D,B,C,B,A,B,B,A,A,A,B,D,A,C,A,A,D,A,D,C,A,D,A,A,C,C,A,D,A,D,B,C,C,A,D,A
;
run;

data work.FormB;
  infile datalines dsd dlm=',' missover;
  input Student $ Q1-Q150 $;
  datalines;
BBBBKEY,B,C,B,A,D,A,D,D,C,D,D,C,C,C,D,B,D,B,C,A,C,B,B,C,A,A,D,C,D,B,C,B,C,D,C,D,A,A,A,D,B,D,C,A,D,B,A,C,B,C,C,A,B,C,A,D,B,A,C,C,B,B,A,A,B,B,B,A,A,D,B,B,D,C,D,B,A,C,B,B,B,B,C,D,D,B,B,B,D,C,A,C,B,C,D,C,D,C,A,D,B,D,B,C,A,C,D,D,B,A,D,A,C,C,C,D,B,D,D,C,C,A,B,A,D,B,A,D,C,D,C,B,D,A,A,C,B,C,D,D,A,B,A,C,C,B,C,D,D,A
2,C,C,B,A,D,A,A,D,C,D,D,C,C,C,D,B,D,B,C,A,C,B,B,B,A,A,D,B,D,C,C,B,C,D,C,D,A,A,B,D,B,D,A,A,D,B,B,C,B,C,C,D,B,C,A,D,B,A,C,C,B,B,A,A,B,B,B,A,A,A,B,B,D,C,D,B,D,C,B,B,B,B,A,D,C,B,D,B,D,A,A,B,D,C,B,C,D,C,A,D,B,D,B,C,A,C,D,D,B,A,D,A,C,B,D,C,C,D,C,D,C,A,B,A,D,B,A,B,C,D,C,B,B,A,A,C,D,C,D,B,A,B,A,C,C,D,C,D,D,A
4,C,A,B,A,D,A,D,A,C,D,D,D,C,C,D,B,D,B,C,A,C,D,B,C,A,A,D,B,D,B,C,B,C,D,C,D,A,A,A,D,B,D,C,A,D,B,D,C,B,D,A,B,A,C,A,D,B,A,C,B,A,B,A,A,B,B,B,A,B,B,B,B,C,C,D,B,D,C,B,B,C,A,A,D,D,A,B,B,D,A,A,C,C,C,D,C,D,C,D,D,B,D,B,C,A,C,C,D,B,A,D,A,C,C,D,D,A,D,B,B,C,A,B,A,A,B,A,D,C,D,A,B,D,C,A,C,D,C,D,A,A,B,A,C,A,D,C,D,D,A
6,C,C,C,A,D,A,D,D,C,D,D,D,C,C,D,B,D,B,C,A,C,B,D,C,B,A,C,C,D,D,C,B,C,D,C,D,B,A,A,D,B,A,A,A,D,B,B,C,B,D,C,A,B,C,B,D,B,A,C,B,B,C,A,A,B,B,B,A,B,D,B,A,C,C,D,B,D,C,B,B,B,A,A,D,C,A,C,B,D,C,C,C,D,C,B,C,D,C,A,D,B,D,B,C,A,C,C,A,C,A,D,A,C,C,B,D,D,D,B,C,C,D,B,A,A,B,D,D,C,D,A,B,D,A,A,C,D,C,D,B,C,B,A,C,C,A,C,B,D,A
8,C,A,B,A,D,A,C,D,C,D,D,D,C,C,D,A,C,D,A,A,C,B,C,C,A,A,D,C,A,D,C,B,C,D,C,D,A,C,A,D,B,D,C,C,B,B,A,C,D,B,A,C,A,B,A,D,C,A,C,B,B,A,A,B,B,D,B,A,C,C,B,B,D,C,D,A,D,C,B,B,B,D,A,A,A,B,C,B,D,A,A,C,D,C,B,C,B,C,A,D,A,D,B,A,A,B,D,C,B,B,D,A,C,C,C,D,A,D,C,D,C,A,B,A,A,C,A,D,C,D,C,C,B,C,A,C,D,C,D,B,A,B,D,C,A,D,C,D,D,A
10,C,C,B,A,D,B,A,D,C,D,D,D,A,C,D,C,D,B,A,A,B,B,D,B,A,A,D,C,D,A,C,B,C,D,C,D,A,D,B,A,B,D,A,C,D,B,A,C,D,A,A,B,B,C,A,D,B,A,B,C,B,D,A,A,A,B,B,A,C,A,B,B,D,C,D,A,C,B,B,B,B,D,D,B,A,A,C,B,D,A,A,C,D,C,D,C,D,C,A,D,B,D,B,C,B,C,D,D,B,A,D,A,C,C,B,D,B,D,C,B,C,A,B,D,A,B,A,D,C,D,D,B,D,B,A,C,D,C,D,B,A,B,A,C,C,A,C,D,D,A
12,C,C,B,A,A,A,D,D,A,D,D,D,C,C,D,B,D,B,C,A,C,B,B,C,A,A,C,C,A,B,C,B,C,D,C,D,A,A,A,D,B,D,A,B,D,C,A,C,B,D,B,C,B,C,A,D,D,A,C,C,B,B,A,A,B,B,B,A,A,A,B,B,C,C,D,B,A,B,B,B,B,B,A,B,C,A,B,B,D,A,A,C,D,C,A,C,B,C,C,D,A,D,B,A,A,C,D,B,B,A,D,A,C,B,B,D,C,D,C,B,C,D,B,A,B,A,A,B,C,B,C,B,B,A,A,C,B,C,D,B,A,B,D,C,A,A,C,D,D,A
14,C,A,B,A,D,A,D,B,A,D,D,C,C,C,D,B,C,B,C,A,C,B,D,C,A,A,D,C,D,B,C,B,C,D,B,D,A,C,A,D,B,D,C,A,D,B,B,C,B,D,B,C,B,C,A,D,C,A,C,B,B,B,B,A,B,B,B,D,B,A,B,B,D,B,D,B,A,B,B,B,B,A,B,D,A,B,A,B,D,B,D,C,B,C,D,C,D,C,A,D,B,C,D,C,B,C,A,D,C,C,D,A,C,D,B,D,A,D,C,C,C,B,B,A,B,B,C,B,C,D,C,B,C,A,A,C,C,C,D,B,A,B,A,D,A,B,C,D,D,A
16,C,A,B,A,D,B,A,D,A,C,D,D,C,C,D,B,D,B,C,A,C,B,B,C,A,A,C,B,D,B,C,B,C,D,C,D,A,C,A,D,B,D,C,A,D,B,A,C,B,A,C,B,B,C,A,D,B,A,C,C,B,B,A,A,B,B,B,A,B,C,B,B,C,C,D,C,A,D,A,B,B,B,A,B,A,B,B,B,D,C,A,C,A,C,A,C,B,C,A,D,A,D,B,C,A,C,D,D,B,A,D,A,C,C,D,D,B,D,C,C,C,A,B,A,B,B,A,D,C,B,A,B,B,A,A,C,D,C,D,B,A,B,B,C,C,A,C,D,D,A
;
run;

data work.Domains_FormA;
  infile datalines dsd dlm=',';
  input ItemId Domain :$50. DomainNum QuestionNum;
  datalines;
49552,Organizational and Administrative Responsibilities,5,1
49432,Athlete Testing and Evaluation,4,2
49497,Organizational and Administrative Responsibilities,5,3
49473,Organizational and Administrative Responsibilities,5,4
49425,Program Design and Development,2,5
49503,Athlete Testing and Evaluation,4,6
49286,Program Design and Development,2,7
49563,Athlete Education and Training,3,8
49544,Organizational and Administrative Responsibilities,5,9
49334,Program Design and Development,2,10
49506,Program Design and Development,2,11
49486,Athlete Testing and Evaluation,4,12
49536,Athlete Education and Training,3,13
49354,Assessment of Performance Needs,1,14
49568,Athlete Education and Training,3,15
49318,Program Design and Development,2,16
49343,Assessment of Performance Needs,1,17
49749,Organizational and Administrative Responsibilities,5,18
49360,Assessment of Performance Needs,1,19
49255,Athlete Testing and Evaluation,4,20
49356,Assessment of Performance Needs,1,21
49490,Organizational and Administrative Responsibilities,5,22
49555,Athlete Education and Training,3,23
49415,Athlete Testing and Evaluation,4,24
49545,Athlete Education and Training,3,25
49242,Program Design and Development,2,26
49511,Athlete Education and Training,3,27
49547,Athlete Education and Training,3,28
49265,Athlete Testing and Evaluation,4,29
49483,Athlete Testing and Evaluation,4,30
49189,Assessment of Performance Needs,1,31
49258,Program Design and Development,2,32
49466,Athlete Education and Training,3,33
49430,Athlete Testing and Evaluation,4,34
49530,Organizational and Administrative Responsibilities,5,35
49337,Assessment of Performance Needs,1,36
49463,Organizational and Administrative Responsibilities,5,37
49413,Assessment of Performance Needs,1,38
49194,Program Design and Development,2,39
49250,Assessment of Performance Needs,1,40
49485,Athlete Education and Training,3,41
49291,Assessment of Performance Needs,1,42
49402,Assessment of Performance Needs,1,43
49550,Organizational and Administrative Responsibilities,5,44
49282,Program Design and Development,2,45
49521,Athlete Testing and Evaluation,4,46
49514,Athlete Testing and Evaluation,4,47
49531,Organizational and Administrative Responsibilities,5,48
49268,Athlete Education and Training,3,49
49489,Athlete Testing and Evaluation,4,50
49387,Assessment of Performance Needs,1,51
49554,Athlete Education and Training,3,52
49206,Program Design and Development,2,53
49225,Assessment of Performance Needs,1,54
49399,Program Design and Development,2,55
49567,Organizational and Administrative Responsibilities,5,56
49414,Athlete Education and Training,3,57
49347,Assessment of Performance Needs,1,58
49411,Program Design and Development,2,59
49261,Assessment of Performance Needs,1,60
49481,Program Design and Development,2,61
49559,Athlete Education and Training,3,62
49491,Organizational and Administrative Responsibilities,5,63
49564,Athlete Testing and Evaluation,4,64
49346,Athlete Education and Training,3,65
49419,Athlete Testing and Evaluation,4,66
49394,Assessment of Performance Needs,1,67
49476,Athlete Testing and Evaluation,4,68
49526,Organizational and Administrative Responsibilities,5,69
49561,Athlete Education and Training,3,70
49501,Athlete Education and Training,3,71
49234,Athlete Testing and Evaluation,4,72
49280,Assessment of Performance Needs,1,73
49462,Organizational and Administrative Responsibilities,5,74
49488,Program Design and Development,2,75
49560,Organizational and Administrative Responsibilities,5,76
49464,Organizational and Administrative Responsibilities,5,77
49226,Program Design and Development,2,78
49533,Organizational and Administrative Responsibilities,5,79
49424,Athlete Education and Training,3,80
49575,Program Design and Development,2,81
49349,Assessment of Performance Needs,1,82
49266,Athlete Education and Training,3,83
49467,Organizational and Administrative Responsibilities,5,84
49247,Athlete Education and Training,3,85
49477,Organizational and Administrative Responsibilities,5,86
49510,Program Design and Development,2,87
49325,Program Design and Development,2,88
49745,Athlete Testing and Evaluation,4,89
49537,Program Design and Development,2,90
49316,Program Design and Development,2,91
49434,Organizational and Administrative Responsibilities,5,92
49558,Athlete Education and Training,3,93
49494,Athlete Testing and Evaluation,4,94
49397,Assessment of Performance Needs,1,95
49433,Athlete Education and Training,3,96
49469,Organizational and Administrative Responsibilities,5,97
49520,Athlete Testing and Evaluation,4,98
49569,Program Design and Development,2,99
49335,Assessment of Performance Needs,1,100
49217,Athlete Education and Training,3,101
49746,Athlete Testing and Evaluation,4,102
49551,Athlete Education and Training,3,103
49385,Assessment of Performance Needs,1,104
49232,Assessment of Performance Needs,1,105
49429,Athlete Testing and Evaluation,4,106
49517,Program Design and Development,2,107
49527,Athlete Education and Training,3,108
49437,Program Design and Development,2,109
49496,Athlete Testing and Evaluation,4,110
49556,Athlete Education and Training,3,111
49744,Athlete Testing and Evaluation,4,112
49391,Assessment of Performance Needs,1,113
49543,Athlete Testing and Evaluation,4,114
49480,Program Design and Development,2,115
49540,Athlete Education and Training,3,116
49522,Organizational and Administrative Responsibilities,5,117
49460,Athlete Education and Training,3,118
49524,Organizational and Administrative Responsibilities,5,119
49410,Assessment of Performance Needs,1,120
49412,Program Design and Development,2,121
49277,Assessment of Performance Needs,1,122
49249,Program Design and Development,2,123
49508,Athlete Testing and Evaluation,4,124
49405,Assessment of Performance Needs,1,125
49351,Assessment of Performance Needs,1,126
49557,Athlete Education and Training,3,127
49295,Assessment of Performance Needs,1,128
49404,Program Design and Development,2,129
49198,Athlete Testing and Evaluation,4,130
49572,Athlete Education and Training,3,131
49263,Program Design and Development,2,132
49529,Organizational and Administrative Responsibilities,5,133
49203,Program Design and Development,2,134
49319,Athlete Testing and Evaluation,4,135
49498,Program Design and Development,2,136
49196,Assessment of Performance Needs,1,137
49525,Athlete Testing and Evaluation,4,138
49516,Athlete Testing and Evaluation,4,139
49341,Assessment of Performance Needs,1,140
49515,Athlete Testing and Evaluation,4,141
49479,Program Design and Development,2,142
49288,Program Design and Development,2,143
49311,Program Design and Development,2,144
49388,Program Design and Development,2,145
49502,Athlete Education and Training,3,146
49228,Program Design and Development,2,147
49428,Organizational and Administrative Responsibilities,5,148
49407,Assessment of Performance Needs,1,149
49421,Athlete Testing and Evaluation,4,150
;
run;

data work.Domains_FormB;
  infile datalines dsd dlm=',';
  input ItemId Domain :$50. DomainNum QuestionNum;
  datalines;
49294,Athlete Education and Training,3,1
49231,Assessment of Performance Needs,1,2
49342,Assessment of Performance Needs,1,3
49267,Athlete Education and Training,3,4
49542,Athlete Education and Training,3,5
49488,Program Design and Development,2,6
49526,Organizational and Administrative Responsibilities,5,7
49352,Assessment of Performance Needs,1,8
49515,Athlete Testing and Evaluation,4,9
49420,Athlete Testing and Evaluation,4,10
49392,Assessment of Performance Needs,1,11
49429,Athlete Testing and Evaluation,4,12
49521,Athlete Testing and Evaluation,4,13
49327,Program Design and Development,2,14
49437,Program Design and Development,2,15
49195,Program Design and Development,2,16
49498,Program Design and Development,2,17
49260,Program Design and Development,2,18
49313,Program Design and Development,2,19
49508,Athlete Testing and Evaluation,4,20
49412,Program Design and Development,2,21
49533,Organizational and Administrative Responsibilities,5,22
49251,Program Design and Development,2,23
49531,Organizational and Administrative Responsibilities,5,24
49472,Organizational and Administrative Responsibilities,5,25
49544,Organizational and Administrative Responsibilities,5,26
49289,Program Design and Development,2,27
49464,Organizational and Administrative Responsibilities,5,28
49312,Assessment of Performance Needs,1,29
49350,Assessment of Performance Needs,1,30
49461,Athlete Education and Training,3,31
49244,Program Design and Development,2,32
49278,Assessment of Performance Needs,1,33
49746,Athlete Testing and Evaluation,4,34
49497,Organizational and Administrative Responsibilities,5,35
49559,Athlete Education and Training,3,36
49408,Athlete Testing and Evaluation,4,37
49272,Assessment of Performance Needs,1,38
49432,Athlete Testing and Evaluation,4,39
49479,Program Design and Development,2,40
49481,Program Design and Development,2,41
49529,Organizational and Administrative Responsibilities,5,42
49245,Athlete Testing and Evaluation,4,43
49524,Organizational and Administrative Responsibilities,5,44
49572,Athlete Education and Training,3,45
49209,Assessment of Performance Needs,1,46
49530,Organizational and Administrative Responsibilities,5,47
49538,Athlete Education and Training,3,48
49560,Organizational and Administrative Responsibilities,5,49
49548,Athlete Education and Training,3,50
49522,Organizational and Administrative Responsibilities,5,51
49494,Athlete Testing and Evaluation,4,52
49503,Athlete Testing and Evaluation,4,53
49221,Athlete Education and Training,3,54
49568,Athlete Education and Training,3,55
49480,Program Design and Development,2,56
49348,Assessment of Performance Needs,1,57
49418,Athlete Education and Training,3,58
49227,Program Design and Development,2,59
49340,Assessment of Performance Needs,1,60
49190,Athlete Education and Training,3,61
49468,Athlete Education and Training,3,62
49290,Assessment of Performance Needs,1,63
49336,Assessment of Performance Needs,1,64
49534,Athlete Education and Training,3,65
49358,Athlete Education and Training,3,66
49546,Athlete Education and Training,3,67
49421,Athlete Testing and Evaluation,4,68
49520,Athlete Testing and Evaluation,4,69
49471,Organizational and Administrative Responsibilities,5,70
49317,Program Design and Development,2,71
49411,Program Design and Development,2,72
49355,Assessment of Performance Needs,1,73
49462,Organizational and Administrative Responsibilities,5,74
49204,Program Design and Development,2,75
49321,Program Design and Development,2,76
49550,Organizational and Administrative Responsibilities,5,77
49567,Organizational and Administrative Responsibilities,5,78
49563,Athlete Education and Training,3,79
49517,Program Design and Development,2,80
49486,Athlete Testing and Evaluation,4,81
49483,Athlete Testing and Evaluation,4,82
49516,Athlete Testing and Evaluation,4,83
49496,Athlete Testing and Evaluation,4,84
49557,Athlete Education and Training,3,85
49410,Assessment of Performance Needs,1,86
49504,Athlete Education and Training,3,87
49275,Program Design and Development,2,88
49390,Assessment of Performance Needs,1,89
49555,Athlete Education and Training,3,90
49259,Assessment of Performance Needs,1,91
49434,Organizational and Administrative Responsibilities,5,92
49569,Program Design and Development,2,93
49518,Athlete Education and Training,3,94
49426,Athlete Education and Training,3,95
49239,Assessment of Performance Needs,1,96
49489,Athlete Testing and Evaluation,4,97
49208,Athlete Testing and Evaluation,4,98
49220,Program Design and Development,2,99
49271,Athlete Testing and Evaluation,4,100
49514,Athlete Testing and Evaluation,4,101
49554,Athlete Education and Training,3,102
49262,Athlete Testing and Evaluation,4,103
49402,Assessment of Performance Needs,1,104
49188,Program Design and Development,2,105
49285,Program Design and Development,2,106
49556,Athlete Education and Training,3,107
49248,Athlete Education and Training,3,108
49463,Organizational and Administrative Responsibilities,5,109
49345,Assessment of Performance Needs,1,110
49419,Athlete Testing and Evaluation,4,111
49482,Organizational and Administrative Responsibilities,5,112
49393,Program Design and Development,2,113
49525,Athlete Testing and Evaluation,4,114
49552,Organizational and Administrative Responsibilities,5,115
49510,Program Design and Development,2,116
49430,Athlete Testing and Evaluation,4,117
49338,Program Design and Development,2,118
49357,Assessment of Performance Needs,1,119
49467,Organizational and Administrative Responsibilities,5,120
49476,Athlete Testing and Evaluation,4,121
49386,Assessment of Performance Needs,1,122
49575,Program Design and Development,2,123
49425,Program Design and Development,2,124
49428,Organizational and Administrative Responsibilities,5,125
49233,Program Design and Development,2,126
49362,Assessment of Performance Needs,1,127
49749,Organizational and Administrative Responsibilities,5,128
49397,Assessment of Performance Needs,1,129
49519,Assessment of Performance Needs,1,130
49474,Organizational and Administrative Responsibilities,5,131
49413,Assessment of Performance Needs,1,132
49407,Assessment of Performance Needs,1,133
49744,Athlete Testing and Evaluation,4,134
49564,Athlete Testing and Evaluation,4,135
49435,Athlete Education and Training,3,136
49506,Program Design and Development,2,137
49558,Athlete Education and Training,3,138
49500,Athlete Education and Training,3,139
49537,Program Design and Development,2,140
49561,Athlete Education and Training,3,141
49490,Organizational and Administrative Responsibilities,5,142
49543,Athlete Testing and Evaluation,4,143
49287,Program Design and Development,2,144
49293,Assessment of Performance Needs,1,145
49405,Assessment of Performance Needs,1,146
49416,Athlete Testing and Evaluation,4,147
49191,Assessment of Performance Needs,1,148
49505,Athlete Education and Training,3,149
49404,Program Design and Development,2,150
;
run;

/*Set macro variable to create Form A or Form B  */
%let file_form = A;

/*create two tables (one for form A and one for form B) that display whether students got each question correct   */
/*Part 1  */
data correct&file_form;
	set Form&file_form;
	
	array Form&file_form(150) $ Q1-Q150;
	array answer(150) $ Answer1-Answer150;
	
	retain Answer1-Answer150;
	
	Form = "&file_form";
	
	if Student = "BBBBKEY" or Student = "AAAAKEY" then do i = 1 to 150;
		answer(i) = Form&file_form(i);
	end;

	else do Question = 1 to 150;
		if answer(Question) = Form&file_form(Question) then Scores = 1;
		else Scores = 0;
		keep Student Scores Question Form;
		output;
	end;
run;

/*Part 2  */
/*Merge the two tables (FormA and Domains_FormA)  */
proc sql; 
	create table work.Form_merged_&file_form as
	select Question, Scores, Student, Form, DomainNum
	from  correct&file_form inner join Domains_Form&file_form
	on Question = QuestionNum;
run;

%let file_form = B;

data correct&file_form;
	set Form&file_form;
	
	array Form&file_form(150) $ Q1-Q150;
	array answer(150) $ Answer1-Answer150;
	
	retain Answer1-Answer150;
	
	Form = "&file_form";
	
	if Student = "BBBBKEY" or Student = "AAAAKEY" then do i = 1 to 150;
		answer(i) = Form&file_form(i);
	end;

	else do Question = 1 to 150;
		if answer(Question) = Form&file_form(Question) then Scores = 1;
		else Scores = 0;
		keep Student Scores Question Form;
		output;
	end;
run;

proc sql; 
	create table work.Form_merged_&file_form as
	select Question, Scores, Student, Form, DomainNum
	from  correct&file_form inner join Domains_Form&file_form
	on Question = QuestionNum;
run;

/*Part 3  */
/*Combine the two tables (Form_merged_A and Form_merged_B) into one table (Form_AB) */
data Form_AB;
	set Form_merged_A Form_merged_B;
	output Form_AB;
run;

/*Part 4  */
/*Calculate the totalscore and percent for each student.Also calculate the student's score and percentage foreach of the five domain categories.  */
proc means data = Form_AB mean sum nonobs noprint;
	var Scores;
	class Student DomainNum;
	id Question Form;
	output out = means_Form_AB mean = percent sum = Student_Scores;
run;

/*Delete missing values, change Student to numeric, and keep variables  */
data means_Form_AB;
	set means_Form_AB;
	Student = input(Student, 8.);
	if Student <= .Z then delete;
	keep percent Student_Scores Student Form DomainNum;
run; 

/*Part 5  */
/*Sort the table created in Step 4 (means_Form_AB) by Student  */
proc sort data = means_Form_AB out = sorted_Form_AB;
	by Student;
run;

/*Part 6  */
/*Using the table (wide_sorted), create another table where each row contains all of the student scores/percentages (converting the table to "wide" format).  */
data wide_sorted;
	set sorted_Form_AB;
	array sorted_array(*) TotalPer TotalScore D1Per D1Score D2Per D2Score D3Per D3Score D4Per D4Score D5Per D5Score;
	retain TotalPer TotalScore D1Per D1Score D2Per D2Score D3Per D3Score D4Per D4Score D5Per D5Score;
	
	by Student;
	if first.Student then i = 0; 
	i + 1;
	sorted_array(i) = percent;
	i + 1;
	sorted_array(i) = Student_Scores;
	if last.Student then output;
	drop i;
run;

/*Part 8  */
/*Calculate the percentage correct for each question  */
proc means data = Form_AB mean nonobs noprint;
	var Scores;
	class Question Form;
	id Question Form;
	output out = means_Question mean = Scores;
run;

/*Delete missing data  */
data clean_Question;
	set means_Question;
	if Form = ' ' then delete;
	if Question <= .Z then delete;
run; 

/*Sorted data by Form  */
proc sort data = clean_Question out = sorted_Question;
	by Form;
run;

/*Part 9  */
/*Output as pdf file — path rewritten relative for the sandbox */
/*Create a final report with two sections as described below  */
ods pdf file = "./FinalProject.pdf";
options orientation=landscape;
options nodate nonumber;

/*Reorder columns, set format as percentae, and label columns*/
data reorder_wide_sorted;
	retain Student Form TotalScore TotalPer D1Score D2Score D3Score D4Score D5Score D1Per D2Per D3Per D4Per D5Per;
	set wide_sorted;
	format TotalPer D1Per D1Per D2Per D3Per D4Per D5Per percent10.1;
	label TotalScore = "Overall Score" TotalPer = "Overall Percentage" D1Score = "Domain 1 Score" D1Per = "Domain 1 Percentage" D2Score = "Domain 2 Score" D2Per = "Domain 2 Percentage" D3Score = "Domain 3 Score" D3Per = "Domain 3 Percentage" D4Score = "Domain 4 Score" D4Per = "Domain 4 Percentage" D5Score = "Domain 5 Score" D5Per = "Domain 5 Percentage";
run;

/*Print a table sorted by Student ID  */
title "Section A: Student Scores Sorted by Student ID";
proc print data = reorder_wide_sorted (drop = percent DomainNum Student_Scores ) noobs label;
run;

/*Reorder columns, set format percentage, and label columns*/
data order_wide_sorted;
	retain Student Form TotalPer TotalScore D1Per D2Per D3Per D4Per D5Per D1Score D2Score D3Score D4Score D5Score;
	set wide_sorted;
	format TotalPer D1Per D1Per D2Per D3Per D4Per D5Per percent10.1;
	label TotalScore = "Overall Score" TotalPer = "Overall Percentage" D1Score = "Domain 1 Score" D1Per = "Domain 1 Percentage" D2Score = "Domain 2 Score" D2Per = "Domain 2 Percentage" D3Score = "Domain 3 Score" D3Per = "Domain 3 Percentage" D4Score = "Domain 4 Score" D4Per = "Domain 4 Percentage" D5Score = "Domain 5 Score" D5Per = "Domain 5 Percentage";
run;

/*Sort data by Overall Percentage (TotalPer)  */
proc sort data = order_wide_sorted out = percent_wide_sorted;
by descending Totalper;
run;

/*Print a table (percent_wide_sorted) sorted by overall percentage  */
title "Section A: Student Scores Sorted Highest to Lowest Overall Score";
proc print data = percent_wide_sorted (drop = percent DomainNum Student_Scores ) noobs label;
run;

/*Create side-by-side boxplots of the five domains using student percentages as the response  */
title "Section A: Student Scores Boxplots of Student Percentages for the Five Domains";
proc sgplot data=sorted_Form_AB;
	vbox percent/category=DomainNum;
	xaxis label = "Domain";
	yaxis label = "Percent";
run;

/*Reorder columns, set format percentage, and label columns */
data reorder_clean_Question;
	retain Form Question Scores;
	set clean_Question;
	format Scores percent10.1;
	label Question = "Question Number" Scores = "Question Percentage";
run; 

/*Sort reorder_clean_Question by Form  */
proc sort data = reorder_clean_Question out = sorted_clean_Question;
by Form;
run;

/*Print a table (sorted_clean_Question ) sorted by exam form then by question number   */
title "Section B: Question Analysis Sorted by Exam Form and Question Number";
proc print data = sorted_clean_Question (drop= _type_ _freq_) noobs label;
run;

/*reorder columns, set percent formats, and label columns*/
data order_clean_Question;
	retain Scores Form Question;
	set clean_Question;
	format Scores percent10.1;
	label Question = "Question Number" Scores = "Question Percentage";
run;

/*Sort order_clean_Question by Scores and then Form  */
proc sort data = order_clean_Question out = sorted_easy_Question;
by descending Scores Form;
run;

/*Print a table (sorted_easy_Question) sorted by question percentage (easiest to hardest)    */
title "Section B: Question Analysis Sorted by Question Percentage";
proc print data = sorted_easy_Question (drop = _type_ _freq_) noobs label;
run;

/*End of pdf file*/
ods pdf close;
