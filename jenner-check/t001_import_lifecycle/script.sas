/*******************************************************************************/
/*                                                                             */
/*                   Identifying Firm Life Cycles                              */
/*                                                                             */
/*  Program      : 01-Dataset_import.sas (Jenner compatibility bundle)        */
/*  Author       : Attila Balogh, School of Banking and Finance                */
/*                 UNSW Business School, UNSW Sydney                           */
/*  Adapted for  : Jenner compatibility bundle (jenner-check)                  */
/*                                                                             */
/*  Notes        : Please reference the following paper when using this code   */
/*                 Balogh, A, Identifying Firm Life Cycles                     */
/*                 Available at SSRN: https://ssrn.com/abstract=xxxxxxx        */
/*                                                                             */
/*                 This is a byte-for-byte copy of the data steps and PROC    */
/*                 SORT / PROC SQL logic from 01-Dataset_import.sas. The      */
/*                 only change: the original script's final PROC SQL joins    */
/*                 A_input_02 against the live WRDS library "compm.funda",    */
/*                 which requires a paid WRDS subscription and is not         */
/*                 reachable outside a WRDS session. Here compm.funda is      */
/*                 replaced with a small mock table (compm.funda, defined     */
/*                 in autoexec.sas) shaped like the real Compustat "funda"    */
/*                 table for the gvkey/fyear keys used below, so the join     */
/*                 logic runs unmodified.                                    */
/*******************************************************************************/

/*	Sample dataset to test functionality in the absence of a live input file   */
/*  (This datalines block is the author's own — it ships in 01-Dataset_import.sas
    under the same comment, for the same purpose.)                            */

data A_input_00;
	informat gvkey $6.;
	informat fyear 6.;
	format gvkey $6.;
	format fyear F6.;
	infile datalines;
	input gvkey fyear;
return;
datalines;
001690 2010
001690 2011
001690 2012
001690 2013
001690 2014
011974 1998
011974 1999
011974 2000
011974 2001
011974 2002
029028 2010
029028 2011
029028 2012
029028 2013
029028 2014
170617 2010
170617 2011
170617 2012
170617 2013
170617 2014
061143 1993
061143 1994
061143 1995
061143 1996
061143 1997
061143 1998
002136 2005
002136 2006
002136 2007
002136 2008
002136 2009
002136 2010
183920 2005
183920 2006
183920 2007
183920 2008
183920 2009
183920 2010
;
run;

/*  Dataset import starts here with a starting dataset named A_input_00        */

/*  Creating lagged FYEAR dataset 				 		*/
data A_input_01;
	set A_input_00;
	Lfyear = fyear - 1;
	drop fyear;
	rename Lfyear = fyear;
run;

/*  Merging FYEAR and lagged FYEAR datasets				                       */
data A_input_02;
	set A_input_00 A_input_01;
run;

/*  Removing duplicates for final input dataset                                */
proc sort data=A_input_02 nodupkey;
	by gvkey fyear;
run;

/*  Connecting to WRDS to upload query file and obtain                         */
/*  Compustat dataset for the GVKEY-FYEAR combinations                         */

/*  Use this code if you need to connect to WRDS remotely                      */
/*  It first uploads the Input file, matches financial data from comp.funda    */
/*  and finally downloads the dataset to the local SAS instance                */

/*

%let wrds = wrds.wharton.upenn.edu 4016;
options comamid=TCP remote=wrds;
signon username=_prompt_ password=_prompt_;

rsubmit;
proc upload data=A_input_02;
run;
endrsubmit;

*/

proc sql;
	create table A_FR_00 as
 		select a.gvkey as gvkeyA, a.fyear as fyearA, b.*
		from A_input_02 a left join compm.funda b
		on a.gvkey = b.gvkey and a.fyear = b.fyear;
quit;

proc print data=A_FR_00 (obs=20) label;
	title "A_FR_00 - Input GVKEY/FYEAR joined against mock Compustat funda";
run;

proc means data=A_FR_00 n nmiss;
	var at ni sale;
	title "A_FR_00 - coverage of matched Compustat fields";
run;

/*  Use this code if you need to connect to WRDS remotely                      */

/*

rsubmit;
proc download data=A_FR_00 out=A_FR_00;
run;
endrsubmit;
signoff;

*/

/* *************************************************************************** */
/* *************************  Attila Balogh, 2017  *************************** */
/* *************************************************************************** */
