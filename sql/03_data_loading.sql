-- Run from the repository root with: mysql --local-infile=1 -u USER -p < sql/03_data_loading.sql
-- Requires local_infile=ON on the server. Run 02 first (tables must be empty).
USE global_ai_workforce_db;
SET NAMES utf8mb4;

LOAD DATA LOCAL INFILE 'powerbi/processed_powerbi_data/DimOccupationGroup.csv' INTO TABLE DimOccupationGroup
 CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n'
 IGNORE 1 LINES (major_group_code, major_group);

LOAD DATA LOCAL INFILE 'powerbi/processed_powerbi_data/DimOccupation.csv' INTO TABLE DimOccupation
 CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n'
 IGNORE 1 LINES (occupation_key, occupation_code, occupation_title, major_group_code, data_source);

LOAD DATA LOCAL INFILE 'powerbi/processed_powerbi_data/DimCapability.csv' INTO TABLE DimCapability
 CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n'
 IGNORE 1 LINES (capability_key, capability_code, capability_name);

LOAD DATA LOCAL INFILE 'powerbi/processed_powerbi_data/FactAICapabilityExposure.csv' INTO TABLE FactAICapabilityExposure
 CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n'
 IGNORE 1 LINES (occupation_key, capability_key, capability_gap, capability_demand);

LOAD DATA LOCAL INFILE 'powerbi/processed_powerbi_data/DimCluster.csv' INTO TABLE DimCluster
 CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n'
 IGNORE 1 LINES (cluster_id, cluster_name);

LOAD DATA LOCAL INFILE 'powerbi/processed_powerbi_data/FactOccupationalClusters.csv' INTO TABLE FactOccupationalClusters
 CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n'
 IGNORE 1 LINES (occupation_key, cluster_id, gap_total, exposure_reversed, pc1, pc2);

LOAD DATA LOCAL INFILE 'powerbi/processed_powerbi_data/DimIscoOccupation.csv' INTO TABLE DimIscoOccupation
 CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n'
 IGNORE 1 LINES (isco_key, isco_code, occupation_title, major_group);

LOAD DATA LOCAL INFILE 'powerbi/processed_powerbi_data/DimGradient.csv' INTO TABLE DimGradient
 CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n'
 IGNORE 1 LINES (gradient_key, gradient_name);

LOAD DATA LOCAL INFILE 'powerbi/processed_powerbi_data/FactGenAIOccupation.csv' INTO TABLE FactGenAIOccupation
 CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n'
 IGNORE 1 LINES (isco_key, gradient_key, mean_score, @sd_score, task_count) SET sd_score=NULLIF(@sd_score,'');

LOAD DATA LOCAL INFILE 'powerbi/processed_powerbi_data/FactGenAITask.csv' INTO TABLE FactGenAITask
 CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n'
 IGNORE 1 LINES (isco_key, task_id, genai_score, score_source, task_text);

LOAD DATA LOCAL INFILE 'powerbi/processed_powerbi_data/DimCountry.csv' INTO TABLE DimCountry
 CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n'
 IGNORE 1 LINES (country_key, area_identifier, @country_name, is_aggregate) SET country_name=NULLIF(@country_name,'');

LOAD DATA LOCAL INFILE 'powerbi/processed_powerbi_data/DimGender.csv' INTO TABLE DimGender
 CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n'
 IGNORE 1 LINES (gender_key, sex);

LOAD DATA LOCAL INFILE 'powerbi/processed_powerbi_data/DimExposure.csv' INTO TABLE DimExposure
 CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n'
 IGNORE 1 LINES (exposure_key, exposure_identifier, @exposure_name, is_total_exposure) SET exposure_name=NULLIF(@exposure_name,'');

LOAD DATA LOCAL INFILE 'powerbi/processed_powerbi_data/DimDate.csv' INTO TABLE DimDate
 CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n'
 IGNORE 1 LINES (date_key, year);

LOAD DATA LOCAL INFILE 'powerbi/processed_powerbi_data/FactEmploymentExposure.csv' INTO TABLE FactEmploymentExposure
 CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n'
 IGNORE 1 LINES (country_key, gender_key, exposure_key, date_key, employment_thousands, @obs_status, @survey_source, is_latest) SET obs_status=NULLIF(@obs_status,''), survey_source=NULLIF(@survey_source,'');
