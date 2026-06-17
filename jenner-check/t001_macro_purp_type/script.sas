/**************************************************************************
 Bundle:  t001_macro_purp_type
 Source:  Macros/Purp_type.sas  (NeighborhoodInfoDC/HMDA)

 Exercises the %purp_type loan-purpose flag macro against a small
 mock HMDA loan extract. The macro body below is copied verbatim from
 Macros/Purp_type.sas; only a %let year and a calling DATA step + a
 small inline sample have been added so it runs standalone.
**************************************************************************/

%let year = 2005;   /* drives the post-2003 (>2003) branch of the macro */

/* ---- macro copied verbatim from Macros/Purp_type.sas ---- */
%macro purp_type();

                array zerovar2 {*} purch impr refin multi;

                do i = 1 to dim(zerovar2);
                        zerovar2{i} = 0;
                end;

                **** pre-2004 purpose flags (for 1-4 family units and manufactured homes) *****;

                %if &year. gt 2003 %then %do;
                if type ne "3" then do;
                    if purpose eq "1" then purch=1;
                	else if purpose eq "2" then impr=1;
                	else if purpose eq "3" then refin=1;
                end;
		%end;
                %else %do;
                     if purpose eq "1" then purch=1;
                	else if purpose eq "2" then impr=1;
                	else if purpose eq "3" then refin=1;
            	%end;

                *** dsd - in 04, purpose only had 3 categories. Need to get multi from type now *****;
                %if &year. gt 2003 %then %do;
                        else if type eq "3" then multi=1;
                %end;
                %else %do;
                        else if purpose eq "4" then multi=1;
                %end;
                else delete;

	       *** 2/22/06  kp - in 04, purpose only had 3 categories. Need to reformat to old purpose categories *****;
	       length purpose4cat $1.;

	       %if &year. gt 2003 %then %do;
	               if type eq '3' then purpose4cat = '4';
	               		else purpose4cat=purpose;
	       %end;
	       %else %do;
	       				 purpose4cat=purpose;
	       %end;


		label
			purch = 'purchase flag (for 1-4 family units and manufactured homes)'
			impr = 'improvement flag (for 1-4 family units and manufactured homes)'
			refin= 'refinance flag (for 1-4 family units and manufactured homes)'
			multi = 'multifamily housing, all purposes flag';



	%mend purp_type;
/* ---- end verbatim macro ---- */

/* small mock HMDA loan extract: type (property) + purpose codes */
data loans;
  length type $1 purpose $1;
  input id type $ purpose $;
  datalines;
1 1 1
2 1 2
3 1 3
4 2 1
5 2 3
6 3 1
7 1 1
8 1 2
9 3 4
10 2 2
;
run;

data flags;
  set loans;
  %purp_type;
run;

proc print data=flags label;
  var id type purpose purch impr refin multi purpose4cat;
run;

proc freq data=flags;
  tables purch impr refin multi;
run;
