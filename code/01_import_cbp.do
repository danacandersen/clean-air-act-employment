********************************************************************************
/*******************************************************************************
Project:    Local Labor Market Effects of the US Clean Air Act
Author:     Dana C. Andersen (dca@ualberta.ca)

Script:     01_import_cbp.do
Purpose:    Download and assemble the imputed County Business Patterns (CBP)
            panel from Eckert, Fort, Schott, and Yang (2020), and merge across
            the SIC77, SIC87, and NAICS industry classifications onto a
            consistent NAICS 2012 basis. Produces the county-by-industry-by-year
            employment panel that feeds the cleaning and analysis stages.

Inputs:     EFSY imputed CBP files (public), pulled from
            http://fpeckert.me/cbp/  (Eckert et al. 2020)

Outputs:    cbp_imputed/efsy_cbp_naics12_panel.dta

Notes:      Adjust the global ${root} below to point to your local project
            directory. No proprietary or restricted-use data are required for
            this step.
*******************************************************************************/
clear all
capture log close
set more off
macro drop _all
program drop _all
matrix drop _all

/******************************************************************************
Define directory structure & macros
------------------------------------------------------------------------------
EDIT THIS BLOCK to point ${root} at the local project directory before running.
******************************************************************************/
global root = "/path/to/clean-air-act-employment/"
global data    = "${root}data/"
global cbp     = "${data}cbp_imputed/"      // EFSY imputed CBP
global nei     = "${data}nei/"              // EPA National Emissions Inventory
global naaqs   = "${data}naaqs/"            // EPA NAAQS designations
global output  = "${root}out/"
global do      = "${root}code/"
cap mkdir "${cbp}"
cap mkdir "${cbp}raw_data"
log using "${root}log/import_cbp", text replace

cd "${cbp}raw_data"
global start_year_efsy = 1986
global end_year_efsy =   2016
global baseline = "min_year"

forvalues i = $start_year_efsy/$end_year_efsy{
copy  "http://fpeckert.me/cbp/Imputed%20Files/efsy_cbp_`i'.zip" "efsy_cbp_`i'.zip"
unzipfile "efsy_cbp_`i'.zip", replace
erase "efsy_cbp_`i'.zip"
}

/********************************************************************************
1977 to 1987 dataset 
********************************************************************************/
global i1 sic77
global start_year_efsy1 1977
global end_year_efsy1 1987
local nfile 0
forvalues i = $start_year_efsy1/$end_year_efsy1{
clear 
local ++nfile
import delimited "efsy_cbp_`i'.csv"
g year = `i'
tempfile temp`nfile'
 save "`temp`nfile''"
}
clear
forval i = 1/`nfile' {
  append using "`temp`i''"
}
rename sic $i1

preserve
import delimited "http://fpeckert.me/cbp/Imputed%20Files/efsy_${i1}_to_naics12.csv", clear
save ${i1}_to_naics12, replace  
restore 

mmerge $i1 using ${i1}_to_naics12 
keep if _merge==3

g employment = weight*emp 
keep year fipstate fipscty naics12 employment 
collapse (sum) employment, by(year fipstate fipscty naics12)

save "${cbp}efsy_cbp_${start_year_efsy1}_${end_year_efsy1}", replace 
*********************************************************************************


/********************************************************************************
1988 to 1997 dataset 
********************************************************************************/
global i2 sic87
global start_year_efsy2 1988
global end_year_efsy2 1997
local nfile 0
forvalues i = $start_year_efsy2/$end_year_efsy2{
clear 
local ++nfile
import delimited "efsy_cbp_`i'.csv"
g year = `i'
tempfile temp`nfile'
 save "`temp`nfile''"
}
clear
forval i = 1/`nfile' {
  append using "`temp`i''"
}
rename sic $i2

preserve
import delimited "http://fpeckert.me/cbp/Imputed%20Files/efsy_${i2}_to_naics12.csv", clear
save ${i2}_to_naics12, replace  
restore 

mmerge $i2 using ${i2}_to_naics12 
keep if _merge==3


g employment = weight*emp 
keep year fipstate fipscty naics12 employment 
collapse (sum) employment, by(year fipstate fipscty naics12)

save "${cbp}efsy_cbp_${start_year_efsy2}_${end_year_efsy2}", replace 
*********************************************************************************

/********************************************************************************
1998 to 2002 dataset 
********************************************************************************/
global i3 naics97
global start_year_efsy3 1998
global end_year_efsy3 2002
local nfile 0
forvalues i = $start_year_efsy3/$end_year_efsy3{
clear 
local ++nfile
import delimited "efsy_cbp_`i'.csv"
g year = `i'
tempfile temp`nfile'
 save "`temp`nfile''"
}
clear
forval i = 1/`nfile' {
  append using "`temp`i''"
}
rename naics $i3

preserve
import delimited "http://fpeckert.me/cbp/Imputed%20Files/efsy_${i3}_to_naics12.csv", clear
save ${i3}_to_naics12, replace  
restore 

mmerge $i3 using ${i3}_to_naics12 
keep if _merge==3

g employment = weight*emp 
keep year fipstate fipscty naics12 employment 
collapse (sum) employment, by(year fipstate fipscty naics12)

save "${cbp}efsy_cbp_${start_year_efsy3}_${end_year_efsy3}", replace 
*********************************************************************************

/********************************************************************************
2003 to 2007 dataset 
********************************************************************************/
global i4 naics02
global start_year_efsy4 2003
global end_year_efsy4 2007
local nfile 0
forvalues i = $start_year_efsy4/$end_year_efsy4{
clear 
local ++nfile
import delimited "efsy_cbp_`i'.csv"
g year = `i'
tempfile temp`nfile'
 save "`temp`nfile''"
}
clear
forval i = 1/`nfile' {
  append using "`temp`i''"
}
rename naics $i4

preserve
import delimited "http://fpeckert.me/cbp/Imputed%20Files/efsy_${i4}_to_naics12.csv", clear
save ${i4}_to_naics12, replace  
restore 

mmerge $i4 using ${i4}_to_naics12 
keep if _merge==3

g employment = weight*emp 
keep year fipstate fipscty naics12 employment 
collapse (sum) employment, by(year fipstate fipscty naics12)

save "${cbp}efsy_cbp_${start_year_efsy4}_${end_year_efsy4}", replace 
*********************************************************************************


/********************************************************************************
2008 to 2011 dataset 
********************************************************************************/
global i5 naics07
global start_year_efsy5 2008
global end_year_efsy5 2011
local nfile 0
forvalues i = $start_year_efsy5/$end_year_efsy5{
clear 
local ++nfile
import delimited "efsy_cbp_`i'.csv"
g year = `i'
tempfile temp`nfile'
 save "`temp`nfile''"
}
clear
forval i = 1/`nfile' {
  append using "`temp`i''"
}
rename naics $i5

preserve
import delimited "http://fpeckert.me/cbp/Imputed%20Files/efsy_${i5}_to_naics12.csv", clear
save ${i5}_to_naics12, replace  
restore 

mmerge $i5 using ${i5}_to_naics12 
keep if _merge==3

g employment = weight*emp 
keep year fipstate fipscty naics12 employment 
collapse (sum) employment, by(year fipstate fipscty naics12)

save "${cbp}efsy_cbp_${start_year_efsy5}_${end_year_efsy5}", replace 
*********************************************************************************

/********************************************************************************
2012 and after, and append all years
********************************************************************************/

global start_year_efsy6 2012
global end_year_efsy6 2016
local nfile 0
forvalues i = $start_year_efsy6/$end_year_efsy6{
clear 
local ++nfile
import delimited "efsy_cbp_`i'.csv"
g year = `i'
tempfile temp`nfile'
 save "`temp`nfile''"
}
clear
forval i = 1/`nfile' {
  append using "`temp`i''"
}
rename emp employment
rename naics naics12
forvalues i = 1/5{
append using "${cbp}efsy_cbp_${start_year_efsy`i'}_${end_year_efsy`i'}"
}
rename employment emp
rename naics12 naics  
save "${cbp}efsy_cbp_${start_year_efsy1}_${end_year_efsy5}", replace 
*********************************************************************************


 









 
 
/*

// This is to generate baseline for every year. Code takes very long to run. 
//forvalues year = $start_year_efsy/$end_year_efsy{
forvalues year = 2000/2010  {  
g temp_bl`year'_share_emp = share_emp if year == `year' 
bys fips naics: egen bl`year'_share_emp = max(temp_bl`year'_share_emp)
g  bl`year'_Dln_cty_naics_emp = Dln_cty_naics_emp * bl`year'_share_emp
bys fips year: egen temp_cty_ss_naics2_bl`year' = sum(bl`year'_Dln_cty_naics_emp) if NAICS2!=.
bys fips year: egen  cty_ss_naics2_bl`year' = max(temp_cty_ss_naics2_bl`year')
}


// This generates variables to be used in analysis 
g ln_emp = ln(emp) 
sort fips naics year
bys fips naics: g Dln_emp = ln_emp - ln_emp[_n-1] 


/*
local nfile 0
forvalues i = $start_year_efsy/$end_year_efsy{
clear 
local ++nfile
import delimited "efsy_cbp_`i'.csv"
g year = `i'
tempfile temp`nfile'
 save "`temp`nfile''"
}
clear
forval i = 1/`nfile' {
  append using "`temp`i''"
}
save "${data}efsy_cbp_${start_year_efsy}_${end_year_efsy}", replace 


foreach ind in sic77 sic87 naics97 naics02 naics07 { 
import delimited "http://fpeckert.me/cbp/Imputed%20Files/efsy_`ind'_to_naics12.csv", clear
save `ind', replace 
}

use "${data}efsy_cbp_${start_year_efsy}_${end_year_efsy}" , clear 

capture g sic77   = sic if year>=1977 & year<=1987 
capture g sic87   = sic if year>=1988 & year<=1997
capture g naics97 = naics  if year>=1998 & year<=2002
capture g naics02 = naics  if year>=2003 & year<=2007
capture g naics07 = naics if year>=2008 & year<=2011

foreach ind in sic77 sic87 naics97 naics02 naics07 {
mmerge `ind' using `ind'
}


tempfile sic87_to_naics12.csv naics97_to_naics12.csv naics02_to_naics12.csv naics07_to_naics12.csv


import delimited "http://fpeckert.me/cbp/Imputed%20Files/efsy_sic87_to_naics12.csv",clear
save sic87_to_naics12, replace 

1988-1997	| sic87_to_naics12.csv
1998-2002	| naics97_to_naics12.csv
2003-2007	| naics02_to_naics12.csv
2008-2011	| naics07_to_naics12.csv 


 
import delimited "efsy_cbp_1989.csv", clear 
rename sic sic87 
preserve 
import delimited "http://fpeckert.me/cbp/Imputed%20Files/efsy_sic87_to_naics12.csv",clear
save sic87_to_naics12, replace 
restore 
mmerge sic87 using sic87_to_naics12
g w_emp = weight*emp 
bys fipstate fipscty naics12: egen employment = sum(w_emp)
keep fipstate fipscty naics12 employment 
duplicates drop 



http://fpeckert.me/cbp/Imputed%20Files/efsy_cbp_2011.zip

import delimited "${data}cbp`year'.txt"

copy  "http://fpeckert.me/cbp/Imputed%20Files/efsy_cbp_2008.zip" "efsy_cbp_2008.zip"
unzipfile "efsy_cbp_2008.zip", replace 



 /**************************************************************************************
This imports all of the zipped files for all years from CBP
**************************************************************************************/

foreach d in 19{
foreach t in 86 87 88 89 90 91 92 93 94 95 96 97 98 99 {
copy "https://www2.census.gov/programs-surveys/cbp/datasets/`d'`t'/cbp`t'co.zip" "cbp`t'.zip"
unzipfile  "cbp`t'.zip", replace 
! mv  "cbp`t'co.txt"   "cbp`d'`t'.txt"
erase "cbp`t'.zip"
}
}

foreach d in 20{
foreach t in 00 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18{
copy "https://www2.census.gov/programs-surveys/cbp/datasets/`d'`t'/cbp`t'co.zip" "cbp`t'.zip"
unzipfile  "cbp`t'.zip", replace 
! mv  "cbp`t'co.txt"   "cbp`d'`t'.txt"
erase "cbp`t'.zip"
}
}


/**************************************************************************************
Part I: This imports data from 1986 to 1997. In 1997 industry classifications switched from SIC to NAICS.      
**************************************************************************************/

global start_year_efsy = 1986
global end_year_efsy =   1997
global sample_years = $end_year_efsy - $start_year_efsy 

local nfile 0
forvalues year = $start_year_efsy/$end_year_efsy{
clear 
local ++nfile
import delimited "${data}cbp`year'.txt"
g year = `year'
tempfile temp`nfile'
 save "`temp`nfile''"
}
clear
forval i = 1/`nfile' {
  append using "`temp`i''"
}



drop if fipscty==999 // This is for state-level aggregates
g str2 state = string(fipstate,"%02.0f")
g str3 cty   = string(fipscty,"%03.0f")
g FIPS = state + cty
destring FIPS, g(fips) 
