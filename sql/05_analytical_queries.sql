USE global_ai_workforce_db;
-- INNER JOIN: 15 occupations closest to current AI capability
SELECT o.occupation_title, c.gap_total FROM FactOccupationalClusters c
JOIN DimOccupation o ON o.occupation_key=c.occupation_key ORDER BY c.gap_total, o.occupation_title LIMIT 15;
-- GROUP BY / HAVING / aggregates: major groups
SELECT g.major_group, COUNT(*) AS occupations, ROUND(AVG(c.gap_total),2) AS avg_gap, MIN(c.gap_total) AS min_gap, MAX(c.gap_total) AS max_gap
FROM FactOccupationalClusters c JOIN DimOccupation o ON o.occupation_key=c.occupation_key
JOIN DimOccupationGroup g ON g.major_group_code=o.major_group_code
GROUP BY g.major_group HAVING COUNT(*)>=10 ORDER BY avg_gap;
-- LEFT JOIN: gradients, including empty ones
SELECT d.gradient_name, COUNT(f.isco_key) AS occupations FROM DimGradient d
LEFT JOIN FactGenAIOccupation f ON f.gradient_key=d.gradient_key GROUP BY d.gradient_key, d.gradient_name ORDER BY d.gradient_key;
-- CASE: gap bands (descriptive cut points chosen for this project)
SELECT CASE WHEN gap_total<2 THEN '1. under 2' WHEN gap_total<5 THEN '2. 2 to under 5' ELSE '3. 5 and over' END AS gap_band,
       COUNT(*) AS occupations FROM FactOccupationalClusters GROUP BY gap_band ORDER BY gap_band;
-- Cluster analysis
SELECT k.cluster_name, p.capability_name, ROUND(AVG(f.capability_gap),2) AS avg_gap
FROM FactOccupationalClusters c JOIN DimCluster k ON k.cluster_id=c.cluster_id
JOIN FactAICapabilityExposure f ON f.occupation_key=c.occupation_key
JOIN DimCapability p ON p.capability_key=f.capability_key
GROUP BY k.cluster_name, p.capability_name ORDER BY k.cluster_name, avg_gap DESC;
-- Country comparison (latest available year per country; ILOSTAT label-only area identifiers are used where codes were not supplied)
SELECT co.country_name, f.date_key AS year, SUM(f.employment_thousands) AS employment_thousands
FROM FactEmploymentExposure f JOIN DimCountry co ON co.country_key=f.country_key
JOIN DimGender g ON g.gender_key=f.gender_key JOIN DimExposure e ON e.exposure_key=f.exposure_key
WHERE f.is_latest=1 AND co.is_aggregate=0 AND g.sex='Total' AND e.is_total_exposure=0
GROUP BY co.country_name, f.date_key ORDER BY employment_thousands DESC;
-- Gender comparison by exposure category
SELECT e.exposure_name, SUM(CASE WHEN g.sex='Female' THEN f.employment_thousands END) AS female_thousands,
       SUM(CASE WHEN g.sex='Male' THEN f.employment_thousands END) AS male_thousands
FROM FactEmploymentExposure f JOIN DimGender g ON g.gender_key=f.gender_key
JOIN DimExposure e ON e.exposure_key=f.exposure_key JOIN DimCountry co ON co.country_key=f.country_key
WHERE f.is_latest=1 AND co.is_aggregate=0 GROUP BY e.exposure_name;
