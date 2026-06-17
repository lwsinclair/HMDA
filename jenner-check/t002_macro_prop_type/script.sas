/**************************************************************************
 Bundle:  t002_macro_prop_type
 Source:  Macros/Prop_type.sas  (NeighborhoodInfoDC/HMDA)

 Exercises the %prop_type property-type flag macro against a small mock
 HMDA loan extract. The macro body below is copied verbatim from
 Macros/Prop_type.sas; only a %let year and a calling DATA step + a small
 inline sample have been added so it runs standalone. year=2005 drives
 the post-2003 branch, which reads the numeric property-type code `type`.
**************************************************************************/

%let year = 2005;

/* ---- macro copied verbatim from Macros/Prop_type.sas ---- */
%macro prop_type();
 	*** create and init property flag vars ***;
 	array zeroprop {*} prop1_4 prop1_4m prop5 prop_man prop_miss hasProp;
 	do i = 1 to dim(zeroprop);
 		zeroprop{i} = 0;
 	end;

 %if &year. gt 2003 %then %do;

 	if type in (1,2,3) then hasProp=1;

 	if type = 1 then prop1_4=1;
 	else if type=2 then prop_man=1;
 	else if type = 3 then prop5=1;
 	else prop_miss=1;

 	*creating flag consistent with 2003 and earlier-kp 2/5/06;
 	if type in (1,2) then prop1_4m = 1;
 %end;

 *creating parallel set of flags for 2003 and earlier-kp 2/5/06;
 %if &year. lt 2004 %then %do;
  if purpose in ('1','2','3') then prop1_4m = 1;
  		else if purpose = '4' then prop5 = 1;
 %end;

 	label
 		prop1_4 ='1 to 4 family'
 		prop1_4m ='1 to 4 family, plus manufactured housing'
 		prop5 = '5 + family'
 		prop_man ='manufactured'
 		prop_miss = 'missing property type information'
 		hasProp = 'has property type information'
 	;

 %mend prop_type;
/* ---- end verbatim macro ---- */

/* small mock HMDA loan extract: numeric property-type code `type` */
data loans;
  input id type;
  datalines;
1 1
2 1
3 2
4 3
5 1
6 2
7 3
8 1
9 .
10 1
;
run;

data flags;
  set loans;
  %prop_type;
run;

proc print data=flags label;
  var id type prop1_4 prop1_4m prop5 prop_man prop_miss hasProp;
run;

proc freq data=flags;
  tables prop1_4 prop_man prop5 hasProp;
run;
