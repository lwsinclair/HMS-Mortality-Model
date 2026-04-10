/***************************************************************************************
Michigan Hospital Medicine Safety's Risk-adjusted Mortality Model

Description:
This script includes the risk-adjusted 30-day mortality model described in:

	Prescott HC, Heath M, Munroe ES, et al. Development and Validation 
	of the Hospital Medicine Safety Sepsis Initiative Mortality Model. 
	Chest. 2024;166(5):1035-1045. doi:10.1016/j.chest.2024.06.3769

Users must supply a dataset with all required variables. See README and
data dictionary for the definitions and functional form of variables.
***************************************************************************************/

/*---------------------------------------------------  
DEFINE SPLINE KNOTS
---------------------------------------------------*/

/* Calculate splines for model */

/* Creatinine - 5 nodes */
proc univariate data=input_data noprint;
   var creatinine_high;
   output out=pctls5_deriv_creat pctlpts=5 27.5 50 72.5 95 pctlpre=p_; /* specify the percentiles */
run;

data _null5_deriv_creat;
set pctls5_deriv_creat;
call symput('pctls5_creat_D',catx(',', of _numeric_));   /* put all values into a comma-separated list */
run;

/* Lactate - 5 nodes */
proc univariate data=input_data noprint;
   var lactate_high;
   output out=pctls5_deriv_lact pctlpts=5 27.5 50 72.5 95 pctlpre=p_; /* specify the percentiles */
run;
 
data _null5_deriv_lact;
set pctls5_deriv_lact;
call symput("pctls5_lact_D",catx(',', of _numeric_));   /* put all values into a comma-separated list */
run;

/* Platelets - 5 nodes */
proc univariate data=input_data noprint;
   var platelets_low;
   output out=pctls5_deriv_plate pctlpts=5 27.5 50 72.5 95 pctlpre=p_; /* specify the percentiles */
run;
 
data _null5_deriv_plate;
set pctls5_deriv_plate;
call symput("pctls5_plate_D",catx(',', of _numeric_));   /* put all values into a comma-separated list */
run;

/* BMI - 5 nodes */
proc univariate data=input_data noprint;
   var bmi_calculated;
   output out=pctls5_deriv_bmi pctlpts=5 27.5 50 72.5 95 pctlpre=p_; /* specify the percentiles */
run;
 
data _null5_deriv_bmi;
set pctls5_deriv_bmi;
call symput("pctls5_bmi_D",catx(',', of _numeric_));   /* put all values into a comma-separated list */
run;

/* PF Ratio - 4 nodes */
proc univariate data=input_data noprint;
   var ratio_min;
   output out=pctls4_deriv_ratio pctlpts=5 35 65 95 pctlpre=p_; /* specify the percentiles */
run;
 
data _null4_deriv_ratio;
set pctls4_deriv_ratio;
call symput("pctls4_ratio_D",catx(',', of _numeric_));   /* put all values into a comma-separated list */
run;

/* Age - 4 nodes */
proc univariate data=input_data noprint;
   var age;
   output out=pctls4_deriv_age pctlpts=5 35 65 95 pctlpre=p_; /* specify the percentiles */
run;
 
data _null4_deriv_age;
set pctls4_deriv_age;
call symput("pctls4_age_D",catx(',', of _numeric_));   /* put all values into a comma-separated list */
run;


/********************************************************************************************* 
RUN THE FINAL MODEL AND OUTPUT RESULTS 
**********************************************************************************************/

proc logistic data=input_data;
	class 
		max_temp(ref="2") 
		max_RR(ref="1") 
		max_HR(ref="2") 
		min_sysBP(ref="3") 
		vaso_6hrs(ref="0") 
		mechvent_6hr(ref="0") 
		alter_mental_status(ref="0") 
		covid_pos(ref="0") 
		adl_scores(ref="0") 
		priorhosp(ref="0") 
		admitfrom_SNF(ref="0") 
		cognitive_abnormal(ref="0") 
		AtrialFib(ref="0") 
		CHF(ref="0") 
		cardio_MI(ref="0") 
		Hypertension(ref="0") 
		KidneyDisease(ref="0") 
		leukemia_lymphoma(ref="0") 
		Metastatic(ref="0") 
		MildLiverDisease(ref="0") 
		SevereLiverDisease(ref="0") 
		VascularDisorders(ref="0");

	/* Spline effects */
    effect 	spl_creatinine = spline(creatinine_high/ details naturalcubic basis=tpf(noint) knotmethod=list(&pctls5_creat_D));
	effect	spl_lactate = spline(lactate_high/ details naturalcubic basis=tpf(noint) knotmethod=list(&pctls5_lact_D));
	effect	spl_platelet = spline(platelets_low/ details naturalcubic basis=tpf(noint) knotmethod=list(&pctls5_plate_D));
	effect	spl_ratiomin = spline(ratio_min/ details naturalcubic basis=tpf(noint) knotmethod=list(&pctls4_ratio_D));
	effect	spl_age = spline(age/ details naturalcubic basis=tpf(noint) knotmethod=list(&pctls4_age_D));
	effect	spl_BMI = spline(bmi_calculated/ details naturalcubic basis=tpf(noint) knotmethod=list(&pctls5_bmi_D));

	/* Final model */
	model mortality_30day(event="1") = 
		spl_creatinine 
		spl_lactate 
		spl_platelet 
		bilirubin_sq 
		spl_ratiomin 
		max_temp 
		max_RR 
		max_HR 
		min_sysBP 
		vaso_6hrs 
		mechvent_6hr 
		alter_mental_status 
		covid_pos 
		spl_age 
		spl_BMI 
		adl_scores 
		priorhosp 
		admitfrom_SNF 
		cognitive_abnormal 
		AtrialFib 
		CHF 
		cardio_MI 
		Hypertension 
		KidneyDisease 
		leukemia_lymphoma 
		Metastatic 
		MildLiverDisease 
		SevereLiverDisease 
		VascularDisorders 
		KidneyDisease*spl_creatinine 
		covid_pos*mechvent_6hr;

	/* Predictions */
    score data=input_data out=predicted_output;
run;
