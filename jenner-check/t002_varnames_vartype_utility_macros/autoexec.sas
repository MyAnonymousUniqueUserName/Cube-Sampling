/* cap input rows for the captured run */
options obs=100;

/* Dataset-introspection utility macros from Cube.sas (this repo):
   VarNames(Data), varType(data,var), varExist(Data,var), Nobs(dataIn) - these
   read a dataset's variable names/types/existence via %sysfunc(open/varnum/
   varname/varType/attrn/close(...)). Included verbatim as setup. */
%macro Nobs(dataIn);
/*Returns the number of observations in a dataset*/
	%local dataid nobs rc;
	%let dataid=%sysfunc(open(&dataIn));
	%let nobs=%sysfunc(attrn(&dataid,nobs));
	%let rc=%sysfunc(close(&dataid));
	&nobs 
%mend Nobs;
%macro VarNames(Data);
	/*Generates the complete list of column names in a SAS dataset */
	%local VarList CurrentVar DSID NumVars;
	%let DSID = %sysfunc(open(&Data));
	%let NumVars = %sysfunc(attrn(&DSID, nvars));

	/* loop through all variables and get their names */
	%let CurrentVar = 1;
	%do %while(&CurrentVar <= &NumVars);
		%let VarList = &VarList %sysfunc(varname(&DSID, &CurrentVar));
		/* append current variable's name to output list */
		%let CurrentVar = %eval(&CurrentVar + 1);
	%end;

	%let DSID = %sysfunc(close(&DSID));
	&VarList 
%mend VarNames;

%macro varType(data,var);
	/*return a list of types for the variables of a Data set*/
	%local id nvar types rc N i varnum n;
	%let id= %sysfunc(open(&data));

	%if (&var eq) %then %do;
		%let nvar=%sysfunc(attrn(&id,nvar));
		%let types=;
		%do i = 1 %to &nvar;
			%let types= &types %sysfunc(varType(&id,&i));
		%end;
	%end;
	%else %do;
		%let n=  %sysfunc(countw(&var,%str( )));
		%let types=;
		%do i = 1 %to &n;
			%let varnum = %sysfunc(varnum(&id,%scan(&var,&i)));
			%let types= &types %sysfunc(varType(&id,&varnum));
		%end;
	%end;

	%let rc= %sysfunc(close(&id));
	&types
%mend varType;

%macro varExist(Data,var);
	/*Check if a set of variables exists in a data set */
	%local count DSID varexist N varnum;
	%let DSID = %sysfunc(open(&Data));
	%let n=  %sysfunc(countw(&var,%str( )));

	%let count = 1;
	%let varexist=1;
	%do %while(&count <= &N);
		%let varnum = %sysfunc(varnum(&DSID, %scan(&var,&count)));
		%if &varnum eq 0 %then %do;
			%let varexist=0;
		%end;
		%let count = %eval(&count + 1);
	%end;
	
	%let DSID = %sysfunc(close(&DSID));
	&varexist 
%mend varExist;

