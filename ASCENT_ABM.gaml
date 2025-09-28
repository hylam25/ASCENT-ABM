/**
* Name: ASC 
* Author: Ho Yeung Lam hoyeung_lam@utas.edu.au
* Date: 2024-06-19
* Developed using GAMA 1.9.3
*
*/

/*
 * 
 *  This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License 
 *  as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
 *  This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty 
 *  of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details.
 *  You should have received a copy of the GNU General Public License along with this program. If not, see <https://www.gnu.org/licenses/>. 
 * 
 */

model ASC

global {
	
	/*Global variables*/
	
	// set time step
	float step <- 1 #mn;
	
	//seed value
	float seed_value <- 19.0;
	
	//Set model starting date as 1 Jan 2025 (default is 1 Jan 1970)
	date starting_date <- date([2025,1,1,0,0,0]);
	
	//load shapefiles (projected to ESPG 32755 using QGIS, where metre is the unit of measurement)
	
	//Burnie
//	file shape_file_houses <- file("../includes/LGA_separate/house_burnie.shp");
//	file shape_file_schools <- file("../includes/LGA_separate/school_burnie.shp");
//	file shape_file_car_roads <- file("../includes/LGA_separate/cleaned_car_road_burnie.shp");
//	file shape_file_walk_roads <- file("../includes/LGA_separate/cleaned_walk_road_burnie.shp");
//	file shape_file_drop_pick_locations <- file("../includes/LGA_separate/drop_pick_location_burnie.shp"); 
//	file shape_file_wsb_locations <- file("../includes/LGA_separate/wsb_locations_burnie.shp");
//	file shape_file_catchment <- file("../includes/LGA_separate/catchment_burnie.shp");
//	file shape_file_sa1 <- file("../includes/LGA_separate/sa1_burnie.shp");
//	file shape_file_lga <- file("../includes/LGA_separate/lga_burnie.shp");
	
	//Devonport
//	file shape_file_houses <- file("../includes/LGA_separate/house_devonport.shp");
//	file shape_file_schools <- file("../includes/LGA_separate/school_devonport.shp");
//	file shape_file_car_roads <- file("../includes/LGA_separate/cleaned_car_road_devonport.shp");
//	file shape_file_walk_roads <- file("../includes/LGA_separate/cleaned_walk_road_devonport.shp");
//	file shape_file_drop_pick_locations <- file("../includes/LGA_separate/drop_pick_location_devonport.shp"); 
//	file shape_file_wsb_locations <- file("../includes/LGA_separate/wsb_locations_devonport.shp");
//	file shape_file_catchment <- file("../includes/LGA_separate/catchment_devonport.shp");
//	file shape_file_sa1 <- file("../includes/LGA_separate/sa1_devonport.shp");
//	file shape_file_lga <- file("../includes/LGA_separate/lga_devonport.shp");
	
	//Circular Head
//	file shape_file_houses <- file("../includes/LGA_separate/house_circularhead.shp");
//	file shape_file_schools <- file("../includes/LGA_separate/school_circularhead.shp");
//	file shape_file_car_roads <- file("../includes/LGA_separate/cleaned_car_road_circularhead.shp");
//	file shape_file_walk_roads <- file("../includes/LGA_separate/cleaned_walk_road_circularhead.shp");
//	file shape_file_drop_pick_locations <- file("../includes/LGA_separate/drop_pick_location_circularhead.shp"); 
//	file shape_file_wsb_locations <- file("../includes/LGA_separate/wsb_locations_circularhead.shp");
//	file shape_file_catchment <- file("../includes/LGA_separate/catchment_circularhead.shp");
//	file shape_file_sa1 <- file("../includes/LGA_separate/sa1_circularhead.shp");
//	file shape_file_lga <- file("../includes/LGA_separate/lga_circularhead.shp");	
	
	//All three LGAs
	file shape_file_houses <- file("../includes/house.shp");
	file shape_file_schools <- file("../includes/schools.shp");
	file shape_file_car_roads <- file("../includes/cleaned_car_roads.shp");
	file shape_file_walk_roads <- file("../includes/cleaned_walk_roads.shp");
	file shape_file_drop_pick_locations <- file("../includes/drop_pick_location.shp"); 
	file shape_file_wsb_locations <- file("../includes/wsb_locations.shp");
	file shape_file_catchment <- file("../includes/catchment.shp");
	file shape_file_sa1 <- file("../includes/target_sa1_spatial_with_prob.shp");
	file shape_file_lga <- file("../includes/lga.shp");
	
	//set boundary of the environment
	geometry shape <- envelope(
		envelope(shape_file_houses), 
		envelope(shape_file_schools), 
		envelope(shape_file_car_roads),
		envelope(shape_file_walk_roads),
		envelope(shape_file_drop_pick_locations)
//		envelope(shape_file_catchment),
//		envelope(shape_file_sa1),
//		envelope(shape_file_lga)
	);
	
	//Define number of children simulated
	int num_child_total;
	
	//Load csv containing the weights for mode selection; from Library Model: CSV File Import.gaml
	
	file weights_hts_benefits_file <- csv_file("../includes/weights_hts_benefits.csv", false); //false indicates header = false; 
	matrix weights_hts_benefits;
	
	file weights_hts_costs_file <- csv_file("../includes/weights_hts_costs.csv", false);
	matrix weights_hts_costs;
	
	file weights_sth_benefits_file <- csv_file("../includes/weights_sth_benefits.csv", false);
	matrix weights_sth_benefits;
	
	file weights_sth_costs_file <- csv_file("../includes/weights_sth_costs.csv", false);
	matrix weights_sth_costs;	
	
	//Whether to disable all hybrid modes (disabled in the baseline model)
	bool hybrid_modes_enabled;
	
	//Whether to disable WSB (disabled in the baseline model)
	bool wsb_hts_enabled;
	bool wsb_sth_enabled;
	string wsb_frequency_all among:[nil, "Daily", "Weekly"];
	bool all_school_wsb; //all schools organise WSB?
	
	//Define wsb participation rates last time
	float lasttime_wsb_hts_participation <- 0.2 min:0 max:1;
	float lasttime_wsb_sth_participation <- 0 min:0 max:1;	
	
	//Enable driving modes
	bool driving_hts_enabled;
	bool driving_sth_enabled;
	
	//Crossing guard
	bool crossing_guard; //?enable crossing guard
	int crossing_guard_radius <- 200#m;
	
	//School opening hours offset
	int school_opening_offset;
	
	//Pedestrian path safety offset
	int pedestrian_unsafety_offset;
	
	//Define different commuting speeds
	float child_walking_speed <- 1.1 #m / #s;
	float adult_walking_speed <- 1.5 #m / #s;
	float car_speed <- (40*5/18) #m / #s; //40 is the kmh speed
	int schoolbus_speed_factor <- 5;
	float schoolbus_speed <- car_speed/schoolbus_speed_factor;
	
	//Define miscellaneous attributes
	int morning_prep_duration <- 30;  //in minutes
	int schoolbus_wait_duration <- 15; //in minutes
	int encounter_distance <- 100; //radius, in metres, where children count number of others encountered
	int stop_encounter_distance <- 100; //distance from school, in metres, where children stop counting number of others encountered
		
	//Define neighbourhood radius (in metres)
	int neighbourhood_radius <- 500;
	
	//Define fuel-related parameters
	float fuel_consumption <- 0.000134; //unit is "litre per metre"
	float fuel_price <- 1.9; //unit is "dollar per litre"
	float prop_fuel <- 0.0531; //proportion of daily family income spent on fuel
	float fuel_cost <- fuel_price * fuel_consumption; //unit is "dollar per metre"
	
	//road networks for children to move on
	graph car_road_graph;
	graph walk_road_graph;
		
	/*Global actions*/
	
	//Update weather and temperature
	action update_weather_temp {
		
		ask lga{
		
			weather <- rnd_choice(["Sunny"::p_s, 
									  "Rainy"::p_r, 
									  "Windy"::p_w, 
									  "Rainy&Windy"::p_rw]);
			temp <- rnd_choice(["Cold"::p_c, 
								  "Hot"::p_h, 
								  "Normal"::p_n]);
		
		}
	}
	
	//Determine good weather and temperature
	action assess_weather_temp {
		
		ask lga {
		
	    	if (weather = "Sunny") {
	        	good_weather <- true;
	    	} else {
	        	good_weather <- false;
	    	}
	
	    	if (temp = "Normal") {
	        	good_temp <- true;
	    	} else {
	        	good_temp <- false;
	    	}
    	
    	}
	}

	//define action for writing to csv at the end of each day (need a reflex for that)
	action write_csv {
		ask child {
			// save [index, age, school_attend.name, string(current_date), today_hts_mode, today_sth_mode] 
				// to: "../results/text_data.csv" 
				// format:"csv" 
				// header:true 
				// rewrite:false;	
		}
	}
	
	/*Initialisation*/
	
	init {
		
		float init_start_time <- gama.machine_time;
		
		float seed <- seed_value; //set a fixed random seed
		
		/* Preparing csv */
		//ensure the old csv will be overwritten everytime the experiment is rerun
		// save ("index, age, school_attend.name, string(current_date), today_hts_mode, today_sth_mode") 
			// to: "../results/text_data.csv" 
			// format:"csv" 
			// header:false 
			// rewrite:true;
		
		//initialise the weights csv as matrices
		weights_hts_benefits <- matrix(weights_hts_benefits_file);
		weights_hts_costs <- matrix(weights_hts_costs_file);
		weights_sth_benefits <- matrix(weights_sth_benefits_file);
		weights_sth_costs <- matrix(weights_sth_costs_file);

		create house 
			from: shape_file_houses 
			with: [house_id::int(read("BUILD_ID"))];
		
		create catchment 
			from: shape_file_catchment 
			with: [//id::int(read("fid")),
				  school_name::string(read("name"))]
			{
				available_houses <- shuffle(agents_inside(self) of_species house);
			}
		
		create lga
			from: shape_file_lga
			with: [lga_name::string(read("NAME")),
					//child_num::int(read("num_child")),
					p_r::float(read("p_r")),
					p_rw::float(read("p_rw")),
					p_w::float(read("p_w")),
					p_s::float(read("p_s")),
					p_n::float(read("p_n")),
					p_h::float(read("p_h")),
					p_c::float(read("p_c"))
					];

		create sa1
			from: shape_file_sa1
			with: [	sa1_code::string(read("SA1_CODE21")),
					sa2_code::string(read("SA2_CODE21")),
					sa2_name::string(read("SA2_NAME21")),
					p_M::float(read("p_M")),
			        p_F::float(read("p_F")),
			        p_6_M::float(read("p_6_M")),
			        p_6_F::float(read("p_6_F")),
			        p_7_M::float(read("p_7_M")),
			        p_7_F::float(read("p_7_F")),
			        p_8_M::float(read("p_8_M")),
			        p_8_F::float(read("p_8_F")),
			        p_9_M::float(read("p_9_M")),
			        p_9_F::float(read("p_9_F")),
			        p_10_M::float(read("p_10_M")),
			        p_10_F::float(read("p_10_F")),
			        p_11_M::float(read("p_11_M")),
			        p_11_F::float(read("p_11_F")),
			        p_12_M::float(read("p_12_M")),
			        p_12_F::float(read("p_12_F")),
			        p_car::float(read("p_car")),
			        p_1par::float(read("p_1par")),
			        p_0_op::float(read("p_0_op")),
			        p_1_op::float(read("p_1_op")),
			        p_150_op::float(read("p_150_op")),
			        p_300_op::float(read("p_300_op")),
			        p_400_op::float(read("p_400_op")),
			        p_500_op::float(read("p_500_op")),
			        p_650_op::float(read("p_650_op")),
			        p_800_op::float(read("p_800_op")),
			        p_1000_op::float(read("p_1000_op")),
			        p_1250_op::float(read("p_1250_op")),
			        p_1500_op::float(read("p_1500_op")),
			        p_1750_op::float(read("p_1750_op")),
			        p_2000_op::float(read("p_2000_op")),
			        p_2500_op::float(read("p_2500_op")),
			        p_3000_op::float(read("p_3000_op")),
			        p_3500_op::float(read("p_3500_op")),
			        p_4000_op::float(read("p_4000_op")),
			        p_0_tp::float(read("p_0_tp")),
			        p_1_tp::float(read("p_1_tp")),
			        p_150_tp::float(read("p_150_tp")),
			        p_300_tp::float(read("p_300_tp")),
			        p_400_tp::float(read("p_400_tp")),
			        p_500_tp::float(read("p_500_tp")),
			        p_650_tp::float(read("p_650_tp")),
			        p_800_tp::float(read("p_800_tp")),
			        p_1000_tp::float(read("p_1000_tp")),
			        p_1250_tp::float(read("p_1250_tp")),
			        p_1500_tp::float(read("p_1500_tp")),
			        p_1750_tp::float(read("p_1750_tp")),
			        p_2000_tp::float(read("p_2000_tp")),
			        p_2500_tp::float(read("p_2500_tp")),
			        p_3000_tp::float(read("p_3000_tp")),
			        p_3500_tp::float(read("p_3500_tp")),
			        p_4000_tp::float(read("p_4000_tp")),
			        p_tp_5_te::float(read("p_tp_5_te")),
			        p_tp_5_oe::float(read("p_tp_5_oe")),
			        p_tp_5_ze::float(read("p_tp_5_ze")),
			        p_tp_10_te::float(read("p_tp_10_te")),
			        p_tp_10_oe::float(read("p_tp_10_oe")),
			        p_tp_10_ze::float(read("p_tp_10_ze")),
			        p_op_5_oe::float(read("p_op_5_oe")),
			        p_op_5_ze::float(read("p_op_5_ze")),
			        p_op_10_oe::float(read("p_op_10_oe")),
			        p_op_10_ze::float(read("p_op_10_ze")),
			        p_walk::float(read("p_walk")),
			        p_w_1::float(read("p_w_1")),
					p_w_20::float(read("p_w_20")),
					p_w_30::float(read("p_w_30")),
					p_w_35::float(read("p_w_35")),
					p_w_40::float(read("p_w_40")),
					p_w_45::float(read("p_w_45")),
					p_w_50::float(read("p_w_50")),
			        avg_dist::float(read("avg_dist")),
			        med_dist::float(read("med_dist")),
			        iqr_dist::float(read("iqr_dist")),
			        sd_dist::float(read("sd_dist"))];
		
		create drop_pick_location 
			from: 	shape_file_drop_pick_locations 
			with: 	[//id::int(read("id")),
					school_name::string(read("school"))];
		
		create wsb_location 
			from: 	shape_file_wsb_locations 
			with: 	[//id::int(read("id")),
					school_name::string(read("school"))];	

		create school 
			from: shape_file_schools 
			with:[	//id::int(read("id")), 
				   	school_name::string(read("name")),
				    opening_hour::int(read("opening_h")),
					opening_minute::int(read("opening_m")),
					starting_hour::int(read("starting_h")),
					starting_minute::int(read("starting_m")),
					ending_hour::int(read("ending_h")),
					ending_minute::int(read("ending_m")),
					closing_hour::int(read("closing_h")),
					closing_minute::int(read("closing_m")),
					organise_wsb::bool(read("organise_w")),
					num_student::int(read("numstudent"))
				  ] {
					 	do update_time;
						catchment_area <- one_of(catchment where (each.school_name = self.school_name));
						drop_pick_locations <- drop_pick_location where (each.school_name = self.school_name);
						wsb_locations <- wsb_location where (each.school_name = self.school_name);
						
						organise_wsb <- all_school_wsb? true:organise_wsb; //change all schools to be WSB organisers
					}			
		
		num_child_total <- sum(school collect each.num_student);
		
		if num_child_total <= 0 {
			do die;
		}
		
		ask drop_pick_location {
			
			school_linked <- one_of(school where (each.school_name = self.school_name));
			
		}
		
		ask wsb_location {
			
			school_linked <- one_of(school where (each.school_name = self.school_name));
			
		}
		
		/* child */
		
		create child
			number: num_child_total {
							
				yesterday_hts_mode <- rnd_choice([
					"driving_hts"::128/194,
					"walking_ind_hts"::(39/194)*(14/37),
					"walking_wp_hts"::(39/194)*(23/37),
					"schoolbus_hts"::27/194
				]);
				
				yesterday_sth_mode <- rnd_choice([
					"driving_sth"::115/189,
					"walking_ind_sth"::(37/189)*(12/32),
					"walking_wp_sth"::(37/189)*(20/32),
					"schoolbus_sth"::37/189
				]);
				
				wsb_hts_last_time <- flip(lasttime_wsb_hts_participation);
				wsb_sth_last_time <- flip(lasttime_wsb_sth_participation);
				
				//assign school
				int rand_value <- rnd(1, num_child_total);
				int cumulative <- 0;
				
				loop individual_school over: school {
					cumulative <- cumulative + individual_school.num_student;
					if (rand_value <= cumulative) {
						self.school_attend <- individual_school;
						break; // Stop once school has been assigned
					}
				}
														
				home <- first(school_attend.catchment_area.available_houses); // Assign the first house in the shuffled list
				school_attend.catchment_area.available_houses <- school_attend.catchment_area.available_houses - home; // Remove the assigned house from the list
				location <- centroid(home); //Remember, home is a polygon			
				
				sa1_live <- one_of(sa1 where (each overlaps self.location)); //assign SA1 region
				lga_live <- one_of(lga where (each overlaps self.location)); //assign LGA region
				
				school_name <- school_attend.school_name; //save the school name for future use
				
				preferred_drop_pick_location <- school_attend.drop_pick_locations closest_to centroid(home);
				preferred_wsb_location <- school_attend.wsb_locations closest_to centroid(home);
				
				sex <- flip(sa1_live.p_M) = true? "M":"F";
				
				age <- 	sex = "M"? rnd_choice([6::sa1_live.p_6_M, 
												 7::sa1_live.p_7_M, 
												 8::sa1_live.p_8_M, 
												 9::sa1_live.p_9_M,
												 10::sa1_live.p_10_M,
												 11::sa1_live.p_11_M,
												 12::sa1_live.p_12_M])
								   :rnd_choice([6::sa1_live.p_6_F, 
												 7::sa1_live.p_7_F, 
												 8::sa1_live.p_8_F, 
												 9::sa1_live.p_9_F,
												 10::sa1_live.p_10_F,
												 11::sa1_live.p_11_F,
												 12::sa1_live.p_12_F]);		
				
				num_parent <- flip(sa1_live.p_1par) = true? 1:2;
				own_car <- flip(sa1_live.p_car);
				parent_commute_mode <- flip(sa1_live.p_walk) = true? "walking":"driving";
				
				//parent_commute_duration <- round(gauss(sa1_live.avg_dist, sa1_live.sd_dist)/50*60); //assume commuting speed is 50km/h
																		
				list_enc_hts_today <- [	"total"::nil,
										"driving"::nil,
										"walking_ind"::nil,
										"walking_wp"::nil,
										"hybrid_ind_walking"::nil,
										"hybrid_wp_walking"::nil,
										"hybrid_ind_driving"::nil,
										"hybrid_wp_driving"::nil,
										"hybrid_ind"::nil,
										"hybrid_wp"::nil];
				
				list_enc_sth_today <- [	"total"::nil,
										 "driving"::nil,
										 "walking_ind"::nil,
										 "walking_wp"::nil,
										 "hybrid_ind_walking"::nil,
										 "hybrid_wp_walking"::nil,
										 "hybrid_ind_driving"::nil,
										 "hybrid_wp_driving"::nil,
										 "hybrid_ind"::nil,
										 "hybrid_wp"::nil];
				
				do update_time;
			}
		
		ask child {
			
			//assign grade here
			switch age {	
				match 6 {grade <- 1;}
				match 7 {grade <- one_of([1, 2]);}
				match 8 {grade <- one_of([2, 3]);}
				match 9 {grade <- one_of([3, 4]);}
				match 10 {grade <- one_of([4, 5]);}
				match 11 {grade <- one_of([5, 6]);}
				match 12 {grade <- 6;}
			}
	
			//assign num employed parent here
			if (age <= 9) and num_parent = 2 {
				num_employed_parent <- rnd_choice([2::sa1_live.p_tp_5_te,
													1::sa1_live.p_tp_5_oe,
													0::sa1_live.p_tp_5_ze]);
			}
			if (age >= 10) and num_parent = 2{
				num_employed_parent <- rnd_choice([2::sa1_live.p_tp_10_te,
													1::sa1_live.p_tp_10_oe,
													0::sa1_live.p_tp_10_ze]);
			}
			if (age <= 9) and num_parent = 1 {
				num_employed_parent <- rnd_choice([1::sa1_live.p_op_5_oe,
													0::sa1_live.p_op_5_ze]);
			}			
			if (age >= 10) and num_parent = 1 {
				num_employed_parent <- rnd_choice([1::sa1_live.p_op_10_oe,
													0::sa1_live.p_op_10_ze]);
			}
			
			//assign daily_family_income here, remember to convert unit from weekly to daily
			
			string income_cat;
			if num_parent = 2 {
				income_cat <- rnd_choice([
					"0"::sa1_live.p_0_tp,
					"1"::sa1_live.p_1_tp,
					"150"::sa1_live.p_150_tp,
					"300"::sa1_live.p_300_tp,
					"400"::sa1_live.p_400_tp,
					"500"::sa1_live.p_500_tp,
					"650"::sa1_live.p_650_tp,
					"800"::sa1_live.p_800_tp,
					"1000"::sa1_live.p_1000_tp,
					"1250"::sa1_live.p_1250_tp,
					"1500"::sa1_live.p_1500_tp,
					"1750"::sa1_live.p_1750_tp,
					"2000"::sa1_live.p_2000_tp,
					"2500"::sa1_live.p_2500_tp,
					"3000"::sa1_live.p_3000_tp,
					"3500"::sa1_live.p_3500_tp,
					"4000"::sa1_live.p_4000_tp]);
				}
			
			if num_parent = 1 {
				income_cat <- rnd_choice([
					"0"::sa1_live.p_0_op,
					"1"::sa1_live.p_1_op,
					"150"::sa1_live.p_150_op,
					"300"::sa1_live.p_300_op,
					"400"::sa1_live.p_400_op,
					"500"::sa1_live.p_500_op,
					"650"::sa1_live.p_650_op,
					"800"::sa1_live.p_800_op,
					"1000"::sa1_live.p_1000_op,
					"1250"::sa1_live.p_1250_op,
					"1500"::sa1_live.p_1500_op,
					"1750"::sa1_live.p_1750_op,
					"2000"::sa1_live.p_2000_op,
					"2500"::sa1_live.p_2500_op,
					"3000"::sa1_live.p_3000_op,
					"3500"::sa1_live.p_3500_op,
					"4000"::sa1_live.p_4000_op]);
				}
				
			switch income_cat {
				match "0" {daily_family_income <- 1/7;}
				match "1" {daily_family_income <- rnd(1, 149)/7;}
				match "150" {daily_family_income <- rnd(150, 299)/7;}
				match "300" {daily_family_income <- rnd(300, 399)/7;}
				match "400" {daily_family_income <- rnd(400, 499)/7;}
				match "500" {daily_family_income <- rnd(500, 649)/7;}
				match "650" {daily_family_income <- rnd(650, 799)/7;}
				match "800" {daily_family_income <- rnd(800, 999)/7;}
				match "1000" {daily_family_income <- rnd(1000, 1249)/7;}
				match "1250" {daily_family_income <- rnd(1250, 1499)/7;}
				match "1500" {daily_family_income <- rnd(1500, 1749)/7;}
				match "1750" {daily_family_income <- rnd(1750, 1999)/7;}
				match "2000" {daily_family_income <- rnd(2000, 2499)/7;}
				match "2500" {daily_family_income <- rnd(2500, 2999)/7;}
				match "3000" {daily_family_income <- rnd(3000, 3499)/7;}
				match "3500" {daily_family_income <- rnd(3500, 3999)/7;}
				match "4000" {daily_family_income <- 4000/7;}	
			}
			
			//wake up hours
			list<point> wake_times <- [point(6,30), 
										point(6,45), 
										point(7,0), 
										point(7,15), 
										point(7,30), 
										point(7,45)	];
			point chosen_wake_time <- one_of(wake_times);
			waking_hour <- chosen_wake_time.x;
			waking_minute <- chosen_wake_time.y;
			
			//parent start work time
			
			if num_employed_parent > 0 {
				
				//assign start work hour and minute
				list<point> start_work_times <- [point(8,0), 
												  point(8,15), 
												  point(8,30), 
												  point(8,45), 
												  point(9,0), 
												  point(9,15),
												  point(9,30),
												  point(9,45),
												  point(10,0),
												  point(10,15),
												  point(10,30)];
				point chosen_start_work_time <- one_of(start_work_times);
				parent_work_start_hour <- chosen_start_work_time.x;
				parent_work_start_minute <- chosen_start_work_time.y;
				
				//assign working hours based on weekly working hours divided by 6,
				//assuming 6 working days
				
				string working_hour_cat;
				int working_minute;
				working_hour_cat <- rnd_choice(["1"::sa1_live.p_w_1,
													"20"::sa1_live.p_w_20,
													"30"::sa1_live.p_w_30,
													"35"::sa1_live.p_w_35,
													"40"::sa1_live.p_w_40,
													"45"::sa1_live.p_w_45,
													"50"::sa1_live.p_w_50]); 
													
				switch working_hour_cat {
					match "1" {working_minute <- int((rnd(1, 19)/6)*60);}
					match "20" {working_minute <- int((rnd(20, 29)/6)*60);}
					match "30" {working_minute <- int((rnd(30, 34)/6)*60);}
					match "35" {working_minute <- int((rnd(35, 39)/6)*60);}
					match "40" {working_minute <- int((rnd(40, 44)/6)*60);}
					match "45" {working_minute <- int((rnd(45, 49)/6)*60);}
					match "50" {working_minute <- int((rnd(50, 54)/6)*60);}
				}
				
				if num_employed_parent = 2 {
					
					string working_hour_cat2 <- rnd_choice(["1"::sa1_live.p_w_1,
													"20"::sa1_live.p_w_20,
													"30"::sa1_live.p_w_30,
													"35"::sa1_live.p_w_35,
													"40"::sa1_live.p_w_40,
													"45"::sa1_live.p_w_45,
													"50"::sa1_live.p_w_50]);
													
					int working_minute1 <- working_minute;
					int working_minute2;
					
					switch working_hour_cat2 {
						match "1"  {working_minute2 <- int((rnd(1, 19)/6)*60);}
						match "20" {working_minute2 <- int((rnd(20, 29)/6)*60);}
						match "30" {working_minute2 <- int((rnd(30, 34)/6)*60);}
						match "35" {working_minute2 <- int((rnd(35, 39)/6)*60);}
						match "40" {working_minute2 <- int((rnd(40, 44)/6)*60);}
						match "45" {working_minute2 <- int((rnd(45, 49)/6)*60);}
						match "50" {working_minute2 <- int((rnd(50, 54)/6)*60);}
					}
					
					working_minute <- min([working_minute1, working_minute2]);
					
				}
				
				//assign work end hour and minute
				date working_end_time <- date([current_date.year, 
							   					current_date.month, 
							   					current_date.day, 
												parent_work_start_hour, 
												parent_work_start_minute, 
												0]) add_minutes working_minute;
				
				parent_work_end_hour <- working_end_time.hour;
				parent_work_end_minute <- working_end_time.minute;
				
				//assign commuting duration here
				//the distribution is quite skewed and a normal distribution cannot be assumed; better use median instead
				float median <- sa1_live.med_dist;
				float iqr_half <- sa1_live.iqr_dist/2;
				float parent_commuting_distance <- rnd(median-iqr_half, median+iqr_half);
				parent_commute_duration <- ceil((parent_commuting_distance/40)*60); //convert to minutes
			}
		}
		
		ask child {
			
			//these cannot be called in the statements above because need to wait for all children to be initiated
			neighbourhood <- child at_distance neighbourhood_radius; //assign neighbourhood network
			remove self from: neighbourhood; //remove self from the neighbourhood network
			same_school <- child where (each.school_attend = self.school_attend and each != self); //assign same school network and remove self
			same_grade <- same_school where (each.grade = self.grade); //assign same grade network; no need to remove self as basing on same_school
			
		}
		
		ask child {
			
			//Generate number of children encountered yesterday
			
			int num_neighbourhood <- length(neighbourhood);
			
			num_enc_total_hts_yesterday <- 			int(rnd(0, 0.5)*num_neighbourhood);
			num_enc_driving_hts_yesterday <- 		int(rnd(0, 0.5)*num_neighbourhood*(128/194));
			num_enc_walking_ind_hts_yesterday <- 	int(rnd(0, 0.5)*num_neighbourhood*(39/194)*(14/37));
			num_enc_walking_wp_hts_yesterday <- 	int(rnd(0, 0.5)*num_neighbourhood*(39/194)*(23/37));
			num_enc_hybrid_ind_walking_hts_yesterday <- 0;
			num_enc_hybrid_wp_walking_hts_yesterday <- 0;
			num_enc_hybrid_ind_driving_hts_yesterday <- 0;
			num_enc_hybrid_wp_driving_hts_yesterday <- 0;
			num_enc_hybrid_ind_hts_yesterday <- 0;
			num_enc_hybrid_wp_hts_yesterday <- 0;
			
			num_enc_total_sth_yesterday <- 			int(rnd(0, 0.5)*num_neighbourhood);
			num_enc_driving_sth_yesterday <- 		int(rnd(0, 0.5)*num_neighbourhood*115/189);
			num_enc_walking_ind_sth_yesterday <- 	int(rnd(0, 0.5)*num_neighbourhood*(37/189)*(12/32));
			num_enc_walking_wp_sth_yesterday <- 	int(rnd(0, 0.5)*num_neighbourhood*(37/189)*(20/32));
			num_enc_hybrid_ind_walking_sth_yesterday <- 0;
			num_enc_hybrid_wp_walking_sth_yesterday <- 0;
			num_enc_hybrid_ind_driving_sth_yesterday <- 0;
			num_enc_hybrid_wp_driving_sth_yesterday <- 0;
			num_enc_hybrid_ind_sth_yesterday <- 0;
			num_enc_hybrid_wp_sth_yesterday <- 0;
		}													  		
		
		ask child {
			
			do disable_all_mode_availability;
			do disable_leave_time;
			do update_time;
			
		}

		
		/* car_road */
		
		create cleaned_car_road 
			from: shape_file_car_roads 
			with:[	name::string(read("name")), 
					safety::float(read("safety")),
					unsafety::float(read("unsafety")),
					aesthetics::float(read("aesthetics")),
					fun::float(read("fun"))
				 ];
		
		car_road_graph <- as_edge_graph(cleaned_car_road);
		
		/* walk_road */

		create cleaned_walk_road 
			from: shape_file_walk_roads 
			with:[ name::string(read("name")), 
					safety::float(read("safety")),
					unsafety::(float(read("unsafety"))/pedestrian_unsafety_offset), 
					aesthetics::float(read("aesthetics")),
					fun::float(read("fun"))
					];
		
		walk_road_graph <- as_edge_graph(cleaned_walk_road);
		
		if crossing_guard = true {			
			ask school {
				ask cleaned_walk_road where (each.shape intersects circle(crossing_guard_radius, centroid(self))) {
					safety <- 1;
					unsafety <- 0;
				}
			}
		}
		
		do update_weather_temp;
		do assess_weather_temp; 
		
		ask drop_pick_location {
				
			dropoff_ts_walking_path <- path_between(walk_road_graph, location, school_linked);
			dropoff_ts_walking_distance <- max(dropoff_ts_walking_path.shape.perimeter, 1);
			dropoff_ts_walking_duration_child <- round(dropoff_ts_walking_distance/child_walking_speed);
			dropoff_ts_walking_duration_adult <- round(dropoff_ts_walking_distance/adult_walking_speed);
			
			st_dropoff_walking_path <- path_between(walk_road_graph, school_linked.location, location);
			st_dropoff_walking_distance <- max(st_dropoff_walking_path.shape.perimeter, 1);
			st_dropoff_walking_duration_child <- round(st_dropoff_walking_distance/child_walking_speed);
			st_dropoff_walking_duration_adult <- round(st_dropoff_walking_distance/adult_walking_speed);
		}
		
		ask wsb_location {
			
			wsb_ts_walking_path <- path_between(walk_road_graph, location, school_linked.location);
			wsb_ts_walking_distance <- max(wsb_ts_walking_path.shape.perimeter, 1);
			wsb_ts_walking_duration <- round(wsb_ts_walking_distance/child_walking_speed);
			
			st_wsb_walking_path <- path_between(walk_road_graph, school_linked.location, location);
			st_wsb_walking_distance <- max(st_wsb_walking_path.shape.perimeter, 1);
			st_wsb_walking_duration <- round(st_wsb_walking_distance/child_walking_speed);
			
		}
		
		ask child {
			
			do generate_paths;
			do calculate_hts_weights;
			do calculate_sth_weights;
			
		}
		
		write "Duration of initialisation: " + (gama.machine_time - init_start_time)/1000 + "s"; //initialisation duration
		bool sound_ok <- play_sound('beep.wav'); //play a beep sound to signify end of initialisation
	}
	
	reflex report_hts_mode_share when: ((current_date.hour) = 8 and (current_date.minute) = 0) {
		
		//Report mode share in console
		
		write "Day: " + current_date.year + "-" + current_date.month + "-" + current_date.day;
 		write "Proportion of driving_hts in total: " + (100*length(child where (each.today_hts_mode = "driving_hts"))/length(child)) with_precision 2;
		write "Proportion of walking_ind_hts in total: " + (100*length(child where (each.today_hts_mode = "walking_ind_hts"))/length(child)) with_precision 2; 
		write "Proportion of walking_wp_hts in total: " + (100*length(child where (each.today_hts_mode = "walking_wp_hts"))/length(child)) with_precision 2;
		write "Proportion of schoolbus_hts in total: " + (100*length(child where (each.today_hts_mode = "schoolbus_hts"))/length(child)) with_precision 2;
		if hybrid_modes_enabled {
			write "Proportion of hybrid_ind_hts in total: " + (100*length(child where (each.today_hts_mode = "hybrid_ind_hts"))/length(child)) with_precision 2;
			write "Proportion of hybrid_wp_hts in total: " + (100*length(child where (each.today_hts_mode = "hybrid_wp_hts"))/length(child)) with_precision 2; 
		}		
		if wsb_hts_enabled {
			write "Proportion of wsb_ind_hts in total: " + (100*length(child where (each.today_hts_mode = "wsb_ind_hts"))/length(child)) with_precision 2;
			write "Proportion of wsb_wp_hts in total: " + (100*length(child where (each.today_hts_mode = "wsb_wp_hts"))/length(child)) with_precision 2;
		}	
		
		//Burnie	
		write "Burnie's weather and temp: " + lga[0].weather + " and " + lga[0].temp;
		write "Proportion of driving_hts in Burnie: " + (100*length(child where (each.today_hts_mode = "driving_hts" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;
		write "Proportion of walking_ind_hts in Burnie: " + (100*length(child where (each.today_hts_mode = "walking_ind_hts" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;		
		write "Proportion of walking_wp_hts in Burnie: " + (100*length(child where (each.today_hts_mode = "walking_wp_hts" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;
		write "Proportion of schoolbus_hts in Burnie: " + (100*length(child where (each.today_hts_mode = "schoolbus_hts" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;
		if hybrid_modes_enabled {
			write "Proportion of hybrid_ind_hts in Burnie: " + (100*length(child where (each.today_hts_mode = "hybrid_ind_hts" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;
			write "Proportion of hybrid_wp_hts in Burnie: " + (100*length(child where (each.today_hts_mode = "hybrid_wp_hts" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;
		}
		if wsb_hts_enabled {
			write "Proportion of wsb_ind_hts in Burnie: " + (100*length(child where (each.today_hts_mode = "wsb_ind_hts" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;
			write "Proportion of wsb_wp_hts in Burnie: " + (100*length(child where (each.today_hts_mode = "wsb_wp_hts" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;
		}
		
		//Circular Head
		write "Circular Head's weather and temp: " + lga[1].weather + " and " + lga[1].temp;
		write "Proportion of driving_hts in Circular Head: " + (100*length(child where (each.today_hts_mode = "driving_hts" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;
		write "Proportion of walking_ind_hts in Circular Head: " + (100*length(child where (each.today_hts_mode = "walking_ind_hts" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;		
		write "Proportion of walking_wp_hts in Circular Head: " + (100*length(child where (each.today_hts_mode = "walking_wp_hts" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;
		write "Proportion of schoolbus_hts in Circular Head: " + (100*length(child where (each.today_hts_mode = "schoolbus_hts" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;
		if hybrid_modes_enabled {
			write "Proportion of hybrid_ind_hts in Circular Head: " + (100*length(child where (each.today_hts_mode = "hybrid_ind_hts" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;
			write "Proportion of hybrid_wp_hts in Circular Head: " + (100*length(child where (each.today_hts_mode = "hybrid_wp_hts" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;
		}
		if wsb_hts_enabled {
			write "Proportion of wsb_ind_hts in Circular Head: " + (100*length(child where (each.today_hts_mode = "wsb_ind_hts" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;
			write "Proportion of wsb_wp_hts in Circular Head: " + (100*length(child where (each.today_hts_mode = "wsb_wp_hts" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;
		}
		
		//Devonport
		write "Devonport's weather and temp: " + lga[2].weather + " and " + lga[2].temp;
		write "Proportion of driving_hts in Devonport: " + (100*length(child where (each.today_hts_mode = "driving_hts" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;
		write "Proportion of walking_ind_hts in Devonport: " + (100*length(child where (each.today_hts_mode = "walking_ind_hts" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;		
		write "Proportion of walking_wp_hts in Devonport: " + (100*length(child where (each.today_hts_mode = "walking_wp_hts" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;
		write "Proportion of schoolbus_hts in Devonport: " + (100*length(child where (each.today_hts_mode = "schoolbus_hts" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;
		if hybrid_modes_enabled {
			write "Proportion of hybrid_ind_hts in Devonport: " + (100*length(child where (each.today_hts_mode = "hybrid_ind_hts" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;
			write "Proportion of hybrid_wp_hts in Devonport: " + (100*length(child where (each.today_hts_mode = "hybrid_wp_hts" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;
		}
		if wsb_hts_enabled {
			write "Proportion of wsb_ind_hts in Devonport: " + (100*length(child where (each.today_hts_mode = "wsb_ind_hts" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;
			write "Proportion of wsb_wp_hts in Devonport: " + (100*length(child where (each.today_hts_mode = "wsb_wp_hts" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;
		}	

	}
	
	reflex save_hts_mode_share when: ((current_date.hour) = 8 and (current_date.minute) = 0) {
		
		//save mode share in text file for analysis
		
		string result <- "Day: " + current_date.year + "-" + current_date.month + "-" + current_date.day + "\n";
		
		if driving_hts_enabled {
			result <- result + "Proportion of driving_hts in total: " + (100 * length(child where (each.today_hts_mode = "driving_hts")) / length(child)) with_precision 2 + "\n";
		}
		
		result <- result + "Proportion of walking_ind_hts in total: " + (100 * length(child where (each.today_hts_mode = "walking_ind_hts")) / length(child)) with_precision 2 + "\n";
		result <- result + "Proportion of walking_wp_hts in total: " + (100 * length(child where (each.today_hts_mode = "walking_wp_hts")) / length(child)) with_precision 2 + "\n";
		result <- result + "Proportion of schoolbus_hts in total: " + (100 * length(child where (each.today_hts_mode = "schoolbus_hts")) / length(child)) with_precision 2 + "\n";
		
		if hybrid_modes_enabled {
			result <- result + "Proportion of hybrid_ind_hts in total: " + (100 * length(child where (each.today_hts_mode = "hybrid_ind_hts")) / length(child)) with_precision 2 + "\n";
			result <- result + "Proportion of hybrid_wp_hts in total: " + (100 * length(child where (each.today_hts_mode = "hybrid_wp_hts")) / length(child)) with_precision 2 + "\n";
		}
		
		if wsb_hts_enabled {
			result <- result + "Proportion of wsb_ind_hts in total: " + (100 * length(child where (each.today_hts_mode = "wsb_ind_hts")) / length(child)) with_precision 2 + "\n";
			result <- result + "Proportion of wsb_wp_hts in total: " + (100 * length(child where (each.today_hts_mode = "wsb_wp_hts")) / length(child)) with_precision 2 + "\n";
		}

		// --------------------
		// Burnie
		// --------------------
		string burnie <- "Burnie's weather and temp: " + lga[0].weather + " and " + lga[0].temp + "\n";
		
		if driving_hts_enabled {
			burnie <- burnie + "Proportion of driving_hts in Burnie: " + (100 * length(child where (each.today_hts_mode = "driving_hts" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
		}
		
		burnie <- burnie + "Proportion of walking_ind_hts in Burnie: " + (100 * length(child where (each.today_hts_mode = "walking_ind_hts" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
		burnie <- burnie + "Proportion of walking_wp_hts in Burnie: " + (100 * length(child where (each.today_hts_mode = "walking_wp_hts" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
		burnie <- burnie + "Proportion of schoolbus_hts in Burnie: " + (100 * length(child where (each.today_hts_mode = "schoolbus_hts" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
		if hybrid_modes_enabled {
			burnie <- burnie + "Proportion of hybrid_ind_hts in Burnie: " + (100 * length(child where (each.today_hts_mode = "hybrid_ind_hts" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
			burnie <- burnie + "Proportion of hybrid_wp_hts in Burnie: " + (100 * length(child where (each.today_hts_mode = "hybrid_wp_hts" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
		}
		if wsb_hts_enabled {
			burnie <- burnie + "Proportion of wsb_ind_hts in Burnie: " + (100 * length(child where (each.today_hts_mode = "wsb_ind_hts" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
			burnie <- burnie + "Proportion of wsb_wp_hts in Burnie: " + (100 * length(child where (each.today_hts_mode = "wsb_wp_hts" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
		}

		// --------------------
		// Circular Head
		// --------------------
		string ch <- "Circular Head's weather and temp: " + lga[1].weather + " and " + lga[1].temp + "\n";
		
		if driving_hts_enabled {
			ch <- ch + "Proportion of driving_hts in Circular Head: " + (100 * length(child where (each.today_hts_mode = "driving_hts" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
		}
		
		ch <- ch + "Proportion of walking_ind_hts in Circular Head: " + (100 * length(child where (each.today_hts_mode = "walking_ind_hts" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
		ch <- ch + "Proportion of walking_wp_hts in Circular Head: " + (100 * length(child where (each.today_hts_mode = "walking_wp_hts" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
		ch <- ch + "Proportion of schoolbus_hts in Circular Head: " + (100 * length(child where (each.today_hts_mode = "schoolbus_hts" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
		if hybrid_modes_enabled {
			ch <- ch + "Proportion of hybrid_ind_hts in Circular Head: " + (100 * length(child where (each.today_hts_mode = "hybrid_ind_hts" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
			ch <- ch + "Proportion of hybrid_wp_hts in Circular Head: " + (100 * length(child where (each.today_hts_mode = "hybrid_wp_hts" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
		}
		if wsb_hts_enabled {
			ch <- ch + "Proportion of wsb_ind_hts in Circular Head: " + (100 * length(child where (each.today_hts_mode = "wsb_ind_hts" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
			ch <- ch + "Proportion of wsb_wp_hts in Circular Head: " + (100 * length(child where (each.today_hts_mode = "wsb_wp_hts" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
		}

		// --------------------
		// Devonport
		// --------------------
		string dev <- "Devonport's weather and temp: " + lga[2].weather + " and " + lga[2].temp + "\n";
		
		if driving_hts_enabled {
			dev <- dev + "Proportion of driving_hts in Devonport: " + (100 * length(child where (each.today_hts_mode = "driving_hts" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
		}
		
		dev <- dev + "Proportion of walking_ind_hts in Devonport: " + (100 * length(child where (each.today_hts_mode = "walking_ind_hts" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
		dev <- dev + "Proportion of walking_wp_hts in Devonport: " + (100 * length(child where (each.today_hts_mode = "walking_wp_hts" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
		dev <- dev + "Proportion of schoolbus_hts in Devonport: " + (100 * length(child where (each.today_hts_mode = "schoolbus_hts" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
		if hybrid_modes_enabled {
			dev <- dev + "Proportion of hybrid_ind_hts in Devonport: " + (100 * length(child where (each.today_hts_mode = "hybrid_ind_hts" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
			dev <- dev + "Proportion of hybrid_wp_hts in Devonport: " + (100 * length(child where (each.today_hts_mode = "hybrid_wp_hts" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
		}
		if wsb_hts_enabled {
			dev <- dev + "Proportion of wsb_ind_hts in Devonport: " + (100 * length(child where (each.today_hts_mode = "wsb_ind_hts" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
			dev <- dev + "Proportion of wsb_wp_hts in Devonport: " + (100 * length(child where (each.today_hts_mode = "wsb_wp_hts" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
		}

		result <- result + burnie + ch + dev;

		save result to: "hts_mode_share.txt" format: "text" rewrite: (cycle = 0)? true : false;
	}
	
	reflex report_sth_mode_share when: ((current_date.hour) = 13 and (current_date.minute) = 0) {
		
		//Report mode share in console
		
		write "Day: " + current_date.year + "-" + current_date.month + "-" + current_date.day;
 		write "Proportion of driving_sth in total: " + (100*length(child where (each.today_sth_mode = "driving_sth"))/length(child)) with_precision 2;
		write "Proportion of walking_ind_sth in total: " + (100*length(child where (each.today_sth_mode = "walking_ind_sth"))/length(child)) with_precision 2; 
		write "Proportion of walking_wp_sth in total: " + (100*length(child where (each.today_sth_mode = "walking_wp_sth"))/length(child)) with_precision 2;
		write "Proportion of schoolbus_sth in total: " + (100*length(child where (each.today_sth_mode = "schoolbus_sth"))/length(child)) with_precision 2;
		if hybrid_modes_enabled {
			write "Proportion of hybrid_ind_sth in total: " + (100*length(child where (each.today_sth_mode = "hybrid_ind_sth"))/length(child)) with_precision 2;
			write "Proportion of hybrid_wp_sth in total: " + (100*length(child where (each.today_sth_mode = "hybrid_wp_sth"))/length(child)) with_precision 2; 
		}		
		if wsb_sth_enabled {
			write "Proportion of wsb_ind_sth in total: " + (100*length(child where (each.today_sth_mode = "wsb_ind_sth"))/length(child)) with_precision 2;
			write "Proportion of wsb_wp_sth in total: " + (100*length(child where (each.today_sth_mode = "wsb_wp_sth"))/length(child)) with_precision 2;
		}	
		
		//Burnie	
		write "Burnie's weather and temp: " + lga[0].weather + " and " + lga[0].temp;
		write "Proportion of driving_sth in Burnie: " + (100*length(child where (each.today_sth_mode = "driving_sth" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;
		write "Proportion of walking_ind_sth in Burnie: " + (100*length(child where (each.today_sth_mode = "walking_ind_sth" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;		
		write "Proportion of walking_wp_sth in Burnie: " + (100*length(child where (each.today_sth_mode = "walking_wp_sth" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;
		write "Proportion of schoolbus_sth in Burnie: " + (100*length(child where (each.today_sth_mode = "schoolbus_sth" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;
		if hybrid_modes_enabled {
			write "Proportion of hybrid_ind_sth in Burnie: " + (100*length(child where (each.today_sth_mode = "hybrid_ind_sth" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;
			write "Proportion of hybrid_wp_sth in Burnie: " + (100*length(child where (each.today_sth_mode = "hybrid_wp_sth" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;
		}
		if wsb_sth_enabled {
			write "Proportion of wsb_ind_sth in Burnie: " + (100*length(child where (each.today_sth_mode = "wsb_ind_sth" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;
			write "Proportion of wsb_wp_sth in Burnie: " + (100*length(child where (each.today_sth_mode = "wsb_wp_sth" and each.lga_live.lga_name = "Burnie"))/length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2;
		}
		
		//Circular Head
		write "Circular Head's weather and temp: " + lga[1].weather + " and " + lga[1].temp;
		write "Proportion of driving_sth in Circular Head: " + (100*length(child where (each.today_sth_mode = "driving_sth" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;
		write "Proportion of walking_ind_sth in Circular Head: " + (100*length(child where (each.today_sth_mode = "walking_ind_sth" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;		
		write "Proportion of walking_wp_sth in Circular Head: " + (100*length(child where (each.today_sth_mode = "walking_wp_sth" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;
		write "Proportion of schoolbus_sth in Circular Head: " + (100*length(child where (each.today_sth_mode = "schoolbus_sth" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;
		if hybrid_modes_enabled {
			write "Proportion of hybrid_ind_sth in Circular Head: " + (100*length(child where (each.today_sth_mode = "hybrid_ind_sth" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;
			write "Proportion of hybrid_wp_sth in Circular Head: " + (100*length(child where (each.today_sth_mode = "hybrid_wp_sth" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;
		}
		if wsb_sth_enabled {
			write "Proportion of wsb_ind_sth in Circular Head: " + (100*length(child where (each.today_sth_mode = "wsb_ind_sth" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;
			write "Proportion of wsb_wp_sth in Circular Head: " + (100*length(child where (each.today_sth_mode = "wsb_wp_sth" and each.lga_live.lga_name = "Circular Head"))/length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2;
		}
		
		//Devonport
		write "Devonport's weather and temp: " + lga[2].weather + " and " + lga[2].temp;
		write "Proportion of driving_sth in Devonport: " + (100*length(child where (each.today_sth_mode = "driving_sth" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;
		write "Proportion of walking_ind_sth in Devonport: " + (100*length(child where (each.today_sth_mode = "walking_ind_sth" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;		
		write "Proportion of walking_wp_sth in Devonport: " + (100*length(child where (each.today_sth_mode = "walking_wp_sth" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;
		write "Proportion of schoolbus_sth in Devonport: " + (100*length(child where (each.today_sth_mode = "schoolbus_sth" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;
		if hybrid_modes_enabled {
			write "Proportion of hybrid_ind_sth in Devonport: " + (100*length(child where (each.today_sth_mode = "hybrid_ind_sth" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;
			write "Proportion of hybrid_wp_sth in Devonport: " + (100*length(child where (each.today_sth_mode = "hybrid_wp_sth" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;
		}
		if wsb_sth_enabled {
			write "Proportion of wsb_ind_sth in Devonport: " + (100*length(child where (each.today_sth_mode = "wsb_ind_sth" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;
			write "Proportion of wsb_wp_sth in Devonport: " + (100*length(child where (each.today_sth_mode = "wsb_wp_sth" and each.lga_live.lga_name = "Devonport"))/length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2;
		}	
	}	
	
	reflex save_sth_mode_share when: ((current_date.hour) = 13 and (current_date.minute) = 0) {
		
		//save mode share in text file for analysis
		
		string result <- "Day: " + current_date.year + "-" + current_date.month + "-" + current_date.day + "\n";
		
		if driving_sth_enabled {
			result <- result + "Proportion of driving_sth in total: " + (100 * length(child where (each.today_sth_mode = "driving_sth")) / length(child)) with_precision 2 + "\n";
		}
		
		result <- result + "Proportion of walking_ind_sth in total: " + (100 * length(child where (each.today_sth_mode = "walking_ind_sth")) / length(child)) with_precision 2 + "\n";
		result <- result + "Proportion of walking_wp_sth in total: " + (100 * length(child where (each.today_sth_mode = "walking_wp_sth")) / length(child)) with_precision 2 + "\n";
		result <- result + "Proportion of schoolbus_sth in total: " + (100 * length(child where (each.today_sth_mode = "schoolbus_sth")) / length(child)) with_precision 2 + "\n";

		if hybrid_modes_enabled {
			result <- result + "Proportion of hybrid_ind_sth in total: " + (100 * length(child where (each.today_sth_mode = "hybrid_ind_sth")) / length(child)) with_precision 2 + "\n";
			result <- result + "Proportion of hybrid_wp_sth in total: " + (100 * length(child where (each.today_sth_mode = "hybrid_wp_sth")) / length(child)) with_precision 2 + "\n";
		}

		if wsb_sth_enabled {
			result <- result + "Proportion of wsb_ind_sth in total: " + (100 * length(child where (each.today_sth_mode = "wsb_ind_sth")) / length(child)) with_precision 2 + "\n";
			result <- result + "Proportion of wsb_wp_sth in total: " + (100 * length(child where (each.today_sth_mode = "wsb_wp_sth")) / length(child)) with_precision 2 + "\n";
		}

		// --------------------
		// Burnie
		// --------------------
		string burnie <- "Burnie's weather and temp: " + lga[0].weather + " and " + lga[0].temp + "\n";
		
		if driving_sth_enabled {
			burnie <- burnie + "Proportion of driving_sth in Burnie: " + (100 * length(child where (each.today_sth_mode = "driving_sth" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
		}
		burnie <- burnie + "Proportion of walking_ind_sth in Burnie: " + (100 * length(child where (each.today_sth_mode = "walking_ind_sth" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
		burnie <- burnie + "Proportion of walking_wp_sth in Burnie: " + (100 * length(child where (each.today_sth_mode = "walking_wp_sth" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
		burnie <- burnie + "Proportion of schoolbus_sth in Burnie: " + (100 * length(child where (each.today_sth_mode = "schoolbus_sth" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
		if hybrid_modes_enabled {
			burnie <- burnie + "Proportion of hybrid_ind_sth in Burnie: " + (100 * length(child where (each.today_sth_mode = "hybrid_ind_sth" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
			burnie <- burnie + "Proportion of hybrid_wp_sth in Burnie: " + (100 * length(child where (each.today_sth_mode = "hybrid_wp_sth" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
		}
		if wsb_sth_enabled {
			burnie <- burnie + "Proportion of wsb_ind_sth in Burnie: " + (100 * length(child where (each.today_sth_mode = "wsb_ind_sth" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
			burnie <- burnie + "Proportion of wsb_wp_sth in Burnie: " + (100 * length(child where (each.today_sth_mode = "wsb_wp_sth" and each.lga_live.lga_name = "Burnie")) / length(child where (each.lga_live.lga_name = "Burnie"))) with_precision 2 + "\n";
		}

		// --------------------
		// Circular Head
		// --------------------
		string ch <- "Circular Head's weather and temp: " + lga[1].weather + " and " + lga[1].temp + "\n";
		
		if driving_sth_enabled {
			ch <- ch + "Proportion of driving_sth in Circular Head: " + (100 * length(child where (each.today_sth_mode = "driving_sth" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
		}
		
		ch <- ch + "Proportion of walking_ind_sth in Circular Head: " + (100 * length(child where (each.today_sth_mode = "walking_ind_sth" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
		ch <- ch + "Proportion of walking_wp_sth in Circular Head: " + (100 * length(child where (each.today_sth_mode = "walking_wp_sth" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
		ch <- ch + "Proportion of schoolbus_sth in Circular Head: " + (100 * length(child where (each.today_sth_mode = "schoolbus_sth" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
		if hybrid_modes_enabled {
			ch <- ch + "Proportion of hybrid_ind_sth in Circular Head: " + (100 * length(child where (each.today_sth_mode = "hybrid_ind_sth" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
			ch <- ch + "Proportion of hybrid_wp_sth in Circular Head: " + (100 * length(child where (each.today_sth_mode = "hybrid_wp_sth" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
		}
		if wsb_sth_enabled {
			ch <- ch + "Proportion of wsb_ind_sth in Circular Head: " + (100 * length(child where (each.today_sth_mode = "wsb_ind_sth" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
			ch <- ch + "Proportion of wsb_wp_sth in Circular Head: " + (100 * length(child where (each.today_sth_mode = "wsb_wp_sth" and each.lga_live.lga_name = "Circular Head")) / length(child where (each.lga_live.lga_name = "Circular Head"))) with_precision 2 + "\n";
		}

		// --------------------
		// Devonport
		// --------------------
		string dev <- "Devonport's weather and temp: " + lga[2].weather + " and " + lga[2].temp + "\n";
		
		if driving_sth_enabled {
			dev <- dev + "Proportion of driving_sth in Devonport: " + (100 * length(child where (each.today_sth_mode = "driving_sth" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
		}
		dev <- dev + "Proportion of walking_ind_sth in Devonport: " + (100 * length(child where (each.today_sth_mode = "walking_ind_sth" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
		dev <- dev + "Proportion of walking_wp_sth in Devonport: " + (100 * length(child where (each.today_sth_mode = "walking_wp_sth" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
		dev <- dev + "Proportion of schoolbus_sth in Devonport: " + (100 * length(child where (each.today_sth_mode = "schoolbus_sth" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
		if hybrid_modes_enabled {
			dev <- dev + "Proportion of hybrid_ind_sth in Devonport: " + (100 * length(child where (each.today_sth_mode = "hybrid_ind_sth" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
			dev <- dev + "Proportion of hybrid_wp_sth in Devonport: " + (100 * length(child where (each.today_sth_mode = "hybrid_wp_sth" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
		}
		if wsb_sth_enabled {
			dev <- dev + "Proportion of wsb_ind_sth in Devonport: " + (100 * length(child where (each.today_sth_mode = "wsb_ind_sth" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
			dev <- dev + "Proportion of wsb_wp_sth in Devonport: " + (100 * length(child where (each.today_sth_mode = "wsb_wp_sth" and each.lga_live.lga_name = "Devonport")) / length(child where (each.lga_live.lga_name = "Devonport"))) with_precision 2 + "\n";
		}

		result <- result + burnie + ch + dev;

		save result to: "sth_mode_share.txt" format: "text" rewrite: (cycle = 0)? true : false;
	}
	
	
	
	reflex daily_midnight_noon_update when: every(720 #cycles) { 
		//update every day at midnight and noon (every 720 minutes = 12 hours) for each LGA
		do update_weather_temp;
		do assess_weather_temp;
		}
	
	reflex end_of_day_update when: 	current_date.hour = 23 and 
									current_date.minute = 58 and
									current_date.second = 0 { 
		//updates at the 23:58 of each day, before child's daily update
		do write_csv;
		
	}
	
	reflex end_of_simulation when: 	current_date.year = 2025 and
									current_date.month = 2 and
									current_date.day = 8 {
										
										do pause;
										bool sound_ok <- play_sound('finish.wav'); //play sound when reaching Day 36
										
									}
	
}

species child skills:[moving] {
	
	/*ATTRIBUTES */
	
	//child aspect
	rgb color <- #yellow;

	//child attribute
	int age min:7 max:12; 
	string sex among:["F", "M", nil];
	int id;
	house home; //an instance of house species
	sa1 sa1_live; //an instance of sa1 species
	lga lga_live; //an instance of lga species
	int waking_hour min:0 max:23;
	int waking_minute min:0 max:59;
	date waking_time;
	date leave_home_time;
	date earliest_leave_home_time;
	date latest_leave_home_time;
	date leave_school_time;
	date earliest_leave_school_time;
	date latest_leave_school_time;
		
	//child hts modes availability
	bool driving_hts_av;
	bool walking_ind_hts_av;
	bool walking_wp_hts_av;
	bool schoolbus_hts_av;
	bool hybrid_ind_hts_av;
	bool hybrid_wp_hts_av;
	bool wsb_ind_hts_av;
	bool wsb_wp_hts_av;
	
	//child sth modes availability
	bool driving_sth_av;
	bool walking_ind_sth_av;
	bool walking_wp_sth_av;
	bool schoolbus_sth_av;
	bool hybrid_ind_sth_av;
	bool hybrid_wp_sth_av;
	bool wsb_ind_sth_av;
	bool wsb_wp_sth_av;	
	
	//parent attributes
	int num_parent min:1 max:2;
	int num_employed_parent min: 0 max:num_parent;
	int parent_work_start_hour min:0 max:23;
	int parent_work_start_minute min:0 max:59;
	int parent_work_end_hour min:0 max:23;
	int parent_work_end_minute min:0 max:59;

	date parent_work_start_time;
	date parent_work_end_time;
	
	int parent_commute_duration min:0; //in minutes, assuming same duration for both journey
	string parent_commute_mode among:[nil, "walking", "driving", "na"];
	
	bool own_car; //car ownership in family
	float daily_family_income; //daily family income
	
	//school-related
	int grade min:1 max:6;
	string school_name;
	school school_attend; //an instance of the school species
	
	//networks
	list<child> neighbourhood; //list of child agents belonging to same neightbourhood (radius of neighbourhood_radius metre)
	list<child> same_school; //list of child agents belonging to the same school
	list<child> same_grade; //list of child agents belonging to the same grade and school

	//commuting-related
	
	string state among:[nil,
						 "at_home", 
						 "at_school",
						 "at_drop_pick_location",
						 "at_wsb_location",
						 "hts",
						 "sth",
						 "ht_drop_pick_location",
						 "st_drop_pick_location",
						 "ht_wsb_location",
						 "st_wsb_location",
						 "drop_pick_location_th",
						 "drop_pick_location_ts",
						 "wsb_location_th",
						 "wsb_location_ts"];
	
	string objective among:[nil,
							 "nil_objective", 
							 "to_school", 
							 "to_home", 
							 "to_drop_pick_location", 
							 "to_wsb_location"];		
	
	point target; //for goto action
	
	//for planning and assessment
	
	drop_pick_location preferred_drop_pick_location;
	wsb_location preferred_wsb_location;
	
	path today_hts_driving_path;
	float today_hts_driving_distance;
	int today_hts_driving_duration; //all durations below are in sec
	int today_hts_schoolbus_duration;
	
	path today_hts_walking_path;
	float today_hts_walking_distance;
	int today_hts_walking_duration_child;
	int today_hts_walking_duration_adult;
	
	path today_sth_driving_path;
	float today_sth_driving_distance;
	int today_sth_driving_duration;
	int today_sth_schoolbus_duration;
	
	path today_sth_walking_path;
	float today_sth_walking_distance;
	int today_sth_walking_duration_adult;
	int today_sth_walking_duration_child;
	
	path today_dropoff_th_driving_path;
	float today_dropoff_th_driving_distance;
	int today_dropoff_th_driving_duration;
	
	path today_st_wsb_path;
	float today_st_wsb_distance;
	int today_st_wsb_duration;
	
	path today_wsb_th_walking_path;
	float today_wsb_th_walking_distance;
	int today_wsb_th_walking_duration;

	path today_wsb_th_driving_path;
	float today_wsb_th_driving_distance;
	int today_wsb_th_driving_duration;
	
	path today_wsb_ts_path;
	float today_wsb_ts_distance;
	int today_wsb_ts_duration;
	
	path today_dropoff_ts_walking_path;
	float today_dropoff_ts_walking_distance;
	int today_dropoff_ts_walking_duration_child;
	int today_dropoff_ts_walking_duration_adult;

	path today_ht_dropoff_driving_path;
	float today_ht_dropoff_driving_distance;
	int today_ht_dropoff_driving_duration;

	path today_st_dropoff_walking_path;
	float today_st_dropoff_walking_distance;
	int today_st_dropoff_walking_duration_adult;
	int today_st_dropoff_walking_duration_child;

	path today_ht_wsb_walking_path;
	float today_ht_wsb_walking_distance;
	int today_ht_wsb_walking_duration;

	path today_ht_wsb_driving_path;
	float today_ht_wsb_driving_distance;
	int today_ht_wsb_driving_duration;
	
	//weighted score for different modes
	
	float total_weighted_fun_driving_hts;
	float total_weighted_aes_driving_hts;
	float total_weighted_unsafe_driving_hts;
	
	float total_weighted_fun_walking_hts;
	float total_weighted_aes_walking_hts;
	float total_weighted_unsafe_walking_hts;
	
	float total_weighted_fun_hybrid_driving_hts;
	float total_weighted_aes_hybrid_driving_hts;
	float total_weighted_unsafe_hybrid_driving_hts;
	
	float total_weighted_fun_hybrid_walking_hts;
	float total_weighted_aes_hybrid_walking_hts;
	float total_weighted_unsafe_hybrid_walking_hts;
	
	float total_weighted_fun_wsb_walking_hts;
	float total_weighted_aes_wsb_walking_hts;
	float total_weighted_unsafe_wsb_walking_hts;
	
	float total_weighted_fun_wsb_driving_hts;
	float total_weighted_aes_wsb_driving_hts;
	float total_weighted_unsafe_wsb_driving_hts;
	
	float total_weighted_fun_wsb_activity_hts;
	float total_weighted_aes_wsb_activity_hts;
	float total_weighted_unsafe_wsb_activity_hts;
	
	float total_weighted_fun_driving_sth;
	float total_weighted_aes_driving_sth;
	float total_weighted_unsafe_driving_sth;
	
	float total_weighted_fun_walking_sth;
	float total_weighted_aes_walking_sth;
	float total_weighted_unsafe_walking_sth;
	
	float total_weighted_fun_hybrid_walking_sth;
	float total_weighted_aes_hybrid_walking_sth;
	float total_weighted_unsafe_hybrid_walking_sth;
	
	float total_weighted_fun_hybrid_driving_sth;
	float total_weighted_aes_hybrid_driving_sth;
	float total_weighted_unsafe_hybrid_driving_sth;
	
	float total_weighted_fun_wsb_activity_sth;
	float total_weighted_aes_wsb_activity_sth;
	float total_weighted_unsafe_wsb_activity_sth;
	
	float total_weighted_fun_wsb_walking_sth;
	float total_weighted_aes_wsb_walking_sth;
	float total_weighted_unsafe_wsb_walking_sth;

	float total_weighted_fun_wsb_driving_sth;
	float total_weighted_aes_wsb_driving_sth;
	float total_weighted_unsafe_wsb_driving_sth;
	
	//maps for ranking and comparing scores
		
	map<string, float> hts_mode_b_score <- [];
	map<string, float> hts_mode_c_score <- [];
	map<string, float> hts_mode_b_score_sorted <- [];
	map<string, float> hts_mode_c_score_sorted <- [];
	map<string, int>   hts_b_score_ranked <- [];
	map<string, int>   hts_c_score_ranked <- [];
	map<string, int>   hts_rank_combined <- [];
	map <string, int>  hts_max_rank <- [];
	
	map<string, float> sth_mode_b_score <- [];
	map<string, float> sth_mode_c_score <- [];
	map<string, float> sth_mode_b_score_sorted <- [];
	map<string, float> sth_mode_c_score_sorted <- [];
	map<string, int>   sth_b_score_ranked <- [];
	map<string, int>   sth_c_score_ranked <- [];
	map<string, int>   sth_rank_combined <- [];
	map <string, int>  sth_max_rank <- [];
	
	//child hts modes for today and yesterday
	
	string today_hts_mode among:[nil, 
								  "driving_hts", 
								  "walking_ind_hts",  
								  "walking_wp_hts", 
								  "schoolbus_hts", 
								  "hybrid_ind_hts", 
								  "hybrid_wp_hts",
								  "wsb_ind_hts",
								  "wsb_wp_hts"];
								  
	string yesterday_hts_mode among:[nil, 
								      "driving_hts", 
								      "walking_ind_hts", 
								      "walking_wp_hts", 
								      "schoolbus_hts", 
								      "hybrid_ind_hts", 
								      "hybrid_wp_hts",
								      "wsb_ind_hts",
								      "wsb_wp_hts"];
								      
	bool wsb_hts_last_time; //need to turn back to false if not attend current WSB
	bool wsb_sth_last_time; //need to turn back to false if not attend current WSB
	
	//child sth modes for today and yesterday

	string today_sth_mode among:[nil, 
								  "driving_sth", 
								  "walking_ind_sth",  
								  "walking_wp_sth", 
								  "schoolbus_sth", 
								  "hybrid_ind_sth", 
								  "hybrid_wp_sth",
								  "wsb_ind_sth",
								  "wsb_wp_sth"];
								  
	string yesterday_sth_mode among:[nil, 
								      "driving_sth", 
								      "walking_ind_sth", 
								      "walking_wp_sth", 
								      "schoolbus_sth", 
								      "hybrid_ind_sth", 
								      "hybrid_wp_sth",
								  	  "wsb_ind_sth",
								  	  "wsb_wp_sth"];
	
	//numbers encountered during hts journey today
	
	map <string, list<child>> list_enc_hts_today; //for storing list of child(ren) encountered
	
	int num_enc_driving_hts_today;
	int num_enc_total_hts_today;
	int	num_enc_walking_ind_hts_today;
	int	num_enc_walking_wp_hts_today;
	int num_enc_hybrid_ind_walking_hts_today;
	int num_enc_hybrid_wp_walking_hts_today;
	int	num_enc_hybrid_ind_driving_hts_today;
	int num_enc_hybrid_wp_driving_hts_today;
	int num_enc_hybrid_ind_hts_today;
	int num_enc_hybrid_wp_hts_today;
	
	//numbers encountered during hts journey yesterday	
	
	int num_enc_driving_hts_yesterday;
	int num_enc_total_hts_yesterday;
	int num_enc_walking_ind_hts_yesterday;
	int num_enc_walking_wp_hts_yesterday;
	int num_enc_hybrid_ind_walking_hts_yesterday;
	int num_enc_hybrid_wp_walking_hts_yesterday;
	int num_enc_hybrid_ind_driving_hts_yesterday;
	int num_enc_hybrid_wp_driving_hts_yesterday;
	int num_enc_hybrid_ind_hts_yesterday;
	int num_enc_hybrid_wp_hts_yesterday;
	
	//numbers encountered during sth journey today

	map <string, list<child>> list_enc_sth_today; //for storing list of child(ren) encountered
	
	int num_enc_driving_sth_today;
	int num_enc_total_sth_today;
	int num_enc_walking_ind_sth_today;
	int num_enc_walking_wp_sth_today;
	int num_enc_hybrid_ind_walking_sth_today;
	int num_enc_hybrid_wp_walking_sth_today;
	int num_enc_hybrid_ind_driving_sth_today;
	int num_enc_hybrid_wp_driving_sth_today;
	int num_enc_hybrid_ind_sth_today;
	int num_enc_hybrid_wp_sth_today;
	
	//numbers encountered during sth journey yesterday
	
	int num_enc_driving_sth_yesterday;
	int num_enc_total_sth_yesterday;
	int num_enc_walking_ind_sth_yesterday;
	int num_enc_walking_wp_sth_yesterday;
	int num_enc_hybrid_ind_walking_sth_yesterday;
	int num_enc_hybrid_wp_walking_sth_yesterday;
	int num_enc_hybrid_ind_driving_sth_yesterday;
	int num_enc_hybrid_wp_driving_sth_yesterday;
	int num_enc_hybrid_ind_sth_yesterday;
	int num_enc_hybrid_wp_sth_yesterday;
	
	//factors for hts mode selection
	
	float car_road_fun_driving_hts;
	float car_road_aes_driving_hts;
	float grade_pref_driving_hts;
	float neigh_pref_driving_hts;
	float prop_encounter_driving_hts;
	int weather_am_good;
	int temp_am_good;
	int yesterday_driving_hts;
	
	float car_road_unsafe_driving_hts;
	float yesterday_congestion_hts;
	float duration_driving_hts;
	float cost_driving_hts;
	int weather_am_bad;
	int temp_am_bad;
	
	float walk_road_fun_walking_hts;
	float walk_road_aes_walking_hts;
	float grade_pref_walking_hts;
	float neigh_pref_walking_hts;
	float prop_encounter_walking_hts;
	int yesterday_walking_ind_hts;
	
	float walk_road_unsafe_walking_hts;
	float duration_walking_hts;
	float cost_walking_ind_hts;
	
	int yesterday_walking_wp_hts;
	
	float cost_walking_wp_hts;
	
	float grade_pref_schoolbus_hts;
	float neigh_pref_schoolbus_hts;
	float prop_schoolbus_hts;
	int yesterday_schoolbus_hts;

	float duration_schoolbus_hts;
	float cost_schoolbus_hts;
	float road_fun_hybrid_hts;
	float road_aes_hybrid_hts;
	float grade_pref_hybrid_hts;
	float neigh_pref_hybrid_hts;
	float prop_hybrid_hts;
	int yesterday_hybrid_wsb_ind_hts;
	float road_hybrid_hts;
	float duration_hybrid_hts;
	float cost_hybrid_hts;
	int yesterday_hybrid_wsb_wp_hts;
	float road_unsafe_hybrid_hts;
	float road_fun_wsb_ind_hts;
	float road_aes_wsb_ind_hts;
	float grade_pref_wsb_hts;
	float neigh_pref_wsb_hts;
	float prop_wsb_hts;
	int lasttime_wsb_hts;
	float road_unsafe_wsb_ind_hts;
	float duration_wsb_ind_hts;
	float cost_wsb_ind_hts;
	float road_fun_wsb_wp_hts;
	float road_aes_wsb_wp_hts;
	float road_unsafe_wsb_wp_hts;
	float duration_wsb_wp_hts;
	float cost_wsb_wp_hts;

	//factors for sth mode selection
	
	float car_road_fun_driving_sth;
	float car_road_aes_driving_sth;
	float grade_pref_driving_sth;
	float neigh_pref_driving_sth;
	float prop_encounter_driving_sth;
	int weather_pm_good;
	int temp_pm_good;
	int yesterday_driving_sth;
	float car_road_unsafe_driving_sth;
	float yesterday_congestion_sth;
	float duration_driving_sth;
	float cost_driving_sth;
	int weather_pm_bad;
	int temp_pm_bad;
	float walk_road_fun_walking_sth;
	float walk_road_aes_walking_sth;
	float grade_pref_walking_sth;
	float neigh_pref_walking_sth;
	float prop_encounter_walking_sth;
	int yesterday_walking_ind_sth;
	float walk_road_unsafe_walking_sth;
	float duration_walking_sth;
	float cost_walking_ind_sth;
	int yesterday_walking_wp_sth;
	float cost_walking_wp_sth;

	float grade_pref_schoolbus_sth;
	float neigh_pref_schoolbus_sth;
	float prop_schoolbus_sth;
	int yesterday_schoolbus_sth;
	float duration_schoolbus_sth;
	float cost_schoolbus_sth;
	float road_fun_hybrid_sth;
	float road_aes_hybrid_sth;
	float grade_pref_hybrid_sth;
	float neigh_pref_hybrid_sth;
	float prop_hybrid_sth;
	int yesterday_hybrid_wsb_ind_sth;
	float road_hybrid_sth;
	float duration_hybrid_sth;
	float cost_hybrid_sth;
	int yesterday_hybrid_wsb_wp_sth;
	float road_unsafe_hybrid_sth;
	float road_fun_wsb_ind_sth;
	float road_aes_wsb_ind_sth;
	float grade_pref_wsb_sth;
	float neigh_pref_wsb_sth;
	float prop_wsb_sth;
	int lasttime_wsb_sth;
	float road_unsafe_wsb_ind_sth;
	float duration_wsb_ind_sth;
	float cost_wsb_ind_sth;
	float road_fun_wsb_wp_sth;
	float road_aes_wsb_wp_sth;
	float road_unsafe_wsb_wp_sth;
	float duration_wsb_wp_sth;
	float cost_wsb_wp_sth;
	
	/*ACTIONS */
	
	action disable_all_mode_availability { 
	//Change all mode availability to false; to be run once at the beginning of each day
	
		driving_hts_av <- false;
		walking_ind_hts_av <- false;
		walking_wp_hts_av <- false;
		schoolbus_hts_av <- false;
		hybrid_ind_hts_av <- false;
		hybrid_wp_hts_av <- false;
		wsb_ind_hts_av <- false; 
		wsb_wp_hts_av <- false;
	
		driving_sth_av <- false;
		walking_ind_sth_av <- false;
		walking_wp_sth_av <- false;
		schoolbus_sth_av <- false;
		hybrid_ind_sth_av <- false;
		hybrid_wp_sth_av <- false;
		wsb_ind_sth_av <- false;
		wsb_wp_sth_av <- false;
			
	}

	action disable_leave_time {
	//convert all earliest and latest leave home and school time to nil; to be run at the beginning of each day
		earliest_leave_home_time <- nil;
		latest_leave_home_time <- nil;
		earliest_leave_school_time <- nil;
		latest_leave_school_time <- nil;
	}
	
	action update_time {
	//Convert hour and minutes to datetime for today; to be run once at the beginning of each day
	
		parent_work_start_time <-  date([current_date.year, 
									  current_date.month, 
									  current_date.day,
									  parent_work_start_hour, 
									  parent_work_start_minute, 
									  0]);
									  
		parent_work_end_time <- 	date([current_date.year, 
									current_date.month, 
									current_date.day, 
									parent_work_end_hour, 
									parent_work_end_minute, 
									0]);
									
		waking_time <- date([current_date.year, 
							   current_date.month, 
							   current_date.day, 
							   waking_hour, 
							   waking_minute, 
							   0]);
									  
	}
	
	action generate_paths {
		
		//Purpose of this action is to pre-generate the paths between different locations and generate different
		//variables for mode choice decisions
		
		//hts paths
		
		today_hts_driving_path <- path_between(car_road_graph, centroid(home), centroid(school_attend));
		today_hts_driving_distance <- max(today_hts_driving_path.shape.perimeter, 1);
		today_hts_driving_duration <- round(today_hts_driving_distance/car_speed);
		today_hts_schoolbus_duration <- round(today_hts_driving_distance/schoolbus_speed);		
		
		today_hts_walking_path <- path_between(walk_road_graph, centroid(home), centroid(school_attend));
		today_hts_walking_distance <- max(today_hts_walking_path.shape.perimeter, 1);
		today_hts_walking_duration_child <- round(today_hts_walking_distance/child_walking_speed);
		today_hts_walking_duration_adult <- round(today_hts_walking_distance/adult_walking_speed);
		
		today_ht_dropoff_driving_path <- path_between(car_road_graph, centroid(home), centroid(preferred_drop_pick_location));
		today_ht_dropoff_driving_distance <- max(today_ht_dropoff_driving_path.shape.perimeter, 1);
		today_ht_dropoff_driving_duration <- round(today_ht_dropoff_driving_distance/car_speed);
						
		today_dropoff_ts_walking_path <- preferred_drop_pick_location.dropoff_ts_walking_path;
		today_dropoff_ts_walking_distance <- preferred_drop_pick_location.dropoff_ts_walking_distance;
		today_dropoff_ts_walking_duration_child <- preferred_drop_pick_location.dropoff_ts_walking_duration_child;				
		today_dropoff_ts_walking_duration_adult <- preferred_drop_pick_location.dropoff_ts_walking_duration_adult;
		
		today_ht_wsb_walking_path <- path_between(walk_road_graph, centroid(home), centroid(preferred_wsb_location));
		today_ht_wsb_walking_distance <- max(today_ht_wsb_walking_path.shape.perimeter, 1);
		today_ht_wsb_walking_duration <- round(today_ht_wsb_walking_distance/child_walking_speed);
		
		today_ht_wsb_driving_path <- path_between(car_road_graph, centroid(home), centroid(preferred_wsb_location));
		today_ht_wsb_driving_distance <- max(today_ht_wsb_driving_path.shape.perimeter, 1);
		today_ht_wsb_driving_duration <- round(today_ht_wsb_driving_distance/car_speed);
		
		today_wsb_ts_path <- preferred_wsb_location.wsb_ts_walking_path;
		today_wsb_ts_distance <- preferred_wsb_location.wsb_ts_walking_distance;
		today_wsb_ts_duration <- preferred_wsb_location.wsb_ts_walking_duration;
		
		//sth paths
		
		today_sth_driving_path <- path_between(car_road_graph, centroid(school_attend), centroid(home));
		today_sth_driving_distance <- max(today_sth_driving_path.shape.perimeter, 1);
		today_sth_driving_duration <- round(today_sth_driving_distance/car_speed);
		today_sth_schoolbus_duration <- round(today_sth_driving_distance/schoolbus_speed);				
		
		today_sth_walking_path <- path_between(walk_road_graph, centroid(school_attend), centroid(home));
		today_sth_walking_distance <- max(today_sth_walking_path.shape.perimeter, 1);
		today_sth_walking_duration_child <- round(today_sth_walking_distance/child_walking_speed);
		today_sth_walking_duration_adult <- round(today_sth_walking_distance/adult_walking_speed);
		
		today_st_dropoff_walking_path <- preferred_drop_pick_location.st_dropoff_walking_path;
		today_st_dropoff_walking_distance <- preferred_drop_pick_location.st_dropoff_walking_distance;
		today_st_dropoff_walking_duration_child <- preferred_drop_pick_location.st_dropoff_walking_duration_child;
		today_st_dropoff_walking_duration_adult <- preferred_drop_pick_location.st_dropoff_walking_duration_adult;		
		
		today_dropoff_th_driving_path <- path_between(car_road_graph, centroid(preferred_drop_pick_location), centroid(home));
		today_dropoff_th_driving_distance <- max(today_dropoff_th_driving_path.shape.perimeter, 1);
		today_dropoff_th_driving_duration <- round(today_dropoff_th_driving_distance/car_speed);
		
		today_st_wsb_path <- preferred_wsb_location.st_wsb_walking_path;
		today_st_wsb_distance <- preferred_wsb_location.st_wsb_walking_distance;
		today_st_wsb_duration <- preferred_wsb_location.st_wsb_walking_duration;
		
		today_wsb_th_walking_path <- path_between(walk_road_graph, centroid(preferred_wsb_location), centroid(home));
		today_wsb_th_walking_distance <- max(today_wsb_th_walking_path.shape.perimeter, 1);
		today_wsb_th_walking_duration <- round(today_wsb_th_walking_distance/child_walking_speed);
		
		today_wsb_th_driving_path <- path_between(car_road_graph, centroid(preferred_wsb_location), centroid(home));
		today_wsb_th_driving_distance <- max(today_wsb_th_driving_path.shape.perimeter, 1);
		today_wsb_th_driving_duration <- round(today_wsb_th_driving_distance/car_speed);		
		
	}
	
	action assess_hts_mode_availability {
		
		//driving_hts
		if (own_car = true) and (driving_hts_enabled = true) and
	   	(
	      	(num_employed_parent < num_parent) or 
			(
         		(school_attend.opening_time <= (parent_work_start_time minus_minutes parent_commute_duration)) and
         		(
         		 	(waking_time add_minutes morning_prep_duration) <= 
         		 	(parent_work_start_time minus_minutes parent_commute_duration minus_seconds today_hts_driving_duration)
         		)
      		)
   	   	) 	{
				driving_hts_av <- true;
			} else {
				driving_hts_av <- false;
			}
		
		//walking_ind_hts
		if (school_attend.starting_time minus_seconds 
				today_hts_walking_duration_child) >= 
					(waking_time add_minutes morning_prep_duration) {
			walking_ind_hts_av <- true;
		} else {
			walking_ind_hts_av <- false;
		}
		
		//walking_wp_hts
		if (num_employed_parent < num_parent) or
		   (
		   		(parent_commute_mode = "driving") and
		   		(school_attend.opening_time <= 
		   			parent_work_start_time minus_minutes 
		   				parent_commute_duration minus_seconds 
		   					today_sth_walking_duration_adult
		   		) and
		   		(waking_time add_minutes 
		   			morning_prep_duration <= 
		   				parent_work_start_time minus_minutes 
		   					parent_commute_duration minus_seconds 
		   						today_sth_walking_duration_adult minus_seconds
		   							today_hts_walking_duration_child
		   		)
		   ) or
		   (
		   		(parent_commute_mode = "walking") and
		   		(school_attend.opening_time <=
		   			parent_work_start_time minus_minutes 
		   				parent_commute_duration
		   		) and
		   		(waking_time add_minutes 
		   			morning_prep_duration <= 
		   				parent_work_start_time minus_minutes 
		   					parent_commute_duration minus_seconds 
		   						today_hts_walking_duration_child
		   		)
		   		
		   ){
		   		walking_wp_hts_av <- true;
		   } else {
		   		walking_wp_hts_av <- false;
		   }
		
		//schoolbus_hts
		if (school_attend.schoolbus_hts_arrival_time minus_seconds 
				today_hts_schoolbus_duration) >= 
					(waking_time add_minutes 
		   				morning_prep_duration) {
		   					schoolbus_hts_av <- true;
		   				} else {
		   					schoolbus_hts_av <- false;
		   				}
		
		//hybrid_ind_hts
		if 	(hybrid_modes_enabled = true) and
			(own_car = true) and
			(
				(num_employed_parent < num_parent) or
				(
					(school_attend.opening_time <= parent_work_start_time minus_minutes 
						parent_commute_duration minus_seconds
							today_dropoff_ts_walking_duration_child
					) and
					(waking_time add_minutes 
		   				morning_prep_duration <= 
		   					parent_work_start_time minus_minutes 
		   						parent_commute_duration minus_seconds
		   							today_ht_dropoff_driving_duration
					)
				)
			) {
				hybrid_ind_hts_av <- true;
			} else {
				hybrid_ind_hts_av <- false;
			}
		
		//hybrid_wp_hts
		if 	(hybrid_modes_enabled = true) and
			(own_car = true) and
			(
				(num_employed_parent < num_parent) or
				(
					(school_attend.opening_time <= parent_work_start_time minus_minutes 
						parent_commute_duration minus_seconds
							today_st_dropoff_walking_duration_adult
					) and
					(waking_time add_minutes 
		   				morning_prep_duration <= 
		   					parent_work_start_time minus_minutes 
		   						parent_commute_duration minus_seconds
		   							today_st_dropoff_walking_duration_adult minus_seconds
		   								today_ht_dropoff_driving_duration
					)
				)
			) {
				hybrid_wp_hts_av <- true;
			} else {
				hybrid_wp_hts_av <- false;
			}
		
		//wsb_ind_hts
		if 	(school_attend.wsb_hts_today = true) and
			(school_attend.wsb_gathering_time minus_seconds 
				today_ht_wsb_walking_duration) > 
				(waking_time add_minutes 
		   				morning_prep_duration) {
		   					wsb_ind_hts_av <- true;
		   				} else {
		   					wsb_ind_hts_av <- false;
		   				}
		   				
		//wsb_wp_hts
		if 	(school_attend.wsb_hts_today = true) and
			(own_car = true) and
			(
				(num_employed_parent < num_parent) or
				(
					(parent_work_start_time minus_minutes 
		   				parent_commute_duration <=
		   					school_attend.wsb_gathering_time) and
					(waking_time add_minutes 
		   				morning_prep_duration <=
		   					parent_work_start_time minus_minutes 
		   						parent_commute_duration minus_seconds
		   							today_ht_wsb_driving_duration)
				)
			) {
				wsb_wp_hts_av <- true;
		   		} else {
		   		wsb_wp_hts_av <- false;
				
			}	
	}

	action assess_sth_mode_availability {

		//driving_sth
		if 	(own_car = true) and (driving_sth_enabled = true) and
			(
				(num_employed_parent < num_parent) or
				(parent_work_end_time add_minutes 
		   				parent_commute_duration <=
		   					school_attend.closing_time)
			) {
				driving_sth_av <- true;
			} else {
				driving_sth_av <- false;
			}						
		
		//walking_ind_sth
		walking_ind_sth_av <- true; //always available
		
		//walking_wp_sth
		if 	(num_employed_parent < num_parent) or
			(
				(parent_commute_mode = "driving" and
					parent_work_end_time add_minutes 
		   				parent_commute_duration add_seconds
		   					today_hts_walking_duration_adult <=
		   						school_attend.closing_time) or
				(parent_commute_mode = "walking" and
					parent_work_end_time add_minutes 
		   				parent_commute_duration <=
		   					school_attend.closing_time)
			) {
				walking_wp_sth_av <- true;
			} else {
				walking_wp_sth_av <- false;
			}
		
		//schoolbus_sth
		schoolbus_sth_av <- true;
		
		//hybrid_ind_sth
		if	(hybrid_modes_enabled = true) and
			(own_car = true) and
			(parent_commute_mode = "driving") and
			(
				(num_employed_parent < num_parent) or
				(parent_work_end_time add_minutes 
		   				parent_commute_duration <=
		   					school_attend.closing_time add_seconds
		   						today_st_dropoff_walking_duration_child)
			) {
				hybrid_ind_sth_av <- true;
			} else {
				hybrid_ind_sth_av <- false;
			}
		
		//hybrid_wp_sth
		if	(hybrid_modes_enabled = true) and
			(own_car = true) and
			(parent_commute_mode = "driving") and
			(
				(num_employed_parent < num_parent) or
				(parent_work_end_time add_minutes 
		   				parent_commute_duration add_seconds 
		   					today_dropoff_ts_walking_duration_adult <=
		   					school_attend.closing_time)
			) {
				hybrid_wp_sth_av <- true;
			} else {
				hybrid_wp_sth_av <- false;
			}
		
		//wsb_ind_sth
		if (school_attend.wsb_sth_today = true) {
			wsb_ind_sth_av <- true;
		} else {
			wsb_ind_sth_av <- false;
		}
		
		//wsb_wp_sth
		if 	(school_attend.wsb_sth_today = true) and
			(own_car = true) and
			(
				(num_employed_parent < num_parent) or
				(parent_work_end_time add_minutes 
		   				parent_commute_duration <= 
		   					school_attend.wsb_dispersal_time)
			) {
				wsb_wp_sth_av <- true;
			} else {
				wsb_wp_sth_av <- false;
			}
	}

	action calculate_hts_weights {
		
		// hts 
		
		// driving_hts
		
		total_weighted_fun_driving_hts <- 0;
		total_weighted_aes_driving_hts <- 0;
		total_weighted_unsafe_driving_hts <- 0;
		
		loop segment over: today_hts_driving_path.segments {
			
			/* The path does not perfectly align with the road geometry.  
 			* Relying solely on overlaps() or intersects() may result in missing some road segments.  
 			*  
 			* To address this, a 5-metre buffer zone is created around each segment to ensure coverage.  
 			*  
 			* Additionally, both overlaps() and intersects() may return multiple matches per segment.  
 			* To determine the best match, the intersection() function is used to compare overlap lengths,  
 			* selecting the longest one as the best match.  
 			*/
			
			list<cleaned_car_road> matched_road <- cleaned_car_road overlapping (segment + 5); //create a 5-metre buffer around segment
			
			//write "Child " + index + " matched_road is: " + (matched_road);
			
			cleaned_car_road best_match <- nil;
			 
			if (length(matched_road) > 0) {
				
				float max_overlap <- -1;
								
				loop road over: matched_road {
            		geometry intersection_geom <- inter(road, (segment + 5));
            		
            		//write "Child " + index + " intersection_geom is: " + intersection_geom;
            		
            		if intersection_geom != nil {
            		
            			float overlap <- intersection_geom.perimeter;  // approximate overlap length

            			if (overlap > max_overlap) {
                			max_overlap <- overlap;
                			best_match <- road;
            			}
            		}
       			}	
			}
			
			if (best_match != nil) {
			//extract the fun, aes, and unsafe value from the matched cleaned_car_road agent
				float fun_value <- best_match.fun;
				float aes_value <- best_match.aesthetics;
				float unsafe_value <- best_match.unsafety;
				float length_value <- segment.perimeter;
				
				total_weighted_fun_driving_hts <- total_weighted_fun_driving_hts + (fun_value * length_value);
				total_weighted_aes_driving_hts <- total_weighted_aes_driving_hts + (aes_value * length_value);
				total_weighted_unsafe_driving_hts <- total_weighted_unsafe_driving_hts + (unsafe_value * length_value);
			}
		}
		
		// walking_hts
		
		total_weighted_fun_walking_hts <- 0;
		total_weighted_aes_walking_hts <- 0;
		total_weighted_unsafe_walking_hts <- 0;
		
		loop segment over: today_hts_walking_path.segments {
			
			list<cleaned_walk_road> matched_road <- cleaned_walk_road overlapping (segment + 5); //create a 5-metre buffer around segment
			
			cleaned_walk_road best_match <- nil;
			 
			if (length(matched_road) > 0) {
				
				float max_overlap <- -1;
								
				loop road over: matched_road {
            		geometry intersection_geom <- inter(road, (segment + 5));
            		
            		if intersection_geom != nil {
            		 
            			float overlap <- intersection_geom.perimeter;  // Approximate overlap length

            			if (overlap > max_overlap) {
                			max_overlap <- overlap;
                			best_match <- road;
            			}	
            		}	
       			}
			}

			if (best_match != nil) {
			//extract the fun, aes, and unsafe value from the matched cleaned_car_road agent
				float fun_value <- best_match.fun;
				float aes_value <- best_match.aesthetics;
				float unsafe_value <- best_match.unsafety;
				float length_value <- segment.perimeter;
			
				total_weighted_fun_walking_hts <- total_weighted_fun_walking_hts + (fun_value * length_value);
				total_weighted_aes_walking_hts <- total_weighted_aes_walking_hts + (aes_value * length_value);
				total_weighted_unsafe_walking_hts <- total_weighted_unsafe_walking_hts + (unsafe_value * length_value);
			}
		}				
		
		// hybrid hts
		
		total_weighted_fun_hybrid_driving_hts <- 0;
		total_weighted_aes_hybrid_driving_hts <- 0;
		total_weighted_unsafe_hybrid_driving_hts <- 0;
		
		loop segment over: today_ht_dropoff_driving_path.segments {
					
			list<cleaned_car_road> matched_road <- cleaned_car_road overlapping (segment + 5); //create a 5-metre buffer around segment
			
			cleaned_car_road best_match <- nil;
			 
			if (length(matched_road) > 0) {
				
				float max_overlap <- -1;
								
				loop road over: matched_road {
            		geometry intersection_geom <- inter(road, (segment + 5));
            		
            		if intersection_geom != nil {
            		 
            			float overlap <- intersection_geom.perimeter;  // Approximate overlap length

            			if (overlap > max_overlap) {
                			max_overlap <- overlap;
                			best_match <- road;
            			}	
            		}	
       			}	
			}
			
			if (best_match != nil) {
			//extract the fun, aes, and unsafe value from the matched cleaned_car_road agent
				float fun_value <- best_match.fun;
				float aes_value <- best_match.aesthetics;
				float unsafe_value <- best_match.unsafety;
				float length_value <- segment.perimeter;
				
				total_weighted_fun_hybrid_driving_hts <- total_weighted_fun_hybrid_driving_hts + (fun_value * length_value);
				total_weighted_aes_hybrid_driving_hts <- total_weighted_aes_hybrid_driving_hts + (aes_value * length_value);
				total_weighted_unsafe_hybrid_driving_hts <- total_weighted_unsafe_hybrid_driving_hts + (unsafe_value * length_value);
				//total_length_hybrid_driving <- total_length_hybrid_driving + length_value;
			}
		}	
		
		total_weighted_fun_hybrid_walking_hts <- 0;
		total_weighted_aes_hybrid_walking_hts <- 0;
		total_weighted_unsafe_hybrid_walking_hts <- 0;
		
		loop segment over: today_dropoff_ts_walking_path.segments {
					
			list<cleaned_walk_road> matched_road <- cleaned_walk_road overlapping (segment + 5); //create a 5-metre buffer around segment
			
			cleaned_walk_road best_match <- nil;
			 
			if (length(matched_road) > 0) {
				
				float max_overlap <- -1;
								
				loop road over: matched_road {
            		geometry intersection_geom <- inter(road, (segment + 5));
					
					if intersection_geom != nil {
					            		 
            			float overlap <- intersection_geom.perimeter;  // Approximate overlap length

            			if (overlap > max_overlap) {
                			max_overlap <- overlap;
                			best_match <- road;
            			}	
            		}	
       			}
			}
			
			//write "best match is: " + best_match;
			
			if (best_match != nil) {
			//extract the fun, aes, and unsafe value from the matched cleaned_car_road agent
				float fun_value <- best_match.fun;
				float aes_value <- best_match.aesthetics;
				float unsafe_value <- best_match.unsafety;
				float length_value <- segment.perimeter;
				
				total_weighted_fun_hybrid_walking_hts <- total_weighted_fun_hybrid_walking_hts + (fun_value * length_value);
				total_weighted_aes_hybrid_walking_hts <- total_weighted_aes_hybrid_walking_hts + (aes_value * length_value);
				total_weighted_unsafe_hybrid_walking_hts <- total_weighted_unsafe_hybrid_walking_hts + (unsafe_value * length_value);
			}
		}	
					
		// wsb hts
		
		total_weighted_fun_wsb_walking_hts <- 0;
		total_weighted_aes_wsb_walking_hts <- 0;
		total_weighted_unsafe_wsb_walking_hts <- 0;
		
		loop segment over: today_ht_wsb_walking_path.segments {
					
			list<cleaned_walk_road> matched_road <- cleaned_walk_road overlapping (segment + 5); //create a 5-metre buffer around segment
			
			cleaned_walk_road best_match <- nil;
			 
			if (length(matched_road) > 0) {
				
				float max_overlap <- -1;
								
				loop road over: matched_road {
            		geometry intersection_geom <- inter(road, (segment + 5));
            		
            		if intersection_geom != nil {
            		
            			float overlap <- intersection_geom.perimeter;  // Approximate overlap length

            			if (overlap > max_overlap) {
                			max_overlap <- overlap;
                			best_match <- road;
            			}
            		}	
       			}
			}
			
			if (best_match != nil) {
			//extract the fun, aes, and unsafe value from the matched cleaned_car_road agent
				float fun_value <- best_match.fun;
				float aes_value <- best_match.aesthetics;
				float unsafe_value <- best_match.unsafety;
				float length_value <- segment.perimeter;
				
				total_weighted_fun_wsb_walking_hts <- total_weighted_fun_wsb_walking_hts + (fun_value * length_value);
				total_weighted_aes_wsb_walking_hts <- total_weighted_aes_wsb_walking_hts + (aes_value * length_value);
				total_weighted_unsafe_wsb_walking_hts <- total_weighted_unsafe_wsb_walking_hts + (unsafe_value * length_value);
			}
		}	
				
		total_weighted_fun_wsb_driving_hts <- 0;
		total_weighted_aes_wsb_driving_hts <- 0;
		total_weighted_unsafe_wsb_driving_hts <- 0;		
		
		loop segment over: today_ht_wsb_driving_path.segments {		
					
			list<cleaned_car_road> matched_road <- cleaned_car_road overlapping (segment + 5); //create a 5-metre buffer around segment
			
			cleaned_car_road best_match <- nil;
			 
			if (length(matched_road) > 0) {
				
				float max_overlap <- -1;
								
				loop road over: matched_road {
            		geometry intersection_geom <- inter(road, (segment + 5));
            		
            		if intersection_geom != nil {
            		 
            			float overlap <- intersection_geom.perimeter;  // Approximate overlap length

            			if (overlap > max_overlap) {
                			max_overlap <- overlap;
                			best_match <- road;
            			}
            		}	
       			}
			}
			
			//write "best match is: " + best_match;
			
			if (best_match != nil) {
			//extract the fun, aes, and unsafe value from the matched cleaned_car_road agent
				float fun_value <- best_match.fun;
				float aes_value <- best_match.aesthetics;
				float unsafe_value <- best_match.unsafety;
				float length_value <- segment.perimeter;
				
				total_weighted_fun_wsb_driving_hts <- total_weighted_fun_wsb_driving_hts + (fun_value * length_value);
				total_weighted_aes_wsb_driving_hts <- total_weighted_aes_wsb_driving_hts + (aes_value * length_value);
				total_weighted_unsafe_wsb_driving_hts <- total_weighted_unsafe_wsb_driving_hts + (unsafe_value * length_value);
				//total_length_wsb_driving <- total_length_wsb_driving + length_value;
			}
		}	
		
		total_weighted_fun_wsb_activity_hts <-  1 * today_wsb_ts_distance;
		total_weighted_aes_wsb_activity_hts <- 0;
		total_weighted_unsafe_wsb_activity_hts <- 0 * today_wsb_ts_distance;
		
		loop segment over: today_wsb_ts_path.segments {
					
			list<cleaned_walk_road> matched_road <- cleaned_walk_road overlapping (segment + 5); //create a 5-metre buffer around segment
			
			cleaned_walk_road best_match <- nil;
			 
			if (length(matched_road) > 0) {
				
				float max_overlap <- -1;
								
				loop road over: matched_road {
            		geometry intersection_geom <- inter(road, (segment + 5));
            		
            		if intersection_geom != nil {
            		 
            			float overlap <- intersection_geom.perimeter;  // Approximate overlap length

            			if (overlap > max_overlap) {
                			max_overlap <- overlap;
                			best_match <- road;
            			}	
            		}	
       			}
			}
			
			//write "best match is: " + best_match;
			
			if (best_match != nil) {
			//extract the aes value from the matched cleaned_car_road agent; unsafe and fun is assumed to be 0 and 1
				float aes_value <- best_match.aesthetics;
				float length_value <- segment.perimeter;
			
				total_weighted_aes_wsb_activity_hts <- total_weighted_aes_wsb_activity_hts + (aes_value * length_value);
			}
		}		
	}
	
	action calculate_sth_weights {
		
		// sth
		
		// driving sth
		
		total_weighted_fun_driving_sth <- 0;
		total_weighted_aes_driving_sth <- 0;
		total_weighted_unsafe_driving_sth <- 0;
		
		loop segment over: today_sth_driving_path.segments {
			
			list<cleaned_car_road> matched_road <- cleaned_car_road overlapping (segment + 5); //create a 5-metre buffer around segment
			
			cleaned_car_road best_match <- nil;
			 
			if (length(matched_road) > 0) {
				
				float max_overlap <- -1;
								
				loop road over: matched_road {
            		geometry intersection_geom <- inter(road, (segment + 5));
            		
            		if intersection_geom != nil {
            		 
            			float overlap <- intersection_geom.perimeter;  // Approximate overlap length

            			if (overlap > max_overlap) {
                			max_overlap <- overlap;
                			best_match <- road;
            			}
            		}	
       			}
			}
			
			if (best_match != nil) {
			//extract the fun, aes, and unsafe value from the matched cleaned_car_road agent
				float fun_value <- best_match.fun;
				float aes_value <- best_match.aesthetics;
				float unsafe_value <- best_match.unsafety;
				float length_value <- segment.perimeter;
				
				total_weighted_fun_driving_sth <- total_weighted_fun_driving_sth + (fun_value * length_value);
				total_weighted_aes_driving_sth <- total_weighted_aes_driving_sth + (aes_value * length_value);
				total_weighted_unsafe_driving_sth <- total_weighted_unsafe_driving_sth + (unsafe_value * length_value);
				
			}
		}
		
		// walking sth
		
		total_weighted_fun_walking_sth <- 0;
		total_weighted_aes_walking_sth <- 0;
		total_weighted_unsafe_walking_sth <- 0;
		
		loop segment over: today_sth_walking_path.segments {
			
			list<cleaned_walk_road> matched_road <- cleaned_walk_road overlapping (segment + 5); //create a 5-metre buffer around segment
			
			cleaned_walk_road best_match <- nil;
			 
			if (length(matched_road) > 0) {
				
				float max_overlap <- -1;
								
				loop road over: matched_road {
            		geometry intersection_geom <- inter(road, (segment + 5));
            		
            		if intersection_geom != nil {
            		 
            			float overlap <- intersection_geom.perimeter;  // Approximate overlap length

            			if (overlap > max_overlap) {
                			max_overlap <- overlap;
                			best_match <- road;
            			}
            		}	
       			}
			}
			
			if (best_match != nil) {
			//extract the fun, aes, and unsafe value from the matched cleaned_car_road agent
				float fun_value <- best_match.fun;
				float aes_value <- best_match.aesthetics;
				float unsafe_value <- best_match.unsafety;
				float length_value <- segment.perimeter;
			
				total_weighted_fun_walking_sth <- total_weighted_fun_walking_sth + (fun_value * length_value);
				total_weighted_aes_walking_sth <- total_weighted_aes_walking_sth + (aes_value * length_value);
				total_weighted_unsafe_walking_sth <- total_weighted_unsafe_walking_sth + (unsafe_value * length_value);
			}
		}
						
		// hybrid sth
		
		total_weighted_fun_hybrid_walking_sth <- 0;
		total_weighted_aes_hybrid_walking_sth <- 0;
		total_weighted_unsafe_hybrid_walking_sth <- 0;		
		
		loop segment over: today_st_dropoff_walking_path.segments {
					
			list<cleaned_walk_road> matched_road <- cleaned_walk_road overlapping (segment + 5); //create a 5-metre buffer around segment
			
			cleaned_walk_road best_match <- nil;
			 
			if (length(matched_road) > 0) {
				
				float max_overlap <- -1;
								
				loop road over: matched_road {
            		geometry intersection_geom <- inter(road, (segment + 5));
            		
            		if intersection_geom != nil {
            		 
            			float overlap <- intersection_geom.perimeter;  // Approximate overlap length

            			if (overlap > max_overlap) {
                			max_overlap <- overlap;
                			best_match <- road;
            			}
            		}	
       			}
			}
			
			//write "best match is: " + best_match;
			
			if (best_match != nil) {
			//extract the fun, aes, and unsafe value from the matched cleaned_car_road agent
				float fun_value <- best_match.fun;
				float aes_value <- best_match.aesthetics;
				float unsafe_value <- best_match.unsafety;
				float length_value <- segment.perimeter;
				
				total_weighted_fun_hybrid_walking_sth <- total_weighted_fun_hybrid_walking_sth + (fun_value * length_value);
				total_weighted_aes_hybrid_walking_sth <- total_weighted_aes_hybrid_walking_sth + (aes_value * length_value);
				total_weighted_unsafe_hybrid_walking_sth <- total_weighted_unsafe_hybrid_walking_sth + (unsafe_value * length_value);
				//total_length_hybrid_walking <- total_length_hybrid_walking + length_value;
			}
		}	
		
		total_weighted_fun_hybrid_driving_sth <- 0;
		total_weighted_aes_hybrid_driving_sth <- 0;
		total_weighted_unsafe_hybrid_driving_sth <- 0;
		
		loop segment over: today_dropoff_th_driving_path.segments {
					
			list<cleaned_car_road> matched_road <- cleaned_car_road overlapping (segment + 5); //create a 5-metre buffer around segment
			
			cleaned_car_road best_match <- nil;
			 
			if (length(matched_road) > 0) {
				
				float max_overlap <- -1;
								
				loop road over: matched_road {
            		geometry intersection_geom <- inter(road, (segment + 5));
            		
            		if intersection_geom != nil {
            		 
            			float overlap <- intersection_geom.perimeter;  // Approximate overlap length

            			if (overlap > max_overlap) {
                			max_overlap <- overlap;
                			best_match <- road;
            			}
            		}	
       			}
			}
			
			//write "best match is: " + best_match;
			
			if (best_match != nil) {
			//extract the fun, aes, and unsafe value from the matched cleaned_car_road agent
				float fun_value <- best_match.fun;
				float aes_value <- best_match.aesthetics;
				float unsafe_value <- best_match.unsafety;
				float length_value <- segment.perimeter;
				
				total_weighted_fun_hybrid_driving_sth <- total_weighted_fun_hybrid_driving_sth + (fun_value * length_value);
				total_weighted_aes_hybrid_driving_sth <- total_weighted_aes_hybrid_driving_sth + (aes_value * length_value);
				total_weighted_unsafe_hybrid_driving_sth <- total_weighted_unsafe_hybrid_driving_sth + (unsafe_value * length_value);
			}
		}	
		
		// wsb sth

		total_weighted_fun_wsb_activity_sth <- 1 * today_st_wsb_distance;
		total_weighted_aes_wsb_activity_sth <- 0;
		total_weighted_unsafe_wsb_activity_sth <- 0 * today_st_wsb_distance;
		
		loop segment over: today_st_wsb_path.segments {
					
			list<cleaned_walk_road> matched_road <- cleaned_walk_road overlapping (segment + 5); //create a 5-metre buffer around segment
			
			cleaned_walk_road best_match <- nil;
			 
			if (length(matched_road) > 0) {
				
				float max_overlap <- -1;
								
				loop road over: matched_road {
            		geometry intersection_geom <- inter(road, (segment + 5));
            		
            		if intersection_geom != nil {
            		 
            			float overlap <- intersection_geom.perimeter;  // Approximate overlap length

            			if (overlap > max_overlap) {
                			max_overlap <- overlap;
                			best_match <- road;
            			}
            		}	
       			}
			}
			
			//write "best match is: " + best_match;
			
			if (best_match != nil) {
			//extract the aes value from the matched cleaned_car_road agent; unsafe and fun is assumed to be 0 and 1
				float aes_value <- best_match.aesthetics;
				float length_value <- segment.perimeter;
				
				total_weighted_aes_wsb_activity_sth <- total_weighted_aes_wsb_activity_sth + (aes_value * length_value);
			}
		}	
				
		total_weighted_fun_wsb_walking_sth <- 0;
		total_weighted_aes_wsb_walking_sth <- 0;
		total_weighted_unsafe_wsb_walking_sth <- 0;

		loop segment over: today_wsb_th_walking_path.segments {
					
			list<cleaned_walk_road> matched_road <- cleaned_walk_road overlapping (segment + 5); //create a 5-metre buffer around segment
			
			cleaned_walk_road best_match <- nil;
			 
			if (length(matched_road) > 0) {
				
				float max_overlap <- -1;
								
				loop road over: matched_road {
            		geometry intersection_geom <- inter(road, (segment + 5));
            		
            		if intersection_geom != nil {
            		 
            			float overlap <- intersection_geom.perimeter;  // Approximate overlap length

            			if (overlap > max_overlap) {
                			max_overlap <- overlap;
                			best_match <- road;
            			}
            		}
       			}
			}
			
			//write "best match is: " + best_match;
			
			if (best_match != nil) {
			//extract the fun, aes, and unsafe value from the matched cleaned_car_road agent
				float fun_value <- best_match.fun;
				float aes_value <- best_match.aesthetics;
				float unsafe_value <- best_match.unsafety;
				float length_value <- segment.perimeter;
				
				total_weighted_fun_wsb_walking_sth <- total_weighted_fun_wsb_walking_sth + (fun_value * length_value);
				total_weighted_aes_wsb_walking_sth <- total_weighted_aes_wsb_walking_sth + (aes_value * length_value);
				total_weighted_unsafe_wsb_walking_sth <- total_weighted_unsafe_wsb_walking_sth + (unsafe_value * length_value);
			}
		}	
		
		total_weighted_fun_wsb_driving_sth <- 0;
		total_weighted_aes_wsb_driving_sth <- 0;
		total_weighted_unsafe_wsb_driving_sth <- 0;
		
		loop segment over: today_wsb_th_driving_path.segments {
					
			list<cleaned_car_road> matched_road <- cleaned_car_road overlapping (segment + 5); //create a 5-metre buffer around segment
			
			cleaned_car_road best_match <- nil;
			 
			if (length(matched_road) > 0) {
				
				float max_overlap <- -1;
								
				loop road over: matched_road {
            		geometry intersection_geom <- inter(road, (segment + 5));
            		
            		if intersection_geom != nil {
            		 
            			float overlap <- intersection_geom.perimeter;  // Approximate overlap length

            			if (overlap > max_overlap) {
                			max_overlap <- overlap;
                			best_match <- road;
            			}
            		}	
       			}
			}
			
			//write "best match is: " + best_match;
			
			if (best_match != nil) {
			//extract the fun, aes, and unsafe value from the matched cleaned_car_road agent
				float fun_value <- best_match.fun;
				float aes_value <- best_match.aesthetics;
				float unsafe_value <- best_match.unsafety;
				float length_value <- segment.perimeter;
				
				total_weighted_fun_wsb_driving_sth <- total_weighted_fun_wsb_driving_sth + (fun_value * length_value);
				total_weighted_aes_wsb_driving_sth <- total_weighted_aes_wsb_driving_sth + (aes_value * length_value);
				total_weighted_unsafe_wsb_driving_sth <- total_weighted_unsafe_wsb_driving_sth + (unsafe_value * length_value);
			}
		}	
	}
	
	action select_hts_mode {
		
		//Calculate benefits and costs
		
		hts_mode_b_score <- [];
		hts_mode_b_score_sorted <- [];
		hts_mode_c_score <- [];
		hts_mode_c_score_sorted <- [];
		hts_b_score_ranked <- [];
		hts_c_score_ranked <- [];
		hts_rank_combined <- [];
		hts_max_rank <- [];
		
		//driving_hts benefits
						
		car_road_fun_driving_hts <- total_weighted_fun_driving_hts/today_hts_driving_distance;
		car_road_aes_driving_hts <- total_weighted_aes_driving_hts/today_hts_driving_distance;
		grade_pref_driving_hts <- length(same_grade) = 0? 0 : length(same_grade where (each.yesterday_hts_mode = "driving_hts"))/length(same_grade);
		neigh_pref_driving_hts <- length(neighbourhood) = 0? 0 : length(neighbourhood where (each.yesterday_hts_mode = "driving_hts"))/length(neighbourhood);
		prop_encounter_driving_hts <- num_enc_total_hts_yesterday = 0? 0 : num_enc_driving_hts_yesterday/num_enc_total_hts_yesterday; //avoid divison by zero
		weather_am_good <- lga_live.good_weather ? 1 : 0;
		temp_am_good <- lga_live.good_temp ? 1 : 0;
		yesterday_driving_hts <- yesterday_hts_mode = "driving_hts"? 1 : 0;
										
		//driving_hts costs
		
		car_road_unsafe_driving_hts <- total_weighted_unsafe_driving_hts/today_hts_driving_distance;
		yesterday_congestion_hts <- num_enc_driving_hts_yesterday/length(same_school);
		duration_driving_hts <- min([(today_hts_driving_duration)/(40*60), 1]);
		
		if daily_family_income > 0 {
			cost_driving_hts <- (fuel_cost * today_hts_driving_distance)/(prop_fuel*daily_family_income) > 1? 1 : (fuel_cost * today_hts_driving_distance)/(prop_fuel*daily_family_income);
		} else {
			cost_driving_hts <- 1;
		}
		
		weather_am_bad <- lga_live.good_weather ? 0 : 1;
		temp_am_bad <- lga_live.good_temp ? 0 : 1;
		
		if driving_hts_av = true {
		
			hts_mode_b_score <- hts_mode_b_score + 
									["driving_hts"::(float(weights_hts_benefits[1,1])*car_road_fun_driving_hts + //matrix[c,r] 
										float(weights_hts_benefits[2,1])*car_road_aes_driving_hts +
										float(weights_hts_benefits[3,1])*grade_pref_driving_hts +
										float(weights_hts_benefits[4,1])*neigh_pref_driving_hts +
										float(weights_hts_benefits[5,1])*prop_encounter_driving_hts +
										float(weights_hts_benefits[6,1])*weather_am_good +
										float(weights_hts_benefits[7,1])*temp_am_good +
										float(weights_hts_benefits[8,1])*yesterday_driving_hts)];
			
			hts_mode_c_score <- hts_mode_c_score +
									["driving_hts"::(float(weights_hts_costs[1,1])*car_road_unsafe_driving_hts +
										float(weights_hts_costs[2,1])*yesterday_congestion_hts + 
										float(weights_hts_costs[3,1])*duration_driving_hts +
										float(weights_hts_costs[4,1])*cost_driving_hts +
										float(weights_hts_costs[5,1])*weather_am_bad +
										float(weights_hts_costs[6,1])*temp_am_bad)];
		}
				
		//write "Child " + index + " driving_hts_c_score: " + driving_hts_c_score;
		
		//walking_ind_hts benefits
		
		walk_road_fun_walking_hts <- total_weighted_fun_walking_hts/today_hts_walking_distance;
		walk_road_aes_walking_hts <- total_weighted_aes_walking_hts/today_hts_walking_distance;
		grade_pref_walking_hts <- length(same_grade) = 0? 0 : length(same_grade where (each.yesterday_hts_mode = "walking_ind_hts" or 
																each.yesterday_hts_mode = "walking_wp_hts"))/length(same_grade);
		neigh_pref_walking_hts <- length(neighbourhood) = 0? 0 : length(neighbourhood where (each.yesterday_hts_mode = "walking_ind_hts" or 
																	each.yesterday_hts_mode = "walking_wp_hts"))/length(neighbourhood);
		prop_encounter_walking_hts <- num_enc_total_hts_yesterday = 0? 0 : sum([num_enc_walking_ind_hts_yesterday, 
											num_enc_walking_wp_hts_yesterday,
											num_enc_hybrid_ind_walking_hts_yesterday,
											num_enc_hybrid_wp_walking_hts_yesterday])/num_enc_total_hts_yesterday;
		//weather_am_good already calculated above
		//temp_am_good already calculated above
		yesterday_walking_ind_hts <- yesterday_hts_mode = "walking_ind_hts"? 1 : 0;
		

		//walking_ind_hts costs
		
		walk_road_unsafe_walking_hts <- total_weighted_unsafe_walking_hts/today_hts_walking_distance;								
		//yesterday_congestion_hts already calculated;
		duration_walking_hts <- min([(today_hts_walking_distance/child_walking_speed)/(30*60), 1]);
		cost_walking_ind_hts <- 0;
		//weather_am_bad already calculated above 
		//temp_am_bad already calculated above
		
		if walking_ind_hts_av = true {
		
			hts_mode_b_score <- hts_mode_b_score +
									["walking_ind_hts"::(float(weights_hts_benefits[1,2])*walk_road_fun_walking_hts + //matrix[c,r] 
										float(weights_hts_benefits[2,2])*walk_road_aes_walking_hts +
										float(weights_hts_benefits[3,2])*grade_pref_walking_hts +
										float(weights_hts_benefits[4,2])*neigh_pref_walking_hts +
										float(weights_hts_benefits[5,2])*prop_encounter_walking_hts +
										float(weights_hts_benefits[6,2])*weather_am_good +
										float(weights_hts_benefits[7,2])*temp_am_good +
										float(weights_hts_benefits[8,2])*yesterday_walking_ind_hts)];
		
			hts_mode_c_score <- hts_mode_c_score +
									["walking_ind_hts"::(float(weights_hts_costs[1,2])*walk_road_unsafe_walking_hts +
										float(weights_hts_costs[2,2])*yesterday_congestion_hts + 
										float(weights_hts_costs[3,2])*duration_walking_hts +
										float(weights_hts_costs[4,2])*cost_walking_ind_hts +
										float(weights_hts_costs[5,2])*weather_am_bad +
										float(weights_hts_costs[6,2])*temp_am_bad)];
											
		}
		
		//walking_wp_hts benefits
		
		//walk_road_fun_walking_hts already calculated above   
		//walk_road_aes_walking_hts already calculated above 
		//grade_pref_walking_hts already calculated above 
		//neigh_pref_walking_hts already calculated above 
		//prop_encounter_walking_hts already calculated above 
		//weather_am_good already calculated above 
		//temp_am_good already calculated above 
		yesterday_walking_wp_hts <- yesterday_hts_mode = "walking_wp_hts"? 1 : 0;
		
		
		//walking_wp_hts costs
		
		//walk_road_unsafe_walking_hts already calculated above
		//yesterday_congestion_hts already calculated above
		//duration_walking_hts already calculated above
		cost_walking_wp_hts <- 0;
		//weather_am_bad already calculated above
		//temp_am_bad already calculated above

		if walking_wp_hts_av = true {

			hts_mode_b_score <- hts_mode_b_score + 
									["walking_wp_hts"::(float(weights_hts_benefits[1,3])*walk_road_fun_walking_hts + //matrix[c,r] 
										float(weights_hts_benefits[2,3])*walk_road_aes_walking_hts +
										float(weights_hts_benefits[3,3])*grade_pref_walking_hts +
										float(weights_hts_benefits[4,3])*neigh_pref_walking_hts +
										float(weights_hts_benefits[5,3])*prop_encounter_walking_hts +
										float(weights_hts_benefits[6,3])*weather_am_good +
										float(weights_hts_benefits[7,3])*temp_am_good +
										float(weights_hts_benefits[8,3])*yesterday_walking_wp_hts)];	
			
			hts_mode_c_score <- hts_mode_c_score + 
									["walking_wp_hts"::(float(weights_hts_costs[1,3])*walk_road_unsafe_walking_hts +
										float(weights_hts_costs[2,3])*yesterday_congestion_hts + 
										float(weights_hts_costs[3,3])*duration_walking_hts +
										float(weights_hts_costs[4,3])*cost_walking_wp_hts +
										float(weights_hts_costs[5,3])*weather_am_bad +
										float(weights_hts_costs[6,3])*temp_am_bad)];		
		}
		
		//schoolbus_hts benefits
		
		//car_road_fun_driving_hts already calculated above
		//car_road_aes_driving_hts already calculated above
		grade_pref_schoolbus_hts <- length(same_grade) = 0? 0 : length(same_grade where (each.yesterday_hts_mode = "schoolbus_hts"))/length(same_grade);
		neigh_pref_schoolbus_hts <- length(neighbourhood) = 0? 0 : length(neighbourhood where (each.yesterday_hts_mode = "schoolbus_hts"))/length(neighbourhood);
		prop_schoolbus_hts <- length(same_school where (each.yesterday_hts_mode = "schoolbus_hts"))/length(same_school);
		//weather_am_good already calculated above
		//temp_am_good already calculated above
		yesterday_schoolbus_hts <- yesterday_hts_mode = "schoolbus_hts"? 1 : 0;
		
		//schoolbus_hts costs
		
		//car_road_unsafe_driving_hts already calculated above
		//yesterday_congestion_hts already calculated above
		duration_schoolbus_hts <- min([(today_hts_driving_distance/schoolbus_speed)/(40*60), 1]);
		cost_schoolbus_hts <- 0;
		//weather_am_bad already calculated above
		//temp_am_bad already calculated above
		
		if schoolbus_hts_av = true {
		
			hts_mode_b_score <- hts_mode_b_score + 
									["schoolbus_hts"::(float(weights_hts_benefits[1,4])*car_road_fun_driving_hts + //matrix[c,r] 
										float(weights_hts_benefits[2,4])*car_road_aes_driving_hts +
										float(weights_hts_benefits[3,4])*grade_pref_schoolbus_hts +
										float(weights_hts_benefits[4,4])*neigh_pref_schoolbus_hts +
										float(weights_hts_benefits[5,4])*prop_schoolbus_hts +
										float(weights_hts_benefits[6,4])*weather_am_good +
										float(weights_hts_benefits[7,4])*temp_am_good +
										float(weights_hts_benefits[8,4])*yesterday_schoolbus_hts)];
			
			hts_mode_c_score <- hts_mode_c_score +
									["schoolbus_hts"::(float(weights_hts_costs[1,4])*car_road_unsafe_driving_hts +
										float(weights_hts_costs[2,4])*yesterday_congestion_hts + 
										float(weights_hts_costs[3,4])*duration_schoolbus_hts +
										float(weights_hts_costs[4,4])*cost_schoolbus_hts +
										float(weights_hts_costs[5,4])*weather_am_bad +
										float(weights_hts_costs[6,4])*temp_am_bad)];
		}
		
		//hybrid_ind_hts benefits
		
		road_fun_hybrid_hts <- (total_weighted_fun_hybrid_driving_hts + total_weighted_fun_hybrid_walking_hts)/
									(today_ht_dropoff_driving_distance + today_dropoff_ts_walking_distance);
		road_aes_hybrid_hts <- (total_weighted_aes_hybrid_driving_hts + total_weighted_aes_hybrid_walking_hts)/
									(today_ht_dropoff_driving_distance + today_dropoff_ts_walking_distance);
		grade_pref_hybrid_hts <- length(same_grade) = 0? 0 : length(same_grade where (each.yesterday_hts_mode = "hybrid_ind_hts" or 
																each.yesterday_hts_mode = "hybrid_wp_hts"))/length(same_grade);							
		neigh_pref_hybrid_hts <- length(neighbourhood) = 0? 0 : length(neighbourhood where (each.yesterday_hts_mode = "hybrid_ind_hts" or 
																	each.yesterday_hts_mode = "hubrid_wp_hts"))/length(neighbourhood);
		prop_hybrid_hts <- num_enc_total_hts_yesterday = 0? 0 : (num_enc_hybrid_ind_hts_yesterday + num_enc_hybrid_wp_hts_yesterday)/num_enc_total_hts_yesterday;
		//weather_am_good already calculated above
		//temp_am_good already calculated above
		yesterday_hybrid_wsb_ind_hts <- ((yesterday_hts_mode = "hybrid_ind_hts") or 
											(yesterday_hts_mode = "wsb_ind_hts"))? 1 : 0;
		
		//hybrid_ind_hts costs
			
		road_unsafe_hybrid_hts <- (total_weighted_unsafe_hybrid_driving_hts + total_weighted_unsafe_hybrid_walking_hts)/
										(today_ht_dropoff_driving_distance + today_dropoff_ts_walking_distance);
		//yesterday_congestion_hts already calculated above
		duration_hybrid_hts <- min([((today_dropoff_ts_walking_duration_child) + 
										(today_ht_dropoff_driving_duration))/(40*60), 1]);
										
		cost_hybrid_hts <- ((fuel_cost * today_ht_dropoff_driving_distance) + 0)/(prop_fuel*daily_family_income);
		
		if daily_family_income > 0 {
			cost_hybrid_hts <- ((fuel_cost * today_ht_dropoff_driving_distance) + 0)/(prop_fuel*daily_family_income) > 1? 1: ((fuel_cost * today_ht_dropoff_driving_distance) + 0)/(prop_fuel*daily_family_income);
		} else {
			cost_hybrid_hts	<- 1;	
		}
		
		//weather_am_bad already calculated above
		//temp_am_bad already calculated above
		
		if hybrid_ind_hts_av = true {
		
			hts_mode_b_score <- hts_mode_b_score +
									["hybrid_ind_hts"::(float(weights_hts_benefits[1,5])*road_fun_hybrid_hts + //matrix[c,r] 
										float(weights_hts_benefits[2,5])*road_aes_hybrid_hts +
										float(weights_hts_benefits[3,5])*grade_pref_hybrid_hts +
										float(weights_hts_benefits[4,5])*neigh_pref_hybrid_hts +
										float(weights_hts_benefits[5,5])*prop_hybrid_hts +
										float(weights_hts_benefits[6,5])*weather_am_good +
										float(weights_hts_benefits[7,5])*temp_am_good +
										float(weights_hts_benefits[8,5])*yesterday_hybrid_wsb_ind_hts)];
			
			hts_mode_c_score <- hts_mode_c_score +
									["hybrid_ind_hts"::(float(weights_hts_costs[1,5])*road_unsafe_hybrid_hts +
										float(weights_hts_costs[2,5])*yesterday_congestion_hts + 
										float(weights_hts_costs[3,5])*duration_hybrid_hts +
										float(weights_hts_costs[4,5])*cost_hybrid_hts +
										float(weights_hts_costs[5,5])*weather_am_bad +
										float(weights_hts_costs[6,5])*temp_am_bad)];					
		}
		
		//hybrid_wp_hts benebits
		
		//road_fun_hybrid_hts already calculated above
		//road_aes_hybrid_hts already calculated above
		//grade_pref_hybrid_hts already calculated above
		//neigh_pref_hybrid_hts already calculated above
		//prop_hybrid_hts already calculated above
		//weather_am_good already calculated above
		//temp_am_good already calculated above
		yesterday_hybrid_wsb_wp_hts <- ((yesterday_hts_mode = "hybrid_wp_hts") or 
											(yesterday_hts_mode = "wsb_wp_hts"))? 1 : 0;
		
		//hybrid_wp_hts costs
		
		//road_unsafe_hybrid_hts already calculated above
		//yesterday_congestion_hts already calculated above
		//duration_hybrid_hts already calculated above
		//cost_hybrid_hts already calculated above
		//weather_am_bad already calculated above
		//temp_am_bad already calculated above
		
		if hybrid_wp_hts_av = true {
			
			hts_mode_b_score <- hts_mode_b_score +
									["hybrid_wp_hts"::(float(weights_hts_benefits[1,6])*road_fun_hybrid_hts + //matrix[c,r] 
										float(weights_hts_benefits[2,6])*road_aes_hybrid_hts +
										float(weights_hts_benefits[3,6])*grade_pref_hybrid_hts +
										float(weights_hts_benefits[4,6])*neigh_pref_hybrid_hts +
										float(weights_hts_benefits[5,6])*prop_hybrid_hts +
										float(weights_hts_benefits[6,6])*weather_am_good +
										float(weights_hts_benefits[7,6])*temp_am_good +
										float(weights_hts_benefits[8,6])*yesterday_hybrid_wsb_wp_hts)];
			
			hts_mode_c_score <- hts_mode_c_score +
									["hybrid_wp_hts"::(float(weights_hts_costs[1,6])*road_unsafe_hybrid_hts +
										float(weights_hts_costs[2,6])*yesterday_congestion_hts + 
										float(weights_hts_costs[3,6])*duration_hybrid_hts +
										float(weights_hts_costs[4,6])*cost_hybrid_hts +
										float(weights_hts_costs[5,6])*weather_am_bad +
										float(weights_hts_costs[6,6])*temp_am_bad)];
		}
		
		
		//wsb_ind_hts benefits
				
		road_fun_wsb_ind_hts <- (total_weighted_fun_wsb_walking_hts + total_weighted_fun_wsb_activity_hts)/
									(today_ht_wsb_walking_distance + today_wsb_ts_distance);
		road_aes_wsb_ind_hts <- (total_weighted_aes_wsb_walking_hts + total_weighted_aes_wsb_activity_hts)/
									(today_ht_wsb_walking_distance + today_wsb_ts_distance);
		grade_pref_wsb_hts <- length(same_grade) = 0? 0 : length(same_grade where (each.wsb_hts_last_time = true))/length(same_grade);
		neigh_pref_wsb_hts <- length(neighbourhood) = 0? 0 : length(neighbourhood where (each.wsb_hts_last_time = true))/length(neighbourhood);
		prop_wsb_hts <- length(same_school where (each.wsb_hts_last_time = true))/length(same_school);
		//weather_am_good already calculated above
		//temp_am_good already calculated above
		lasttime_wsb_hts <- (wsb_hts_last_time = true)? 1 : 0;
		
		//wsb_ind_hts costs
		
		road_unsafe_wsb_ind_hts <- (total_weighted_unsafe_wsb_walking_hts + total_weighted_unsafe_wsb_activity_hts)/
										(today_ht_wsb_walking_distance + today_wsb_ts_distance);
		//yesterday_congestion_hts already calculated above
		duration_wsb_ind_hts <- min([((today_ht_wsb_walking_duration) + 
										(today_wsb_ts_duration))/(30*60), 1]);
		cost_wsb_ind_hts <- 0;
		//weather_am_bad already calculated above
		//temp_am_bad already calculated above
		
		if wsb_ind_hts_av = true {
		
			hts_mode_b_score <- hts_mode_b_score +
									["wsb_ind_hts"::(float(weights_hts_benefits[1,7])*road_fun_wsb_ind_hts + //matrix[c,r] 
										float(weights_hts_benefits[2,7])*road_aes_wsb_ind_hts +
										float(weights_hts_benefits[3,7])*grade_pref_wsb_hts +
										float(weights_hts_benefits[4,7])*neigh_pref_wsb_hts +
										float(weights_hts_benefits[5,7])*prop_wsb_hts +
										float(weights_hts_benefits[6,7])*weather_am_good +
										float(weights_hts_benefits[7,7])*temp_am_good +
										float(weights_hts_benefits[8,7])*lasttime_wsb_hts)];
			
			hts_mode_c_score <- hts_mode_c_score +
									["wsb_ind_hts"::(float(weights_hts_costs[1,7])*road_unsafe_wsb_ind_hts +
										float(weights_hts_costs[2,7])*yesterday_congestion_hts + 
										float(weights_hts_costs[3,7])*duration_wsb_ind_hts +
										float(weights_hts_costs[4,7])*cost_wsb_ind_hts +
										float(weights_hts_costs[5,7])*weather_am_bad +
										float(weights_hts_costs[6,7])*temp_am_bad)];					
		}
		
		//wsb_wp_hts benefits
		
		road_fun_wsb_wp_hts <- (total_weighted_fun_wsb_driving_hts + total_weighted_fun_wsb_activity_hts)/
									(today_ht_wsb_driving_distance + today_wsb_ts_distance);
		road_aes_wsb_wp_hts <- (total_weighted_aes_wsb_driving_hts + total_weighted_aes_wsb_activity_hts)/
									(today_ht_wsb_driving_distance + today_wsb_ts_distance);
		//grade_pref_wsb_hts already calculated above
		//neigh_pref_wsb_hts already calculated above
		//prop_wsb_hts already calculated above
		//weather_am_good already calculated above
		//temp_am_good already calculated above
		//lasttime_wsb_hts already calculated above
		
		//wsb_wp_hts costs
		
		road_unsafe_wsb_wp_hts <- (total_weighted_unsafe_wsb_driving_hts + total_weighted_unsafe_wsb_activity_hts)/
										(today_ht_wsb_driving_distance + today_wsb_ts_distance);
		//yesterday_congestion_hts already calculated above
		duration_wsb_wp_hts <- min([((today_ht_wsb_driving_duration) + 
										(today_wsb_ts_duration))/(40*60), 1]);
		
		if daily_family_income > 0 {
			cost_wsb_wp_hts <- ((fuel_cost * today_ht_wsb_driving_distance) + 0)/(prop_fuel*daily_family_income) > 1? 1 : ((fuel_cost *today_ht_wsb_driving_distance) + 0)/(prop_fuel*daily_family_income);
		} else {
			cost_wsb_wp_hts <- 1;
		}
		
		//weather_am_bad already calculated above
		//temp_am_bad already calculated above
		
		if wsb_wp_hts_av = true {
		
			hts_mode_b_score <- hts_mode_b_score +
									["wsb_wp_hts"::(float(weights_hts_benefits[1,8])*road_fun_wsb_wp_hts + //matrix[c,r] 
										float(weights_hts_benefits[2,8])*road_aes_wsb_wp_hts +
										float(weights_hts_benefits[3,8])*grade_pref_wsb_hts +
										float(weights_hts_benefits[4,8])*neigh_pref_wsb_hts +
										float(weights_hts_benefits[5,8])*prop_wsb_hts +
										float(weights_hts_benefits[6,8])*weather_am_good +
										float(weights_hts_benefits[7,8])*temp_am_good +
										float(weights_hts_benefits[8,8])*lasttime_wsb_hts)];
			
			hts_mode_c_score <- hts_mode_c_score +
									["wsb_wp_hts"::(float(weights_hts_costs[1,8])*road_unsafe_wsb_wp_hts +
										float(weights_hts_costs[2,8])*yesterday_congestion_hts + 
										float(weights_hts_costs[3,8])*duration_wsb_wp_hts +
										float(weights_hts_costs[4,8])*cost_wsb_wp_hts +
										float(weights_hts_costs[5,8])*weather_am_bad +
										float(weights_hts_costs[6,8])*temp_am_bad)];					
		}
		
		//write "Child " + index + "hts_mode_b_score for all: " + hts_mode_b_score;
		//write "Child " + index + "hts_mode_c_score for all: " + hts_mode_c_score;
			
		//sorting the benefit scores map
		hts_mode_b_score_sorted <- (hts_mode_b_score.pairs collect (each.key::each.value)) sort_by(each.value, each.key);
		
		//ranking the benefit scores map
		hts_b_score_ranked <- [];
		
		int b_count <- 1;
		int b_rank <- 1;
		float prev_b_value <- -1.0;
		
		loop i over: hts_mode_b_score_sorted.pairs {
    		if i.value != prev_b_value {  
        		b_rank <- b_count;  // Update rank only if value changes
    		}
    		hts_b_score_ranked <- hts_b_score_ranked + [string(i.key)::b_rank];
   			prev_b_value <- i.value;  // Update previous value
   			b_count <- b_count + 1;  // Increase count (but not always rank)
		}
		
		//write "Child " + index + "'s hts_b_score_ranked:" + hts_b_score_ranked;
		
		//sorting the cost scores map
		hts_mode_c_score_sorted <- (hts_mode_c_score.pairs collect (each.key::each.value)) sort_by(each.value, each.key);
		
		//ranking the cost scores map
		hts_c_score_ranked <- [];
		
		int c_count <- 1;
		int c_rank <- 1;
		float prev_c_value <- -1.0;
		
		loop i over: hts_mode_c_score_sorted.pairs {
    		if i.value != prev_c_value {  
        		c_rank <- c_count;  // Update rank only if value changes
    		}
    		hts_c_score_ranked <- hts_c_score_ranked + [string(i.key)::c_rank];
   			prev_c_value <- i.value;  // Update previous value
   			c_count <- c_count + 1;  // Increase count (but not always rank)
		}
		
		//write "Child " + index + "'s hts_c_score_ranked:" + hts_c_score_ranked;
		
		//combining the benefit and cost ranks
		
		hts_rank_combined <- [];
		
		loop i over: hts_b_score_ranked.pairs{
			
			hts_rank_combined <- hts_rank_combined + [string(i.key)::i.value-hts_c_score_ranked[string(i.key)]];
			
		}
		
		//using "where" below generates a list instead of a map and 
		//therefore need to recast it as a map
		hts_max_rank <- (hts_rank_combined.pairs where (each.value = max_of(hts_rank_combined, each)));
		
		if empty(hts_max_rank) = false {
			today_hts_mode <- string((one_of(hts_max_rank.pairs)).key); //pick today's hts mode
		} else {
			today_hts_mode <- driving_hts_enabled? "driving_hts":"schoolbus_hts"; //default as driving/schoolbus reflective of motor dependence
		}
		
				
		//write "Child " + index + "'s hts mode today: " + today_hts_mode;
		
		//if either WSB mode is chosen then set wsb_hts_last_time to true
		//if WSB not chosen when it is available today, then set wsb_hts_last_time to false
		
		if (today_hts_mode = "wsb_ind_hts") or (today_hts_mode = "wsb_wp_hts") {
			wsb_hts_last_time <- true;
		} else if school_attend.wsb_hts_today = true {
			wsb_hts_last_time <- false;
		}
		
		//clear all maps declared at last just in case
		//hts_mode_b_score <- [];
		//hts_mode_b_score_sorted <- [];
		//hts_mode_c_score <- [];
		//hts_mode_c_score_sorted <- [];
		//hts_b_score_ranked <- [];
		//hts_c_score_ranked <- [];
		//hts_rank_combined <- [];
		//hts_max_rank <- [];
		
	}
	
	
	action select_sth_mode {
		
		//Calculate benefits and costs
		
		sth_mode_b_score <- [];
		sth_mode_b_score_sorted <- [];
		sth_mode_c_score <- [];
		sth_mode_c_score_sorted <- [];
		sth_b_score_ranked <- [];
		sth_c_score_ranked <- [];
		sth_rank_combined <- [];
		sth_max_rank <- [];
		
		//driving_sth benefits
		
		car_road_fun_driving_sth <- total_weighted_fun_driving_sth/today_sth_driving_distance;
		car_road_aes_driving_sth <- total_weighted_aes_driving_sth/today_sth_driving_distance;
		grade_pref_driving_sth <- length(same_grade) = 0? 0 : length(same_grade where (each.yesterday_sth_mode = "driving_sth"))/length(same_grade);
		neigh_pref_driving_sth <- length(neighbourhood) = 0? 0 : length(neighbourhood where (each.yesterday_sth_mode = "driving_sth"))/length(neighbourhood);
		prop_encounter_driving_sth <- num_enc_total_sth_yesterday = 0? 0 : num_enc_driving_sth_yesterday/num_enc_total_sth_yesterday;
		weather_pm_good <- lga_live.good_weather ? 1 : 0;
		temp_pm_good <- lga_live.good_temp ? 1 : 0;
		yesterday_driving_sth <- yesterday_sth_mode = "driving_sth"? 1 : 0;
		
		//driving_sth costs
		
		car_road_unsafe_driving_sth <- total_weighted_unsafe_driving_sth/today_sth_driving_distance;
		yesterday_congestion_sth <- num_enc_driving_sth_yesterday/length(same_school);
		duration_driving_sth <- min([(today_sth_driving_duration)/(40*60), 1]);
		
		if daily_family_income > 0 {
			cost_driving_sth <- (fuel_cost * today_sth_driving_distance)/(prop_fuel*daily_family_income) > 1? 1 : (fuel_cost * today_sth_driving_distance)/(prop_fuel*daily_family_income);
		} else {
			cost_driving_sth <- 1;
		}
		weather_pm_bad <- lga_live.good_weather ? 0 : 1;
		temp_pm_bad <- lga_live.good_temp ? 0 : 1;													
		
		if driving_sth_av = true {
		
			sth_mode_b_score <- sth_mode_b_score + 
									["driving_sth"::(float(weights_sth_benefits[1,1])*car_road_fun_driving_sth + //matrix[c,r] 
										float(weights_sth_benefits[2,1])*car_road_aes_driving_sth +
										float(weights_sth_benefits[3,1])*grade_pref_driving_sth +
										float(weights_sth_benefits[4,1])*neigh_pref_driving_sth +
										float(weights_sth_benefits[5,1])*prop_encounter_driving_sth +
										float(weights_sth_benefits[6,1])*weather_pm_good +
										float(weights_sth_benefits[7,1])*temp_pm_good +
										float(weights_sth_benefits[8,1])*yesterday_driving_sth)];
			
			sth_mode_c_score <- sth_mode_c_score +
									["driving_sth"::(float(weights_sth_costs[1,1])*car_road_unsafe_driving_sth +
										float(weights_sth_costs[2,1])*yesterday_congestion_sth + 
										float(weights_sth_costs[3,1])*duration_driving_sth +
										float(weights_sth_costs[4,1])*cost_driving_sth +
										float(weights_sth_costs[5,1])*weather_pm_bad +
										float(weights_sth_costs[6,1])*temp_pm_bad)];
		}
			
		//walking_ind_sth benefits
		
		walk_road_fun_walking_sth <- total_weighted_fun_walking_sth/today_sth_walking_distance;
		walk_road_aes_walking_sth <- total_weighted_aes_walking_sth/today_sth_walking_distance;
		grade_pref_walking_sth <- length(same_grade) = 0? 0 : length(same_grade where (each.yesterday_sth_mode = "walking_ind_sth" or 
																each.yesterday_sth_mode = "walking_wp_sth"))/length(same_grade);
		neigh_pref_walking_sth <- length(neighbourhood) = 0? 0 : length(neighbourhood where (each.yesterday_sth_mode = "walking_ind_sth" or 
																	each.yesterday_sth_mode = "walking_wp_sth"))/length(neighbourhood);
		prop_encounter_walking_sth <- num_enc_total_sth_yesterday = 0? 0 : sum([num_enc_walking_ind_sth_yesterday, 
											num_enc_walking_wp_sth_yesterday,
											num_enc_hybrid_ind_walking_sth_yesterday,
											num_enc_hybrid_wp_walking_sth_yesterday])/num_enc_total_sth_yesterday;
		//weather_pm_good already calculated above
		//temp_pm_good already calculated above
		yesterday_walking_ind_sth <- yesterday_sth_mode = "walking_ind_sth"? 1 : 0;		
		
		//walking_ind_sth costs
		
		walk_road_unsafe_walking_sth <- total_weighted_unsafe_walking_sth/today_sth_walking_distance;								
		//yesterday_congestion_sth already calculated;
		duration_walking_sth <- min([(today_sth_walking_duration_child)/(30*60), 1]);
		cost_walking_ind_sth <- 0;
		//weather_pm_bad already calculated above 
		//temp_pm_bad already calculated above		
		
		if walking_ind_sth_av = true {
		
			sth_mode_b_score <- sth_mode_b_score +
									["walking_ind_sth"::(float(weights_sth_benefits[1,2])*walk_road_fun_walking_sth + //matrix[c,r] 
										float(weights_sth_benefits[2,2])*walk_road_aes_walking_sth +
										float(weights_sth_benefits[3,2])*grade_pref_walking_sth +
										float(weights_sth_benefits[4,2])*neigh_pref_walking_sth +
										float(weights_sth_benefits[5,2])*prop_encounter_walking_sth +
										float(weights_sth_benefits[6,2])*weather_pm_good +
										float(weights_sth_benefits[7,2])*temp_pm_good +
										float(weights_sth_benefits[8,2])*yesterday_walking_ind_sth)];
		
			sth_mode_c_score <- sth_mode_c_score +
									["walking_ind_sth"::(float(weights_sth_costs[1,2])*walk_road_unsafe_walking_sth +
										float(weights_sth_costs[2,2])*yesterday_congestion_sth + 
										float(weights_sth_costs[3,2])*duration_walking_sth +
										float(weights_sth_costs[4,2])*cost_walking_ind_sth +
										float(weights_sth_costs[5,2])*weather_pm_bad +
										float(weights_sth_costs[6,2])*temp_pm_bad)];
											
		}
		
		//walking_wp_sth benefits
		
		//walk_road_fun_walking_sth already calculated above   
		//walk_road_aes_walking_sth already calculated above 
		//grade_pref_walking_sth already calculated above 
		//neigh_pref_walking_sth already calculated above 
		//prop_encounter_walking_sth already calculated above 
		//weather_pm_good already calculated above 
		//temp_pm_good already calculated above 
		yesterday_walking_wp_sth <- yesterday_sth_mode = "walking_wp_sth"? 1 : 0;
		
		//walking_wp_sth costs
		
		//walk_road_unsafe_walking_sth already calculated above
		//yesterday_congestion_stj already calculated above
		//duration_walking_sth already calculated above
		cost_walking_wp_sth <- 0;
		//weather_pm_bad already calculated above
		//temp_pm_bad already calculated above
		
		if walking_wp_sth_av = true {

			sth_mode_b_score <- sth_mode_b_score + 
									["walking_wp_sth"::(float(weights_sth_benefits[1,3])*walk_road_fun_walking_sth + //matrix[c,r] 
										float(weights_sth_benefits[2,3])*walk_road_aes_walking_sth +
										float(weights_sth_benefits[3,3])*grade_pref_walking_sth +
										float(weights_sth_benefits[4,3])*neigh_pref_walking_sth +
										float(weights_sth_benefits[5,3])*prop_encounter_walking_sth +
										float(weights_sth_benefits[6,3])*weather_pm_good +
										float(weights_sth_benefits[7,3])*temp_pm_good +
										float(weights_sth_benefits[8,3])*yesterday_walking_wp_sth)];	
			
			sth_mode_c_score <- sth_mode_c_score + 
									["walking_wp_sth"::(float(weights_sth_costs[1,3])*walk_road_unsafe_walking_sth +
										float(weights_sth_costs[2,3])*yesterday_congestion_sth + 
										float(weights_sth_costs[3,3])*duration_walking_sth +
										float(weights_sth_costs[4,3])*cost_walking_wp_sth +
										float(weights_sth_costs[5,3])*weather_pm_bad +
										float(weights_sth_costs[6,3])*temp_pm_bad)];		
		}
		
		//schoolbus_sth benefits
		
		//car_road_fun_driving_sth already calculated above
		//car_road_aes_driving_sth already calculated above
		grade_pref_schoolbus_sth <- length(same_grade) = 0? 0 : length(same_grade where (each.yesterday_sth_mode = "schoolbus_sth"))/length(same_grade);
		neigh_pref_schoolbus_sth <- length(neighbourhood) = 0? 0 : length(neighbourhood where (each.yesterday_sth_mode = "schoolbus_sth"))/length(neighbourhood);
		prop_schoolbus_sth <- length(same_school where (each.yesterday_sth_mode = "schoolbus_sth"))/length(same_school);
		//weather_pm_good already calculated above
		//temp_pm_good already calculated above
		yesterday_schoolbus_sth <- yesterday_sth_mode = "schoolbus_sth"? 1 : 0;
		
		//schoolbus_sth costs
		
		//car_road_unsafe_driving_sth already calculated above
		//yesterday_congestion_sth already calculated above
		duration_schoolbus_sth <- min([(today_sth_schoolbus_duration)/(40*60), 1]);
		cost_schoolbus_sth <- 0;
		//weather_pm_bad already calculated above
		//temp_pm_bad already calculated above
		
		if schoolbus_sth_av = true {
		
			sth_mode_b_score <- sth_mode_b_score + 
									["schoolbus_sth"::(float(weights_sth_benefits[1,4])*car_road_fun_driving_sth + //matrix[c,r] 
										float(weights_sth_benefits[2,4])*car_road_aes_driving_sth +
										float(weights_sth_benefits[3,4])*grade_pref_schoolbus_sth +
										float(weights_sth_benefits[4,4])*neigh_pref_schoolbus_sth +
										float(weights_sth_benefits[5,4])*prop_schoolbus_sth +
										float(weights_sth_benefits[6,4])*weather_pm_good +
										float(weights_sth_benefits[7,4])*temp_pm_good +
										float(weights_sth_benefits[8,4])*yesterday_schoolbus_sth)];
			
			sth_mode_c_score <- sth_mode_c_score +
									["schoolbus_sth"::(float(weights_sth_costs[1,4])*car_road_unsafe_driving_sth +
										float(weights_sth_costs[2,4])*yesterday_congestion_sth + 
										float(weights_sth_costs[3,4])*duration_schoolbus_sth +
										float(weights_sth_costs[4,4])*cost_schoolbus_sth +
										float(weights_sth_costs[5,4])*weather_pm_bad +
										float(weights_sth_costs[6,4])*temp_pm_bad)];
		}
		
		//hybrid_ind_sth benefits
		
		//resume
		
		road_fun_hybrid_sth <- (total_weighted_fun_hybrid_driving_sth + total_weighted_fun_hybrid_walking_sth)/
									(today_dropoff_th_driving_distance + today_st_dropoff_walking_distance);
		road_aes_hybrid_sth <- (total_weighted_aes_hybrid_driving_sth + total_weighted_aes_hybrid_walking_sth)/
									(today_dropoff_th_driving_distance + today_st_dropoff_walking_distance);
		grade_pref_hybrid_sth <- length(same_grade) = 0? 0 : length(same_grade where (each.yesterday_sth_mode = "hybrid_ind_sth" or 
																each.yesterday_sth_mode = "hybrid_wp_sth"))/length(same_grade);							
		neigh_pref_hybrid_sth <- length(neighbourhood) = 0? 0 : length(neighbourhood where (each.yesterday_sth_mode = "hybrid_ind_sth" or 
																	each.yesterday_sth_mode = "hubrid_wp_sth"))/length(neighbourhood);
		prop_hybrid_sth <- num_enc_total_sth_yesterday = 0? 0 : (num_enc_hybrid_ind_sth_yesterday + num_enc_hybrid_wp_sth_yesterday)/num_enc_total_sth_yesterday;
		//weather_pm_good already calculated above
		//temp_pm_good already calculated above
		yesterday_hybrid_wsb_ind_sth <- ((yesterday_sth_mode = "hybrid_ind_sth") or 
											(yesterday_sth_mode = "wsb_ind_sth"))? 1 : 0;
		
		//hybrid_ind_sth costs
			
		road_unsafe_hybrid_sth <- (total_weighted_unsafe_hybrid_driving_sth + total_weighted_unsafe_hybrid_walking_sth)/
										(today_dropoff_th_driving_distance + today_st_dropoff_walking_distance);
		//yesterday_congestion_sth already calculated above
		duration_hybrid_sth <- min([((today_st_dropoff_walking_duration_child) + 
										(today_dropoff_th_driving_duration))/(40*60), 1]);
		
		if daily_family_income > 0 {
			cost_hybrid_sth <- ((fuel_cost * today_dropoff_th_driving_distance) + 0)/(prop_fuel*daily_family_income) > 1? 1:((fuel_cost * today_dropoff_th_driving_distance) + 0)/(prop_fuel*daily_family_income);
		} else {
			cost_hybrid_sth <- 1;
		}
		
		
		//weather_pm_bad already calculated above
		//temp_pm_bad already calculated above
		
		if hybrid_ind_sth_av = true {
		
			sth_mode_b_score <- sth_mode_b_score +
									["hybrid_ind_sth"::(float(weights_sth_benefits[1,5])*road_fun_hybrid_sth + //matrix[c,r] 
										float(weights_sth_benefits[2,5])*road_aes_hybrid_sth +
										float(weights_sth_benefits[3,5])*grade_pref_hybrid_sth +
										float(weights_sth_benefits[4,5])*neigh_pref_hybrid_sth +
										float(weights_sth_benefits[5,5])*prop_hybrid_sth +
										float(weights_sth_benefits[6,5])*weather_pm_good +
										float(weights_sth_benefits[7,5])*temp_pm_good +
										float(weights_sth_benefits[8,5])*yesterday_hybrid_wsb_ind_sth)];
			
			sth_mode_c_score <- sth_mode_c_score +
									["hybrid_ind_sth"::(float(weights_sth_costs[1,5])*road_unsafe_hybrid_sth +
										float(weights_sth_costs[2,5])*yesterday_congestion_sth + 
										float(weights_sth_costs[3,5])*duration_hybrid_sth +
										float(weights_sth_costs[4,5])*cost_hybrid_sth +
										float(weights_sth_costs[5,5])*weather_pm_bad +
										float(weights_sth_costs[6,5])*temp_pm_bad)];					
		}
		
		//hybrid_wp_sth benebits
		
		//road_fun_hybrid_sth already calculated above
		//road_aes_hybrid_sth already calculated above
		//grade_pref_hybrid_sth already calculated above
		//neigh_pref_hybrid_sth already calculated above
		//prop_hybrid_sth already calculated above
		//weather_pm_good already calculated above
		//temp_pm_good already calculated above
		yesterday_hybrid_wsb_wp_sth <- ((yesterday_sth_mode = "hybrid_wp_sth") or 
											(yesterday_sth_mode = "wsb_wp_sth"))? 1 : 0;
		
		//hybrid_wp_sth costs
		
		//road_unsafe_hybrid_sth already calculated above
		//yesterday_congestion_sth already calculated above
		//duration_hybrid_sth already calculated above
		//cost_hybrid_sth already calculated above
		//weather_pm_bad already calculated above
		//temp_pm_bad already calculated above		
		
		if hybrid_wp_sth_av = true {
			
			sth_mode_b_score <- sth_mode_b_score +
									["hybrid_wp_sth"::(float(weights_sth_benefits[1,6])*road_fun_hybrid_sth + //matrix[c,r] 
										float(weights_sth_benefits[2,6])*road_aes_hybrid_sth +
										float(weights_sth_benefits[3,6])*grade_pref_hybrid_sth +
										float(weights_sth_benefits[4,6])*neigh_pref_hybrid_sth +
										float(weights_sth_benefits[5,6])*prop_hybrid_sth +
										float(weights_sth_benefits[6,6])*weather_pm_good +
										float(weights_sth_benefits[7,6])*temp_pm_good +
										float(weights_sth_benefits[8,6])*yesterday_hybrid_wsb_wp_sth)];
			
			sth_mode_c_score <- sth_mode_c_score +
									["hybrid_wp_sth"::(float(weights_sth_costs[1,6])*road_unsafe_hybrid_sth +
										float(weights_sth_costs[2,6])*yesterday_congestion_sth + 
										float(weights_sth_costs[3,6])*duration_hybrid_sth +
										float(weights_sth_costs[4,6])*cost_hybrid_sth +
										float(weights_sth_costs[5,6])*weather_pm_bad +
										float(weights_sth_costs[6,6])*temp_pm_bad)];
		}
		
		//wsb_ind_sth benefits
		
		road_fun_wsb_ind_sth <- (total_weighted_fun_wsb_walking_sth + total_weighted_fun_wsb_activity_sth)/
									(today_st_wsb_distance + today_wsb_th_walking_distance);
		road_aes_wsb_ind_sth <- (total_weighted_aes_wsb_walking_sth + total_weighted_aes_wsb_activity_sth)/
									(today_st_wsb_distance + today_wsb_th_walking_distance);
		grade_pref_wsb_sth <- length(same_grade) = 0? 0 : length(same_grade where (each.wsb_sth_last_time = true))/length(same_grade);
		neigh_pref_wsb_sth <- length(neighbourhood) = 0? 0 : length(neighbourhood where (each.wsb_sth_last_time = true))/length(neighbourhood);
		prop_wsb_sth <- length(same_school where (each.wsb_sth_last_time = true))/length(same_school);
		//weather_pm_good already calculated above
		//temp_pm_good already calculated above
		lasttime_wsb_sth <- (wsb_sth_last_time = true)? 1 : 0;		
		
		//wsb_ind_sth costs
		
		road_unsafe_wsb_ind_sth <- (total_weighted_unsafe_wsb_walking_sth + total_weighted_unsafe_wsb_activity_sth)/
										(today_st_wsb_distance + today_wsb_th_walking_distance);
		//yesterday_congestion_sth already calculated above
		duration_wsb_ind_sth <- min([((today_st_wsb_duration) + 
										(today_wsb_th_walking_duration))/(30*60), 1]);
		cost_wsb_ind_sth <- 0;
		//weather_pm_bad already calculated above
		//temp_pm_bad already calculated above
		
		if wsb_ind_sth_av = true {
		
			sth_mode_b_score <- sth_mode_b_score +
									["wsb_ind_sth"::(float(weights_sth_benefits[1,7])*road_fun_wsb_ind_sth + //matrix[c,r] 
										float(weights_sth_benefits[2,7])*road_aes_wsb_ind_sth +
										float(weights_sth_benefits[3,7])*grade_pref_wsb_sth +
										float(weights_sth_benefits[4,7])*neigh_pref_wsb_sth +
										float(weights_sth_benefits[5,7])*prop_wsb_sth +
										float(weights_sth_benefits[6,7])*weather_pm_good +
										float(weights_sth_benefits[7,7])*temp_pm_good +
										float(weights_sth_benefits[8,7])*lasttime_wsb_sth)];
			
			sth_mode_c_score <- sth_mode_c_score +
									["wsb_ind_sth"::(float(weights_sth_costs[1,7])*road_unsafe_wsb_ind_sth +
										float(weights_sth_costs[2,7])*yesterday_congestion_sth + 
										float(weights_sth_costs[3,7])*duration_wsb_ind_sth +
										float(weights_sth_costs[4,7])*cost_wsb_ind_sth +
										float(weights_sth_costs[5,7])*weather_pm_bad +
										float(weights_sth_costs[6,7])*temp_pm_bad)];					
		}
		
		//wsb_wp_sth benefits
		
		road_fun_wsb_wp_sth <- (total_weighted_fun_wsb_driving_sth + total_weighted_fun_wsb_activity_sth)/
									(today_wsb_th_driving_distance + today_st_wsb_distance);
		road_aes_wsb_wp_sth <- (total_weighted_aes_wsb_driving_sth + total_weighted_aes_wsb_activity_sth)/
									(today_wsb_th_driving_distance + today_st_wsb_distance);
		//grade_pref_wsb_sth already calculated above
		//neigh_pref_wsb_sth already calculated above
		//prop_wsb_sth already calculated above
		//weather_pm_good already calculated above
		//temp_pm_good already calculated above
		//lasttime_wsb_sth already calculated above
		
		//wsb_wp_sth costs
		
		road_unsafe_wsb_wp_sth <- (total_weighted_unsafe_wsb_driving_sth + total_weighted_unsafe_wsb_activity_sth)/
										(today_wsb_th_driving_distance + today_st_wsb_distance);
		//yesterday_congestion_sth already calculated above
		duration_wsb_wp_sth <- min([((today_wsb_th_driving_duration) + 
										(today_st_wsb_duration))/(40*60), 1]);
		
		if daily_family_income > 0 {
			cost_wsb_wp_sth <- ((fuel_cost * today_wsb_th_driving_distance) + 0)/(prop_fuel*daily_family_income) > 1? 1:((fuel_cost * today_wsb_th_driving_distance) + 0)/(prop_fuel*daily_family_income);
		} else {
			cost_wsb_wp_sth <- 1;
		}
		//weather_pm_bad already calculated above
		//temp_pm_bad already calculated above
		
		if wsb_wp_sth_av = true {
		
			sth_mode_b_score <- sth_mode_b_score +
									["wsb_wp_sth"::(float(weights_sth_benefits[1,8])*road_fun_wsb_wp_sth + //matrix[c,r] 
										float(weights_sth_benefits[2,8])*road_aes_wsb_wp_sth +
										float(weights_sth_benefits[3,8])*grade_pref_wsb_sth +
										float(weights_sth_benefits[4,8])*neigh_pref_wsb_sth +
										float(weights_sth_benefits[5,8])*prop_wsb_sth +
										float(weights_sth_benefits[6,8])*weather_pm_good +
										float(weights_sth_benefits[7,8])*temp_pm_good +
										float(weights_sth_benefits[8,8])*lasttime_wsb_sth)];
			
			sth_mode_c_score <- sth_mode_c_score +
									["wsb_wp_sth"::(float(weights_sth_costs[1,8])*road_unsafe_wsb_wp_sth +
										float(weights_sth_costs[2,8])*yesterday_congestion_sth + 
										float(weights_sth_costs[3,8])*duration_wsb_wp_sth +
										float(weights_sth_costs[4,8])*cost_wsb_wp_sth +
										float(weights_sth_costs[5,8])*weather_pm_bad +
										float(weights_sth_costs[6,8])*temp_pm_bad)];					
		}
		
		//write "Child " + index + "sth_mode_b_score for all: " + sth_mode_b_score;
		//write "Child " + index + "sth_mode_c_score for all: " + sth_mode_c_score;
		
		//sorting the benefit scores map
		sth_mode_b_score_sorted <- (sth_mode_b_score.pairs collect (each.key::each.value)) sort_by(each.value, each.key);
		
		//ranking the benefit scores map
		sth_b_score_ranked <- [];
		
		int b_count <- 1;
		int b_rank <- 1;
		float prev_b_value <- -1.0;
		
		loop i over: sth_mode_b_score_sorted.pairs {
    		if i.value != prev_b_value {  
        		b_rank <- b_count;  // Update rank only if value changes
    		}
    		sth_b_score_ranked <- sth_b_score_ranked + [string(i.key)::b_rank];
   			prev_b_value <- i.value;  // Update previous value
   			b_count <- b_count + 1;  // Increase count (but not always rank)
		}		
		
		//sorting the cost scores map
		sth_mode_c_score_sorted <- (sth_mode_c_score.pairs collect (each.key::each.value)) sort_by(each.value, each.key);
		
		//ranking the cost scores map
		sth_c_score_ranked <- [];
		
		int c_count <- 1;
		int c_rank <- 1;
		float prev_c_value <- -1.0;
		
		loop i over: sth_mode_c_score_sorted.pairs {
    		if i.value != prev_c_value {  
        		c_rank <- c_count;  // Update rank only if value changes
    		}
    		sth_c_score_ranked <- sth_c_score_ranked + [string(i.key)::c_rank];
   			prev_c_value <- i.value;  // Update previous value
   			c_count <- c_count + 1;  // Increase count (but not always rank)
		}
		
		//combining the benefit and cost ranks
		
		sth_rank_combined <- [];
		
		loop i over: sth_b_score_ranked.pairs{
			
			sth_rank_combined <- sth_rank_combined + [string(i.key)::(i.value - sth_c_score_ranked[string(i.key)])];
			
		}
		
		//using "where" below generates a list instead of a map and 
		//therefore need to recast it as a map
		
		sth_max_rank <- (sth_rank_combined.pairs where (each.value = max_of(sth_rank_combined, each)));

		if empty(sth_max_rank) = false {
			today_sth_mode <- string((one_of(sth_max_rank.pairs)).key); //pick today's sth mode
		} else {
			today_sth_mode <- driving_sth_enabled? "driving_sth":"schoolbus_sth"; //default as driving/schoolbus reflective of motor dependence
		}
		
		
		//write "Child " + index + "'s sth_b_score_ranked:" + sth_b_score_ranked;
		//write "Child " + index + "'s sth_c_score_ranked:" + sth_c_score_ranked;
		//write "Child " + index + "'s sth mode today: " + today_sth_mode;
		
		//if WSB is chosen then set wsb_sth_last_time to true
		//if WSB not chosen when it is available today, then set wsb_sth_last_time to false
		
		if (today_sth_mode = "wsb_ind_sth") or (today_sth_mode = "wsb_wp_sth") {
			wsb_sth_last_time <- true;
		} else if school_attend.wsb_sth_today = true {
			wsb_sth_last_time <- false;
		}
		
		//clear all maps declared at last just in case
		//sth_mode_b_score <- [];
		//sth_mode_b_score_sorted <- [];
		//sth_mode_c_score <- [];
		//sth_mode_c_score_sorted <- [];
		//sth_c_score_ranked <- [];
		//sth_b_score_ranked <- [];
		//sth_rank_combined <- [];
		//sth_max_rank <- [];
		
	}
	
	action select_leave_home_time {
	//Based on the chosen hts mode for today, determine the available time window for the child to leave home 
	//and select a random leave home time within that range; need to check whether it is negative

		if today_hts_mode = "driving_hts" {
			//earliest leave home time
			if waking_time add_minutes
				morning_prep_duration >
					school_attend.opening_time minus_seconds
						today_hts_driving_duration {
							earliest_leave_home_time <- waking_time add_minutes morning_prep_duration;
						} else {
							earliest_leave_home_time <- school_attend.opening_time minus_seconds today_hts_driving_duration;
						}			
			
			//latest leave home time
			if (num_employed_parent < num_parent) {
				latest_leave_home_time <- school_attend.starting_time minus_seconds today_hts_driving_duration;
			} else if 
				school_attend.starting_time minus_seconds today_hts_driving_duration < 
					parent_work_start_time minus_minutes parent_commute_duration minus_seconds today_hts_driving_duration {
						latest_leave_home_time <- school_attend.starting_time minus_seconds today_hts_driving_duration;
					} else {
						latest_leave_home_time <- parent_work_start_time minus_minutes parent_commute_duration minus_seconds today_hts_driving_duration;
			}		
		}
		
		if today_hts_mode = "walking_ind_hts" {
			//earliest leave home time
			if waking_time add_minutes
				morning_prep_duration >
					school_attend.opening_time minus_seconds
						today_hts_walking_duration_child {
							earliest_leave_home_time <- waking_time add_minutes morning_prep_duration;
						} else {
							earliest_leave_home_time <- school_attend.opening_time minus_seconds today_hts_walking_duration_child;
						}
						
			//latest leave home time
			latest_leave_home_time <- school_attend.starting_time minus_seconds today_hts_walking_duration_child;		
		}
		
		if today_hts_mode = "walking_wp_hts" {
			//earliest leave home time
			if waking_time add_minutes
				morning_prep_duration >
					school_attend.opening_time minus_seconds
						today_hts_walking_duration_child {
							earliest_leave_home_time <- waking_time add_minutes morning_prep_duration;
						} else {
							earliest_leave_home_time <- school_attend.opening_time minus_seconds today_hts_walking_duration_child;
						}
									
			//latest leave home time
			if (num_employed_parent < num_parent) {
				latest_leave_home_time <- school_attend.starting_time minus_seconds today_hts_walking_duration_child;
			} else if (parent_commute_mode = "driving") {
				if school_attend.starting_time minus_seconds today_hts_walking_duration_child <
					parent_work_start_time minus_minutes parent_commute_duration minus_seconds today_sth_walking_duration_adult minus_seconds today_hts_walking_duration_child {
						latest_leave_home_time <- school_attend.starting_time minus_seconds today_hts_walking_duration_child;
					} else {
						latest_leave_home_time <- parent_work_start_time minus_minutes parent_commute_duration minus_seconds today_sth_walking_duration_adult minus_seconds today_hts_walking_duration_child;
					}
			} else if (parent_commute_mode = "walking") {
				if school_attend.starting_time minus_seconds today_hts_walking_duration_child <
					parent_work_start_time minus_minutes parent_commute_duration minus_seconds today_hts_walking_duration_child {
						latest_leave_home_time <- school_attend.starting_time minus_seconds today_hts_walking_duration_child;
					} else {
						latest_leave_home_time <- parent_work_start_time minus_minutes parent_commute_duration minus_seconds today_hts_walking_duration_child;
					}
			}	
		}
		
		if today_hts_mode = "schoolbus_hts" {
			//earliest leave home time
			if waking_time add_minutes
				morning_prep_duration >
					school_attend.schoolbus_hts_arrival_time minus_seconds 
						today_hts_schoolbus_duration {
							earliest_leave_home_time <- waking_time add_minutes 
																morning_prep_duration;
						} else {
							earliest_leave_home_time <- school_attend.schoolbus_hts_arrival_time minus_seconds 
																today_hts_schoolbus_duration;
						}
						
			//latest leave home time		  
			latest_leave_home_time <- school_attend.schoolbus_hts_arrival_time minus_seconds 
											today_hts_schoolbus_duration;
		}
		
		if today_hts_mode = "hybrid_ind_hts" {
			//earliest leave home time
			if waking_time add_minutes
				morning_prep_duration >
					school_attend.opening_time minus_seconds 
						today_ht_dropoff_driving_duration minus_seconds
							today_dropoff_ts_walking_duration_child {
								earliest_leave_home_time <- waking_time add_minutes morning_prep_duration;
							} else {
								earliest_leave_home_time <- school_attend.opening_time minus_seconds 
																today_ht_dropoff_driving_duration minus_seconds
																	today_dropoff_ts_walking_duration_child;
							} 			
			
			//latest leave home time
			if (num_employed_parent < num_parent) {
				latest_leave_home_time <- school_attend.starting_time minus_seconds 
												today_ht_dropoff_driving_duration minus_seconds
													today_dropoff_ts_walking_duration_child;
			} else {
				if school_attend.starting_time minus_seconds 
										today_ht_dropoff_driving_duration minus_seconds
											today_dropoff_ts_walking_duration_child <
												 parent_work_start_time minus_minutes 
												 	parent_commute_duration add_seconds
												 		today_ht_dropoff_driving_duration {
												 			latest_leave_home_time <- school_attend.starting_time minus_seconds 
																						today_ht_dropoff_driving_duration minus_seconds
																							today_dropoff_ts_walking_duration_child;
												 		} else {
												 			latest_leave_home_time <- parent_work_start_time minus_minutes 
												 										parent_commute_duration add_seconds
												 											today_ht_dropoff_driving_duration;
												 		}						 		
			}
		}
		
		if today_hts_mode = "hybrid_wp_hts" {
			//earliest leave home time
			if waking_time add_minutes
				morning_prep_duration >
					school_attend.opening_time minus_seconds 
						today_ht_dropoff_driving_duration minus_seconds
							today_dropoff_ts_walking_duration_child {
								earliest_leave_home_time <- waking_time add_minutes morning_prep_duration;
							} else {
								earliest_leave_home_time <- school_attend.opening_time minus_seconds 
																today_ht_dropoff_driving_duration minus_seconds
																	today_dropoff_ts_walking_duration_child;
							} 			
			
			//latest leave home time
			if (num_employed_parent < num_parent) {
				latest_leave_home_time <- school_attend.starting_time minus_seconds 
												today_ht_dropoff_driving_duration minus_seconds
													today_dropoff_ts_walking_duration_child;
			} else {
				if school_attend.starting_time minus_seconds 
										today_ht_dropoff_driving_duration minus_seconds
											today_dropoff_ts_walking_duration_child <
												 parent_work_start_time minus_minutes 
												 	parent_commute_duration minus_seconds
												 		today_st_dropoff_walking_duration_adult minus_seconds
												 			today_ht_dropoff_driving_duration {
												 			latest_leave_home_time <- school_attend.starting_time minus_seconds 
																						today_ht_dropoff_driving_duration minus_seconds
																							today_dropoff_ts_walking_duration_child;
												 		} else {
												 			latest_leave_home_time <- parent_work_start_time minus_minutes 
												 											parent_commute_duration minus_seconds
												 												today_st_dropoff_walking_duration_adult minus_seconds
												 													today_ht_dropoff_driving_duration;
												 		}						 		
			}			
		}
		
		if today_hts_mode = "wsb_ind_hts" {
			//earliest leave home time
			earliest_leave_home_time <- waking_time add_minutes morning_prep_duration;
			
			//latest leave home time
			latest_leave_home_time <- school_attend.wsb_gathering_time minus_seconds today_ht_wsb_walking_duration;
			
		}
		
		if today_hts_mode = "wsb_wp_hts" {
			//earliest leave home time
			earliest_leave_home_time <- waking_time add_minutes morning_prep_duration;
			
			//latest leave home time
			if (num_employed_parent < num_parent) {
				latest_leave_home_time <- school_attend.wsb_gathering_time minus_seconds 
												today_ht_wsb_driving_duration;
			} else {
				if school_attend.wsb_gathering_time minus_seconds today_ht_wsb_driving_duration <
					parent_work_start_time minus_minutes 
						parent_commute_duration minus_seconds 
							today_ht_wsb_driving_duration {
								latest_leave_home_time <- school_attend.wsb_gathering_time minus_seconds 
																today_ht_wsb_driving_duration;
							} else {
								latest_leave_home_time <- parent_work_start_time minus_minutes 
																parent_commute_duration minus_seconds 
																	today_ht_wsb_driving_duration;
							}
			}
		}
		
		//select a random leave home time
		
		date leave_home_time_full <- earliest_leave_home_time add_seconds 
			rnd(int(latest_leave_home_time - earliest_leave_home_time));
		
		//round it as the time-step is 1 minute;
		leave_home_time <- date(leave_home_time_full.year, 
								leave_home_time_full.month, 
								leave_home_time_full.day,
								leave_home_time_full.hour, 
								leave_home_time_full.minute, 
								0);
	}
	
	action select_leave_school_time {
	//Based on the chosen sth mode for today, determine the available time window for the child to leave school 
	//and select a random leave home time within that range.

		if today_sth_mode = "driving_sth" {
			//earliest leave school time
			if (num_employed_parent < num_parent) {
				earliest_leave_school_time <- school_attend.ending_time;
			} else {
				if parent_work_end_time plus_minutes parent_commute_duration > 
						school_attend.ending_time {
							earliest_leave_school_time <- parent_work_end_time plus_minutes parent_commute_duration;
					} else {
						earliest_leave_school_time <- school_attend.ending_time;
					}											
			}
			
			//latest leave school time
			latest_leave_school_time <- school_attend.closing_time; 
		}
		
		if today_sth_mode = "walking_ind_sth" {
			//earliest leave school time
			earliest_leave_school_time <- school_attend.ending_time;
			
			//latest leave school time
			latest_leave_school_time <- school_attend.closing_time;
		}
		
		if today_sth_mode = "walking_wp_sth" {
			//earliest leave school time
			if (num_employed_parent < num_parent) {
				earliest_leave_school_time <- school_attend.ending_time;
			} else if (parent_commute_mode = "driving") {
				if parent_work_end_time plus_minutes 
					parent_commute_duration plus_seconds
						today_hts_walking_duration_adult >
							school_attend.ending_time {
								earliest_leave_school_time <- parent_work_end_time plus_minutes 
																parent_commute_duration plus_seconds
																	today_hts_walking_duration_adult;
							} else {
								earliest_leave_school_time <- school_attend.ending_time;
							}
			} else if (parent_commute_mode = "walking") {
				if parent_work_end_time plus_minutes 
					parent_commute_duration >
						school_attend.ending_time {
							earliest_leave_school_time <- parent_work_end_time plus_minutes 
															parent_commute_duration;
						} else {
							earliest_leave_school_time <- school_attend.ending_time;
						}
			}
			
			//latest leave school time
			latest_leave_school_time <- school_attend.closing_time;
		}
		
		if today_sth_mode = "schoolbus_sth" {
			//earliest leave school time
			earliest_leave_school_time <- school_attend.schoolbus_sth_departure_time;
			
			//latest leave school time
			latest_leave_school_time <- school_attend.schoolbus_sth_departure_time;
		}
		
		if today_sth_mode = "hybrid_ind_sth" {
			//earliest leave school time
			if (num_employed_parent < num_parent) {
				earliest_leave_school_time <- school_attend.ending_time;
			} else {
				if parent_work_end_time plus_minutes 
					parent_commute_duration minus_seconds
						today_st_dropoff_walking_duration_child >
							school_attend.ending_time {
								earliest_leave_school_time <- parent_work_end_time plus_minutes 
																	parent_commute_duration minus_seconds
																		today_st_dropoff_walking_duration_child;
							} else {
								earliest_leave_school_time <- school_attend.ending_time;
							}
			}
			
			//latest leave school time
			latest_leave_school_time <- school_attend.closing_time;
		}
		
		if today_sth_mode = "hybrid_wp_sth" {
			//earliest leave school time
			if (num_employed_parent < num_parent) {
				earliest_leave_school_time <- school_attend.ending_time;
			} else {
				if parent_work_end_time plus_minutes 
					parent_commute_duration plus_seconds
						today_dropoff_ts_walking_duration_adult >
							school_attend.ending_time {
								earliest_leave_school_time <- parent_work_end_time plus_minutes 
																	parent_commute_duration plus_seconds
																		today_dropoff_ts_walking_duration_adult;
							} else {
								earliest_leave_school_time <- school_attend.ending_time;
							}
			}
			
			//latest leave school time
			latest_leave_school_time <- school_attend.closing_time;
		}
		
		if today_sth_mode = "wsb_ind_sth" {
			//earliest leave school time
			earliest_leave_school_time <- school_attend.ending_time;
			//latest leave school time
			latest_leave_school_time <- school_attend.ending_time;
		}
		
		if today_sth_mode = "wsb_wp_sth" {
			//earliest leave school time
			earliest_leave_school_time <- school_attend.ending_time;
			//latest leave school time
			latest_leave_school_time <- school_attend.ending_time;
		}
		
		//select a random leave school time
		
		date leave_school_time_full <- earliest_leave_school_time add_seconds 
			rnd(int(latest_leave_school_time - earliest_leave_school_time));
		
		//round it as the time-step is 1 minute;
		leave_school_time <- date(leave_school_time_full.year, 
									leave_school_time_full.month, 
									leave_school_time_full.day,
									leave_school_time_full.hour, 
									leave_school_time_full.minute, 
									0);
		
			
	}
	

	action summarise_child_encountered_hts {
		
			num_enc_total_hts_today <- length(remove_duplicates(list_enc_hts_today["total"]));
			num_enc_driving_hts_today <- length(remove_duplicates(list_enc_hts_today["driving"]));
			num_enc_walking_ind_hts_today <- length(remove_duplicates(list_enc_hts_today["walking_ind"]));
			num_enc_walking_wp_hts_today <- length(remove_duplicates(list_enc_hts_today["walking_wp"]));
			num_enc_hybrid_ind_walking_hts_today <- length(remove_duplicates(list_enc_hts_today["hybrid_ind_walking"]));
			num_enc_hybrid_wp_walking_hts_today <- length(remove_duplicates(list_enc_hts_today["hybrid_wp_walking"]));
			num_enc_hybrid_ind_driving_hts_today <- length(remove_duplicates(list_enc_hts_today["hybrid_ind_driving"]));
			num_enc_hybrid_wp_driving_hts_today <- length(remove_duplicates(list_enc_hts_today["hybrid_wp_driving"]));
			num_enc_hybrid_ind_hts_today <- length(remove_duplicates(list_enc_hts_today["hybrid_ind"]));
			num_enc_hybrid_wp_hts_today <- length(remove_duplicates(list_enc_hts_today["hybrid_wp"]));
	}
	
	action summarise_child_encountered_sth {
		
			num_enc_total_sth_today <- length(remove_duplicates(list_enc_sth_today["total"]));
			num_enc_driving_sth_today <- length(remove_duplicates(list_enc_sth_today["driving"]));
			num_enc_walking_ind_sth_today <- length(remove_duplicates(list_enc_sth_today["walking_ind"]));
			num_enc_walking_wp_sth_today <- length(remove_duplicates(list_enc_sth_today["walking_wp"]));
			num_enc_hybrid_ind_walking_sth_today <- length(remove_duplicates(list_enc_sth_today["hybrid_ind_walking"]));
			num_enc_hybrid_wp_walking_sth_today <- length(remove_duplicates(list_enc_sth_today["hybrid_wp_walking"]));
			num_enc_hybrid_ind_driving_sth_today <- length(remove_duplicates(list_enc_sth_today["hybrid_ind_driving"]));
			num_enc_hybrid_wp_driving_sth_today <- length(remove_duplicates(list_enc_sth_today["hybrid_wp_driving"]));
			num_enc_hybrid_ind_sth_today <- length(remove_duplicates(list_enc_sth_today["hybrid_ind"]));
			num_enc_hybrid_wp_sth_today <- length(remove_duplicates(list_enc_sth_today["hybrid_wp"]));
	}	
	
	action end_of_day {
		
//		write "Child " + index + "'s number encountered hts today is logical: " + string(num_enc_total_hts_today >= (num_enc_driving_hts_today +
//																												num_enc_walking_ind_hts_today +
//																												 num_enc_walking_wp_hts_today +
//																												 num_enc_hybrid_ind_hts_today +
//																												 num_enc_hybrid_wp_hts_today));
//		
//		write "Child " + index + "'s number encountered sth today is logical: " + string(num_enc_total_sth_today >= (num_enc_driving_sth_today +
//																												num_enc_walking_ind_sth_today +
//																												 num_enc_walking_wp_sth_today +
//																												 num_enc_hybrid_ind_sth_today +
//																												 num_enc_hybrid_wp_sth_today));
//		
		
		//transfer today's modes to yesterday
		yesterday_hts_mode <- today_hts_mode;
		today_hts_mode <- nil;
		yesterday_sth_mode <- today_sth_mode;
		today_sth_mode <- nil;

		//transfer today's encounter number to yesterday
		
		//hts
		num_enc_total_hts_yesterday <- num_enc_total_hts_today;

		num_enc_driving_hts_yesterday <- num_enc_driving_hts_today;
		num_enc_walking_ind_hts_yesterday <- num_enc_walking_ind_hts_today;
		num_enc_walking_wp_hts_yesterday <- num_enc_walking_wp_hts_today;

		num_enc_hybrid_ind_walking_hts_yesterday <- num_enc_hybrid_ind_walking_hts_today;
		num_enc_hybrid_wp_walking_hts_yesterday <- num_enc_hybrid_wp_walking_hts_today;

		num_enc_hybrid_ind_driving_hts_yesterday <- num_enc_hybrid_ind_driving_hts_today;
		num_enc_hybrid_wp_driving_hts_yesterday <- num_enc_hybrid_wp_driving_hts_today;

		num_enc_hybrid_ind_hts_yesterday <- num_enc_hybrid_ind_hts_today;
		num_enc_hybrid_wp_hts_yesterday <- num_enc_hybrid_wp_hts_today;
		
		num_enc_total_hts_today <- nil;
		num_enc_driving_hts_today <- nil;
		num_enc_walking_ind_hts_today <- nil;
		num_enc_walking_wp_hts_today <- nil;
		num_enc_hybrid_ind_walking_hts_today <- nil;
		num_enc_hybrid_wp_walking_hts_today <- nil;
		num_enc_hybrid_ind_driving_hts_today <- nil;
		num_enc_hybrid_wp_driving_hts_today <- nil;
		num_enc_hybrid_ind_hts_today <- nil;
		num_enc_hybrid_wp_hts_today <- nil;
		
		//clean the encountered list
		loop i over: list_enc_hts_today.keys {
			list_enc_hts_today[i] <- nil;
		}	
		
		//sth
		num_enc_total_sth_yesterday <- num_enc_total_sth_today;

		num_enc_driving_sth_yesterday <- num_enc_driving_sth_today;
		num_enc_walking_ind_sth_yesterday <- num_enc_walking_ind_sth_today;
		num_enc_walking_wp_sth_yesterday <- num_enc_walking_wp_sth_today;

		num_enc_hybrid_ind_walking_sth_yesterday <- num_enc_hybrid_ind_walking_sth_today;
		num_enc_hybrid_wp_walking_sth_yesterday <- num_enc_hybrid_wp_walking_sth_today;

		num_enc_hybrid_ind_driving_sth_yesterday <- num_enc_hybrid_ind_driving_sth_today;
		num_enc_hybrid_wp_driving_sth_yesterday <- num_enc_hybrid_wp_driving_sth_today;

		num_enc_hybrid_ind_sth_yesterday <- num_enc_hybrid_ind_sth_today;
		num_enc_hybrid_wp_sth_yesterday <- num_enc_hybrid_wp_sth_today;
		
		num_enc_total_sth_today <- nil;
		num_enc_driving_sth_today <- nil;
		num_enc_walking_ind_sth_today <- nil;
		num_enc_walking_wp_sth_today <- nil;
		num_enc_hybrid_ind_walking_sth_today <- nil;
		num_enc_hybrid_wp_walking_sth_today <- nil;
		num_enc_hybrid_ind_driving_sth_today <- nil;
		num_enc_hybrid_wp_driving_sth_today <- nil;
		num_enc_hybrid_ind_sth_today <- nil;
		num_enc_hybrid_wp_sth_today <- nil;
		
		//clean the encountered list
		loop i over: list_enc_sth_today.keys {
			list_enc_sth_today[i] <- nil;
		}	
		
	}

	/*REFLEXES */
	
	reflex start_of_day_update when:	current_date.hour = 0 and 
										current_date.minute = 1 and
										current_date.second = 0 { //updates at the 00:01 of each day
		do disable_all_mode_availability;
		do disable_leave_time;
		do update_time;
		
	}
	
	reflex morning_plan when: current_date = waking_time {
	//plan morning commute, including assess hts mode availability, hts mode, leaving home time
		
		do assess_hts_mode_availability;
		do select_hts_mode;
		do select_leave_home_time;
	}
	
	reflex start_commute_hts when: current_date = leave_home_time {
		
		switch today_hts_mode { //similar to case_when in R
			match "driving_hts" {	objective <- "to_school"; 
									state <- "hts"; 
									target <- centroid(school_attend);
								}
			match "walking_ind_hts" {	objective <- "to_school"; 
										state <- "hts";
										target <- centroid(school_attend);
									}
			match "walking_wp_hts" {	objective <- "to_school"; 
										state <- "hts";
										target <- centroid(school_attend);
									}
			match "schoolbus_hts" {	objective <- "to_school"; 
									state <- "hts";
									target <- centroid(school_attend);
									} 
			match "hybrid_ind_hts" {objective <- "to_drop_pick_location"; 
									state <- "ht_drop_pick_location";
									target <- centroid(preferred_drop_pick_location);
									} 
			match "hybrid_wp_hts" {	objective <- "to_drop_pick_location"; 
									state <- "ht_drop_pick_location";
									target <- centroid(preferred_drop_pick_location);
									} 
			match "wsb_ind_hts" {	objective <- "to_wsb_location"; 
									state <- "ht_wsb_location";
									target <- centroid(preferred_wsb_location);
								}  
			match "wsb_wp_hts" {objective <- "to_wsb_location"; 
								state <- "ht_wsb_location";
								target <- centroid(preferred_wsb_location);
								}
		}

		//individual move statement cannot be stated here; need reflex
	}
	
	reflex commute_driving_hts when: 	today_hts_mode = "driving_hts" and
										objective = "to_school" and
										state = "hts" {
		do goto target: target on: car_road_graph speed: car_speed;
		
		if (location distance_to target) > stop_encounter_distance {
			
			list_enc_hts_today["total"] <- list_enc_hts_today["total"] +
												where(child at_distance encounter_distance, each.state = "hts" or 
																				each.state = "ht_drop_pick_location" or
																				each.state = "drop_pick_location_ts" or
																				each.state = "ht_wsb_location" or
																				each.state = "wsb_location_ts");
																				
			list_enc_hts_today["driving"] <- list_enc_hts_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "driving_hts"));
													
			list_enc_hts_today["walking_ind"] <- list_enc_hts_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_ind_hts"));
													
			list_enc_hts_today["walking_wp"] <- list_enc_hts_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_wp_hts"));
													
			list_enc_hts_today["hybrid_ind_walking"] <- list_enc_hts_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_walking"] <- list_enc_hts_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind_driving"] <- list_enc_hts_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_driving"] <- list_enc_hts_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind"] <- list_enc_hts_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_ind_hts"));
														
			list_enc_hts_today["hybrid_wp"] <- list_enc_hts_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_wp_hts"));
		}
		
		if target = location { //arrival at school
			target <- nil;
			state <- "at_school";
			objective <- "nil_objective";
			
			do summarise_child_encountered_hts;
			
			// write "Child " + index + " driving total encountered list: " + list_enc_hts_today["total"];
			// write "Child " + index + " driving total encountered number: " + num_enc_total_hts_today;
			// write "Child " + index + " driving encountered driving list: " + list_enc_hts_today["driving"];
			// write "Child " + index + " driving encountered driving number: " + num_enc_driving_hts_today;
			// write "Child " + index + " driving encountered walking_ind list: " + list_enc_hts_today["walking_ind"];
			// write "Child " + index + " driving encountered walking_ind number: " + num_enc_walking_ind_hts_today;
			// write "Child " + index + " driving encountered walking_wp list: " + list_enc_hts_today["walking_wp"];
			// write "Child " + index + " driving encountered walking_wp number: " + num_enc_walking_wp_hts_today;
		}
	}
	
	reflex commute_schoolbus_hts when: 	today_hts_mode = "schoolbus_hts" and
										objective = "to_school" and
										state = "hts" {
		do goto target: target on: car_road_graph speed: schoolbus_speed;
		
		//counting
		if (location distance_to target) > stop_encounter_distance {
			
			list_enc_hts_today["total"] <- list_enc_hts_today["total"] +
												where(child at_distance encounter_distance, 	each.state = "hts" or 
																				each.state = "ht_drop_pick_location" or
																				each.state = "drop_pick_location_ts" or
																				each.state = "ht_wsb_location" or
																				each.state = "wsb_location_ts");
																				
			list_enc_hts_today["driving"] <- list_enc_hts_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "driving_hts"));
													
			list_enc_hts_today["walking_ind"] <- list_enc_hts_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_ind_hts"));
													
			list_enc_hts_today["walking_wp"] <- list_enc_hts_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_wp_hts"));
													
			list_enc_hts_today["hybrid_ind_walking"] <- list_enc_hts_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_walking"] <- list_enc_hts_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind_driving"] <- list_enc_hts_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_driving"] <- list_enc_hts_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind"] <- list_enc_hts_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_ind_hts"));
														
			list_enc_hts_today["hybrid_wp"] <- list_enc_hts_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_wp_hts"));
		}
		
		if target = location { //arrival at school
			target <- nil;
			state <- "at_school";
			objective <- "nil_objective";
			
			do summarise_child_encountered_hts;
			
			// write "Child " + index + " driving total encountered list: " + list_enc_hts_today["total"];
			// write "Child " + index + " driving total encountered number: " + num_enc_total_hts_today;
			// write "Child " + index + " driving encountered driving list: " + list_enc_hts_today["driving"];
			// write "Child " + index + " driving encountered driving number: " + num_enc_driving_hts_today;
			// write "Child " + index + " driving encountered walking_ind list: " + list_enc_hts_today["walking_ind"];
			// write "Child " + index + " driving encountered walking_ind number: " + num_enc_walking_ind_hts_today;
			// write "Child " + index + " driving encountered walking_wp list: " + list_enc_hts_today["walking_wp"];
			// write "Child " + index + " driving encountered walking_wp number: " + num_enc_walking_wp_hts_today;
		}
	}
	
	reflex commute_walking_hts when: 	(today_hts_mode = "walking_ind_hts" or
										 today_hts_mode = "walking_wp_hts") and
										objective = "to_school" and
										state = "hts" {
											
		do goto target: target on: walk_road_graph speed: child_walking_speed;
		
		if (location distance_to target) > stop_encounter_distance {			

			list_enc_hts_today["total"] <- list_enc_hts_today["total"] +
												where(child at_distance encounter_distance, each.state = "hts" or 
																				each.state = "ht_drop_pick_location" or
																				each.state = "drop_pick_location_ts" or
																				each.state = "ht_wsb_location" or
																				each.state = "wsb_location_ts");
																				
			list_enc_hts_today["driving"] <- list_enc_hts_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "driving_hts"));
													
			list_enc_hts_today["walking_ind"] <- list_enc_hts_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_ind_hts"));
													
			list_enc_hts_today["walking_wp"] <- list_enc_hts_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_wp_hts"));
													
			list_enc_hts_today["hybrid_ind_walking"] <- list_enc_hts_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_walking"] <- list_enc_hts_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind_driving"] <- list_enc_hts_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_driving"] <- list_enc_hts_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind"] <- list_enc_hts_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_ind_hts"));
														
			list_enc_hts_today["hybrid_wp"] <- list_enc_hts_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_wp_hts"));
			
		}
		
		if location = target { //arrival at school
			target <- nil;
			state <- "at_school";
			objective <- "nil_objective";
			
			do summarise_child_encountered_hts;
			
			// write "Child " + index + " walking total encountered list: " + list_enc_hts_today["total"];
			// write "Child " + index + " walking total encountered number: " + num_enc_total_hts_today;
			// write "Child " + index + " walking encountered driving list: " + list_enc_hts_today["driving"];
			// write "Child " + index + " walking encountered driving number: " + num_enc_driving_hts_today;
			// write "Child " + index + " walking encountered walking_ind list: " + list_enc_hts_today["walking_ind"];
			// write "Child " + index + " walking encountered walking_ind number: " + num_enc_walking_ind_hts_today;
			// write "Child " + index + " walking encountered walking_wp list: " + list_enc_hts_today["walking_wp"];
			// write "Child " + index + " walking encountered walking_wp number: " + num_enc_walking_wp_hts_today;
		}
											
	}
	
	reflex commute_hybrid_ind_ht_drop_pick_location when: (today_hts_mode = "hybrid_ind_hts") and
														   objective = "to_drop_pick_location" and
															state = "ht_drop_pick_location" {
											
		do goto target: target on: walk_road_graph speed: child_walking_speed;
		
		if (location distance_to centroid(school_attend)) > stop_encounter_distance {			

			list_enc_hts_today["total"] <- list_enc_hts_today["total"] +
												where(child at_distance encounter_distance, each.state = "hts" or 
																				each.state = "ht_drop_pick_location" or
																				each.state = "drop_pick_location_ts" or
																				each.state = "ht_wsb_location" or
																				each.state = "wsb_location_ts");
																				
			list_enc_hts_today["driving"] <- list_enc_hts_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "driving_hts"));
													
			list_enc_hts_today["walking_ind"] <- list_enc_hts_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_ind_hts"));
													
			list_enc_hts_today["walking_wp"] <- list_enc_hts_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_wp_hts"));
													
			list_enc_hts_today["hybrid_ind_walking"] <- list_enc_hts_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_walking"] <- list_enc_hts_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind_driving"] <- list_enc_hts_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_driving"] <- list_enc_hts_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind"] <- list_enc_hts_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_ind_hts"));
														
			list_enc_hts_today["hybrid_wp"] <- list_enc_hts_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_wp_hts"));
			
		}
		
		if location = target { //arrival at drop pick location
			state <- "at_drop_pick_location";
			target <- centroid(school_attend);
			state <- "drop_pick_location_ts";
			objective <- "to_school";
		}
											
	}
	
	reflex commute_hybrid_wp_ht_drop_pick_location when: (today_hts_mode = "hybrid_wp_hts") and
														   objective = "to_drop_pick_location" and
															state = "ht_drop_pick_location" {
											
		do goto target: target on: car_road_graph speed: car_speed;
		
		if (location distance_to centroid(school_attend)) > stop_encounter_distance {			

			list_enc_hts_today["total"] <- list_enc_hts_today["total"] +
												where(child at_distance encounter_distance, each.state = "hts" or 
																				each.state = "ht_drop_pick_location" or
																				each.state = "drop_pick_location_ts" or
																				each.state = "ht_wsb_location" or
																				each.state = "wsb_location_ts");
																				
			list_enc_hts_today["driving"] <- list_enc_hts_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "driving_hts"));
													
			list_enc_hts_today["walking_ind"] <- list_enc_hts_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_ind_hts"));
													
			list_enc_hts_today["walking_wp"] <- list_enc_hts_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_wp_hts"));
													
			list_enc_hts_today["hybrid_ind_walking"] <- list_enc_hts_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_walking"] <- list_enc_hts_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind_driving"] <- list_enc_hts_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_driving"] <- list_enc_hts_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind"] <- list_enc_hts_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_ind_hts"));
														
			list_enc_hts_today["hybrid_wp"] <- list_enc_hts_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_wp_hts"));
			
		}
		
		if location = target { //arrival at drop pick location
			state <- "at_drop_pick_location";
			target <- centroid(school_attend);
			state <- "drop_pick_location_ts";
			objective <- "to_school";
		}
	}
	
	reflex commute_hybrid_drop_pick_location_ts when: ((today_hts_mode = "hybrid_ind_hts") or 
													(today_hts_mode = "hybrid_wp_hts")) and 
													state = "drop_pick_location_ts" and
													objective = "to_school" {
											
		do goto target: target on: walk_road_graph speed: child_walking_speed;
		
		if (location distance_to target) > stop_encounter_distance {			

			list_enc_hts_today["total"] <- list_enc_hts_today["total"] +
												where(child at_distance encounter_distance, each.state = "hts" or 
																				each.state = "ht_drop_pick_location" or
																				each.state = "drop_pick_location_ts" or
																				each.state = "ht_wsb_location" or
																				each.state = "wsb_location_ts");
																				
			list_enc_hts_today["driving"] <- list_enc_hts_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "driving_hts"));
													
			list_enc_hts_today["walking_ind"] <- list_enc_hts_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_ind_hts"));
													
			list_enc_hts_today["walking_wp"] <- list_enc_hts_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_wp_hts"));
													
			list_enc_hts_today["hybrid_ind_walking"] <- list_enc_hts_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_walking"] <- list_enc_hts_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind_driving"] <- list_enc_hts_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_driving"] <- list_enc_hts_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind"] <- list_enc_hts_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_ind_hts"));
														
			list_enc_hts_today["hybrid_wp"] <- list_enc_hts_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_wp_hts"));
			
		}
		
		if location = target { //arrival at school
			target <- nil;
			state <- "at_school";
			objective <- "nil_objective";
			
			do summarise_child_encountered_hts;
			
			// write "Child " + index + " walking total encountered list: " + list_enc_hts_today["total"];
			// write "Child " + index + " walking total encountered number: " + num_enc_total_hts_today;
			// write "Child " + index + " walking encountered driving list: " + list_enc_hts_today["driving"];
			// write "Child " + index + " walking encountered driving number: " + num_enc_driving_hts_today;
			// write "Child " + index + " walking encountered walking_ind list: " + list_enc_hts_today["walking_ind"];
			// write "Child " + index + " walking encountered walking_ind number: " + num_enc_walking_ind_hts_today;
			// write "Child " + index + " walking encountered walking_wp list: " + list_enc_hts_today["walking_wp"];
			// write "Child " + index + " walking encountered walking_wp number: " + num_enc_walking_wp_hts_today;
		}
		
	}
	
	reflex commute_wsb_ind_ht_wsb_location when: (today_hts_mode = "wsb_ind_hts") and
														   objective = "to_wsb_location" and
															state = "ht_wsb_location" {
											
		do goto target: target on: walk_road_graph speed: child_walking_speed;
		
		if (location distance_to centroid(school_attend)) > stop_encounter_distance {			

			list_enc_hts_today["total"] <- list_enc_hts_today["total"] +
												where(child at_distance encounter_distance, each.state = "hts" or 
																				each.state = "ht_drop_pick_location" or
																				each.state = "drop_pick_location_ts" or
																				each.state = "ht_wsb_location" or
																				each.state = "wsb_location_ts");
																				
			list_enc_hts_today["driving"] <- list_enc_hts_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "driving_hts"));
													
			list_enc_hts_today["walking_ind"] <- list_enc_hts_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_ind_hts"));
													
			list_enc_hts_today["walking_wp"] <- list_enc_hts_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_wp_hts"));
													
			list_enc_hts_today["hybrid_ind_walking"] <- list_enc_hts_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_walking"] <- list_enc_hts_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind_driving"] <- list_enc_hts_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_driving"] <- list_enc_hts_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind"] <- list_enc_hts_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_ind_hts"));
														
			list_enc_hts_today["hybrid_wp"] <- list_enc_hts_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_wp_hts"));
			
		}
		
		if location = target { //arrival at wsb location
			state <- "at_wsb_location";
			target <- centroid(school_attend);
			state <- "wsb_location_ts";
			objective <- "to_school";
		}
											
	}
	
	reflex commute_wsb_wp_ht_wsb_location when: (today_hts_mode = "wsb_wp_hts") and
														   objective = "to_wsb_location" and
															state = "ht_wsb_location" {
											
		do goto target: target on: car_road_graph speed: car_speed;
		
		if (location distance_to centroid(school_attend)) > stop_encounter_distance {			

			list_enc_hts_today["total"] <- list_enc_hts_today["total"] +
												where(child at_distance encounter_distance, each.state = "hts" or 
																				each.state = "ht_drop_pick_location" or
																				each.state = "drop_pick_location_ts" or
																				each.state = "ht_wsb_location" or
																				each.state = "wsb_location_ts");
																				
			list_enc_hts_today["driving"] <- list_enc_hts_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "driving_hts"));
													
			list_enc_hts_today["walking_ind"] <- list_enc_hts_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_ind_hts"));
													
			list_enc_hts_today["walking_wp"] <- list_enc_hts_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_wp_hts"));
													
			list_enc_hts_today["hybrid_ind_walking"] <- list_enc_hts_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_walking"] <- list_enc_hts_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind_driving"] <- list_enc_hts_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_driving"] <- list_enc_hts_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind"] <- list_enc_hts_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_ind_hts"));
														
			list_enc_hts_today["hybrid_wp"] <- list_enc_hts_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_wp_hts"));
			
		}
		
		if location = target { //arrival at wsb location
			state <- "at_wsb_location";
			target <- centroid(school_attend);
			state <- "wsb_location_ts";
			objective <- "to_school";
		}
											
	}
	
	reflex commute_wsb_wsb_location_ts when: ((today_hts_mode = "wsb_ind_hts") or 
													(today_hts_mode = "wsb_wp_hts")) and 
													state = "wsb_location_ts" and
													objective = "to_school" {
											
		do goto target: target on: walk_road_graph speed: child_walking_speed;
		
		if (location distance_to target) > stop_encounter_distance {			

			list_enc_hts_today["total"] <- list_enc_hts_today["total"] +
												where(child at_distance encounter_distance, each.state = "hts" or 
																				each.state = "ht_drop_pick_location" or
																				each.state = "drop_pick_location_ts" or
																				each.state = "ht_wsb_location" or
																				each.state = "wsb_location_ts");
																				
			list_enc_hts_today["driving"] <- list_enc_hts_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "driving_hts"));
													
			list_enc_hts_today["walking_ind"] <- list_enc_hts_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_ind_hts"));
													
			list_enc_hts_today["walking_wp"] <- list_enc_hts_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "hts") and
													(each.today_hts_mode = "walking_wp_hts"));
													
			list_enc_hts_today["hybrid_ind_walking"] <- list_enc_hts_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_walking"] <- list_enc_hts_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_ts") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind_driving"] <- list_enc_hts_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_ind_hts"));
															
			list_enc_hts_today["hybrid_wp_driving"] <- list_enc_hts_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "ht_drop_pick_location") and
														(each.today_hts_mode = "hybrid_wp_hts"));
														
			list_enc_hts_today["hybrid_ind"] <- list_enc_hts_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_ind_hts"));
														
			list_enc_hts_today["hybrid_wp"] <- list_enc_hts_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "ht_drop_pick_location" or
														  each.state = "drop_pick_location_ts") and
														each.today_hts_mode = "hybrid_wp_hts"));
			
		}
		
		if location = target { //arrival at school
			target <- nil;
			state <- "at_school";
			objective <- "nil_objective";
			
			do summarise_child_encountered_hts;
			
			// write "Child " + index + " walking total encountered list: " + list_enc_hts_today["total"];
			// write "Child " + index + " walking total encountered number: " + num_enc_total_hts_today;
			// write "Child " + index + " walking encountered driving list: " + list_enc_hts_today["driving"];
			// write "Child " + index + " walking encountered driving number: " + num_enc_driving_hts_today;
			// write "Child " + index + " walking encountered walking_ind list: " + list_enc_hts_today["walking_ind"];
			// write "Child " + index + " walking encountered walking_ind number: " + num_enc_walking_ind_hts_today;
			// write "Child " + index + " walking encountered walking_wp list: " + list_enc_hts_today["walking_wp"];
			// write "Child " + index + " walking encountered walking_wp number: " + num_enc_walking_wp_hts_today;
		}
		
	}
	
	
	reflex afternoon_plan when:	current_date.hour = 12 and 
								current_date.minute = 2 and
								current_date.second = 0 {  //set at 12:02 to avoid overlapping with weather change
	//plan afternoon commute, including assess sth mode availability, sth mode, leaving school time
		do assess_sth_mode_availability;
		do select_sth_mode;
		do select_leave_school_time;
	}		
	
	reflex start_commute_sth when: current_date = leave_school_time {
		
		switch today_sth_mode {
			match "driving_sth" {	objective <- "to_home"; 
									state <- "sth"; 
									target <- centroid(home);
								}
			match "walking_ind_sth" {	objective <- "to_home"; 
										state <- "sth";
										target <- centroid(home);
									}
			match "walking_wp_sth" {	objective <- "to_home"; 
										state <- "sth";
										target <- centroid(home);
									}
			match "schoolbus_sth" {	objective <- "to_home"; 
									state <- "sth";
									target <- centroid(home);
									} 
			match "hybrid_ind_sth" {objective <- "to_drop_pick_location"; 
									state <- "st_drop_pick_location";
									target <- centroid(preferred_drop_pick_location);
									} 
			match "hybrid_wp_sth" {	objective <- "to_drop_pick_location"; 
									state <- "st_drop_pick_location";
									target <- centroid(preferred_drop_pick_location);
									} 
			match "wsb_ind_sth" {	objective <- "to_wsb_location"; 
									state <- "st_wsb_location";
									target <- centroid(preferred_wsb_location);
								}  
			match "wsb_wp_sth" {objective <- "to_wsb_location"; 
								state <- "st_wsb_location";
								target <- centroid(preferred_wsb_location);
								}
		}
	}
	
	reflex commute_driving_sth when: 	today_sth_mode = "driving_sth" and
										objective = "to_home" and
										state = "sth" {
		do goto target: target on: car_road_graph speed: car_speed;
		
		if (location distance_to centroid(school_attend)) > stop_encounter_distance {
			
			list_enc_sth_today["total"] <- list_enc_sth_today["total"] +
												where(child at_distance encounter_distance, 	each.state = "sth" or 
																				each.state = "st_drop_pick_location" or
																				each.state = "drop_pick_location_th" or
																				each.state = "st_wsb_location" or
																				each.state = "wsb_location_th");
																				
			list_enc_sth_today["driving"] <- list_enc_sth_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "driving_sth"));
													
			list_enc_sth_today["walking_ind"] <- list_enc_sth_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_ind_sth"));
													
			list_enc_sth_today["walking_wp"] <- list_enc_sth_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_wp_sth"));
													
			list_enc_sth_today["hybrid_ind_walking"] <- list_enc_sth_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_walking"] <- list_enc_sth_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind_driving"] <- list_enc_sth_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_driving"] <- list_enc_sth_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind"] <- list_enc_sth_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_ind_sth"));
														
			list_enc_sth_today["hybrid_wp"] <- list_enc_sth_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_wp_sth"));
		}
		
		if location = target { //arrival at home
			target <- nil;
			state <- "at_home";
			objective <- "nil_objective";
			
			do summarise_child_encountered_sth;
			
			//write "Child " + index + " driving total encountered list: " + list_enc_sth_today["total"];
			//write "Child " + index + " driving total encountered number: " + num_enc_total_sth_today;
			//write "Child " + index + " driving encountered driving list: " + list_enc_sth_today["driving"];
			//write "Child " + index + " driving encountered driving number: " + num_enc_driving_sth_today;
			//write "Child " + index + " driving encountered walking_ind list: " + list_enc_sth_today["walking_ind"];
			//write "Child " + index + " driving encountered walking_ind number: " + num_enc_walking_ind_sth_today;
			//write "Child " + index + " driving encountered walking_wp list: " + list_enc_sth_today["walking_wp"];
			//write "Child " + index + " driving encountered walking_wp number: " + num_enc_walking_wp_sth_today;
		}
		
											
	}
	
	reflex commute_schoolbus_sth when: 	today_sth_mode = "schoolbus_sth" and
										objective = "to_home" and
										state = "sth" {
		do goto target: target on: car_road_graph speed: schoolbus_speed;
		
		//counting
		if (location distance_to centroid(school_attend)) > stop_encounter_distance {
			
			list_enc_sth_today["total"] <- list_enc_sth_today["total"] +
												where(child at_distance encounter_distance, 	each.state = "sth" or 
																				each.state = "st_drop_pick_location" or
																				each.state = "drop_pick_location_th" or
																				each.state = "st_wsb_location" or
																				each.state = "wsb_location_th");
																				
			list_enc_sth_today["driving"] <- list_enc_sth_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "driving_sth"));
													
			list_enc_sth_today["walking_ind"] <- list_enc_sth_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_ind_sth"));
													
			list_enc_sth_today["walking_wp"] <- list_enc_sth_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_wp_sth"));
													
			list_enc_sth_today["hybrid_ind_walking"] <- list_enc_sth_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_walking"] <- list_enc_sth_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind_driving"] <- list_enc_sth_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_driving"] <- list_enc_sth_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind"] <- list_enc_sth_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_ind_sth"));
														
			list_enc_sth_today["hybrid_wp"] <- list_enc_sth_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_wp_sth"));
		}
		
		if location = target { //arrival at home
			target <- nil;
			state <- "at_home";
			objective <- "nil_objective";
			
			do summarise_child_encountered_sth;
			
			// write "Child " + index + " driving total encountered list: " + list_enc_sth_today["total"];
			// write "Child " + index + " driving total encountered number: " + num_enc_total_sth_today;
			// write "Child " + index + " driving encountered driving list: " + list_enc_sth_today["driving"];
			// write "Child " + index + " driving encountered driving number: " + num_enc_driving_sth_today;
			// write "Child " + index + " driving encountered walking_ind list: " + list_enc_sth_today["walking_ind"];
			// write "Child " + index + " driving encountered walking_ind number: " + num_enc_walking_ind_sth_today;
			// write "Child " + index + " driving encountered walking_wp list: " + list_enc_sth_today["walking_wp"];
			// write "Child " + index + " driving encountered walking_wp number: " + num_enc_walking_wp_sth_today;
		}
	}
	
	reflex commute_walking_sth when: 	(today_sth_mode = "walking_ind_sth" or
										 today_sth_mode = "walking_wp_sth") and
										objective = "to_home" and
										state = "sth" {
											
		do goto target: target on: walk_road_graph speed: child_walking_speed;
		
		if (location distance_to centroid(school_attend)) > stop_encounter_distance {
			
			list_enc_sth_today["total"] <- list_enc_sth_today["total"] +
												where(child at_distance encounter_distance, 	each.state = "sth" or 
																				each.state = "st_drop_pick_location" or
																				each.state = "drop_pick_location_th" or
																				each.state = "st_wsb_location" or
																				each.state = "wsb_location_th");
																				
			list_enc_sth_today["driving"] <- list_enc_sth_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "driving_sth"));
													
			list_enc_sth_today["walking_ind"] <- list_enc_sth_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_ind_sth"));
													
			list_enc_sth_today["walking_wp"] <- list_enc_sth_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_wp_sth"));
													
			list_enc_sth_today["hybrid_ind_walking"] <- list_enc_sth_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_walking"] <- list_enc_sth_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind_driving"] <- list_enc_sth_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_driving"] <- list_enc_sth_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind"] <- list_enc_sth_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_ind_sth"));
														
			list_enc_sth_today["hybrid_wp"] <- list_enc_sth_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_wp_sth"));
		}
		
		if location = target { //arrival at home
			target <- nil;
			state <- "at_home";
			objective <- "nil_objective";
			
			do summarise_child_encountered_sth;
			
			// write "Child " + index + " driving total encountered list: " + list_enc_sth_today["total"];
			// write "Child " + index + " driving total encountered number: " + num_enc_total_sth_today;
			// write "Child " + index + " driving encountered driving list: " + list_enc_sth_today["driving"];
			// write "Child " + index + " driving encountered driving number: " + num_enc_driving_sth_today;
			// write "Child " + index + " driving encountered walking_ind list: " + list_enc_sth_today["walking_ind"];
			// write "Child " + index + " driving encountered walking_ind number: " + num_enc_walking_ind_sth_today;
			// write "Child " + index + " driving encountered walking_wp list: " + list_enc_sth_today["walking_wp"];
			// write "Child " + index + " driving encountered walking_wp number: " + num_enc_walking_wp_sth_today;
		}
											
	}
	
	reflex commute_hybrid_st_drop_pick_location when: ((today_sth_mode = "hybrid_ind_sth") or today_sth_mode = "hybrid_wp_sth") and
														   objective = "to_drop_pick_location" and
															state = "st_drop_pick_location" {
											
		do goto target: target on: walk_road_graph speed: child_walking_speed;

		if (location distance_to centroid(school_attend)) > stop_encounter_distance {
			
			list_enc_sth_today["total"] <- list_enc_sth_today["total"] +
												where(child at_distance encounter_distance, 	each.state = "sth" or 
																				each.state = "st_drop_pick_location" or
																				each.state = "drop_pick_location_th" or
																				each.state = "st_wsb_location" or
																				each.state = "wsb_location_th");
																				
			list_enc_sth_today["driving"] <- list_enc_sth_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "driving_sth"));
													
			list_enc_sth_today["walking_ind"] <- list_enc_sth_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_ind_sth"));
													
			list_enc_sth_today["walking_wp"] <- list_enc_sth_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_wp_sth"));
													
			list_enc_sth_today["hybrid_ind_walking"] <- list_enc_sth_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_walking"] <- list_enc_sth_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind_driving"] <- list_enc_sth_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_driving"] <- list_enc_sth_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind"] <- list_enc_sth_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_ind_sth"));
														
			list_enc_sth_today["hybrid_wp"] <- list_enc_sth_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_wp_sth"));
		}		
	
		if location = target { //arrival at drop pick location
			state <- "at_drop_pick_location";
			target <- centroid(home);
			state <- "drop_pick_location_th";
			objective <- "to_home";
		}
											
	}
	
	reflex commute_hybrid_wp_drop_pick_location_th when: (today_sth_mode = "hybrid_wp_sth") and
														   objective = "to_home" and
															state = "drop_pick_location_th" {
											
		do goto target: target on: car_road_graph speed: car_speed;
		
		if (location distance_to centroid(school_attend)) > stop_encounter_distance {
			
			list_enc_sth_today["total"] <- list_enc_sth_today["total"] +
												where(child at_distance encounter_distance, 	each.state = "sth" or 
																				each.state = "st_drop_pick_location" or
																				each.state = "drop_pick_location_th" or
																				each.state = "st_wsb_location" or
																				each.state = "wsb_location_th");
																				
			list_enc_sth_today["driving"] <- list_enc_sth_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "driving_sth"));
													
			list_enc_sth_today["walking_ind"] <- list_enc_sth_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_ind_sth"));
													
			list_enc_sth_today["walking_wp"] <- list_enc_sth_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_wp_sth"));
													
			list_enc_sth_today["hybrid_ind_walking"] <- list_enc_sth_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_walking"] <- list_enc_sth_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind_driving"] <- list_enc_sth_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_driving"] <- list_enc_sth_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind"] <- list_enc_sth_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_ind_sth"));
														
			list_enc_sth_today["hybrid_wp"] <- list_enc_sth_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_wp_sth"));
		}

		if location = target { //arrival at home
			state <- "at_home";
			target <- nil;
			objective <- "nil_objective";
			
			do summarise_child_encountered_sth;
			
			// write "Child " + index + " driving total encountered list: " + list_enc_sth_today["total"];
			// write "Child " + index + " driving total encountered number: " + num_enc_total_sth_today;
			// write "Child " + index + " driving encountered driving list: " + list_enc_sth_today["driving"];
			// write "Child " + index + " driving encountered driving number: " + num_enc_driving_sth_today;
			// write "Child " + index + " driving encountered walking_ind list: " + list_enc_sth_today["walking_ind"];
			// write "Child " + index + " driving encountered walking_ind number: " + num_enc_walking_ind_sth_today;
			// write "Child " + index + " driving encountered walking_wp list: " + list_enc_sth_today["walking_wp"];
			// write "Child " + index + " driving encountered walking_wp number: " + num_enc_walking_wp_sth_today;
		}	
	}
	
	reflex commute_hybrid_ind_drop_pick_location_th when: (today_sth_mode = "hybrid_ind_sth") and 
													state = "drop_pick_location_th" and
													objective = "to_home" {
											
		do goto target: target on: walk_road_graph speed: child_walking_speed;
		
		if (location distance_to centroid(school_attend)) > stop_encounter_distance {
			
			list_enc_sth_today["total"] <- list_enc_sth_today["total"] +
												where(child at_distance encounter_distance, 	each.state = "sth" or 
																				each.state = "st_drop_pick_location" or
																				each.state = "drop_pick_location_th" or
																				each.state = "st_wsb_location" or
																				each.state = "wsb_location_th");
																				
			list_enc_sth_today["driving"] <- list_enc_sth_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "driving_sth"));
													
			list_enc_sth_today["walking_ind"] <- list_enc_sth_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_ind_sth"));
													
			list_enc_sth_today["walking_wp"] <- list_enc_sth_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_wp_sth"));
													
			list_enc_sth_today["hybrid_ind_walking"] <- list_enc_sth_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_walking"] <- list_enc_sth_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind_driving"] <- list_enc_sth_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_driving"] <- list_enc_sth_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind"] <- list_enc_sth_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_ind_sth"));
														
			list_enc_sth_today["hybrid_wp"] <- list_enc_sth_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_wp_sth"));
		}

		if location = target { //arrival at home
			target <- nil;
			state <- "at_home";
			objective <- "nil_objective";
			
			do summarise_child_encountered_sth;
			
			// write "Child " + index + " driving total encountered list: " + list_enc_sth_today["total"];
			// write "Child " + index + " driving total encountered number: " + num_enc_total_sth_today;
			// write "Child " + index + " driving encountered driving list: " + list_enc_sth_today["driving"];
			// write "Child " + index + " driving encountered driving number: " + num_enc_driving_sth_today;
			// write "Child " + index + " driving encountered walking_ind list: " + list_enc_sth_today["walking_ind"];
			// write "Child " + index + " driving encountered walking_ind number: " + num_enc_walking_ind_sth_today;
			// write "Child " + index + " driving encountered walking_wp list: " + list_enc_sth_today["walking_wp"];
			// write "Child " + index + " driving encountered walking_wp number: " + num_enc_walking_wp_sth_today;
		}
	}
	
	
	reflex commute_wsb_st_wsb_location when: ((today_sth_mode = "wsb_ind_sth") or 
													(today_sth_mode = "wsb_wp_sth")) and 
													state = "st_wsb_location" and
													objective = "to_wsb_location" {
		
		do goto target: target on: walk_road_graph speed: child_walking_speed;
		
		if (location distance_to centroid(school_attend)) > stop_encounter_distance {
			
			list_enc_sth_today["total"] <- list_enc_sth_today["total"] +
												where(child at_distance encounter_distance, 	each.state = "sth" or 
																				each.state = "st_drop_pick_location" or
																				each.state = "drop_pick_location_th" or
																				each.state = "st_wsb_location" or
																				each.state = "wsb_location_th");
																				
			list_enc_sth_today["driving"] <- list_enc_sth_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "driving_sth"));
													
			list_enc_sth_today["walking_ind"] <- list_enc_sth_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_ind_sth"));
													
			list_enc_sth_today["walking_wp"] <- list_enc_sth_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_wp_sth"));
													
			list_enc_sth_today["hybrid_ind_walking"] <- list_enc_sth_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_walking"] <- list_enc_sth_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind_driving"] <- list_enc_sth_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_driving"] <- list_enc_sth_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind"] <- list_enc_sth_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_ind_sth"));
														
			list_enc_sth_today["hybrid_wp"] <- list_enc_sth_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_wp_sth"));
		}
	
		if location = target { //arrival at wsb location
			state <- "at_wsb_location";
			target <- centroid(home);
			state <- "wsb_location_th";
			objective <- "to_home";
			
		}		
	}													
	
	reflex commute_wsb_ind_wsb_location_th when: (today_sth_mode = "wsb_ind_sth") and
														   objective = "to_home" and
															state = "wsb_location_th" {
											
		do goto target: target on: walk_road_graph speed: child_walking_speed;
		
		if (location distance_to centroid(school_attend)) > stop_encounter_distance {
			
			list_enc_sth_today["total"] <- list_enc_sth_today["total"] +
												where(child at_distance encounter_distance, 	each.state = "sth" or 
																				each.state = "st_drop_pick_location" or
																				each.state = "drop_pick_location_th" or
																				each.state = "st_wsb_location" or
																				each.state = "wsb_location_th");
																				
			list_enc_sth_today["driving"] <- list_enc_sth_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "driving_sth"));
													
			list_enc_sth_today["walking_ind"] <- list_enc_sth_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_ind_sth"));
													
			list_enc_sth_today["walking_wp"] <- list_enc_sth_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_wp_sth"));
													
			list_enc_sth_today["hybrid_ind_walking"] <- list_enc_sth_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_walking"] <- list_enc_sth_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind_driving"] <- list_enc_sth_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_driving"] <- list_enc_sth_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind"] <- list_enc_sth_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_ind_sth"));
														
			list_enc_sth_today["hybrid_wp"] <- list_enc_sth_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_wp_sth"));
		}
	
		if location = target { //arrival at home
			state <- "at_home";
			target <- nil;
			objective <- "nil_objective";
			
			do summarise_child_encountered_sth;
			
			// write "Child " + index + " driving total encountered list: " + list_enc_sth_today["total"];
			// write "Child " + index + " driving total encountered number: " + num_enc_total_sth_today;
			// write "Child " + index + " driving encountered driving list: " + list_enc_sth_today["driving"];
			// write "Child " + index + " driving encountered driving number: " + num_enc_driving_sth_today;
			// write "Child " + index + " driving encountered walking_ind list: " + list_enc_sth_today["walking_ind"];
			// write "Child " + index + " driving encountered walking_ind number: " + num_enc_walking_ind_sth_today;
			// write "Child " + index + " driving encountered walking_wp list: " + list_enc_sth_today["walking_wp"];
			// write "Child " + index + " driving encountered walking_wp number: " + num_enc_walking_wp_sth_today;
		}
											
	}
	
	reflex commute_wsb_wp_wsb_location_th when: (today_sth_mode = "wsb_wp_sth") and
														   objective = "to_home" and
															state = "wsb_location_th" {
											
		do goto target: target on: car_road_graph speed: car_speed;
		
		if (location distance_to centroid(school_attend)) > stop_encounter_distance {
			
			list_enc_sth_today["total"] <- list_enc_sth_today["total"] +
												where(child at_distance encounter_distance, 	each.state = "sth" or 
																				each.state = "st_drop_pick_location" or
																				each.state = "drop_pick_location_th" or
																				each.state = "st_wsb_location" or
																				each.state = "wsb_location_th");
																				
			list_enc_sth_today["driving"] <- list_enc_sth_today["driving"] +
											where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "driving_sth"));
													
			list_enc_sth_today["walking_ind"] <- list_enc_sth_today["walking_ind"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_ind_sth"));
													
			list_enc_sth_today["walking_wp"] <- list_enc_sth_today["walking_wp"] +
												where(	child at_distance encounter_distance,
													(each.state = "sth") and
													(each.today_sth_mode = "walking_wp_sth"));
													
			list_enc_sth_today["hybrid_ind_walking"] <- list_enc_sth_today["hybrid_ind_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_walking"] <- list_enc_sth_today["hybrid_wp_walking"] +
														where(	child at_distance encounter_distance,
														(each.state = "st_drop_pick_location") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind_driving"] <- list_enc_sth_today["hybrid_ind_driving"] +	
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_ind_sth"));
															
			list_enc_sth_today["hybrid_wp_driving"] <- list_enc_sth_today["hybrid_wp_driving"] +
														where(	child at_distance encounter_distance,
														(each.state = "drop_pick_location_th") and
														(each.today_sth_mode = "hybrid_wp_sth"));
														
			list_enc_sth_today["hybrid_ind"] <- list_enc_sth_today["hybrid_ind"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_ind_sth"));
														
			list_enc_sth_today["hybrid_wp"] <- list_enc_sth_today["hybrid_wp"] +
												where(	child at_distance encounter_distance,
														((each.state = "drop_pick_location_th" or
														  each.state = "st_drop_pick_location") and
														each.today_sth_mode = "hybrid_wp_sth"));
		}
	
		if location = target { //arrival at home
			state <- "at_home";
			target <- nil;
			objective <- "nil_objective";
			
			do summarise_child_encountered_sth;
			
			// write "Child " + index + " driving total encountered list: " + list_enc_sth_today["total"];
			// write "Child " + index + " driving total encountered number: " + num_enc_total_sth_today;
			// write "Child " + index + " driving encountered driving list: " + list_enc_sth_today["driving"];
			// write "Child " + index + " driving encountered driving number: " + num_enc_driving_sth_today;
			// write "Child " + index + " driving encountered walking_ind list: " + list_enc_sth_today["walking_ind"];
			// write "Child " + index + " driving encountered walking_ind number: " + num_enc_walking_ind_sth_today;
			// write "Child " + index + " driving encountered walking_wp list: " + list_enc_sth_today["walking_wp"];
			// write "Child " + index + " driving encountered walking_wp number: " + num_enc_walking_wp_sth_today;
		}
	}	
	
	reflex end_of_day_update when: 	current_date.hour = 23 and 
									current_date.minute = 59 and
									current_date.second = 0 { //updates at the 23:59 of each day
		
		do end_of_day;
		
	}
	
	aspect base {	
		draw circle(3) color: color border: #black;
		//draw string(index) size: 0.5 color:#black at: location + 5;	
	}
}

species school {

	rgb color <- #blue;
	int id;
	string school_name;

	catchment catchment_area;
	list<drop_pick_location> drop_pick_locations;
	list<wsb_location> wsb_locations;
	
	int num_student min:0;
	
	int opening_hour min:0 max:23;
	int opening_minute min:0 max:59;
	
	int starting_hour min:0 max:23;
	int starting_minute min:0 max:59;

	int ending_hour min:0 max:23;
	int ending_minute min:0 max:59;
	
	int closing_hour min:0 max:23;
	int closing_minute min:0 max:59;
	
	date opening_time;
	date starting_time;
	date ending_time;
	date closing_time;
	date schoolbus_hts_arrival_time;
	date schoolbus_sth_departure_time;
	
	date wsb_gathering_time;
	date wsb_dispersal_time;
	
	bool organise_wsb;
	string wsb_frequency <- wsb_frequency_all among:[nil, "Daily", "Weekly"] update: wsb_frequency_all;
	bool wsb_hts_today <- false;
	bool wsb_sth_today <- false;
	int wsb_duration <- 30; //number of minutes of the WSB activity between gathering location and school
	
	action update_time {
	
		opening_time <- date([current_date.year, 
							   current_date.month, 
							   current_date.day, 
								opening_hour, 
								opening_minute, 
								0]) minus_minutes school_opening_offset;
								
		starting_time <- date([current_date.year, 
							   current_date.month, 
							   current_date.day,
								 starting_hour, 
								 starting_minute, 
								 0]);	
																  
		ending_time <- date([current_date.year, 
							   current_date.month, 
							   current_date.day, 
							   ending_hour, 
							   ending_minute, 
							   0]);	
								
		closing_time <- date([current_date.year, 
							   current_date.month, 
							   current_date.day, 
								closing_hour, 
								closing_minute, 
								0]);
		
		schoolbus_hts_arrival_time <- starting_time subtract_minutes schoolbus_wait_duration;
		schoolbus_sth_departure_time <- ending_time add_minutes schoolbus_wait_duration;
		wsb_gathering_time <- nil;
		wsb_dispersal_time <- nil;
				
	}
	
	reflex update_time_daily when:	current_date.hour = 0 and 
									current_date.minute = 0 and
									current_date.second = 0 {//update at the beginning of each day
		do update_time;						  
	}

	reflex determine_wsb_hts_today when:(wsb_hts_enabled = true) and
										(organise_wsb = true) and
										current_date.hour = 0 and 
										current_date.minute = 1 and
										current_date.second = 0 {
    
    	//update at 00:01 of each day if other two conditions are met
    
    	list<int> frequencies <- [525600, 43200, 10080, 1440];  // Yearly, Monthly, Weekly, Daily

    	if 	(wsb_frequency = "Yearly" and (cycle mod frequencies[0]) = 1) or
       		(wsb_frequency = "Monthly" and (cycle mod frequencies[1]) = 1) or
       		(wsb_frequency = "Weekly" and (cycle mod frequencies[2]) = 1) or
       		(wsb_frequency = "Daily" and (cycle mod frequencies[3]) = 1) {
        
       		wsb_hts_today <- true;
        	wsb_gathering_time <- opening_time subtract_minutes wsb_duration;
        
    	} else {
        	wsb_hts_today <- false;
        	wsb_gathering_time <- nil;
    	}
	}

	reflex determine_wsb_sth_today when:(wsb_sth_enabled = true) and
										(organise_wsb = true) and
										current_date.hour = 0 and 
										current_date.minute = 1 and
										current_date.second = 0 {
    
    	//update at 00:01 of each day if other two conditions are met
    
    	list<int> frequencies <- [525600, 43200, 10080, 1440];  // Yearly, Monthly, Weekly, Daily

    	if 	(wsb_frequency = "Yearly" and (cycle mod frequencies[0]) = 1) or
       		(wsb_frequency = "Monthly" and (cycle mod frequencies[1]) = 1) or
       		(wsb_frequency = "Weekly" and (cycle mod frequencies[2]) = 1) or
       		(wsb_frequency = "Daily" and (cycle mod frequencies[3]) = 1) {
        
       		wsb_sth_today <- true;
        	wsb_dispersal_time <- ending_time add_minutes wsb_duration;
        
    	} else {
        	wsb_sth_today <- false;
        	wsb_dispersal_time <- nil;
    	}
	}
	
	/*Back up structure for the above code
	 * reflex determine_wsb_today when: (wsb_enabled = true) and (organise_wsb = true) and (cycle mod 1440 = 0) {

        if (wsb_frequency = "Yearly" and (cycle mod 525600) = 0) { 
            wsb_today <- true;
            wsb_gathering_time <- opening_time subtract_minutes wsb_duration;
            wsb_dispersal_time <- ending_time add_minutes wsb_duration; 
        } 
        else if (wsb_frequency = "Monthly" and (cycle mod 43200) = 0) { 
            wsb_today <- true;
            wsb_gathering_time <- opening_time subtract_minutes wsb_duration;
            wsb_dispersal_time <- ending_time add_minutes wsb_duration; 
        }
        else if (wsb_frequency = "Weekly" and (cycle mod 10080) = 0) { 
            wsb_today <- true;
            wsb_gathering_time <- opening_time subtract_minutes wsb_duration;
            wsb_dispersal_time <- ending_time add_minutes wsb_duration; 
        }
        else if (wsb_frequency = "Daily" and (cycle mod 1440) = 0) { 
            wsb_today <- true;
            wsb_gathering_time <- opening_time subtract_minutes wsb_duration;
            wsb_dispersal_time <- ending_time add_minutes wsb_duration; 
        } 
        else {
            wsb_today <- false;
            wsb_gathering_time <- nil;
            wsb_dispersal_time <- nil;
        }
    }
	 */
	
	aspect base {
		draw circle(10) color: color;
		//draw circle(100, location);
	}
}
	
species house {
	int id;
	int house_id;
	
	aspect base {
		draw shape color: #green;
	}
}

species catchment {
	int id;
	string school_name;
	list<house> available_houses;
	
	aspect base{
		draw shape border: #black wireframe: true;
	}
	
}

species lga {
	string lga_name;
	int child_num;
	float p_r min:0 max:1;	//probability of rainy
	float p_rw min:0 max:1;	//probability of rainy and windy
	float p_w min:0 max:1; //probability of windy
	float p_s min:0 max:1;	//probability of sunny
	float p_n min:0 max:1;	//probability of normal
	float p_h min:0 max:1;	//probability of hot
	float p_c min:0 max:1;	//probability of cold
	
	
	//Set weather variable (between Sunny, Rainy, Windy)
	string weather <- nil among:[nil, "Sunny", "Rainy", "Windy", "Rainy&Windy"];
	bool good_weather <- false; 
	
	//Set temperature vaiable (between Cold, Hot, Normal)
	string temp <- nil among:[nil, "Cold", "Hot", "Normal"];
	bool good_temp <- false;
}

species sa1 {
	string sa2_name;
	string sa1_code;
	string sa2_code;
	float p_M;
	float p_F;
	float p_6_M;
	float p_6_F;
	float p_7_M;
	float p_7_F;
	float p_8_M;
	float p_8_F;
	float p_9_M;
	float p_9_F;
	float p_10_M;
	float p_10_F;
	float p_11_M;
	float p_11_F;
	float p_12_M;
	float p_12_F;
	float p_car;
	float p_1par;
	float p_0_op;
	float p_1_op;
	float p_150_op;
	float p_300_op;
	float p_400_op;
	float p_500_op;
	float p_650_op;
	float p_800_op;
	float p_1000_op;
	float p_1250_op;
	float p_1500_op;
	float p_1750_op;
	float p_2000_op;
	float p_2500_op;
	float p_3000_op;
	float p_3500_op;
	float p_4000_op;
	float p_0_tp;
	float p_1_tp;
	float p_150_tp;
	float p_300_tp;
	float p_400_tp;
	float p_500_tp;
	float p_650_tp;
	float p_800_tp;
	float p_1000_tp;
	float p_1250_tp;
	float p_1500_tp;
	float p_1750_tp;
	float p_2000_tp;
	float p_2500_tp;
	float p_3000_tp;
	float p_3500_tp;
	float p_4000_tp;
	float p_tp_5_te;
	float p_tp_5_oe;
	float p_tp_5_ze;
	float p_tp_10_te;
	float p_tp_10_oe;
	float p_tp_10_ze;
	float p_op_5_oe;
	float p_op_5_ze;
	float p_op_10_oe;
	float p_op_10_ze;
	float p_walk;
	float p_w_1;
	float p_w_20;
	float p_w_30;
	float p_w_35;
	float p_w_40;
	float p_w_45;
	float p_w_50;
	float avg_dist;
	float med_dist;
	float iqr_dist;
	float sd_dist;
	
	aspect base{
		draw shape border:#green wireframe:true;
	}
	
}

species cleaned_car_road {
	float safety min:0 max:1;
	float unsafety min:0 max:1;
	float aesthetics min:0 max:1;
	float fun min:0 max:1;

	aspect base {
		draw shape buffer(3) color:#purple begin_arrow: 2 end_arrow: 2;
	}	
}

species cleaned_walk_road {

	float safety min:0 max:1;
	float unsafety min:0 max:1;
	float aesthetics min:0 max:1;
	float fun min:0 max:1;
	
	aspect base {
		draw shape color: #grey width: 5;
	}
}

species drop_pick_location {
	
	int id;
	string school_name;
	school school_linked;
	
	path dropoff_ts_walking_path;
	float dropoff_ts_walking_distance;
	int dropoff_ts_walking_duration_child;
	int dropoff_ts_walking_duration_adult;

	path st_dropoff_walking_path;
	float st_dropoff_walking_distance;
	int st_dropoff_walking_duration_child;
	int st_dropoff_walking_duration_adult;
	
	aspect base {
		draw square(10) color:#purple border: #black;
	}
}

species wsb_location {
	
	int id;
	string school_name;
	school school_linked;
	
	path wsb_ts_walking_path;
	float wsb_ts_walking_distance;
	int wsb_ts_walking_duration;
	
	path st_wsb_walking_path;
	float st_wsb_walking_distance;
	int st_wsb_walking_duration;
	
	aspect base{
		draw square(5) color:#red border: #black;
	}
}


experiment "00. Baseline" type: gui {

	float minimum_cycle_duration <- 0.0#s; //set the cycle duration to 0.01 sec
	float seed <- seed_value;
	
	//Intervention parameters

	parameter "Crossing guards enabled"
		category:"Interventions"
		var: crossing_guard <- false;
	
	parameter "Crossing guard radius"
		category: "Interventions"
		var: crossing_guard_radius;

	parameter "Pedestrian safety increase by"
		category: "Interventions"
		var: pedestrian_unsafety_offset <- 1;

	parameter "School opens earlier by (min)"
		category: "Interventions"
		var: school_opening_offset <- 0;
	
	parameter "Hybrid modes enabled" 
		category:"Interventions" 
		var:hybrid_modes_enabled <- false;

	parameter "Driving (AM) enabled"
		category:"Interventions"
		var:driving_hts_enabled <- true;
		
	parameter "Driving (PM) enabled"
		category:"Interventions"
		var:driving_sth_enabled <- true;
		
	parameter "Walking school bus (AM) enabled" 
		category:"Interventions" 
		var:wsb_hts_enabled <- false;
		
	parameter "Walking school bus (PM) enabled" 
		category:"Interventions" 
		var:wsb_sth_enabled <- false;
		
	parameter "All schools have Walking school bus" 
		category: "Interventions" 
		var:all_school_wsb <- false;
		
	parameter "Frequency of Walking school bus" 
		category:"Interventions" 
		var:wsb_frequency_all <- nil among:[nil, "Daily", "Weekly"];
	
	//Assumptions (for global variables only)
	
	parameter "Speed factor of schoolbus" category:"Assumptions" var:schoolbus_speed_factor <- 5 min:1 max:10 step:1;

	
	output {
		
		//layout
		
		//monitors
		monitor "Current experiment" value: experiment.name;
		monitor "Current DateTime" value: current_date;
		
		//displays
//		display model_display type: 3d {
//			species school aspect: base refresh: false;
//			species house aspect: base; //This may save some RAM
//			species child aspect: base;
//			//species cleaned_walk_road aspect: base;			
//			species cleaned_car_road aspect: base refresh: false;
//			//species car_road aspect: base;
//			//species drop_pick_location aspect: base;
//			//species catchment aspect: base;
//			//species sa1 aspect: base;
//			
//			//add labels on the display map
//			graphics "legend"{
//				
//				//draw "Number of children: " + length(child) at:{10,25} size:3 color:#black;		
//				//draw "Time now: " + string(current_date) at:{10,25} size:3 color:#black;
//				//draw "Weather now: " + lga[0].weather at:{10, 100} size:3 color: #black;
//				//draw "Good weather: " + lga[0].good_weather at:{10, 125} size:3 color: #black;
//				//draw "Temperature now: " + lga[0].temp at:{10, 150} size:3 color: #black;
//				//draw "Good temperature: " + lga[0].good_temp at:{10, 175} size:3 color: #black;
//				
//				//add a scale to the map
//				//draw line([{1500, 100}, {1600, 100}]) buffer(5) color:#black width: 100; //buffer is the width
//				//draw "100m" at:{1500, 80} size:4 color:#black;
//				
//				//weird jumping by agent 34
//				//draw polyline ([{1215.1464733587939,1120.1349490625469,0.0},{1290.8745149627794,872.8385244198143,0.0},{1371.4761449598009,530.0388209391385,0.0}]) color:#red ;
//				//draw polyline ([{1182.9152093942039,1229.0254120895752,0.0},{1214.5108589404263,1120.2112776236609,0.0},{1215.1464733587939,1120.1349490625469,0.0}]) color:#red;
//				//draw polyline ([{1182.9152093942039,1229.0254120895752,0.0},{1353.8793433851679,1275.0861142985523,0.0},{1358.768462804961,1285.7829916048795,0.0},{1332.2190305538243,1371.7670730743557,0.0},{1327.7923047448608,1373.6584526665122,0.0}]) color:#red;
//				//draw polyline ([{1327.7923047448608,1373.6584526665122,0.0},{1360.4884256152436,1386.4683884615079,0.0},{1395.9137467648834,1386.445690468885,0.0},{1424.8708299113205,1387.3665851773694,0.0},{1445.532885727007,1381.5076743429527,0.0},{1497.1162205651635,1395.05082552135,0.0},{1520.7305133104092,1383.55961307697,0.0},{1575.4079798924504,1396.9918953962624,0.0}]) color:#red;
//				
//			}
//		}
		
		display chart_display_hts
			refresh: (cycle > 0) and ((current_date.hour) = 8 and (current_date.minute) = 0) //update at 08:00 each day 
			type: 2d 
			{
				chart "Mode share hts" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_hts" value: 100*length(child where (each.today_hts_mode = "driving_hts"))/length(child) color: #blue;
						data "Proportion of walking_ind_hts" value: 100*length(child where (each.today_hts_mode = "walking_ind_hts"))/length(child) color: #green;
						data "Proportion of walking_wp_hts" value: 100*length(child where (each.today_hts_mode = "walking_wp_hts"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_hts" value: 100*length(child where (each.today_hts_mode = "schoolbus_hts"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_ind_hts"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_wp_hts"))/length(child) color: #salmon;
						}
						
						if wsb_hts_enabled {
							data "Proportion of wsb_ind_hts" value: 100*length(child where (each.today_hts_mode = "wsb_ind_hts"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_hts" value: 100*length(child where (each.today_hts_mode = "wsb_wp_hts"))/length(child) color: #mediumpurple;
						}
				} 
			}	
		
		display chart_display_sth 
			refresh: (cycle > 0) and ((current_date.hour) = 13 and (current_date.minute) = 0) //update at 13:00 each day 
			type: 2d {
				chart "Mode share sth" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_sth" value: 100*length(child where (each.today_sth_mode = "driving_sth"))/length(child) color: #blue;
						data "Proportion of walking_ind_sth" value: 100*length(child where (each.today_sth_mode = "walking_ind_sth"))/length(child) color: #green;
						data "Proportion of walking_wp_sth" value: 100*length(child where (each.today_sth_mode = "walking_wp_sth"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_sth" value: 100*length(child where (each.today_sth_mode = "schoolbus_sth"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_ind_sth"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_wp_sth"))/length(child) color: #salmon;
						}
						
						if wsb_sth_enabled {
							data "Proportion of wsb_ind_sth" value: 100*length(child where (each.today_sth_mode = "wsb_ind_sth"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_sth" value: 100*length(child where (each.today_sth_mode = "wsb_wp_sth"))/length(child) color: #mediumpurple;
						}
					} 
			}
	}
}

experiment "01. Crossing guard" type: gui {
	
	float minimum_cycle_duration <- 0.0#s; //set the cycle duration to 0.01 sec
	float seed <- seed_value;
	
	//Intervention parameters

	parameter "Crossing guards enabled"
		category:"Interventions"
		var: crossing_guard <- true;
	
	parameter "Crossing guard radius"
		category: "Interventions"
		var: crossing_guard_radius;

	parameter "Pedestrian safety increase by"
		category: "Interventions"
		var: pedestrian_unsafety_offset <- 1;

	parameter "School opens earlier by (min)"
		category: "Interventions"
		var: school_opening_offset <- 0;
	
	parameter "Hybrid modes enabled" 
		category:"Interventions" 
		var:hybrid_modes_enabled <- false;

	parameter "Driving (AM) enabled"
		category:"Interventions"
		var:driving_hts_enabled <- true;
		
	parameter "Driving (PM) enabled"
		category:"Interventions"
		var:driving_sth_enabled <- true;
		
	parameter "Walking school bus (AM) enabled" 
		category:"Interventions" 
		var:wsb_hts_enabled <- false;
		
	parameter "Walking school bus (PM) enabled" 
		category:"Interventions" 
		var:wsb_sth_enabled <- false;
		
	parameter "All schools have Walking school bus" 
		category: "Interventions" 
		var:all_school_wsb <- false;
		
	parameter "Frequency of Walking school bus" 
		category:"Interventions" 
		var:wsb_frequency_all <- nil among:[nil, "Daily", "Weekly"];
	
	//Assumptions (for global variables only)
	
	parameter "Speed factor of schoolbus" category:"Assumptions" var:schoolbus_speed_factor <- 5 min:1 max:10 step:1;

	
	output {
		
		//layout
		
		//monitors
		monitor "Current experiment" value: experiment.name;
		monitor "Current DateTime" value: current_date;

		//display
		display chart_display_hts
			refresh: (cycle > 0) and ((current_date.hour) = 8 and (current_date.minute) = 0) //update at 08:00 each day 
			type: 2d 
			{
				chart "Mode share hts" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_hts" value: 100*length(child where (each.today_hts_mode = "driving_hts"))/length(child) color: #blue;
						data "Proportion of walking_ind_hts" value: 100*length(child where (each.today_hts_mode = "walking_ind_hts"))/length(child) color: #green;
						data "Proportion of walking_wp_hts" value: 100*length(child where (each.today_hts_mode = "walking_wp_hts"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_hts" value: 100*length(child where (each.today_hts_mode = "schoolbus_hts"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_ind_hts"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_wp_hts"))/length(child) color: #salmon;
						}
						
						if wsb_hts_enabled {
							data "Proportion of wsb_ind_hts" value: 100*length(child where (each.today_hts_mode = "wsb_ind_hts"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_hts" value: 100*length(child where (each.today_hts_mode = "wsb_wp_hts"))/length(child) color: #mediumpurple;
						}
				} 
			}	
		
		display chart_display_sth 
			refresh: (cycle > 0) and ((current_date.hour) = 13 and (current_date.minute) = 0) //update at 13:00 each day 
			type: 2d {
				chart "Mode share sth" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_sth" value: 100*length(child where (each.today_sth_mode = "driving_sth"))/length(child) color: #blue;
						data "Proportion of walking_ind_sth" value: 100*length(child where (each.today_sth_mode = "walking_ind_sth"))/length(child) color: #green;
						data "Proportion of walking_wp_sth" value: 100*length(child where (each.today_sth_mode = "walking_wp_sth"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_sth" value: 100*length(child where (each.today_sth_mode = "schoolbus_sth"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_ind_sth"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_wp_sth"))/length(child) color: #salmon;
						}
						
						if wsb_sth_enabled {
							data "Proportion of wsb_ind_sth" value: 100*length(child where (each.today_sth_mode = "wsb_ind_sth"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_sth" value: 100*length(child where (each.today_sth_mode = "wsb_wp_sth"))/length(child) color: #mediumpurple;
						}
						
					} 
			}
	
	}
	
}

experiment "02. Pedestrian safety" type: gui {
	
	float minimum_cycle_duration <- 0.0#s; //set the cycle duration to 0.01 sec
	float seed <- seed_value;
	
	//Intervention parameters

	parameter "Crossing guards enabled"
		category:"Interventions"
		var: crossing_guard <- false;
	
	parameter "Crossing guard radius"
		category: "Interventions"
		var: crossing_guard_radius;

	parameter "Pedestrian safety increase by"
		category: "Interventions"
		var: pedestrian_unsafety_offset <- 2;

	parameter "School opens earlier by (min)"
		category: "Interventions"
		var: school_opening_offset <- 0;
	
	parameter "Hybrid modes enabled" 
		category:"Interventions" 
		var:hybrid_modes_enabled <- false;

	parameter "Driving (AM) enabled"
		category:"Interventions"
		var:driving_hts_enabled <- true;
		
	parameter "Driving (PM) enabled"
		category:"Interventions"
		var:driving_sth_enabled <- true;
		
	parameter "Walking school bus (AM) enabled" 
		category:"Interventions" 
		var:wsb_hts_enabled <- false;
		
	parameter "Walking school bus (PM) enabled" 
		category:"Interventions" 
		var:wsb_sth_enabled <- false;
		
	parameter "All schools have Walking school bus" 
		category: "Interventions" 
		var:all_school_wsb <- false;
		
	parameter "Frequency of Walking school bus" 
		category:"Interventions" 
		var:wsb_frequency_all <- nil among:[nil, "Daily", "Weekly"];
	
	//Assumptions (for global variables only)
	
	parameter "Speed factor of schoolbus" category:"Assumptions" var:schoolbus_speed_factor <- 5 min:1 max:10 step:1;
	
	output {
		
		//layout
		
		//monitors
		monitor "Current experiment" value: experiment.name;
		monitor "Current DateTime" value: current_date;

		//display
		display chart_display_hts
			refresh: (cycle > 0) and ((current_date.hour) = 8 and (current_date.minute) = 0) //update at 08:00 each day 
			type: 2d 
			{
				chart "Mode share hts" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_hts" value: 100*length(child where (each.today_hts_mode = "driving_hts"))/length(child) color: #blue;
						data "Proportion of walking_ind_hts" value: 100*length(child where (each.today_hts_mode = "walking_ind_hts"))/length(child) color: #green;
						data "Proportion of walking_wp_hts" value: 100*length(child where (each.today_hts_mode = "walking_wp_hts"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_hts" value: 100*length(child where (each.today_hts_mode = "schoolbus_hts"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_ind_hts"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_wp_hts"))/length(child) color: #salmon;
						}
						
						if wsb_hts_enabled {
							data "Proportion of wsb_ind_hts" value: 100*length(child where (each.today_hts_mode = "wsb_ind_hts"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_hts" value: 100*length(child where (each.today_hts_mode = "wsb_wp_hts"))/length(child) color: #mediumpurple;
						}
				} 
			}	
		
		display chart_display_sth 
			refresh: (cycle > 0) and ((current_date.hour) = 13 and (current_date.minute) = 0) //update at 13:00 each day 
			type: 2d {
				chart "Mode share sth" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_sth" value: 100*length(child where (each.today_sth_mode = "driving_sth"))/length(child) color: #blue;
						data "Proportion of walking_ind_sth" value: 100*length(child where (each.today_sth_mode = "walking_ind_sth"))/length(child) color: #green;
						data "Proportion of walking_wp_sth" value: 100*length(child where (each.today_sth_mode = "walking_wp_sth"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_sth" value: 100*length(child where (each.today_sth_mode = "schoolbus_sth"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_ind_sth"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_wp_sth"))/length(child) color: #salmon;
						}
						
						if wsb_sth_enabled {
							data "Proportion of wsb_ind_sth" value: 100*length(child where (each.today_sth_mode = "wsb_ind_sth"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_sth" value: 100*length(child where (each.today_sth_mode = "wsb_wp_sth"))/length(child) color: #mediumpurple;
						}
						
					} 
			}
	}
}

experiment "03-1. School opening 30min" type: gui{
	
	float minimum_cycle_duration <- 0.0#s; //set the cycle duration to 0.0 sec
	float seed <- seed_value;
	
	//Intervention parameters

	parameter "Crossing guards enabled"
		category:"Interventions"
		var: crossing_guard <- false;
	
	parameter "Crossing guard radius"
		category: "Interventions"
		var: crossing_guard_radius;

	parameter "Pedestrian safety increase by"
		category: "Interventions"
		var: pedestrian_unsafety_offset <- 1;

	parameter "School opens earlier by (min)"
		category: "Interventions"
		var: school_opening_offset <- 30;
	
	parameter "Hybrid modes enabled" 
		category:"Interventions" 
		var:hybrid_modes_enabled <- false;

	parameter "Driving (AM) enabled"
		category:"Interventions"
		var:driving_hts_enabled <- true;
		
	parameter "Driving (PM) enabled"
		category:"Interventions"
		var:driving_sth_enabled <- true;
		
	parameter "Walking school bus (AM) enabled" 
		category:"Interventions" 
		var:wsb_hts_enabled <- false;
		
	parameter "Walking school bus (PM) enabled" 
		category:"Interventions" 
		var:wsb_sth_enabled <- false;
		
	parameter "All schools have Walking school bus" 
		category: "Interventions" 
		var:all_school_wsb <- false;
		
	parameter "Frequency of Walking school bus" 
		category:"Interventions" 
		var:wsb_frequency_all <- nil among:[nil, "Daily", "Weekly"];
	
	//Assumptions (for global variables only)
	
	parameter "Speed factor of schoolbus" category:"Assumptions" var:schoolbus_speed_factor <- 5 min:1 max:10 step:1;
	
	output {
		
		//layout
		
		//monitors
		monitor "Current experiment" value: experiment.name;
		monitor "Current DateTime" value: current_date;

		//display
		display chart_display_hts
			refresh: (cycle > 0) and ((current_date.hour) = 8 and (current_date.minute) = 0) //update at 08:00 each day 
			type: 2d 
			{
				chart "Mode share hts" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_hts" value: 100*length(child where (each.today_hts_mode = "driving_hts"))/length(child) color: #blue;
						data "Proportion of walking_ind_hts" value: 100*length(child where (each.today_hts_mode = "walking_ind_hts"))/length(child) color: #green;
						data "Proportion of walking_wp_hts" value: 100*length(child where (each.today_hts_mode = "walking_wp_hts"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_hts" value: 100*length(child where (each.today_hts_mode = "schoolbus_hts"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_ind_hts"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_wp_hts"))/length(child) color: #salmon;
						}
						
						if wsb_hts_enabled {
							data "Proportion of wsb_ind_hts" value: 100*length(child where (each.today_hts_mode = "wsb_ind_hts"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_hts" value: 100*length(child where (each.today_hts_mode = "wsb_wp_hts"))/length(child) color: #mediumpurple;
						}
				} 
			}	
		
		display chart_display_sth 
			refresh: (cycle > 0) and ((current_date.hour) = 13 and (current_date.minute) = 0) //update at 13:00 each day 
			type: 2d {
				chart "Mode share sth" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_sth" value: 100*length(child where (each.today_sth_mode = "driving_sth"))/length(child) color: #blue;
						data "Proportion of walking_ind_sth" value: 100*length(child where (each.today_sth_mode = "walking_ind_sth"))/length(child) color: #green;
						data "Proportion of walking_wp_sth" value: 100*length(child where (each.today_sth_mode = "walking_wp_sth"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_sth" value: 100*length(child where (each.today_sth_mode = "schoolbus_sth"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_ind_sth"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_wp_sth"))/length(child) color: #salmon;
						}
						
						if wsb_sth_enabled {
							data "Proportion of wsb_ind_sth" value: 100*length(child where (each.today_sth_mode = "wsb_ind_sth"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_sth" value: 100*length(child where (each.today_sth_mode = "wsb_wp_sth"))/length(child) color: #mediumpurple;
						}
						
					} 
			}
	}
	
}

experiment "03-2. School opening 60min" type: gui{
	
	float minimum_cycle_duration <- 0.0#s; //set the cycle duration to 0.0 sec
	float seed <- seed_value;
	
	//Intervention parameters

	parameter "Crossing guards enabled"
		category:"Interventions"
		var: crossing_guard <- false;
	
	parameter "Crossing guard radius"
		category: "Interventions"
		var: crossing_guard_radius;

	parameter "Pedestrian safety increase by"
		category: "Interventions"
		var: pedestrian_unsafety_offset <- 1;

	parameter "School opens earlier by (min)"
		category: "Interventions"
		var: school_opening_offset <- 60;
	
	parameter "Hybrid modes enabled" 
		category:"Interventions" 
		var:hybrid_modes_enabled <- false;

	parameter "Driving (AM) enabled"
		category:"Interventions"
		var:driving_hts_enabled <- true;
		
	parameter "Driving (PM) enabled"
		category:"Interventions"
		var:driving_sth_enabled <- true;
		
	parameter "Walking school bus (AM) enabled" 
		category:"Interventions" 
		var:wsb_hts_enabled <- false;
		
	parameter "Walking school bus (PM) enabled" 
		category:"Interventions" 
		var:wsb_sth_enabled <- false;
		
	parameter "All schools have Walking school bus" 
		category: "Interventions" 
		var:all_school_wsb <- false;
		
	parameter "Frequency of Walking school bus" 
		category:"Interventions" 
		var:wsb_frequency_all <- nil among:[nil, "Daily", "Weekly"];
	
	//Assumptions (for global variables only)
	
	parameter "Speed factor of schoolbus" category:"Assumptions" var:schoolbus_speed_factor <- 5 min:1 max:10 step:1;
	
	output {
		
		//layout
		
		//monitors
		monitor "Current experiment" value: experiment.name;
		monitor "Current DateTime" value: current_date;

		//display
		display chart_display_hts
			refresh: (cycle > 0) and ((current_date.hour) = 8 and (current_date.minute) = 0) //update at 08:00 each day 
			type: 2d 
			{
				chart "Mode share hts" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_hts" value: 100*length(child where (each.today_hts_mode = "driving_hts"))/length(child) color: #blue;
						data "Proportion of walking_ind_hts" value: 100*length(child where (each.today_hts_mode = "walking_ind_hts"))/length(child) color: #green;
						data "Proportion of walking_wp_hts" value: 100*length(child where (each.today_hts_mode = "walking_wp_hts"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_hts" value: 100*length(child where (each.today_hts_mode = "schoolbus_hts"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_ind_hts"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_wp_hts"))/length(child) color: #salmon;
						}
						
						if wsb_hts_enabled {
							data "Proportion of wsb_ind_hts" value: 100*length(child where (each.today_hts_mode = "wsb_ind_hts"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_hts" value: 100*length(child where (each.today_hts_mode = "wsb_wp_hts"))/length(child) color: #mediumpurple;
						}
				} 
			}	
		
		display chart_display_sth 
			refresh: (cycle > 0) and ((current_date.hour) = 13 and (current_date.minute) = 0) //update at 13:00 each day 
			type: 2d {
				chart "Mode share sth" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_sth" value: 100*length(child where (each.today_sth_mode = "driving_sth"))/length(child) color: #blue;
						data "Proportion of walking_ind_sth" value: 100*length(child where (each.today_sth_mode = "walking_ind_sth"))/length(child) color: #green;
						data "Proportion of walking_wp_sth" value: 100*length(child where (each.today_sth_mode = "walking_wp_sth"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_sth" value: 100*length(child where (each.today_sth_mode = "schoolbus_sth"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_ind_sth"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_wp_sth"))/length(child) color: #salmon;
						}
						
						if wsb_sth_enabled {
							data "Proportion of wsb_ind_sth" value: 100*length(child where (each.today_sth_mode = "wsb_ind_sth"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_sth" value: 100*length(child where (each.today_sth_mode = "wsb_wp_sth"))/length(child) color: #mediumpurple;
						}
						
					} 
			}
	}
	
}

experiment "04. Hybrid mode" type: gui {
	
	float minimum_cycle_duration <- 0.0#s; //set the cycle duration to 0.0 sec
	float seed <- seed_value;
	
	//Intervention parameters

	parameter "Crossing guards enabled"
		category:"Interventions"
		var: crossing_guard <- false;
	
	parameter "Crossing guard radius"
		category: "Interventions"
		var: crossing_guard_radius;

	parameter "Pedestrian safety increase by"
		category: "Interventions"
		var: pedestrian_unsafety_offset <- 1;

	parameter "School opens earlier by (min)"
		category: "Interventions"
		var: school_opening_offset <- 0;
	
	parameter "Hybrid modes enabled" 
		category:"Interventions" 
		var:hybrid_modes_enabled <- true;

	parameter "Driving (AM) enabled"
		category:"Interventions"
		var:driving_hts_enabled <- true;
		
	parameter "Driving (PM) enabled"
		category:"Interventions"
		var:driving_sth_enabled <- true;
		
	parameter "Walking school bus (AM) enabled" 
		category:"Interventions" 
		var:wsb_hts_enabled <- false;
		
	parameter "Walking school bus (PM) enabled" 
		category:"Interventions" 
		var:wsb_sth_enabled <- false;
		
	parameter "All schools have Walking school bus" 
		category: "Interventions" 
		var:all_school_wsb <- false;
		
	parameter "Frequency of Walking school bus" 
		category:"Interventions" 
		var:wsb_frequency_all <- nil among:[nil, "Daily", "Weekly"];
	
	//Assumptions (for global variables only)
	
	parameter "Speed factor of schoolbus" category:"Assumptions" var:schoolbus_speed_factor <- 5 min:1 max:10 step:1;
	
	output {
		
		//layout
		
		//monitors
		monitor "Current experiment" value: experiment.name;
		monitor "Current DateTime" value: current_date;

		//display
		display chart_display_hts
			refresh: (cycle > 0) and ((current_date.hour) = 8 and (current_date.minute) = 0) //update at 08:00 each day 
			type: 2d 
			{
				chart "Mode share hts" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_hts" value: 100*length(child where (each.today_hts_mode = "driving_hts"))/length(child) color: #blue;
						data "Proportion of walking_ind_hts" value: 100*length(child where (each.today_hts_mode = "walking_ind_hts"))/length(child) color: #green;
						data "Proportion of walking_wp_hts" value: 100*length(child where (each.today_hts_mode = "walking_wp_hts"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_hts" value: 100*length(child where (each.today_hts_mode = "schoolbus_hts"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_ind_hts"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_wp_hts"))/length(child) color: #salmon;
						}
						
						if wsb_hts_enabled {
							data "Proportion of wsb_ind_hts" value: 100*length(child where (each.today_hts_mode = "wsb_ind_hts"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_hts" value: 100*length(child where (each.today_hts_mode = "wsb_wp_hts"))/length(child) color: #mediumpurple;
						}
				} 
			}	
		
		display chart_display_sth 
			refresh: (cycle > 0) and ((current_date.hour) = 13 and (current_date.minute) = 0) //update at 13:00 each day 
			type: 2d {
				chart "Mode share sth" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_sth" value: 100*length(child where (each.today_sth_mode = "driving_sth"))/length(child) color: #blue;
						data "Proportion of walking_ind_sth" value: 100*length(child where (each.today_sth_mode = "walking_ind_sth"))/length(child) color: #green;
						data "Proportion of walking_wp_sth" value: 100*length(child where (each.today_sth_mode = "walking_wp_sth"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_sth" value: 100*length(child where (each.today_sth_mode = "schoolbus_sth"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_ind_sth"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_wp_sth"))/length(child) color: #salmon;
						}
						
						if wsb_sth_enabled {
							data "Proportion of wsb_ind_sth" value: 100*length(child where (each.today_sth_mode = "wsb_ind_sth"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_sth" value: 100*length(child where (each.today_sth_mode = "wsb_wp_sth"))/length(child) color: #mediumpurple;
						}
						
					} 
			}
	}
		
}

experiment "05. Traffic exclusion zone" type: gui{
	
	float minimum_cycle_duration <- 0.0#s; //set the cycle duration to 0.0 sec
	float seed <- seed_value;
	
	//Intervention parameters

	parameter "Crossing guards enabled"
		category:"Interventions"
		var: crossing_guard <- false;
	
	parameter "Crossing guard radius"
		category: "Interventions"
		var: crossing_guard_radius;

	parameter "Pedestrian safety increase by"
		category: "Interventions"
		var: pedestrian_unsafety_offset <- 1;

	parameter "School opens earlier by (min)"
		category: "Interventions"
		var: school_opening_offset <- 0;
	
	parameter "Hybrid modes enabled" 
		category:"Interventions" 
		var:hybrid_modes_enabled <- true;

	parameter "Driving (AM) enabled"
		category:"Interventions"
		var:driving_hts_enabled <- false;
		
	parameter "Driving (PM) enabled"
		category:"Interventions"
		var:driving_sth_enabled <- false;
		
	parameter "Walking school bus (AM) enabled" 
		category:"Interventions" 
		var:wsb_hts_enabled <- false;
		
	parameter "Walking school bus (PM) enabled" 
		category:"Interventions" 
		var:wsb_sth_enabled <- false;
		
	parameter "All schools have Walking school bus" 
		category: "Interventions" 
		var:all_school_wsb <- false;
		
	parameter "Frequency of Walking school bus" 
		category:"Interventions" 
		var:wsb_frequency_all <- nil among:[nil, "Daily", "Weekly"];
	
	//Assumptions (for global variables only)
	
	parameter "Speed factor of schoolbus" category:"Assumptions" var:schoolbus_speed_factor <- 5 min:1 max:10 step:1;
	
	output {
		
		//layout
		
		//monitors
		monitor "Current experiment" value: experiment.name;
		monitor "Current DateTime" value: current_date;

		//display
		display chart_display_hts
			refresh: (cycle > 0) and ((current_date.hour) = 8 and (current_date.minute) = 0) //update at 08:00 each day 
			type: 2d 
			{
				chart "Mode share hts" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_hts" value: 100*length(child where (each.today_hts_mode = "driving_hts"))/length(child) color: #blue;
						data "Proportion of walking_ind_hts" value: 100*length(child where (each.today_hts_mode = "walking_ind_hts"))/length(child) color: #green;
						data "Proportion of walking_wp_hts" value: 100*length(child where (each.today_hts_mode = "walking_wp_hts"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_hts" value: 100*length(child where (each.today_hts_mode = "schoolbus_hts"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_ind_hts"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_wp_hts"))/length(child) color: #salmon;
						}
						
						if wsb_hts_enabled {
							data "Proportion of wsb_ind_hts" value: 100*length(child where (each.today_hts_mode = "wsb_ind_hts"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_hts" value: 100*length(child where (each.today_hts_mode = "wsb_wp_hts"))/length(child) color: #mediumpurple;
						}	
				} 
			}	
		
		display chart_display_sth 
			refresh: (cycle > 0) and ((current_date.hour) = 13 and (current_date.minute) = 0) //update at 13:00 each day 
			type: 2d {
				chart "Mode share sth" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_sth" value: 100*length(child where (each.today_sth_mode = "driving_sth"))/length(child) color: #blue;
						data "Proportion of walking_ind_sth" value: 100*length(child where (each.today_sth_mode = "walking_ind_sth"))/length(child) color: #green;
						data "Proportion of walking_wp_sth" value: 100*length(child where (each.today_sth_mode = "walking_wp_sth"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_sth" value: 100*length(child where (each.today_sth_mode = "schoolbus_sth"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_ind_sth"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_wp_sth"))/length(child) color: #salmon;
						}
						
						if wsb_sth_enabled {
							data "Proportion of wsb_ind_sth" value: 100*length(child where (each.today_sth_mode = "wsb_ind_sth"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_sth" value: 100*length(child where (each.today_sth_mode = "wsb_wp_sth"))/length(child) color: #mediumpurple;
						}
						
					} 
			}
	}	
}

experiment "06-1. WSTS weekly" type: gui{
	
	float minimum_cycle_duration <- 0.0#s; //set the cycle duration to 0.0 sec
	float seed <- seed_value;
	
	//Intervention parameters

	parameter "Crossing guards enabled"
		category:"Interventions"
		var: crossing_guard <- false;
	
	parameter "Crossing guard radius"
		category: "Interventions"
		var: crossing_guard_radius;

	parameter "Pedestrian safety increase by"
		category: "Interventions"
		var: pedestrian_unsafety_offset <- 1;

	parameter "School opens earlier by (min)"
		category: "Interventions"
		var: school_opening_offset <- 0;
	
	parameter "Hybrid modes enabled" 
		category:"Interventions" 
		var:hybrid_modes_enabled <- false;

	parameter "Driving (AM) enabled"
		category:"Interventions"
		var:driving_hts_enabled <- true;
		
	parameter "Driving (PM) enabled"
		category:"Interventions"
		var:driving_sth_enabled <- true;
		
	parameter "Walking school bus (AM) enabled" 
		category:"Interventions" 
		var:wsb_hts_enabled <- true;
		
	parameter "Walking school bus (PM) enabled" 
		category:"Interventions" 
		var:wsb_sth_enabled <- true;
		
	parameter "All schools have Walking school bus" 
		category: "Interventions" 
		var:all_school_wsb <- true;
		
	parameter "Frequency of Walking school bus" 
		category:"Interventions" 
		var:wsb_frequency_all <- "Weekly" among:[nil, "Daily", "Weekly"];
	
	//Assumptions (for global variables only)
	
	parameter "Speed factor of schoolbus" category:"Assumptions" var:schoolbus_speed_factor <- 5 min:1 max:10 step:1;
	
	output {
		
		//layout
		
		//monitors
		monitor "Current experiment" value: experiment.name;
		monitor "Current DateTime" value: current_date;

		//display
		display chart_display_hts
			refresh: (cycle > 0) and ((current_date.hour) = 8 and (current_date.minute) = 0) //update at 08:00 each day 
			type: 2d 
			{
				chart "Mode share hts" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_hts" value: 100*length(child where (each.today_hts_mode = "driving_hts"))/length(child) color: #blue;
						data "Proportion of walking_ind_hts" value: 100*length(child where (each.today_hts_mode = "walking_ind_hts"))/length(child) color: #green;
						data "Proportion of walking_wp_hts" value: 100*length(child where (each.today_hts_mode = "walking_wp_hts"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_hts" value: 100*length(child where (each.today_hts_mode = "schoolbus_hts"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_ind_hts"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_wp_hts"))/length(child) color: #salmon;
						}
						
						if wsb_hts_enabled {
							data "Proportion of wsb_ind_hts" value: 100*length(child where (each.today_hts_mode = "wsb_ind_hts"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_hts" value: 100*length(child where (each.today_hts_mode = "wsb_wp_hts"))/length(child) color: #mediumpurple;
						}
				} 
			}	
		
		display chart_display_sth 
			refresh: (cycle > 0) and ((current_date.hour) = 13 and (current_date.minute) = 0) //update at 13:00 each day 
			type: 2d {
				chart "Mode share sth" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_sth" value: 100*length(child where (each.today_sth_mode = "driving_sth"))/length(child) color: #blue;
						data "Proportion of walking_ind_sth" value: 100*length(child where (each.today_sth_mode = "walking_ind_sth"))/length(child) color: #green;
						data "Proportion of walking_wp_sth" value: 100*length(child where (each.today_sth_mode = "walking_wp_sth"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_sth" value: 100*length(child where (each.today_sth_mode = "schoolbus_sth"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_ind_sth"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_wp_sth"))/length(child) color: #salmon;
						}
						
						if wsb_sth_enabled {
							data "Proportion of wsb_ind_sth" value: 100*length(child where (each.today_sth_mode = "wsb_ind_sth"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_sth" value: 100*length(child where (each.today_sth_mode = "wsb_wp_sth"))/length(child) color: #mediumpurple;
						}
						
					} 
			}
	}	
}

experiment "06-2. WSTS daily" type: gui {
	
	float minimum_cycle_duration <- 0.0#s; //set the cycle duration to 0.0 sec
	float seed <- seed_value;
	
	//Intervention parameters

	parameter "Crossing guards enabled"
		category:"Interventions"
		var: crossing_guard <- false;
	
	parameter "Crossing guard radius"
		category: "Interventions"
		var: crossing_guard_radius;

	parameter "Pedestrian safety increase by"
		category: "Interventions"
		var: pedestrian_unsafety_offset <- 1;

	parameter "School opens earlier by (min)"
		category: "Interventions"
		var: school_opening_offset <- 0;
	
	parameter "Hybrid modes enabled" 
		category:"Interventions" 
		var:hybrid_modes_enabled <- false;

	parameter "Driving (AM) enabled"
		category:"Interventions"
		var:driving_hts_enabled <- true;
		
	parameter "Driving (PM) enabled"
		category:"Interventions"
		var:driving_sth_enabled <- true;
		
	parameter "Walking school bus (AM) enabled" 
		category:"Interventions" 
		var:wsb_hts_enabled <- true;
		
	parameter "Walking school bus (PM) enabled" 
		category:"Interventions" 
		var:wsb_sth_enabled <- true;
		
	parameter "All schools have Walking school bus" 
		category: "Interventions" 
		var:all_school_wsb <- true;
		
	parameter "Frequency of Walking school bus" 
		category:"Interventions" 
		var:wsb_frequency_all <- "Daily" among:[nil, "Daily", "Weekly"];
	
	//Assumptions (for global variables only)
	
	parameter "Speed factor of schoolbus" category:"Assumptions" var:schoolbus_speed_factor <- 5 min:1 max:10 step:1;
	
	output {
		
		//layout
		
		//monitors
		monitor "Current experiment" value: experiment.name;
		monitor "Current DateTime" value: current_date;

		//display
		display chart_display_hts
			refresh: (cycle > 0) and ((current_date.hour) = 8 and (current_date.minute) = 0) //update at 08:00 each day 
			type: 2d 
			{
				chart "Mode share hts" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_hts" value: 100*length(child where (each.today_hts_mode = "driving_hts"))/length(child) color: #blue;
						data "Proportion of walking_ind_hts" value: 100*length(child where (each.today_hts_mode = "walking_ind_hts"))/length(child) color: #green;
						data "Proportion of walking_wp_hts" value: 100*length(child where (each.today_hts_mode = "walking_wp_hts"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_hts" value: 100*length(child where (each.today_hts_mode = "schoolbus_hts"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_ind_hts"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_hts" value: 100*length(child where (each.today_hts_mode = "hybrid_wp_hts"))/length(child) color: #salmon;
						}
						
						if wsb_hts_enabled {
							data "Proportion of wsb_ind_hts" value: 100*length(child where (each.today_hts_mode = "wsb_ind_hts"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_hts" value: 100*length(child where (each.today_hts_mode = "wsb_wp_hts"))/length(child) color: #mediumpurple;
						}
				} 
			}	
		
		display chart_display_sth 
			refresh: (cycle > 0) and ((current_date.hour) = 13 and (current_date.minute) = 0) //update at 13:00 each day 
			type: 2d {
				chart "Mode share sth" 	
					type: series 
					x_tick_unit: 1440#cycle
					x_serie_labels: string(current_date, "dd/MM") {
						data "Proportion of driving_sth" value: 100*length(child where (each.today_sth_mode = "driving_sth"))/length(child) color: #blue;
						data "Proportion of walking_ind_sth" value: 100*length(child where (each.today_sth_mode = "walking_ind_sth"))/length(child) color: #green;
						data "Proportion of walking_wp_sth" value: 100*length(child where (each.today_sth_mode = "walking_wp_sth"))/length(child) color: #darkgreen;
						data "Proportion of schoolbus_sth" value: 100*length(child where (each.today_sth_mode = "schoolbus_sth"))/length(child) color: #grey;
						
						if hybrid_modes_enabled {
							data "Proportion of hybrid_ind_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_ind_sth"))/length(child) color: #orange;
							data "Proportion of hybrid_wp_sth" value: 100*length(child where (each.today_sth_mode = "hybrid_wp_sth"))/length(child) color: #salmon;
						}
						
						if wsb_sth_enabled {
							data "Proportion of wsb_ind_sth" value: 100*length(child where (each.today_sth_mode = "wsb_ind_sth"))/length(child) color: #darkviolet;
							data "Proportion of wsb_wp_sth" value: 100*length(child where (each.today_sth_mode = "wsb_wp_sth"))/length(child) color: #mediumpurple;
						}
						
					} 
			}
	}	
}

// End of model