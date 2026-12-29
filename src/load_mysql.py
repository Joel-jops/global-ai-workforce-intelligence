"""Alternative loader. Set DB_URL=mysql+pymysql://user:password@localhost/global_ai_workforce_db (never commit it).
Run 01 and 02 first."""
import os
from sqlalchemy import create_engine
from star import build
ORDER = ['DimOccupationGroup', 'DimOccupation', 'DimCapability', 'FactAICapabilityExposure', 'DimCluster', 'FactOccupationalClusters', 'DimIscoOccupation', 'DimGradient', 'FactGenAIOccupation', 'FactGenAITask', 'DimCountry', 'DimGender', 'DimExposure', 'DimDate', 'FactEmploymentExposure']
engine = create_engine(os.environ["DB_URL"])
tables = build()
with engine.begin() as con:
    for name in ORDER:
        if len(tables[name]):
            tables[name].to_sql(name, con, if_exists="append", index=False, chunksize=500)
        print(name, len(tables[name]))
