/* Caller for the dataset-introspection macros defined in Cube.sas (this repo):
   VarNames(), varType(), varExist(), Nobs(). These are internal helper macros
   used throughout the %Cube balanced-sampling pipeline (e.g. inside BuildCons,
   Calibration) to inspect a working dataset's shape before operating on it.
   This bundle exercises them directly against a small mock population table
   with the same unitId/stratId/prob columns the real pipeline uses. */

data sample_pop;
	input unitId stratId prob;
	datalines;
1 0 0.25
2 1 0.25
3 2 0.25
4 0 0.25
5 1 0.25
6 2 0.25
;
run;

%let n_obs = %Nobs(sample_pop);
%put NOTE: sample_pop has &n_obs observations.;

%let all_vars = %VarNames(sample_pop);
%put NOTE: sample_pop variables: &all_vars;

%let all_types = %varType(sample_pop,);
%put NOTE: sample_pop variable types: &all_types;

%let unitid_exists = %varExist(sample_pop, unitId prob);
%put NOTE: unitId+prob exist in sample_pop: &unitid_exists;

%let missing_var = %varExist(sample_pop, unitId nosuchvar);
%put NOTE: unitId+nosuchvar exist in sample_pop: &missing_var;

data check;
	n_obs = &n_obs;
	all_vars = "&all_vars";
	all_types = "&all_types";
	unitid_exists = &unitid_exists;
	missing_var = &missing_var;
run;

proc print data=check; run;
