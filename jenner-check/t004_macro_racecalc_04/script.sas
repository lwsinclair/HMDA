/**************************************************************************
 Bundle:  t004_macro_racecalc_04
 Source:  Macros/Racecalc_04.sas  (NeighborhoodInfoDC/HMDA)

 Exercises the %racecalc_04 race/ethnicity flag macro against a small mock
 HMDA loan extract. The macro body below is copied verbatim from
 Macros/Racecalc_04.sas; only a calling DATA step and a small inline
 sample (applicant/co-applicant race, ethnicity, and multi-race codes)
 have been added so it runs standalone.
**************************************************************************/

/* ---- macro copied verbatim from Macros/Racecalc_04.sas ---- */
%macro racecalc_04();

		 *** recode ethnicity for macro ***;
		 if apprac = "4" then ethn = "1";
		 if coaprac = "4" then ethn = "1";


         *** if either app or coapp is hispanic ****;
         if  ethn in ("1") or coapethn in ("1") then do;

         	*kp - coding 1 hispanic eth with a second na or np eth as hispanic*;
                 if ethn = "1" and coapethn ne "2" then hi=1; ** both are hispanic ***;
                 	else if coapethn = "1" and ethn ne "2" then hi='1';
                 	else mxd=1; *** only one, then mixed **;
                 withrace=1;
         end;
         *** neither app or coapp is hispanic ***;
         else do;
                 *** has race value ****;
                 if apprac in ("1","2","3","4","5","6") or coaprac in ("1","2","3","4","5","6") then withrace=1;

                 ****multiple race categories**;
                 if race2 not in ("7","8","") then do;  **applicant has multiple races**;
                         if coaprac in ("7","8","") then multiple=1 ;  **single applicant with multiple races***;
                                 else if coaprac2 not in ("7","8","") then multiple = 1; **both app have multiple races*;
                                 else mxd= 1 ;  ***co-applicants, one with multiple races, one without;
                 end;

                 *** no multiple races and no coapplicant/coapplicant race is missing or same race ****;
                 else if coaprac in ("7","8","") or apprac=coaprac then do;
                         if apprac eq "1" then ind=1;
                                 else if apprac eq "2" then as=1;
                                 else if apprac eq "3" then bl=1;
                                 else if apprac eq "4" then as=1;
                                 else if apprac eq "5" then wh=1;
								 else if apprac eq "6" then oth=1;
                                 else if apprac eq "7" then np=1;
								 else if apprac eq "8" then na=1;
                                 else np=1;
                 end;

                 *** has coapplicant with/different race ****;
                 else do;
                         *** applicant race is missing - use coapplicant***;
                         if apprac in ("7","8","") then do;
                                 if coaprac eq "1" then ind=1;
                                 else if coaprac eq "2" then as=1;
                                 else if coaprac eq "3" then bl=1;
                                 else if coaprac eq "4" then as=1;
                                 else if coaprac eq "5" then wh=1;
								 else if coaprac eq "6" then oth=1;
                                 else if coaprac eq "7" then np=1;
								 else if coaprac eq "8" then na=1;
                                 else np=1;
                         end;
                         else do;
                                 if apprac ne coaprac then mxd=1;
                         end;
                 end;
         end;
         if withrace=1 and wh=0 then minority=1;

         label
 	         hi = 'hispanic flag'
 	        ind = 'American Indian/Alaska Native flag'
 	        as = 'asian/Native Hawaiian/Pacific Islander flag'
 	        wh = 'white flag'
 	        bl = 'black flag'
 	        multiple = 'single or coapplicants with non hispanic multiple races flag'
 	        mxd = 'applicant/coapplicant with different ethnicities or races flag'
 	        np = 'race not provided flag'
 	        na = 'not applicable flag'
 	        withrace = 'has a value for race variable flag'
 		minority= 'minority flag'
         ;


 %mend racecalc_04;
/* ---- end verbatim macro ---- */

/* small mock HMDA loan extract: race / ethnicity / multi-race codes.
   Flag vars (hi, ind, as, wh, bl, ...) are initialized to 0 here, as the
   macro sets only the ones that apply. */
data loans;
  length apprac $1 coaprac $1 ethn $1 coapethn $1 race2 $1 coaprac2 $1;
  input id apprac $ coaprac $ ethn $ coapethn $ race2 $ coaprac2 $;
  array zerorace {*} hi ind as wh bl oth np na multiple mxd withrace minority;
  do i = 1 to dim(zerorace); zerorace{i} = 0; end;
  datalines;
1 5 8 2 5 7 7
2 3 8 2 5 7 7
3 2 8 2 5 7 7
4 5 5 1 2 7 7
5 1 8 2 5 7 7
6 5 3 2 2 7 7
7 6 8 2 5 7 7
8 7 5 3 5 7 7
9 3 3 1 2 7 7
10 5 8 1 5 7 7
;
run;

data flags;
  set loans;
  %racecalc_04;
run;

proc print data=flags label;
  var id apprac coaprac hi wh bl as ind oth withrace minority mxd;
run;

proc freq data=flags;
  tables withrace minority wh bl;
run;
