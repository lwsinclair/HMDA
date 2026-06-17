/**************************************************************************
 Bundle:  t003_macro_gender
 Source:  Macros/Gender.sas  (NeighborhoodInfoDC/HMDA)

 Exercises the %gender applicant/co-applicant gender-flag macro against a
 small mock HMDA loan extract. The macro body below is copied verbatim
 from Macros/Gender.sas; only a calling DATA step and a small inline
 sample (applicant sex `appsex` / co-applicant sex `coapsex` codes) have
 been added so it runs standalone.
**************************************************************************/

/* ---- macro copied verbatim from Macros/Gender.sas ---- */
%macro gender();
 	*** create and init gender flag vars ***;
 	array zerosex {*} male female samesex samesexm samesexf diffsex withsex sexnp sexna;
 	do i = 1 to dim(zerosex);
 		zerosex{i} = 0;
 	end;


 	*set any missing values to not provided code;
 	if appsex = " " then appsex = "3";
 	if coapsex = " " then coapsex = "3";

 	** applicant or coapplicant has gender ***;
 	if appsex in ("1","2") or coapsex in ("1","2") then withsex=1;

 	*** same sex - either gender ****;
 	if coapsex in ("1","2") and appsex=coapsex then do;
 		samesex=1; ** ss flag ***;
 		if coapsex='1' then samesexm=1;	** ss males flag ***;
 		else if coapsex='2' then samesexf=1; ** ss females flag ***;
 	end;

 	*** male and female ***;
 	else if coapsex in ("1","2") and appsex ^= coapsex then do;
 	*** applicant gender not reported ***;
 		if appsex in ('3','4') then do;
 			sexnp=1;
 			withsex=0;
 		end;
 		else if appsex in ('4') then do; *assumes n/a equals no co-applicant*;
 			if coapsex='1' then male =1;
 				else female=1;
 		end;
 		else do;
 			diffsex=1;
 		end;
 	end;

 	*** single applicant - either gender ***;
 	else if appsex in ("1","2") and coapsex in ('4' '5') then do; *assumes n/a equals no co-applicant*;
 		if appsex='1' then male=1;
 		else if appsex='2' then female=1;
 	end;

 	*** single applicant (either gender) with co-app info missing***;
 	else if appsex in ("1","2") and coapsex in ('3') then do;
 		sexnp=1;
 		withsex=0;
 	end;

 	*** both missing gender ***;
 	else do;
 		if appsex = '4' then sexna=1;
 		else if appsex='3' then sexnp=1;
 		else sexnp=1;
 		withsex=0;
 	end;

 	label
 		male = 'male (1 applicant)'
 		female = 'female (1 applicant)'
 		samesex = 'same sex co-app'
 		samesexm = 'same sex - males'
 		samesexf = 'same sex - females'
 		diffsex = 'app and coapp have diff sex'
 		withsex = 'has valid value for gender applicant and coapplicant'
 		sexnp = 'missing gender'
 		sexna = 'gender not applicable'
 	;



 %mend gender;
/* ---- end verbatim macro ---- */

/* small mock HMDA loan extract: applicant + co-applicant sex codes */
data loans;
  length appsex $1 coapsex $1;
  input id appsex $ coapsex $;
  datalines;
1 1 5
2 2 5
3 1 1
4 2 2
5 1 2
6 3 3
7 1 3
8 4 4
9 2 4
10 1 4
;
run;

data flags;
  set loans;
  %gender;
run;

proc print data=flags label;
  var id appsex coapsex male female samesex diffsex withsex sexnp sexna;
run;

proc freq data=flags;
  tables withsex samesex male female;
run;
