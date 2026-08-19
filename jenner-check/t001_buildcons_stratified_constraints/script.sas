/* Caller for %BuildCons (Cube.sas, this repo). Adapted from the population/
   allocation setup pattern in CubeExample.sas: %BuildCons is the first real
   step %Cube() takes before its PROC IML flight phase - it merges a
   population table against a per-stratum allocation table and emits one
   inverse-inclusion-probability constraint column (Strat_<id>) per stratum,
   the linear constraints the balanced sample must satisfy. Nunits/Nstrat are
   reduced from the 1000/3 in CubeExample.sas to 12/3 for a compact bundle;
   the logic and macro call are otherwise unchanged. */

%let Nunits=12;
%let Nstrat=3;

data Pop;
	do unitid = 1 to &Nunits;
		stratId = mod(unitId,&Nstrat);
		output;
	end;
run;
proc sort data=Pop; by stratId; run;

data Alloc(keep=stratId size);
	input stratId size;
	datalines;
0 2
1 2
2 2
;
run;

%BuildCons(Pop=Pop, Alloc=Alloc, consOut=Cons, PopOut=PopOut);

proc print data=PopOut; run;
proc print data=Cons; run;
