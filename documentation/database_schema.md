# Database schema
Database `global_ai_workforce_db`. Grain, keys and indexes are in `sql/02_table_creation.sql`. Three separate stars:
- OECD: DimOccupationGroup > DimOccupation > FactAICapabilityExposure (x DimCapability) and FactOccupationalClusters (x DimCluster)
- ILO index: DimIscoOccupation, DimGradient > FactGenAIOccupation, FactGenAITask
- ILOSTAT: DimCountry, DimGender, DimExposure, DimDate > FactEmploymentExposure

Tested on MariaDB (scripts 01-07 ran without warnings); **not yet run on MySQL 8**. Country and gender queries return no rows until ILOSTAT is loaded.
