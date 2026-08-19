/* cap input rows for the captured run */
options obs=100;

/* Setup macros from Cube.sas (this repo): Nobs, ListData, ListReplace are
   small helpers BuildCons calls; BuildCons itself builds per-stratum
   inverse-inclusion-probability constraint columns (Strat_<id>) from a
   population + allocation table - the setup step %Cube() runs before its
   PROC IML flight phase. Included verbatim as setup so script.sas below
   can call %BuildCons directly. */
%macro Nobs(dataIn);
/*Returns the number of observations in a dataset*/
	%local dataid nobs rc;
	%let dataid=%sysfunc(open(&dataIn));
	%let nobs=%sysfunc(attrn(&dataid,nobs));
	%let rc=%sysfunc(close(&dataid));
	&nobs 
%mend Nobs;

%macro ListData(data=,var=);
	/*returns a list that constains the content of the variable var= in the dataset data=*/
	%local id n list val varnum type rc i;
	%let id= %sysfunc(open(&data));
	%let n= %sysfunc(attrn(&id,nobs));
	%let varnum =%sysfunc(varnum(&id,&var));
	%let type=%sysfunc(varType(&id,&varnum));

	%let list=;
	%do i = 1 %to &n;
		%let val=%sysfunc(fetch(&id));
		%if &Type=N %then %do;
			%let val=%sysfunc(getvarn(&id,&varnum));
		%end;
		%else %do; 
			%let val=%sysfunc(getvarC(&id,&varnum));
		%end;
		%let list = &list &val;
	%end;
	%let rc= %sysfunc(close(&id));

	&list
%mend ListData;

%macro ListReplace(List, search= %str( ) , replace= %str(,));
	/*Replace elements of a list*/
	%local replaced;
	%let replaced = %sysfunc(tranwrd(%trim(%cmpres(%Str(&List))), &search, &replace));
	&replaced 
%mend ListReplace;

%macro BuildCons(Pop=, Alloc=, ConsIn=, consOut= , PopOut=);
	%local i Nstrat curStrat stratList;

	%if (&alloc ne ) %then %do;
	
		proc sort data  = &Pop out=&popOut ; by stratId;run;
		proc means data = &popOut noprint; by stratId; output out= __StratSizes n=n;run;

		proc sort data= &alloc; by stratId;run;
		proc sort data= __StratSizes; by stratId;run;

		data __StratSizes;
			merge __StratSizes &alloc;
			by stratId;
		run;

		data &popOut(keep = unitId stratId prob);
			merge &popOut __StratSizes;
			by stratId;
			prob = size/n;
		run;
		proc sort data= &popOut; by unitId;run;
		proc delete data= __stratSizes;run;

		%let StratList  = %listData(data=&Alloc,var=stratId);
		%let nStrat = %sysfunc(countw(&StratList,%str( ))); 
		data &ConsOut (drop= stratId prob);
			set &popOut(keep=unitId stratId prob);
			%do i = 1 %to &Nstrat;
				%let curstrat = %scan(&StratList,&i);
				Strat_&curstrat=0;
				if stratId = &CurStrat then do;
					Strat_&curstrat = 1/prob;
				end;
			%end;
		run;

		proc sort data=&ConsOut;by unitId;run;

		%if (&ConsIn ne ) %then %do;
			proc sort data=&ConsIn;by unitId;run;
			data &ConsOut;
				set &ConsOut;
				set &ConsIn;
			run;
		%end;


	%end;
	%else %do;
		data &ConsOut;
			set &ConsIn;
		run;

		data &popOut;
			set &pop;
		run;
	%end;

	proc sort data = &popOut; by unitId; run;
	proc sort data = &ConsOut; by unitId; run;
%mend BuildCons;

