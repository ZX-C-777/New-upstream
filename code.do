use data,clear

global control "size lev roa firmage growth board dual top1 rd mshare fshare lpgdp ennot ctr indr" 

//Descriptive statistics
sum2docx ginv lupst hupst $control using sum1.docx, replace stats(N mean(%9.3f) sd(%9.3f) min(%9.3f) max(%9.3f)) font("Times New Roman", 12)


//VIF
regress ginv lupst hupst $control
logout, save(vif.docx) word replace auto(2): estat vif

//-----1.Base model-----///
ppmlhdfe ginv lupst hupst size lev roa firmage growth board dual top1 rd mshare fshare, abs(bind_id year) cluster(stkcd) 
est sto m1_1

ppmlhdfe ginv lupst hupst size lev roa firmage growth board dual top1 rd mshare fshare, abs(stkcd year) cluster(stkcd) 
est sto m1_2 

ppmlhdfe ginv lupst hupst $control, abs(stkcd year) cluster(stkcd) 
est sto m1_3

reg2docx m1_1 m1_2 m1_3 using t1.docx, replace b(%9.3f) se(%7.3f) addfe("Year FE=Yes" "Industry FE=Yes" "Firm FE=Yes") scalars (N r2_p(%9.3f)) title ("Base model") star(* 0.1 ** 0.05 *** 0.01) font("Times New Roman", 12) starsps


//-----robustness tests-----//
ppmlhdfe ginv2 lupst hupst $control, abs(stkcd year) cluster(stkcd)
est sto m2_1

ppmlhdfe ginv3 lupst hupst $control, abs(stkcd year) cluster(stkcd)
est sto m2_2

ppmlhdfe ginv lupst $control, abs(stkcd year) cluster(stkcd) 
est sto m2_3

xtset stkcd year
ppmlhdfe ginv l.lupst l.hupst $control, abs(stkcd year) cluster(stkcd) 
est sto m2_4

ppmlhdfe ginv lupsq lupst hupst $control, abs(stkcd year) cluster(stkcd) 
est sto m2_5

ppmlhdfe ginv lupst hupst $control, abs(stkcd year) cluster(bind_id)

reg2docx m2_1 m2_2 m2_3 m2_4 m2_5 using t2.docx, replace b(%9.3f) se(%7.3f) drop($control hupst L.hupst _cons) addfe("Control variables=Yes" "Year FE=Yes" "Firm FE=Yes") scalars (N r2_p(%9.3f)) title ("robustness tests") star(* 0.1 ** 0.05 *** 0.01) font("Times New Roman", 12) starsps

//-----Endogeneity concerns-----//
reghdfe lupst ivdist hupst $control, abs(stkcd year) cluster(stkcd) resid  
predict res1,residuals
est sto m3_1

ppmlhdfe ginv lupst hupst $control res1, abs(stkcd year) cluster(stkcd) 
est sto m3_2
drop res1

reghdfe lupst bkiv hupst $control, abs(stkcd year) cluster(stkcd) resid 
predict res1,residuals
est sto m3_3

ppmlhdfe ginv lupst hupst $control res1, abs(stkcd year) cluster(stkcd)
est sto m3_4
drop res1

reg2docx m3_1 m3_2 m3_3 m3_4 using t3.docx, replace b(%9.3f) se(%7.3f) drop($control hupst res1 _cons) order(ivdist bkiv lupst) addfe("Control variables=Yes" "Year FE=Yes" "Firm FE=Yes") scalars (N r2_a r2_p(%9.3f) F) title ("Endogeneity concerns") star(* 0.1 ** 0.05 *** 0.01) font("Times New Roman", 12) starsps

//----Mechanism----//
reghdfe enot lupst hupst $control, abs(stkcd year) cluster(stkcd)
est sto m4_1

reghdfe saidx lupst hupst lev roa growth board dual top1 mshare fshare, abs(stkcd year) cluster(stkcd) 
est sto m4_2

reghdfe kzidx lupst hupst firmage roa growth board dual top1 mshare fshare, abs(stkcd year) cluster(stkcd) 
est sto m4_3

reg2docx m4_1 m4_2 m4_3 using t4.docx, replace b(%9.3f) se(%7.3f) drop($control hupst _cons) addfe("Control variables=Yes" "Year FE=Yes" "Firm FE=Yes") scalars (N r2_a(%9.3f)) title ("Mechanism") star(* 0.1 ** 0.05 *** 0.01) font("Times New Roman", 12) starsps


//----Heterogeneity----//
//pollution
ppmlhdfe ginv lupst hupst $control if kpu==1, abs(stkcd year) cluster(stkcd)
est sto m5_1
ppmlhdfe ginv lupst hupst $control if kpu==0, abs(stkcd year) cluster(stkcd)
est sto m5_2

//competition
ppmlhdfe ginv lupst hupst $control if dcomp==1, abs(stkcd year) cluster(stkcd) 
est sto m5_3
ppmlhdfe ginv lupst hupst $control if dcomp==0, abs(stkcd year) cluster(stkcd) 
est sto m5_4

//tech
ppmlhdfe ginv lupst hupst $control if htech==1, abs(stkcd year) cluster(stkcd) 
est sto m5_5
ppmlhdfe ginv lupst hupst $control if htech==0, abs(stkcd year) cluster(stkcd) 
est sto m5_6

reg2docx m5_1 m5_2 m5_3 m5_4 m5_5 m5_6 using t5.docx, replace b(%9.3f) se(%7.3f) drop($control hupst _cons) addfe("Control variables=Yes" "Year FE=Yes" "Firm FE=Yes") scalars (N r2_p(%9.3f)) title ("Heterogeneity") star(* 0.1 ** 0.05 *** 0.01) font("Times New Roman", 12) starsps



