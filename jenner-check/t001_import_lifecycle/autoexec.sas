/* cap input rows for the captured run */
options obs=100;

/* The repo's 01-Dataset_import.sas joins its GVKEY/FYEAR input against the
   live WRDS library "compm.funda" (Compustat annual fundamentals), which
   requires a paid WRDS subscription. We stand up a small library "compm"
   with a mock "funda" table shaped like the real Compustat funda table,
   covering a handful of the gvkey/fyear pairs used in the sample data below,
   so the script's own PROC SQL join logic runs unmodified. */

libname compm "%sysfunc(pathname(work))";

data compm.funda;
	length gvkey $6 fyear 8 at ni sale 8;
	format gvkey $6. fyear f6.;
	input gvkey $ fyear at ni sale;
	datalines;
001690 2010 1520.3 88.2 2103.5
001690 2011 1610.7 95.4 2245.9
001690 2012 1702.1 101.8 2390.0
011974 1998 842.6 41.2 1024.3
011974 1999 901.4 47.9 1102.7
029028 2010 3105.8 210.6 4520.2
029028 2011 3298.4 225.1 4780.9
170617 2010 512.9 18.7 640.1
061143 1993 210.4 9.8 305.6
002136 2005 1980.2 130.5 2650.7
183920 2005 745.1 30.2 980.4
;
run;
