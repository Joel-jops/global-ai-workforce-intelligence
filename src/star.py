"""Builds the star-schema CSVs shared by MySQL and Power BI."""
import pandas as pd
from common import *
from clean import clean_all
from cluster import fit

GRADIENTS = ["Not Exposed","Minimal Exposure","Exposed: Gradient 1","Exposed: Gradient 2",
             "Exposed: Gradient 3","Exposed: Gradient 4"]

def keyed(df, name):
    df = df.reset_index(drop=True); df.insert(0, name, range(1, len(df)+1)); return df

def build():
    oecd, tasks, isco, emp = clean_all()
    cl, _, _ = fit(oecd, 3)
    t = {}
    t["DimOccupationGroup"] = oecd[["major_group_code","major_group"]].drop_duplicates()
    occ = keyed(oecd, "occupation_key")
    t["DimOccupation"] = occ[["occupation_key","occupation_code","occupation_title","major_group_code","data_source"]]
    cap = keyed(pd.DataFrame({"capability_code":list(CAPS),"capability_name":list(CAPS.values())}), "capability_key")
    t["DimCapability"] = cap
    t["FactAICapabilityExposure"] = pd.concat([pd.DataFrame({"occupation_key":occ.occupation_key,
        "capability_key":r.capability_key, "capability_gap":occ[f"gap_{r.capability_code.lower()}"],
        "capability_demand":occ[f"demand_{r.capability_code.lower()}"]}) for r in cap.itertuples()])
    t["DimCluster"] = cl[["cluster_id","cluster_name"]].drop_duplicates().sort_values("cluster_id")
    t["FactOccupationalClusters"] = cl.merge(occ[["occupation_key","occupation_code"]], on="occupation_code")[
        ["occupation_key","cluster_id","gap_total","exposure_reversed","pc1","pc2"]]
    io = keyed(isco, "isco_key")
    grad = pd.DataFrame({"gradient_key":range(1,7),"gradient_name":GRADIENTS})
    assert set(io.exposure_gradient) <= set(GRADIENTS)
    t["DimIscoOccupation"] = io[["isco_key","isco_code","occupation_title","major_group"]]
    t["DimGradient"] = grad
    t["FactGenAIOccupation"] = io.merge(grad, left_on="exposure_gradient", right_on="gradient_name")[
        ["isco_key","gradient_key","mean_score","sd_score","task_count"]]
    t["FactGenAITask"] = tasks.merge(io[["isco_key","isco_code"]], on="isco_code")[
        ["isco_key","task_id","genai_score","score_source","task_text"]]
    country = keyed(emp[["area_identifier","country_name","is_aggregate"]].drop_duplicates("area_identifier"), "country_key")
    gender = keyed(emp[["sex"]].drop_duplicates(), "gender_key")
    expo = keyed(emp[["exposure_identifier","exposure_name","is_total_exposure"]].drop_duplicates("exposure_identifier"), "exposure_key")
    date = emp[["year"]].drop_duplicates().sort_values("year"); date.insert(0,"date_key",date.year)
    t["DimCountry"], t["DimGender"], t["DimExposure"], t["DimDate"] = country, gender, expo, date
    f = emp.merge(country[["country_key","area_identifier"]], on="area_identifier").merge(gender, on="sex").merge(
        expo[["exposure_key","exposure_identifier"]], on="exposure_identifier")
    f["date_key"] = f.year
    t["FactEmploymentExposure"] = f[["country_key","gender_key","exposure_key","date_key",
        "employment_thousands","obs_status","survey_source","is_latest"]]
    for n, df in t.items():
        df.to_csv(PBI/f"{n}.csv", index=False, lineterminator="\n")
    return t

if __name__ == "__main__":
    print({n:len(d) for n,d in build().items()})
