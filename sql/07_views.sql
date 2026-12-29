USE global_ai_workforce_db;
CREATE OR REPLACE VIEW vw_occupation_exposure AS
SELECT o.occupation_code, o.occupation_title, g.major_group, c.gap_total, c.exposure_reversed, k.cluster_name, c.pc1, c.pc2
FROM FactOccupationalClusters c JOIN DimOccupation o ON o.occupation_key=c.occupation_key
JOIN DimOccupationGroup g ON g.major_group_code=o.major_group_code JOIN DimCluster k ON k.cluster_id=c.cluster_id;
CREATE OR REPLACE VIEW vw_genai_occupation AS
SELECT i.isco_code, i.occupation_title, i.major_group, d.gradient_name, f.mean_score, f.sd_score, f.task_count
FROM FactGenAIOccupation f JOIN DimIscoOccupation i ON i.isco_key=f.isco_key JOIN DimGradient d ON d.gradient_key=f.gradient_key;
CREATE OR REPLACE VIEW vw_employment_latest AS
SELECT co.area_identifier, co.country_name, co.is_aggregate, g.sex, e.exposure_name, e.is_total_exposure, f.date_key AS year, f.employment_thousands
FROM FactEmploymentExposure f JOIN DimCountry co ON co.country_key=f.country_key JOIN DimGender g ON g.gender_key=f.gender_key
JOIN DimExposure e ON e.exposure_key=f.exposure_key WHERE f.is_latest=1;
