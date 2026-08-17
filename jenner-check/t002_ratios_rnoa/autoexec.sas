/* cap input rows for the captured run */
options obs=100;

/* 02-Ratios.sas reads the live WRDS library "compm.funda_&dataver." (Compustat
   annual fundamentals, dataver=20170913), which requires a paid WRDS
   subscription and is unreachable outside a WRDS session. We stand up a
   library "compm" with a mock "funda_20170913" table shaped like the real
   Compustat funda table: the same variable names the script's own
   %let MainVars / %let ROAVars / %let ADDLvars lists reference, plus the
   consol/datafmt/popsrc/indfmt/COMPST fields the script's own %let CSfilter
   filters on, so the script's filter and financial-ratio logic (RNOA, Net
   Financial Expense, Leverage, Profit Margin, etc.) run unmodified against
   6 small mock firm-years. */

libname compm "%sysfunc(pathname(work))";

data compm.funda_20170913;
	length gvkey $6 consol $1 datafmt $4 popsrc $1 indfmt $4 compst $2;
	format gvkey $6. fyear f6.;
	input gvkey $ fyear consol $ datafmt $ popsrc $ indfmt $ compst $
	      at ni dvp msa recta mii mib xint idit ceq tstkp dvpa dlc dltt pstk
	      che ivao sale eiea nopi spi xido
	      dvc xad xrd am epspx csho prcc_f;
	datalines;
001690 2009 C STD D INDL AS 1430.2 79.1 3.1 12.4 45.2 2.0 1.5 18.6 4.2 640.8 0.0 0.0 210.5 305.2 0.0 90.4 15.6 2010.4 0.0 3.2 0.0 0.0 22.5 9.8 12.4 1.8 2.65 55.2 41.30
001690 2010 C STD D INDL AS 1520.3 88.2 3.4 14.1 48.9 2.2 1.6 19.4 4.5 660.1 0.0 0.0 225.0 315.7 0.0 95.1 16.8 2103.5 0.0 3.6 0.0 0.0 24.1 10.5 13.1 1.9 2.90 56.0 44.10
011974 1997 C STD D INDL AS 780.5 36.4 1.2 5.6 20.1 0.8 0.6 8.9 1.9 300.2 0.0 0.0 95.4 140.6 0.0 40.2 6.1 950.8 0.0 1.1 0.0 0.0 9.4 4.2 5.6 0.7 1.35 28.4 18.20
011974 1998 C STD D INDL AS 842.6 41.2 1.4 6.2 22.0 0.9 0.7 9.6 2.1 330.5 0.0 0.0 102.1 150.3 0.0 43.6 6.8 1024.3 0.0 1.3 0.0 0.0 10.2 4.6 6.1 0.8 1.48 29.6 21.05
029028 2009 C STD D INDL AS 2950.6 198.3 8.9 40.2 120.5 6.1 4.8 55.3 12.6 1450.9 0.0 0.0 610.2 890.4 0.0 260.7 48.9 4310.6 0.0 9.5 0.0 0.0 65.4 28.9 35.2 5.6 4.10 102.5 78.40
183920 2004 C STD D INDL AS 690.3 27.5 1.0 4.8 18.2 0.7 0.5 7.4 1.6 260.4 0.0 0.0 82.1 118.9 0.0 34.5 5.2 890.1 0.0 0.9 0.0 0.0 8.1 3.5 4.4 0.6 1.10 24.2 15.80
;
run;
