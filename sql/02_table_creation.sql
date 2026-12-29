USE global_ai_workforce_db;
SET FOREIGN_KEY_CHECKS=0;
DROP TABLE IF EXISTS DimOccupationGroup;
DROP TABLE IF EXISTS DimOccupation;
DROP TABLE IF EXISTS DimCapability;
DROP TABLE IF EXISTS FactAICapabilityExposure;
DROP TABLE IF EXISTS DimCluster;
DROP TABLE IF EXISTS FactOccupationalClusters;
DROP TABLE IF EXISTS DimIscoOccupation;
DROP TABLE IF EXISTS DimGradient;
DROP TABLE IF EXISTS FactGenAIOccupation;
DROP TABLE IF EXISTS FactGenAITask;
DROP TABLE IF EXISTS DimCountry;
DROP TABLE IF EXISTS DimGender;
DROP TABLE IF EXISTS DimExposure;
DROP TABLE IF EXISTS DimDate;
DROP TABLE IF EXISTS FactEmploymentExposure;
SET FOREIGN_KEY_CHECKS=1;

-- Grain: one SOC major group
CREATE TABLE DimOccupationGroup (
  major_group_code CHAR(2) PRIMARY KEY,
  major_group VARCHAR(80) NOT NULL
) ENGINE=InnoDB;

-- Grain: one O*NET-SOC occupation
CREATE TABLE DimOccupation (
  occupation_key INT NOT NULL PRIMARY KEY,
  occupation_code CHAR(10) NOT NULL UNIQUE,
  occupation_title VARCHAR(200) NOT NULL,
  major_group_code CHAR(2) NOT NULL,
  data_source VARCHAR(80) NOT NULL,
  FOREIGN KEY (major_group_code) REFERENCES DimOccupationGroup(major_group_code)
) ENGINE=InnoDB;

-- Grain: one capability domain
CREATE TABLE DimCapability (
  capability_key INT NOT NULL PRIMARY KEY,
  capability_code VARCHAR(20) NOT NULL UNIQUE,
  capability_name VARCHAR(60) NOT NULL
) ENGINE=InnoDB;

-- Grain: occupation x capability
CREATE TABLE FactAICapabilityExposure (
  occupation_key INT NOT NULL,
  capability_key INT NOT NULL,
  capability_gap DECIMAL(6,3) NOT NULL,
  capability_demand DECIMAL(6,3) NOT NULL,
  PRIMARY KEY (occupation_key, capability_key),
  INDEX (capability_key, capability_gap),
  FOREIGN KEY (occupation_key) REFERENCES DimOccupation(occupation_key),
  FOREIGN KEY (capability_key) REFERENCES DimCapability(capability_key)
) ENGINE=InnoDB;

-- Grain: one K-Means cluster
CREATE TABLE DimCluster (
  cluster_id INT PRIMARY KEY,
  cluster_name VARCHAR(80) NOT NULL
) ENGINE=InnoDB;

-- Grain: one occupation
CREATE TABLE FactOccupationalClusters (
  occupation_key INT NOT NULL PRIMARY KEY,
  cluster_id INT NOT NULL,
  gap_total DECIMAL(8,4) NOT NULL,
  exposure_reversed DECIMAL(6,4) NOT NULL,
  pc1 DOUBLE,
  pc2 DOUBLE,
  FOREIGN KEY (occupation_key) REFERENCES DimOccupation(occupation_key),
  FOREIGN KEY (cluster_id) REFERENCES DimCluster(cluster_id)
) ENGINE=InnoDB;

-- Grain: one ISCO-08 4-digit occupation (not joined to O*NET)
CREATE TABLE DimIscoOccupation (
  isco_key INT NOT NULL PRIMARY KEY,
  isco_code CHAR(4) NOT NULL UNIQUE,
  occupation_title VARCHAR(200) NOT NULL,
  major_group VARCHAR(80) NOT NULL
) ENGINE=InnoDB;

-- Grain: one ILO GenAI exposure gradient
CREATE TABLE DimGradient (
  gradient_key INT PRIMARY KEY,
  gradient_name VARCHAR(40) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- Grain: one ISCO occupation
CREATE TABLE FactGenAIOccupation (
  isco_key INT NOT NULL PRIMARY KEY,
  gradient_key INT NOT NULL,
  mean_score DECIMAL(5,3) NOT NULL,
  sd_score DECIMAL(5,3),
  task_count INT NOT NULL,
  FOREIGN KEY (isco_key) REFERENCES DimIscoOccupation(isco_key),
  FOREIGN KEY (gradient_key) REFERENCES DimGradient(gradient_key)
) ENGINE=InnoDB;

-- Grain: ISCO occupation x task
CREATE TABLE FactGenAITask (
  isco_key INT NOT NULL,
  task_id INT NOT NULL,
  genai_score DECIMAL(5,3) NOT NULL,
  score_source VARCHAR(20),
  task_text TEXT,
  PRIMARY KEY (isco_key, task_id),
  FOREIGN KEY (isco_key) REFERENCES DimIscoOccupation(isco_key)
) ENGINE=InnoDB;

-- Grain: one ILOSTAT reference area
CREATE TABLE DimCountry (
  country_key INT NOT NULL PRIMARY KEY,
  area_identifier VARCHAR(150) NOT NULL UNIQUE,
  country_name VARCHAR(150),
  is_aggregate TINYINT NOT NULL
) ENGINE=InnoDB;

-- Grain: one sex category
CREATE TABLE DimGender (
  gender_key INT NOT NULL PRIMARY KEY,
  sex VARCHAR(20) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- Grain: one ILOSTAT exposure category
CREATE TABLE DimExposure (
  exposure_key INT NOT NULL PRIMARY KEY,
  exposure_identifier VARCHAR(255) NOT NULL UNIQUE,
  exposure_name VARCHAR(200),
  is_total_exposure TINYINT NOT NULL
) ENGINE=InnoDB;

-- Grain: one reference year
CREATE TABLE DimDate (
  date_key INT PRIMARY KEY,
  year INT NOT NULL
) ENGINE=InnoDB;

-- Grain: country x sex x exposure x year
CREATE TABLE FactEmploymentExposure (
  country_key INT NOT NULL,
  gender_key INT NOT NULL,
  exposure_key INT NOT NULL,
  date_key INT NOT NULL,
  employment_thousands DECIMAL(18,3) NOT NULL,
  obs_status VARCHAR(100),
  survey_source VARCHAR(255),
  is_latest TINYINT NOT NULL,
  PRIMARY KEY (country_key, gender_key, exposure_key, date_key),
  FOREIGN KEY (country_key) REFERENCES DimCountry(country_key),
  FOREIGN KEY (gender_key) REFERENCES DimGender(gender_key),
  FOREIGN KEY (exposure_key) REFERENCES DimExposure(exposure_key),
  FOREIGN KEY (date_key) REFERENCES DimDate(date_key)
) ENGINE=InnoDB;
