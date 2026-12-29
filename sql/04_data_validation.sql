USE global_ai_workforce_db;
-- Row counts
SELECT 'DimOccupation' AS table_name, COUNT(*) AS row_count FROM DimOccupation
UNION ALL SELECT 'FactAICapabilityExposure', COUNT(*) FROM FactAICapabilityExposure
UNION ALL SELECT 'FactOccupationalClusters', COUNT(*) FROM FactOccupationalClusters
UNION ALL SELECT 'DimIscoOccupation', COUNT(*) FROM DimIscoOccupation
UNION ALL SELECT 'FactGenAITask', COUNT(*) FROM FactGenAITask
UNION ALL SELECT 'FactEmploymentExposure', COUNT(*) FROM FactEmploymentExposure;
-- Duplicate checks (expect no rows)
SELECT occupation_code, COUNT(*) AS n FROM DimOccupation GROUP BY occupation_code HAVING COUNT(*)>1;
SELECT isco_key, task_id, COUNT(*) AS n FROM FactGenAITask GROUP BY isco_key, task_id HAVING COUNT(*)>1;
-- Completeness (expect 0): every occupation has 9 capabilities and a cluster
SELECT COUNT(*) AS incomplete FROM (SELECT occupation_key FROM FactAICapabilityExposure GROUP BY occupation_key HAVING COUNT(*)<>9) x;
SELECT COUNT(*) AS without_cluster FROM DimOccupation o LEFT JOIN FactOccupationalClusters c ON c.occupation_key=o.occupation_key WHERE c.occupation_key IS NULL;
-- Range and missing-value checks (expect 0)
SELECT COUNT(*) AS bad_gap FROM FactAICapabilityExposure WHERE capability_gap<0 OR capability_gap>5;
SELECT COUNT(*) AS bad_score FROM FactGenAITask WHERE genai_score<0 OR genai_score>1;
SELECT SUM(sd_score IS NULL) AS missing_sd FROM FactGenAIOccupation;
SELECT SUM(obs_status IS NULL) AS no_status_flag, COUNT(*) AS employment_rows FROM FactEmploymentExposure;
