USE global_ai_workforce_db;
-- Subquery: occupations below the overall mean gap, per cluster
SELECT cluster_id, COUNT(*) AS below_mean FROM FactOccupationalClusters
WHERE gap_total < (SELECT AVG(gap_total) FROM FactOccupationalClusters) GROUP BY cluster_id;
-- CTE + window ranking: 3 smallest gaps in each major group
WITH ranked AS (
  SELECT g.major_group, o.occupation_title, c.gap_total,
         ROW_NUMBER() OVER (PARTITION BY g.major_group ORDER BY c.gap_total, o.occupation_title) AS position_in_group
  FROM FactOccupationalClusters c JOIN DimOccupation o ON o.occupation_key=c.occupation_key
  JOIN DimOccupationGroup g ON g.major_group_code=o.major_group_code)
SELECT * FROM ranked WHERE position_in_group<=3 ORDER BY major_group, position_in_group;
-- Share of higher-gradient (3 and 4) occupations per ISCO major group
WITH x AS (
  SELECT i.major_group, COUNT(*) AS occupations, SUM(CASE WHEN f.gradient_key>=5 THEN 1 ELSE 0 END) AS gradient_3_4
  FROM FactGenAIOccupation f JOIN DimIscoOccupation i ON i.isco_key=f.isco_key GROUP BY i.major_group)
SELECT major_group, occupations, gradient_3_4, ROUND(100*gradient_3_4/occupations,1) AS pct,
       DENSE_RANK() OVER (ORDER BY gradient_3_4/occupations DESC) AS pct_rank FROM x ORDER BY pct_rank;
