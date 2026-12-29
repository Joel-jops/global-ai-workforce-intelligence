"""Validate processed analytical and Power BI deliverables."""
from pathlib import Path
import sys
import pandas as pd
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))
from clean import load_oecd, load_ilo_scores, load_ilostat
from star import build

oecd, tasks, isco, emp = load_oecd(), *load_ilo_scores(), load_ilostat()
assert len(oecd) == 879, len(oecd)
assert len(tasks) == 3265, len(tasks)
assert len(isco) == 427, len(isco)
assert len(emp) == 2592, len(emp)
assert oecd.occupation_code.is_unique
assert not emp.duplicated(["area_identifier", "sex", "exposure_identifier", "year"]).any()
tables = build()
expected = {"DimOccupation":879, "FactAICapabilityExposure":7911, "FactOccupationalClusters":879,
            "DimIscoOccupation":427, "FactGenAITask":3265, "FactEmploymentExposure":2592}
for name, count in expected.items():
    assert len(tables[name]) == count, (name, len(tables[name]), count)
for name, frame in tables.items():
    path = ROOT / "powerbi" / "processed_powerbi_data" / f"{name}.csv"
    assert path.exists() and len(pd.read_csv(path)) == len(frame), name
print("PROJECT VALIDATION PASSED")
print("OECD occupations:", len(oecd))
print("ILO task rows / occupations:", len(tasks), "/", len(isco))
print("ILOSTAT observations / areas:", len(emp), "/", emp.area_identifier.nunique())
print("Power BI import tables:", len(tables))
