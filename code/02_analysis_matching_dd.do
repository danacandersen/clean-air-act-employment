********************************************************************************
/*******************************************************************************
Project:    Local Labor Market Effects of the US Clean Air Act
Author:     Dana C. Andersen (dca@ualberta.ca)

Script:     02_analysis_matching_dd.do
Purpose:    Estimate ATT of new NAAQS nonattainment designations on county
            employment by combining propensity score matching with
            difference-in-differences. Loops over the five major post-1990
            CAAA standard revisions:
                NNA2  : 8-Hour Ozone (1997 standard, 2004 implementation)
                NNA3  : 8-Hour Ozone (2008 standard, 2012 implementation)
                NNA9  : PM-10        (1987 standard, 1990 implementation)
                NNA10 : PM-2.5       (1997 standard, 2005 implementation)
                NNA11 : PM-2.5       (2006 standard, 2009 implementation)
            Estimates the propensity score, performs matching on pre-period
            covariates, runs event-study DD on matched samples, and outputs
            figures/tables for the paper.

Inputs:     ${data}efsy_cbp_naaqs_aqs_bls.dta
                (county-by-industry-by-year panel: CBP employment + NAAQS
                 designations + AQS pollution monitors + BLS LAUS controls)

Outputs:    Event-study figures and DD coefficient tables under ${output}.

Notes:      Adjust the global ${root} below to point to your local project
            directory. Subroutines (matching loop, event-study, treatment-
            heterogeneity splits) are called as separate do-files; only the
            top-level driver is included in this scaffold.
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
global root           = "/path/to/clean-air-act-employment/"
global data           = "${root}data/"
global data_matching  = "${data}matching/"
global output         = "${root}out/"
global figures        = "${output}figures/"
global tables         = "${output}tables/"
global graphs         = "${output}graphs/"
global do             = "${root}code/"
log using "${root}log/analysis_matching_dd", text replace

// These are the years for the primary policy changes	
global year_NNA2 =  2004
global year_NNA3 =  2012
global year_NNA4 =  2018
global year_NNA9 =  1990
global year_NNA10 = 2005
global year_NNA11 = 2009
global I = "2 3 9 10 11"

********************************************************************************************************************************************************
*********************************************************************************************************************************************************
*********************************************************************************************************************************************************
*** PROPENSITY SCORE MATCHING *** 
*********************************************************************************************************************************************************
*********************************************************************************************************************************************************
*********************************************************************************************************************************************************

use "${data}temp_efsy_cbp_naaqs_aqs_cty", clear
cap drop __*
g a = 1   //manually add constant for table formatting 

foreach i in $I{
	g NNA`i' = 0
	replace NNA`i' = 1 if year == ${year_NNA`i'} & treat_NNA`i' == 1 
}

*********************************************************************************************************************************************************
*** 8-Hour Ozone (1997) ****
*********************************************************************************************************************************************************
cap macro drop title short_title z i pol ss ssc ssd T
global title = "8-Hour Ozone (1997)"
global short_title = "O3-97"
global z = "O3" 
global i = 2
global title${i} = "${title}"
global pol =  "Ozone_8hour_NNA2"
global ss = "ss_cty_naics4_1998"   
global ssc = "ss_clean_${z}_naics4_1998"
global ssd = "ss_dirty_${z}_naics4_1998"
global T = 6
global match_var${i} = "temp_ln_emp_34  temp_ln_emp_38_b temp_pre_temp_ur temp_pre_temp_zi temp_pre_temp_zs"
*************************************
do "${do}subroutine_1"

*********************************************************************************************************************************************************
*** 8-Hour Ozone (2008) ****
*********************************************************************************************************************************************************
cap macro drop title short_title z i pol ss ssc ssd T
global title = "8-Hour Ozone (2008)"
global short_title = "O3-08"
global z = "O3"
global i = 3
global title${i} = "${title}"
global pol = "Ozone_8hour_NNA3"
global ss = "ss_cty_naics4_2006"
global ssc = "ss_clean_${z}_naics4_2006"
global ssd = "ss_dirty_${z}_naics4_2006"
global T = 4
global match_var${i} = "temp_ln_emp_36  temp_ln_emp_38_b temp_pre_temp_ur temp_pre_temp_zi temp_pre_temp_zs"
*************************************
do "${do}subroutine_1"


*********************************************************************************************************************************************************
*** PM-10 (1987) ****
*********************************************************************************************************************************************************
cap macro drop title short_title z i pol ss ssc ssd T
global title = "PM-10 (1987)"
global short_title = "PM10-87"
global z = "PM10"	
global i = 9
global title${i} = "${title}"
global pol =  "PM10_24hour_NNA9 "  
global ss = "ss_cty_naics4_1999"
global ssc = "ss_clean_${z}_naics4_1999"
global ssd = "ss_dirty_${z}_naics4_1999"
global T = 6
global match_var${i} = "temp_ln_emp_34  temp_ln_emp_38_b temp_pre_temp_ur temp_pre_temp_zi temp_pre_temp_zs"
*************************************
do "${do}subroutine_1"


*********************************************************************************************************************************************************
*** PM-2.5 (1997) ****
*********************************************************************************************************************************************************
cap macro drop title short_title z i pol ss ssc ssd T
global title = "PM-2.5 (1997)"
global short_title = "PM25-97"
global z = "PM25"	
global i = 10 
global title${i} = "${title}"
global pol =  "PM25_Annual_NNA10"  
global ss = "ss_cty_naics4_1999"
global ssc = "ss_clean_${z}_naics4_1999"
global ssd = "ss_dirty_${z}_naics4_1999"
global T = 6
global match_var${i} = "temp_ln_emp_34  temp_ln_emp_38_b temp_pre_temp_ur temp_pre_temp_zi temp_pre_temp_zs"
*************************************
do "${do}subroutine_1"

*********************************************************************************************************************************************************
*** PM-2.5 (2006) ****
*********************************************************************************************************************************************************
cap macro drop title short_title z i pol ss ssc ssd T
global title = "PM-2.5 (2006)"
global short_title = "PM25-06"
global z = "PM25"	
global i = 11
global title${i} = "${title}"
global pol =  "PM25_24hour_NNA11"
global ss = "ss_cty_naics4_2003"
global ssc = "ss_clean_${z}_naics4_2003"
global ssd = "ss_dirty_${z}_naics4_2003"
global T = 6
global match_var${i} = "temp_ln_emp_34  temp_ln_emp_38_b temp_pre_temp_ur temp_pre_temp_zi temp_pre_temp_zs"
*************************************
do "${do}subroutine_1"


*********************************************************************************************************************************************************
*** Combine estimations, generate DD figure ****
*********************************************************************************************************************************************************
//Unmatched sample 
#delimit ; 
coefplot 
(M_DDDR12, label(8-Hour Ozone (1997))  offset(-.2) )
(M_DDDR13, label(8-Hour Ozone (2008)) offset(-.1)  )
(M_DDDR19, label(PM-10 (1987)) offset(0.0)        ) 
(M_DDDR110, label(PM-2.5 (1997)) offset(.1)     ) 
(M_DDDR111, label(PM-2.5 (2006)) offset(.2) ) , 
vertical omit scheme(s2mono) recast(scatter) xtitle(Year)   ytitle("") title("") scale(1.2) 
xline(6.5, lcolor(black) lwidth(thin))  
graphregion( fcolor(white)) 
coeflabels(34.temp_time = "-6"  35.temp_time = "-5" 36.temp_time = "-4" 37.temp_time = "-3" 38.temp_time = "-2" 39.temp_time = "-1" 40.temp_time = "0" 41.temp_time = "1" 42.temp_time = "2" 43.temp_time = "3" 44.temp_time = "4"  45.temp_time = "5"  46.temp_time = "6" ) 
;
#d cr
graph export "${figures}DDDR1all.pdf", replace 

//Matched sample 
#delimit ; 
coefplot 
(M_PPDDDR12, label(8-Hour Ozone (1997))  offset(-.2) )
(M_PPDDDR13, label(8-Hour Ozone (2008)) offset(-.1)  )
(M_PPDDDR19, label(PM-10 (1987)) offset(0.0)        ) 
(M_PPDDDR110, label(PM-2.5 (1997)) offset(.1)     ) 
(M_PPDDDR111, label(PM-2.5 (2006)) offset(.2) ) , 
vertical omit scheme(s2mono) recast(scatter) xtitle(Year)   ytitle("") title("") scale(1.2) 
xline(6.5, lcolor(black) lwidth(thin))  
graphregion( fcolor(white)) 
coeflabels(34.temp_time = "-6"  35.temp_time = "-5" 36.temp_time = "-4" 37.temp_time = "-3" 38.temp_time = "-2" 39.temp_time = "-1" 40.temp_time = "0" 41.temp_time = "1" 42.temp_time = "2" 43.temp_time = "3" 44.temp_time = "4"  45.temp_time = "5"  46.temp_time = "6" ) 
;
#d cr
graph export "${figures}PPDDDR1all.pdf", replace 

//Matched sample, match-group fixed effects
#delimit ; 
coefplot 
(M_PPDDDR22, label(8-Hour Ozone (1997))  offset(-.2) )
(M_PPDDDR23, label(8-Hour Ozone (2008)) offset(-.1)  )
(M_PPDDDR29, label(PM-10 (1987)) offset(0.0)        ) 
(M_PPDDDR210, label(PM-2.5 (1997)) offset(.1)     ) 
(M_PPDDDR211, label(PM-2.5 (2006)) offset(.2) ) , 
vertical omit scheme(s2mono) recast(scatter) xtitle(Year)   ytitle("") title("") scale(1.2) 
xline(6.5, lcolor(black) lwidth(thin))  
graphregion( fcolor(white)) 
coeflabels(34.temp_time = "-6"  35.temp_time = "-5" 36.temp_time = "-4" 37.temp_time = "-3" 38.temp_time = "-2" 39.temp_time = "-1" 40.temp_time = "0" 41.temp_time = "1" 42.temp_time = "2" 43.temp_time = "3" 44.temp_time = "4"  45.temp_time = "5"  46.temp_time = "6" ) 
;
#d cr
graph export "${figures}PPDDDR2all.pdf", replace 

*********************************************************************************************************************************************************
*** Combine estimations, generate DD figure, employment pollution index ****
*********************************************************************************************************************************************************
//Unmatched sample 
#delimit ; 
coefplot 
(M_DDDR1A2, label(8-Hour Ozone (1997))  offset(-.2) )
(M_DDDR1A3, label(8-Hour Ozone (2008)) offset(-.1)  )
(M_DDDR1A9, label(PM-10 (1987)) offset(0.0)        ) 
(M_DDDR1A10, label(PM-2.5 (1997)) offset(.1)     ) 
(M_DDDR1A11, label(PM-2.5 (2006)) offset(.2) ) , 
vertical omit scheme(s2mono) recast(scatter) xtitle(Year)   ytitle("") title("") scale(1.2) 
xline(6.5, lcolor(black) lwidth(thin))  
graphregion( fcolor(white)) 
coeflabels(34.temp_time = "-6"  35.temp_time = "-5" 36.temp_time = "-4" 37.temp_time = "-3" 38.temp_time = "-2" 39.temp_time = "-1" 40.temp_time = "0" 41.temp_time = "1" 42.temp_time = "2" 43.temp_time = "3" 44.temp_time = "4"  45.temp_time = "5"  46.temp_time = "6" ) 
;
#d cr
graph export "${figures}DDDR1Aall.pdf", replace 

//Matched sample 
#delimit ; 
coefplot 
(M_PPDDDR1A2, label(8-Hour Ozone (1997))  offset(-.2) )
(M_PPDDDR1A3, label(8-Hour Ozone (2008)) offset(-.1)  )
(M_PPDDDR1A9, label(PM-10 (1987)) offset(0.0)        ) 
(M_PPDDDR1A10, label(PM-2.5 (1997)) offset(.1)     ) 
(M_PPDDDR1A11, label(PM-2.5 (2006)) offset(.2) ) , 
vertical omit scheme(s2mono) recast(scatter) xtitle(Year)   ytitle("") title("") scale(1.2) 
xline(6.5, lcolor(black) lwidth(thin))  
graphregion( fcolor(white)) 
coeflabels(34.temp_time = "-6"  35.temp_time = "-5" 36.temp_time = "-4" 37.temp_time = "-3" 38.temp_time = "-2" 39.temp_time = "-1" 40.temp_time = "0" 41.temp_time = "1" 42.temp_time = "2" 43.temp_time = "3" 44.temp_time = "4"  45.temp_time = "5"  46.temp_time = "6" ) 
;
#d cr
graph export "${figures}PPDDDR1Aall.pdf", replace 

//Matched sample, match-group fixed effects
#delimit ; 
coefplot 
(M_PPDDDR2A2, label(8-Hour Ozone (1997))  offset(-.2) )
(M_PPDDDR2A3, label(8-Hour Ozone (2008)) offset(-.1)  )
(M_PPDDDR2A9, label(PM-10 (1987)) offset(0.0)        ) 
(M_PPDDDR2A10, label(PM-2.5 (1997)) offset(.1)     ) 
(M_PPDDDR2A11, label(PM-2.5 (2006)) offset(.2) ) , 
vertical omit scheme(s2mono) recast(scatter) xtitle(Year)   ytitle("") title("") scale(1.2) 
xline(6.5, lcolor(black) lwidth(thin))  
graphregion( fcolor(white)) 
coeflabels(34.temp_time = "-6"  35.temp_time = "-5" 36.temp_time = "-4" 37.temp_time = "-3" 38.temp_time = "-2" 39.temp_time = "-1" 40.temp_time = "0" 41.temp_time = "1" 42.temp_time = "2" 43.temp_time = "3" 44.temp_time = "4"  45.temp_time = "5"  46.temp_time = "6" ) 
;
#d cr
graph export "${figures}PPDDDR2Aall.pdf", replace 

*********************************************************************************************************************************************************
*** Combine estimations, generate DD figure, employment pollution index ****
*********************************************************************************************************************************************************
//Unmatched sample 
#delimit ; 
coefplot 
(M_DDDR1A2, label(8-Hour Ozone (1997))  offset(-.2) )
(M_DDDR1A3, label(8-Hour Ozone (2008)) offset(-.1)  )
(M_DDDR1A9, label(PM-10 (1987)) offset(0.0)        ) 
(M_DDDR1A10, label(PM-2.5 (1997)) offset(.1)     ) 
(M_DDDR1A11, label(PM-2.5 (2006)) offset(.2) ) , 
vertical omit scheme(s2mono) recast(scatter) xtitle(Year)   ytitle("") title("") scale(1.2) 
xline(6.5, lcolor(black) lwidth(thin))  
graphregion( fcolor(white)) 
coeflabels(34.temp_time = "-6"  35.temp_time = "-5" 36.temp_time = "-4" 37.temp_time = "-3" 38.temp_time = "-2" 39.temp_time = "-1" 40.temp_time = "0" 41.temp_time = "1" 42.temp_time = "2" 43.temp_time = "3" 44.temp_time = "4"  45.temp_time = "5"  46.temp_time = "6" ) 
;
#d cr
graph export "${figures}DDDR1Aall.pdf", replace 

//Matched sample 
#delimit ; 
coefplot 
(M_PPDDDR1A2, label(8-Hour Ozone (1997))  offset(-.2) )
(M_PPDDDR1A3, label(8-Hour Ozone (2008)) offset(-.1)  )
(M_PPDDDR1A9, label(PM-10 (1987)) offset(0.0)        ) 
(M_PPDDDR1A10, label(PM-2.5 (1997)) offset(.1)     ) 
(M_PPDDDR1A11, label(PM-2.5 (2006)) offset(.2) ) , 
vertical omit scheme(s2mono) recast(scatter) xtitle(Year)   ytitle("") title("") scale(1.2) 
xline(6.5, lcolor(black) lwidth(thin))  
graphregion( fcolor(white)) 
coeflabels(34.temp_time = "-6"  35.temp_time = "-5" 36.temp_time = "-4" 37.temp_time = "-3" 38.temp_time = "-2" 39.temp_time = "-1" 40.temp_time = "0" 41.temp_time = "1" 42.temp_time = "2" 43.temp_time = "3" 44.temp_time = "4"  45.temp_time = "5"  46.temp_time = "6" ) 
;
#d cr
graph export "${figures}PPDDDR1Aall.pdf", replace 

//Matched sample, match-group fixed effects
#delimit ; 
coefplot 
(M_PPDDDR2A2, label(8-Hour Ozone (1997))  offset(-.2) )
(M_PPDDDR2A3, label(8-Hour Ozone (2008)) offset(-.1)  )
(M_PPDDDR2A9, label(PM-10 (1987)) offset(0.0)        ) 
(M_PPDDDR2A10, label(PM-2.5 (1997)) offset(.1)     ) 
(M_PPDDDR2A11, label(PM-2.5 (2006)) offset(.2) ) , 
vertical omit scheme(s2mono) recast(scatter) xtitle(Year)   ytitle("") title("") scale(1.2) 
xline(6.5, lcolor(black) lwidth(thin))  
graphregion( fcolor(white)) 
coeflabels(34.temp_time = "-6"  35.temp_time = "-5" 36.temp_time = "-4" 37.temp_time = "-3" 38.temp_time = "-2" 39.temp_time = "-1" 40.temp_time = "0" 41.temp_time = "1" 42.temp_time = "2" 43.temp_time = "3" 44.temp_time = "4"  45.temp_time = "5"  46.temp_time = "6" ) 
;
#d cr
graph export "${figures}PPDDDR2Aall.pdf", replace 

*********************************************************************************************************************************************************
*** Combine estimations, generate DD figure, employment pollution index ****
*********************************************************************************************************************************************************
local est1 DDDR1B
local est2 DDDR2B
//Unmatched sample 
#delimit ; 
coefplot 
(M_`est1'2, label(8-Hour Ozone (1997))  offset(-.2) )
(M_`est1'3, label(8-Hour Ozone (2008)) offset(-.1)  )
(M_`est1'9, label(PM-10 (1987)) offset(0.0)        ) 
(M_`est1'10, label(PM-2.5 (1997)) offset(.1)     ) 
(M_`est1'11, label(PM-2.5 (2006)) offset(.2) ) , 
vertical omit scheme(s2mono) recast(scatter) xtitle(Year)   ytitle("") title("") scale(1.2) 
xline(6.5, lcolor(black) lwidth(thin))  
graphregion( fcolor(white)) 
coeflabels(34.temp_time = "-6"  35.temp_time = "-5" 36.temp_time = "-4" 37.temp_time = "-3" 38.temp_time = "-2" 39.temp_time = "-1" 40.temp_time = "0" 41.temp_time = "1" 42.temp_time = "2" 43.temp_time = "3" 44.temp_time = "4"  45.temp_time = "5"  46.temp_time = "6" ) 
;
#d cr
graph export "${figures}DDDR1Ball.pdf", replace 

//Matched sample 
#delimit ; 
coefplot 
(M_PP`est1'2, label(8-Hour Ozone (1997))  offset(-.2) )
(M_PP`est1'3, label(8-Hour Ozone (2008)) offset(-.1)  )
(M_PP`est1'9, label(PM-10 (1987)) offset(0.0)        ) 
(M_PP`est1'10, label(PM-2.5 (1997)) offset(.1)     ) 
(M_PP`est1'11, label(PM-2.5 (2006)) offset(.2) ) , 
vertical omit scheme(s2mono) recast(scatter) xtitle(Year)   ytitle("") title("") scale(1.2) 
xline(6.5, lcolor(black) lwidth(thin))  
graphregion( fcolor(white)) 
coeflabels(34.temp_time = "-6"  35.temp_time = "-5" 36.temp_time = "-4" 37.temp_time = "-3" 38.temp_time = "-2" 39.temp_time = "-1" 40.temp_time = "0" 41.temp_time = "1" 42.temp_time = "2" 43.temp_time = "3" 44.temp_time = "4"  45.temp_time = "5"  46.temp_time = "6" ) 
;
#d cr
graph export "${figures}PPDDDR1Ball.pdf", replace 

//Matched sample, match-group fixed effects
#delimit ; 
coefplot 
(M_PP`est2'2, label(8-Hour Ozone (1997))  offset(-.2) )
(M_PP`est2'3, label(8-Hour Ozone (2008)) offset(-.1)  )
(M_PP`est2'9, label(PM-10 (1987)) offset(0.0)        ) 
(M_PP`est2'10, label(PM-2.5 (1997)) offset(.1)     ) 
(M_PP`est2'11, label(PM-2.5 (2006)) offset(.2) ) , 
vertical omit scheme(s2mono) recast(scatter) xtitle(Year)   ytitle("") title("") scale(1.2) 
xline(6.5, lcolor(black) lwidth(thin))  
graphregion( fcolor(white)) 
coeflabels(34.temp_time = "-6"  35.temp_time = "-5" 36.temp_time = "-4" 37.temp_time = "-3" 38.temp_time = "-2" 39.temp_time = "-1" 40.temp_time = "0" 41.temp_time = "1" 42.temp_time = "2" 43.temp_time = "3" 44.temp_time = "4"  45.temp_time = "5"  46.temp_time = "6" ) 
;
#d cr
graph export "${figures}PPDDDR2Ball.pdf", replace 


 
 
*********************************************************************************************************************************************************
*** Combine estimations, generate tables ****
*********************************************************************************************************************************************************
// Generate table: treatement effect heterogeneity
estout  TEH*    using "${tables}TEH.tex", replace  ///
style(tex) msign(--)  label  ///
cells(b(star fmt(%9.4f) label("")) se(par fmt(%9.4f) label(" ")))  ///
starlevels(\$^*\$ 0.10 \$^{**}\$ 0.05 \$^\dagger\$ 0.01 )    ///
rename(temp_ln_emp_36 "temp_ln_emp_34") ///
varlabels(temp_ln_emp_34  "Employment (log)" temp_ln_emp_38_b  "Employment growth" temp_pre_temp_zi  "Dirty employment index"   temp_pre_temp_zs "Dirty employment share"  temp_pre_temp_ur "Unemployment Rate"  temp_pre_temp_lf  "Labor Force (log)"   ) ///
eqlabels("" "" "" "") /// 
collabels(, none) /// 
mgroup(,  pattern () prefix( \multicolumn{@span}{c}{ ) suffix(}) span erepeat(\cmidrule(lr){@span}) )   ///
stats(N ,  l("Observations") fmt(%9.0gc  ) ) ///
prehead("\begin{tabular}{l*{@M}{cc}}" "\toprule" ) /// 
posthead() prefoot( )   ///
postfoot("\bottomrule"  "\end{tabular}" ) 
 
// Generate table: post-treatment demand shocks heterogeneity
estout  SSH*    using "${tables}SSH.tex", replace  ///
style(tex) msign(--)  label  ///
cells(b(star fmt(%9.4f) label("")) se(par fmt(%9.4f) label(" ")))  ///
starlevels(\$^*\$ 0.10 \$^{**}\$ 0.05 \$^\dagger\$ 0.01 )    ///
rename(temp_ssc_44_0 "temp_ssc_46_0" temp_ssd_44_0 "temp_ssd_46_0") ///
varlabels(temp_ssc_46_0 "Predicted clean employment growth" temp_ssd_46_0 "Predicted dirty employment growth" ) ///
eqlabels("" "" "" "") /// 
collabels(, none) /// 
mgroup(,  pattern () prefix( \multicolumn{@span}{c}{ ) suffix(}) span erepeat(\cmidrule(lr){@span}) )   ///
stats(r2 N ,  l("R-sq" "Observations") fmt(%9.0gc  ) ) ///
prehead("\begin{tabular}{l*{@M}{cc}}" "\toprule" ) /// 
posthead() prefoot( )   ///
postfoot("\bottomrule"  "\end{tabular}"  ) 


 
*********************************************************************************************************************************

cd "${tables}"

//This defines models (columns)
local col1 DDSRR1
local col2 PPDDSRR1
local col3 NNDDSRR1
local col4 SPDDSRR1
local col5 DDLRR1
local col6 PPDDLRR1
local col7 NNDDLRR1
local col8 SPDDLRR1


texdoc init DDR1_all.tex, replace force
tex  \begin{tabular}{l*{8}{cc}}  \toprule 
tex  & \multicolumn{4}{c}{Short-Run} & \multicolumn{4}{c}{Long-Run} \\
tex  \cmidrule(lr){2-5}\cmidrule(lr){6-9}
tex  & DD & PP-DD & NN-DD & SP-DD & DD & PP-DD & NN-DD & SP-DD \\ 

local r = 2 
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 3
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 9
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 10
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 11
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
tex \bottomrule
tex \end{tabular} 

texdoc close



//This defines models (columns)
local col1 DDSRR2
local col2 PPDDSRR2
local col3 NNDDSRR2
local col4 SPDDSRR2
local col5 DDLRR2
local col6 PPDDLRR2
local col7 NNDDLRR2
local col8 SPDDLRR2

texdoc init DDR2_all.tex, replace force
tex  \begin{tabular}{l*{8}{cc}}  \toprule 
tex  & \multicolumn{4}{c}{Short-Run} & \multicolumn{4}{c}{Long-Run} \\
tex  \cmidrule(lr){2-5}\cmidrule(lr){6-9}
tex  & DD & PP-DD & NN-DD & SP-DD & DD & PP-DD & NN-DD & SP-DD \\ 

local r = 2 
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 3
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 9
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 10
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 11
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
tex \bottomrule
tex \end{tabular} 
texdoc close



******************************************************************************************************************************************************
*** Employment-Pollution Index
******************************************************************************************************************************************************

//This defines models (columns)
local col1 DDSRR1A
local col2 PPDDSRR1A
local col3 NNDDSRR1A
local col4 SPDDSRR1A
local col5 DDLRR1A
local col6 PPDDLRR1A
local col7 NNDDLRR1A
local col8 SPDDLRR1A


texdoc init DDR1A_all.tex, replace force
tex  \begin{tabular}{l*{8}{cc}}  \toprule 
tex  & \multicolumn{4}{c}{Short-Run} & \multicolumn{4}{c}{Long-Run} \\
tex  \cmidrule(lr){2-5}\cmidrule(lr){6-9}
tex  & DD & PP-DD & NN-DD & SP-DD & DD & PP-DD & NN-DD & SP-DD \\ 

local r = 2 
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 3
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 9
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 10
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 11
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
tex \bottomrule
tex \end{tabular} 
texdoc close


******************************************************************************************************************************************************
*** Dirty-Clean Employment Difference
******************************************************************************************************************************************************
local col1 DDSRR1B
local col2 PPDDSRR1B
local col3 NNDDSRR1B
local col4 SPDDSRR1B
local col5 DDLRR1B
local col6 PPDDLRR1B
local col7 NNDDLRR1B
local col8 SPDDLRR1B


texdoc init DDR1B_all.tex, replace force
tex  \begin{tabular}{l*{8}{cc}}  \toprule 
tex  & \multicolumn{4}{c}{Short-Run} & \multicolumn{4}{c}{Long-Run} \\
tex  \cmidrule(lr){2-5}\cmidrule(lr){6-9}
tex  & DD & PP-DD & NN-DD & SP-DD & DD & PP-DD & NN-DD & SP-DD \\ 

local r = 2 
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 3
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 9
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 10
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 11
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
tex \bottomrule
tex \end{tabular} 
texdoc close


*********************************************************************************************************************************
*** Summary Statistics

texdoc init balance_table_all.tex, replace force
tex \begin{tabular}{lccc}  \toprule 
tex & \multicolumn{1}{c}{Treated}  &  \multicolumn{1}{c}{Control}  & \multicolumn{1}{c}{Matched Control} \\
*tex \cmidrule(l){2-2} \cmidrule(l){3-3} \cmidrule(l){4-4}  

local r = 2 
local match_var = "${match_var`r'}"
tex \hline
tex \hspace{-0.25cm} {\bf ${title`r'}}  \\
foreach var in  `match_var' {
tex ${lbe_`var'`r'} & ${muw`var'_1`r'} & ${muw`var'_0`r'}  (${duw_`var'`r'}${staruw_`var'`r'}) & ${mw`var'_0`r'}  (${dw_`var'`r'}${starw_`var'`r'}) \\
}

local r = 3 
local match_var = "${match_var`r'}"
tex \hline
tex \hspace{-0.25cm} {\bf ${title`r'}}  \\
foreach var in  `match_var' {
tex ${lbe_`var'`r'} & ${muw`var'_1`r'} & ${muw`var'_0`r'}  (${duw_`var'`r'}${staruw_`var'`r'}) & ${mw`var'_0`r'}  (${dw_`var'`r'}${starw_`var'`r'}) \\
}

local r = 9
local match_var = "${match_var`r'}"
tex \hline
tex \hspace{-0.25cm} {\bf ${title`r'}}  \\
foreach var in  `match_var' {
tex ${lbe_`var'`r'} & ${muw`var'_1`r'} & ${muw`var'_0`r'}  (${duw_`var'`r'}${staruw_`var'`r'}) & ${mw`var'_0`r'}  (${dw_`var'`r'}${starw_`var'`r'}) \\
}

local r = 10
local match_var = "${match_var`r'}"
tex \hline
tex \hspace{-0.25cm} {\bf ${title`r'}}  \\
foreach var in  `match_var' {
tex ${lbe_`var'`r'} & ${muw`var'_1`r'} & ${muw`var'_0`r'}  (${duw_`var'`r'}${staruw_`var'`r'}) & ${mw`var'_0`r'}  (${dw_`var'`r'}${starw_`var'`r'}) \\
}

local r = 11
local match_var = "${match_var`r'}"
tex \hline
tex \hspace{-0.25cm} {\bf ${title`r'}}  \\
foreach var in  `match_var' {
tex ${lbe_`var'`r'} & ${muw`var'_1`r'} & ${muw`var'_0`r'}  (${duw_`var'`r'}${staruw_`var'`r'}) & ${mw`var'_0`r'}  (${dw_`var'`r'}${starw_`var'`r'}) \\
}

tex \bottomrule
tex \end{tabular} 
texdoc close

*********************************************************************************************************************************



********************************************************************************************************************************************************
********************************************************************************************************************************************************
********************************************************************************************************************************************************
// Part II: Dirty - Clean Sector Impacts // 
********************************************************************************************************************************************************
********************************************************************************************************************************************************
********************************************************************************************************************************************************
********************************************************************************************************************************************************

*********************************************************************************************************************************************************

estimates drop _all //need to make room for more estimates 

use "${data}temp_efsy_cbp_naaqs_dirty_all", clear	
global run_sample = 1  //Set =1 to generate matched sample (time consuming)
g a = 1 

*********************************************************************************************************************************************************
*** 8-Hour Ozone (1997) ****
*********************************************************************************************************************************************************
*************************************
cap macro drop title short_title z i pol ss ssc ssd T
global title = "8-Hour Ozone (1997)"
global short_title = "O3-97"
global z = "O3" 
global i = 2
global pol =  "Ozone_8hour_NNA2"
global ss = "ss_cty_naics4_1998"   
global ssc = "ss_clean_${z}_naics4_1998"
global ssd = "ss_dirty_${z}_naics4_1998"
global T = 6
*************************************
do "${do}subroutine_2"

*********************************************************************************************************************************************************
*** 8-Hour Ozone (2008) ****
*********************************************************************************************************************************************************
*************************************
macro drop title short_title z i pol ss ssc ssd T
global title = "8-Hour Ozone (2008)"
global short_title = "O3-08"
global z = "O3"
global i = 3
global pol = "Ozone_8hour_NNA3"
global ss = "ss_cty_naics4_2006"
global ssc = "ss_clean_${z}_naics4_2006"
global ssd = "ss_dirty_${z}_naics4_2006"
global T = 4
*************************************
do "${do}subroutine_2"

*********************************************************************************************************************************************************
*** PM-10 (1987) ****
*********************************************************************************************************************************************************
macro drop title short_title z i pol ss ssc ssd T
global title = "PM-10 (1987)"
global short_title = "PM10-87"
global z = "PM10"	
global i = 9
global pol =  "PM10_24hour_NNA9 "  
global ss = "ss_cty_naics4_1999"
global ssc = "ss_clean_${z}_naics4_1999"
global ssd = "ss_dirty_${z}_naics4_1999"
global T = 6
*************************************
do "${do}subroutine_2"

*********************************************************************************************************************************************************
*** PM-2.5 (1997) ****
*********************************************************************************************************************************************************
macro drop title short_title z i pol ss ssc ssd T
global title = "PM-2.5 (1997)"
global short_title = "PM25-97"
global z = "PM25"	
global i = 10 
global pol =  "PM25_Annual_NNA10"  
global ss = "ss_cty_naics4_1999"
global ssc = "ss_clean_${z}_naics4_1999"
global ssd = "ss_dirty_${z}_naics4_1999"
global T = 6
*************************************
do "${do}subroutine_2"

*********************************************************************************************************************************************************
*** PM-2.5 (2006) ****
*********************************************************************************************************************************************************
macro drop title short_title z i pol ss ssc ssd T
global title = "PM-2.5 (2006)"
global short_title = "PM25-06"
global z = "PM25"	
global i = 11
global pol =  "PM25_24hour_NNA11"
global ss = "ss_cty_naics4_2003"
global ssc = "ss_clean_${z}_naics4_2003"
global ssd = "ss_dirty_${z}_naics4_2003"
global T = 6
*************************************
do "${do}subroutine_2"


// Generate tables
estout  DDSRR1C${i}    PPDDSRR1C${i}  NNDDSRR1C${i}  SPDDSRR1C${i} DDSRR1D${i}   PPDDSRR1D${i}  NNDDSRR1D${i}  SPDDSRR1D${i} using "${tables}R1SRCD${i}.tex", replace  ///
style(tex) msign(--) drop(a) label  ///
cells(b(star fmt(%9.4f) label("")) se(par fmt(%9.4f) label(" ")))  ///
starlevels(\$^*\$ 0.10 \$^{**}\$ 0.05 \$^\dagger\$ 0.01 )    ///
rename( r1vs0.temp_treat "temp_treat" _cons "temp_treat") ///
varlabels(temp_treat "DiD Estimate" ) ///
eqlabels("" "" "" "") /// 
 collabels(, none) /// 
mgroup("Clean-Sector" "Dirty Sector",  pattern (1 0 0 0 1 0 0 0) prefix( \multicolumn{@span}{c}{ ) suffix(}) span erepeat(\cmidrule(lr){@span}) )   ///
stats(N ,  l("Observations") fmt(%9.0gc  ) ) ///
prehead("%\begin{landscape}" "\begin{table}\caption{Short-Run DiD Estimates(${title})}" "\centering" "\scalebox{0.9}{" "\begin{threeparttable}" "\begin{tabular}{l*{@M}{cc}}" "\toprule" ) /// 
posthead() prefoot( )   ///
postfoot("\bottomrule"  "\end{tabular}" "\begin{tablenotes}" "\item\textit{Notes:} Significance levels: $^*$0.10, $^{**}$0.05, and $^\dagger$0.01.  "  ///
 "\end{tablenotes}"  "\end{threeparttable}"  "}" "\end{table}" "%\end{landscape}" ) 

//This defines models (columns)
local col1  DDSRR1C
local col2  PPDDSRR1C
local col3  NNDDSRR1C
local col4  SPDDSRR1C
local col5  DDSRR1D
local col6  PPDDSRR1D
local col7  NNDDSRR1D
local col8  SPDDSRR1D
local col9  DDLRR1C
local col10 PPDDLRR1C
local col11 NNDDLRR1C
local col12 SPDDLRR1C
local col13 DDLRR1D
local col14 PPDDLRR1D
local col15 NNDDLRR1D
local col16 NNDDLRR1D

texdoc init DDR1CD_all.tex, replace force
tex  \begin{tabular}{l*{8}{cc}}  \toprule 
tex  & \multicolumn{4}{c}{Clean Sector} & \multicolumn{4}{c}{Dirty Sector-Run} \\
tex  \cmidrule(lr){2-5}\cmidrule(lr){6-9}
tex  & DD & PP-DD & NN-DD & SP-DD & DD & PP-DD & NN-DD & SP-DD \\ 

*short run:
tex \hline
tex \hspace{-0.25cm} {\bf Short-Run}  \\
local r = 2 
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 3
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 9
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 10
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 11
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

*long-run:
tex \hline
tex \hspace{-0.25cm} {\bf Long-Run}  \\
local r = 2 
tex ${title`r'} & ${b_`col9'`r'}${st_`col9'`r'} &  ${b_`col10'`r'}${st_`col10'`r'} &  ${b_`col11'`r'}${st_`col11'`r'} &  ${b_`col12'`r'}${st_`col12'`r'} & ${b_`col13'`r'}${st_`col13'`r'} &  ${b_`col14'`r'}${st_`col14'`r'} &  ${b_`col15'`r'}${st_`col15'`r'} &  ${b_`col16'`r'}${st_`col16'`r'} \\
tex  & (${se_`col9'`r'}) &  (${se_`col10'`r'}) &  (${se_`col11'`r'})  &  (${se_`col12'`r'}) & (${se_`col13'`r'}) &  (${se_`col14'`r'}) &  (${se_`col15'`r'}) &  (${se_`col16'`r'}) \\
local r = 3
tex ${title`r'} & ${b_`col9'`r'}${st_`col9'`r'} &  ${b_`col10'`r'}${st_`col10'`r'} &  ${b_`col11'`r'}${st_`col11'`r'} &  ${b_`col12'`r'}${st_`col12'`r'} & ${b_`col13'`r'}${st_`col13'`r'} &  ${b_`col14'`r'}${st_`col14'`r'} &  ${b_`col15'`r'}${st_`col15'`r'} &  ${b_`col16'`r'}${st_`col16'`r'} \\
tex  & (${se_`col9'`r'}) &  (${se_`col10'`r'}) &  (${se_`col11'`r'})  &  (${se_`col12'`r'}) & (${se_`col13'`r'}) &  (${se_`col14'`r'}) &  (${se_`col15'`r'}) &  (${se_`col16'`r'}) \\
local r = 9
tex ${title`r'} & ${b_`col9'`r'}${st_`col9'`r'} &  ${b_`col10'`r'}${st_`col10'`r'} &  ${b_`col11'`r'}${st_`col11'`r'} &  ${b_`col12'`r'}${st_`col12'`r'} & ${b_`col13'`r'}${st_`col13'`r'} &  ${b_`col14'`r'}${st_`col14'`r'} &  ${b_`col15'`r'}${st_`col15'`r'} &  ${b_`col16'`r'}${st_`col16'`r'} \\
tex  & (${se_`col9'`r'}) &  (${se_`col10'`r'}) &  (${se_`col11'`r'})  &  (${se_`col12'`r'}) & (${se_`col13'`r'}) &  (${se_`col14'`r'}) &  (${se_`col15'`r'}) &  (${se_`col16'`r'}) \\
local r = 10
tex ${title`r'} & ${b_`col9'`r'}${st_`col9'`r'} &  ${b_`col10'`r'}${st_`col10'`r'} &  ${b_`col11'`r'}${st_`col11'`r'} &  ${b_`col12'`r'}${st_`col12'`r'} & ${b_`col13'`r'}${st_`col13'`r'} &  ${b_`col14'`r'}${st_`col14'`r'} &  ${b_`col15'`r'}${st_`col15'`r'} &  ${b_`col16'`r'}${st_`col16'`r'} \\
tex  & (${se_`col9'`r'}) &  (${se_`col10'`r'}) &  (${se_`col11'`r'})  &  (${se_`col12'`r'}) & (${se_`col13'`r'}) &  (${se_`col14'`r'}) &  (${se_`col15'`r'}) &  (${se_`col16'`r'}) \\
local r = 11
tex ${title`r'} & ${b_`col9'`r'}${st_`col9'`r'} &  ${b_`col10'`r'}${st_`col10'`r'} &  ${b_`col11'`r'}${st_`col11'`r'} &  ${b_`col12'`r'}${st_`col12'`r'} & ${b_`col13'`r'}${st_`col13'`r'} &  ${b_`col14'`r'}${st_`col14'`r'} &  ${b_`col15'`r'}${st_`col15'`r'} &  ${b_`col16'`r'}${st_`col16'`r'} \\
tex  & (${se_`col9'`r'}) &  (${se_`col10'`r'}) &  (${se_`col11'`r'})  &  (${se_`col12'`r'}) & (${se_`col13'`r'}) &  (${se_`col14'`r'}) &  (${se_`col15'`r'}) &  (${se_`col16'`r'}) \\


tex \bottomrule
tex \end{tabular} 
texdoc close


//This defines models (columns)
local col1  DDSRR2C
local col2  PPDDSRR2C
local col3  NNDDSRR2C
local col4  SPDDSRR2C
local col5  DDSRR2D
local col6  PPDDSRR2D
local col7  NNDDSRR2D
local col8  SPDDSRR2D
local col9  DDLRR2C
local col10 PPDDLRR2C
local col11 NNDDLRR2C
local col12 SPDDLRR2C
local col13 DDLRR2D
local col14 PPDDLRR2D
local col15 NNDDLRR2D
local col16 NNDDLRR2D

texdoc init DDR1CD_all.tex, replace force

tex  \begin{tabular}{l*{8}{cc}}  \toprule 
tex  & \multicolumn{4}{c}{Clean Sector} & \multicolumn{4}{c}{Dirty Sector-Run} \\
tex  \cmidrule(lr){2-5}\cmidrule(lr){6-9}
tex  & DD & PP-DD & NN-DD & SP-DD & DD & PP-DD & NN-DD & SP-DD \\ 

*short run:
tex \hline
tex \hspace{-0.25cm} {\bf Short-Run}  \\
local r = 2 
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 3
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 9
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 10
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\
local r = 11
tex ${title`r'} & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

*long-run:
tex \hline
tex \hspace{-0.25cm} {\bf Long-Run}  \\
local r = 2 
tex ${title`r'} & ${b_`col9'`r'}${st_`col9'`r'} &  ${b_`col10'`r'}${st_`col10'`r'} &  ${b_`col11'`r'}${st_`col11'`r'} &  ${b_`col12'`r'}${st_`col12'`r'} & ${b_`col13'`r'}${st_`col13'`r'} &  ${b_`col14'`r'}${st_`col14'`r'} &  ${b_`col15'`r'}${st_`col15'`r'} &  ${b_`col16'`r'}${st_`col16'`r'} \\
tex  & (${se_`col9'`r'}) &  (${se_`col10'`r'}) &  (${se_`col11'`r'})  &  (${se_`col12'`r'}) & (${se_`col13'`r'}) &  (${se_`col14'`r'}) &  (${se_`col15'`r'}) &  (${se_`col16'`r'}) \\
local r = 3
tex ${title`r'} & ${b_`col9'`r'}${st_`col9'`r'} &  ${b_`col10'`r'}${st_`col10'`r'} &  ${b_`col11'`r'}${st_`col11'`r'} &  ${b_`col12'`r'}${st_`col12'`r'} & ${b_`col13'`r'}${st_`col13'`r'} &  ${b_`col14'`r'}${st_`col14'`r'} &  ${b_`col15'`r'}${st_`col15'`r'} &  ${b_`col16'`r'}${st_`col16'`r'} \\
tex  & (${se_`col9'`r'}) &  (${se_`col10'`r'}) &  (${se_`col11'`r'})  &  (${se_`col12'`r'}) & (${se_`col13'`r'}) &  (${se_`col14'`r'}) &  (${se_`col15'`r'}) &  (${se_`col16'`r'}) \\
local r = 9
tex ${title`r'} & ${b_`col9'`r'}${st_`col9'`r'} &  ${b_`col10'`r'}${st_`col10'`r'} &  ${b_`col11'`r'}${st_`col11'`r'} &  ${b_`col12'`r'}${st_`col12'`r'} & ${b_`col13'`r'}${st_`col13'`r'} &  ${b_`col14'`r'}${st_`col14'`r'} &  ${b_`col15'`r'}${st_`col15'`r'} &  ${b_`col16'`r'}${st_`col16'`r'} \\
tex  & (${se_`col9'`r'}) &  (${se_`col10'`r'}) &  (${se_`col11'`r'})  &  (${se_`col12'`r'}) & (${se_`col13'`r'}) &  (${se_`col14'`r'}) &  (${se_`col15'`r'}) &  (${se_`col16'`r'}) \\
local r = 10
tex ${title`r'} & ${b_`col9'`r'}${st_`col9'`r'} &  ${b_`col10'`r'}${st_`col10'`r'} &  ${b_`col11'`r'}${st_`col11'`r'} &  ${b_`col12'`r'}${st_`col12'`r'} & ${b_`col13'`r'}${st_`col13'`r'} &  ${b_`col14'`r'}${st_`col14'`r'} &  ${b_`col15'`r'}${st_`col15'`r'} &  ${b_`col16'`r'}${st_`col16'`r'} \\
tex  & (${se_`col9'`r'}) &  (${se_`col10'`r'}) &  (${se_`col11'`r'})  &  (${se_`col12'`r'}) & (${se_`col13'`r'}) &  (${se_`col14'`r'}) &  (${se_`col15'`r'}) &  (${se_`col16'`r'}) \\
local r = 11
tex ${title`r'} & ${b_`col9'`r'}${st_`col9'`r'} &  ${b_`col10'`r'}${st_`col10'`r'} &  ${b_`col11'`r'}${st_`col11'`r'} &  ${b_`col12'`r'}${st_`col12'`r'} & ${b_`col13'`r'}${st_`col13'`r'} &  ${b_`col14'`r'}${st_`col14'`r'} &  ${b_`col15'`r'}${st_`col15'`r'} &  ${b_`col16'`r'}${st_`col16'`r'} \\
tex  & (${se_`col9'`r'}) &  (${se_`col10'`r'}) &  (${se_`col11'`r'})  &  (${se_`col12'`r'}) & (${se_`col13'`r'}) &  (${se_`col14'`r'}) &  (${se_`col15'`r'}) &  (${se_`col16'`r'}) \\


tex \bottomrule
tex \end{tabular} 

texdoc close





********************************************************************************************************************************************************
********************************************************************************************************************************************************
********************************************************************************************************************************************************
// Part III: Industry-Level Impacts // 
********************************************************************************************************************************************************
********************************************************************************************************************************************************
********************************************************************************************************************************************************
********************************************************************************************************************************************************


global run_sample = 1

*********************************************************************************************************************************************************
*** 8-Hour Ozone (1997) ****
*********************************************************************************************************************************************************
use "${data}temp_efsy_cbp_naaqs_naics2", clear
g a = 1 
cap macro drop title short_title z i pol ss ssc ssd T
global title = "8-Hour Ozone (1997)"
global short_title = "O3-97"
global z = "O3" 
global i = 2
global title${i} = "${title}"
global pol =  "Ozone_8hour_NNA2"
global ss = "ss_cty_naics4_1998"   
global ssc = "ss_clean_${z}_naics4_1998"
global ssd = "ss_dirty_${z}_naics4_1998"
global T = 6
global match_var${i} = "temp_ln_cty_emp_34  temp_ln_cty_emp_38_b  temp_pre_temp_ur temp_pre_temp_zi temp_pre_temp_zs temp_share_emp_34 temp_ln_emp_38_b"
*************************************
do "${do}subroutine_3"


*********************************************************************************************************************************************************
*** 8-Hour Ozone (2008) ****
*********************************************************************************************************************************************************
use "${data}temp_efsy_cbp_naaqs_naics2", clear
g a = 1 
cap macro drop title short_title z i pol ss ssc ssd T
global title = "8-Hour Ozone (2008)"
global short_title = "O3-08"
global z = "O3"
global i = 3
global title${i} = "${title}"
global pol = "Ozone_8hour_NNA3"
global ss = "ss_cty_naics4_2006"
global ssc = "ss_clean_${z}_naics4_2006"
global ssd = "ss_dirty_${z}_naics4_2006"
global T = 4
global match_var${i} = "temp_ln_cty_emp_36  temp_ln_cty_emp_38_b  temp_pre_temp_ur temp_pre_temp_zi temp_pre_temp_zs temp_share_emp_36  temp_ln_emp_38_b"
*************************************
do "${do}subroutine_3"

*********************************************************************************************************************************************************
*** PM-10 (1987) ****
*********************************************************************************************************************************************************
use "${data}temp_efsy_cbp_naaqs_naics2", clear
g a = 1 
cap macro drop title short_title z i pol ss ssc ssd T
global title = "PM-10 (1987)"
global short_title = "PM10-87"
global z = "PM10"	
global i = 9
global title${i} = "${title}"
global pol =  "PM10_24hour_NNA9 "  
global ss = "ss_cty_naics4_1999"
global ssc = "ss_clean_${z}_naics4_1999"
global ssd = "ss_dirty_${z}_naics4_1999"
global T = 6
global match_var${i} = "temp_ln_cty_emp_34  temp_ln_cty_emp_38_b  temp_pre_temp_ur temp_pre_temp_zi temp_pre_temp_zs temp_share_emp_34 temp_ln_emp_38_b"
*************************************
do "${do}subroutine_3"

*********************************************************************************************************************************************************
*** PM-2.5 (1997) ****
*********************************************************************************************************************************************************
use "${data}temp_efsy_cbp_naaqs_naics2", clear
g a = 1 
cap macro drop title short_title z i pol ss ssc ssd T
global title = "PM-2.5 (1997)"
global short_title = "PM25-97"
global z = "PM25"	
global i = 10 
global title${i} = "${title}"
global pol =  "PM25_Annual_NNA10"  
global ss = "ss_cty_naics4_1999"
global ssc = "ss_clean_${z}_naics4_1999"
global ssd = "ss_dirty_${z}_naics4_1999"
global T = 6
global match_var${i} = "temp_ln_cty_emp_34  temp_ln_cty_emp_38_b  temp_pre_temp_ur temp_pre_temp_zi temp_pre_temp_zs temp_share_emp_34 temp_ln_emp_38_b"
*************************************
do "${do}subroutine_3"

*********************************************************************************************************************************************************
*** PM-2.5 (2006) ****
*********************************************************************************************************************************************************
use "${data}temp_efsy_cbp_naaqs_naics2", clear
g a = 1 
cap macro drop title short_title z i pol ss ssc ssd T
global title = "PM-2.5 (2006)"
global short_title = "PM25-06"
global z = "PM25"	
global i = 11
global title${i} = "${title}"
global pol =  "PM25_24hour_NNA11"
global ss = "ss_cty_naics4_2003"
global ssc = "ss_clean_${z}_naics4_2003"
global ssd = "ss_dirty_${z}_naics4_2003"
global T = 6
global match_var${i} = "temp_ln_cty_emp_34  temp_ln_cty_emp_38_b  temp_pre_temp_ur temp_pre_temp_zi temp_pre_temp_zs temp_share_emp_34 temp_ln_emp_38_b"
*************************************
do "${do}subroutine_3"






*********************************************************************************************************************************************************
cd "${tables}"


foreach i in $I {
local r  =  `i'
texdoc init DDR1_`r'.tex, replace force
tex  \begin{tabular}{l*{8}{cc}}  \toprule 
tex  & \multicolumn{4}{c}{Short-Run} & \multicolumn{4}{c}{Long-Run} \\
tex  \cmidrule(lr){2-5}\cmidrule(lr){6-9}
tex NAICS & DD & PP-DD & NN-DD & SP-DD & DD & PP-DD & NN-DD & SP-DD \\ 


tex \hline
tex \multicolumn{9}{c}{\bf Goods-Producing Industries}  \\ 
tex \hline
local j =  11
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  21
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  23
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  31
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  32
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  33
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

tex \hline
tex \multicolumn{9}{c}{\bf Trade, Transportation \& Utilites}  \\ 
tex \hline
local j =  22
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  42
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  44
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  48
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\


tex \hline
tex \multicolumn{9}{c}{\bf Information \& Services}  \\ 
tex \hline

local j =  51
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  52
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  53
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  54
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  55
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  56
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  61
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  62
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  71
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  72
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

local j =  81
local col1  DDSRR1`j'
local col2  PPDDSRR1`j'
local col3  NNDDSRR1`j'
local col4  SPDDSRR1`j'
local col5  DDLRR1`j'
local col6  PPDDLRR1`j'
local col7  NNDDLRR1`j'
local col8  SPDDLRR1`j'
tex `j' & ${b_`col1'`r'}${st_`col1'`r'} &  ${b_`col2'`r'}${st_`col2'`r'} &  ${b_`col3'`r'}${st_`col3'`r'} &  ${b_`col4'`r'}${st_`col4'`r'} & ${b_`col5'`r'}${st_`col5'`r'} &  ${b_`col6'`r'}${st_`col6'`r'} &  ${b_`col7'`r'}${st_`col7'`r'} &  ${b_`col8'`r'}${st_`col8'`r'} \\
tex  & (${se_`col1'`r'}) &  (${se_`col2'`r'}) &  (${se_`col3'`r'})  &  (${se_`col4'`r'}) & (${se_`col5'`r'}) &  (${se_`col6'`r'}) &  (${se_`col7'`r'}) &  (${se_`col8'`r'}) \\

tex \bottomrule
tex \end{tabular} 
texdoc close

}




*******************************************************
*** Creates Industry-level Graphs ***
*******************************************************
local base = 40 
local coeflabels = ""
forvalues t = 30/50{
local j = `t' - `base'
local coeflabels = "`coeflabels' `t'.temp_time = `j'" 
}
*****************************************************
foreach i in $I{

local plot_title = "Goods-Producing Industries"
local naics = "11 21 23 31 32 33"
local coefplots = " "
local offset = -0.2
foreach n of local naics {
local offset = `offset' + 0.1
local  coefplots = "`coefplots' (M_PPDDDR1`n'`i' , label(`n') offset(`offset') ) "
}
coefplot `coefplots', omit vertical coeflabels(`coeflabels') scheme(s2mono) title("`title'") subtitle("`plot_title'") ytitle(Industry DD Effect ) yline(0, lcolor(black) lwidth(thin) lpattern(dash))  scale(0.8) legend(rows(1)) graphregion( fcolor(white)) 
graph export "${figures}PPDDDR11`i'.pdf", replace 

local plot_title = "Trade, Transportation & Utilites"
local naics = "22 42 44  48 "
local coefplots = " "
local offset = -0.2
foreach n of local naics {
local offset = `offset' + 0.1
local  coefplots = "`coefplots' (M_PPDDDR1`n'`i' , label(`n') offset(`offset') ) "
}
coefplot `coefplots', omit vertical coeflabels(`coeflabels') scheme(s2mono) title("`title'") subtitle("`plot_title'") ytitle(Industry DD Effect ) yline(0, lcolor(black) lwidth(thin) lpattern(dash))  scale(0.8) legend(rows(1)) graphregion( fcolor(white)) 
graph export "${figures}PPDDDR12`i'.pdf", replace 

local plot_title = "Information & Services"
local naics = "51 52 53 54 55 56 61 62 71 72 81"
local coefplots = " "
local offset = -0.25
foreach n of local naics {
local offset = `offset' + 0.07
local  coefplots = "`coefplots' (M_PPDDDR1`n'`i' , label(`n') offset(`offset') ) "
}
coefplot `coefplots', omit vertical coeflabels(`coeflabels') scheme(s2mono) title("`title'") subtitle("`plot_title'") ytitle(Industry DD Effect ) yline(0, lcolor(black) lwidth(thin) lpattern(dash))  scale(0.7) legend(rows(1)) graphregion( fcolor(white)) 
graph export "${figures}PPDDDR13`i'.pdf", replace 

}












