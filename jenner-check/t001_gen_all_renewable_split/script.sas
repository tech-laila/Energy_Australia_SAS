/* Adapted from power.sas, questions 3.1-3.5.
   Only the data source changed: the PROC IMPORT of GenCapData1900-2050.xlsx
   is replaced by a small DATA step with the same column names. */

libname GENCAP ".";
options validvarname= v7;

/* stand-in for: proc import ... range="Generation$B3:K" ... out=GENCAP.gen_all_raw */
data GENCAP.gen_all_raw;
  input B Black_coal Brown_coal Natural_gas Oil_products Hydro Biomass Wind Large_scale_solar_PV Rooftop_solar_PV;
  datalines;
2022 90000 30000 40000 3000 15000 3000 20000 12000 14000
2023 85000 25000 40000 3000 15500 3200 24000 15000 16000
2024 78000 20000 38000 2500 16000 3300 30000 20000 18000
2025 70000 15000 36000 2500 16000 3500 40000 28000 21000
2026 60000 10000 34000 2000 16500 3600 52000 38000 25000
2027 45000 5000 30000 1500 17000 3800 65000 50000 30000
2028 30000 2000 25000 1000 17000 4000 80000 62000 34000
;
run;

Title1 "[3.3] Check that we imported data for 151 years and it's all numeric";
Title2 "The Number of Observations on the first table confirms 151 inputs";
proc contents data=GENCAP.gen_all_raw;
run;

data GENCAP.gen_all;
set GENCAP.gen_all_raw;
Format non_renewable best8.0 
renewable best8.0 
total best8.0 
renewable_diff best8.0
renewable_ratio PERCENT8.2;
non_renewable = Black_coal+Brown_coal+Natural_gas+Oil_products;	
renewable =	Hydro+Biomass+Wind+Large_scale_solar_PV	+Rooftop_solar_PV;
total = non_renewable + renewable;
renewable_ratio = renewable/total;
renewable_diff= non_renewable - renewable; 
rename B = Year;
run;

Title "[3.5] Print the first row from GENCAP.gen_all where year is 2027 and the forecast renewable generation is approx 157TWh";
proc print data=gencap.gen_all;
Format non_renewable comma8.0 renewable comma8.0 total comma8.0 renewable_diff comma8.0;
where Year = 2027;
var Year non_renewable renewable total renewable_diff;
run;
