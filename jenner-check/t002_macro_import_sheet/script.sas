/* Adapted from power.sas: the %import_sheet macro, called for two regions.
   Only the data source changed: the PROC IMPORT inside the macro is replaced
   by a call to %mock_sheet, which builds a small table with the same columns
   (first column named by its sheet column letter, as an import with a blank header gives). */

libname GENCAP ".";

%macro mock_sheet(region, startcol);
  data GENCAP.gen_&region.;
    input &startcol. Black_coal Brown_coal Natural_gas Oil_products Hydro Biomass Wind Large_scale_solar_PV Rooftop_solar_PV;
    datalines;
2021 9000 3000 4000 300 1500 300 2000 1200 1400
2022 8500 2500 4000 300 1550 320 2400 1500 1600
2023 7800 2000 3800 250 1600 330 3000 2000 1800
2024 7000 1500 3600 250 1600 350 4000 2800 2100
2025 6000 1000 3400 200 1650 360 5200 3800 2500
2026 4500 500 3000 150 1700 380 6500 5000 3000
;
  run;
%mend;

%macro import_sheet(region, startcol, endcol);
	%put Importing generation data for &region. (columns &startcol. - &endcol.);

	options validvarname=v7;

	/* PROC IMPORT of the xlsx range replaced by the mock table */
	%mock_sheet(&region., &startcol.);

	data GENCAP.gen_&region.;
		set GENCAP.gen_&region.;
		
		* add the region name to each row;
		length Region $ 9;
		Region = "&region.";
		
		* column name for Year is missing on the spreadsheet, fix it up here;
		rename &startcol. = year;
		
		* calculate the stuff Chris wants;
		non_renewable = sum(black_coal, brown_coal, natural_gas, oil_products);
		renewable = sum(hydro, biomass, wind, large_scale_solar_pv, rooftop_solar_pv);
		total = sum(non_renewable, renewable);
		renewable_diff = sum(non_renewable, -1 * renewable);
		renewable_ratio = divide(renewable, total);
		
		* label and format;
		label 
			&startcol.="Year" non_renewable="Non-renewable" renewable="Renewable" total="Total" 
			renewable_diff="Renewable shortfall" renewable_ratio="Renewable %";
		format renewable_ratio percent.;
		format non_renewable renewable total renewable_diff comma12.0;

	run;
	
	* print the first obs where renewable >= non_renewable;
	
	title "Renewable energy generation (&region., GWh)";
	title2 "Year when &region. will reach 50% renewable generation";
	proc print data=GENCAP.gen_&region.(obs=1) noobs label;
		var region year renewable_ratio non_renewable renewable;
		where renewable >= non_renewable;
	run;
	
	* print renewables ratio and difference for 2023;
	
	title2 "Renewable generation shortfall in 2023";
	proc print data=GENCAP.gen_&region.(obs=1) noobs label;
		var region year renewable_ratio renewable_diff;
		where year = 2023;
	run;
	
%mend;

%import_sheet(Australia, 	B,  	K);
%import_sheet(NSW, 			M,  	V);
