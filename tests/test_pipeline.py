"""python -m pytest tests  (or python tests/test_pipeline.py). Fixture values are artificial and live only in a temp dir."""
import sys, tempfile, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]/"src"))
import pandas as pd
from clean import load_ilostat, load_oecd, load_ilo_scores

def test_ilostat_parser():
    with tempfile.TemporaryDirectory() as d:
        pd.DataFrame({"ref_area":["AAA"]*3+["X01"],"sex":["SEX_T","SEX_M","SEX_F","SEX_T"],
            "classif1":["TEST_TOTAL"]*4,"time":[2000]*4,"obs_value":[3,2,1,9]}).to_csv(f"{d}/f.csv",index=False)
        out = load_ilostat(pathlib.Path(d))
    assert list(out.sex)==["Total","Male","Female","Total"]
    assert out.is_total_exposure.all() and list(out.is_aggregate)==[0,0,0,1]

def test_label_only_ilostat_export():
    out = load_ilostat()
    assert len(out) == 2592
    assert out["area_identifier"].nunique() == 125
    assert out["exposure_identifier"].nunique() == 7
    assert set(out.sex.unique()) == {"Total", "Male", "Female", "Other"}
    # The supplied extract contains labels, not official codes.
    assert out["area_identifier"].str.contains("Afghanistan|India", regex=True).any()
    assert out["is_aggregate"].sum() == 0

def test_real_inputs():
    assert len(load_oecd())==879
    tasks, occ = load_ilo_scores()
    assert len(tasks)==3265 and len(occ)==427

if __name__=="__main__":
    test_ilostat_parser(); test_label_only_ilostat_export(); test_real_inputs(); print("3 test groups passed")
