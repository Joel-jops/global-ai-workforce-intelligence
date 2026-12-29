import pandas as pd
from common import *
from acquire import OECD_OFFICIAL

def load_oecd():
    """Load the official OECD workbook; remove its explanatory placeholder row."""
    if not OECD_OFFICIAL.exists():
        raise FileNotFoundError(f"Official OECD workbook not found: {OECD_OFFICIAL}")
    x = pd.read_excel(OECD_OFFICIAL, sheet_name="Data", header=2, dtype={"OCC_Code": str})
    required = ["OCC_Code", "OCC_Title", "AI Capability Gap Index_Total", "AI Capability Gap Index_Rev. norm."]
    missing = set(required) - set(x.columns)
    if missing:
        raise ValueError(f"OECD workbook missing expected columns: {sorted(missing)}")
    df = pd.DataFrame({
        "occupation_code": x["OCC_Code"].astype("string").str.strip(),
        "occupation_title": x["OCC_Title"].astype("string").str.strip(),
        "gap_total": pd.to_numeric(x["AI Capability Gap Index_Total"], errors="coerce"),
        "exposure_reversed": pd.to_numeric(x["AI Capability Gap Index_Rev. norm."], errors="coerce")
    })
    for k in CAPS:
        gap_col, demand_col = f"{k}_Gap", f"{k}_Dmd"
        if gap_col not in x.columns or demand_col not in x.columns:
            raise ValueError(f"OECD workbook missing capability columns: {gap_col}/{demand_col}")
        df[f"gap_{k.lower()}"] = pd.to_numeric(x[gap_col], errors="coerce")
        df[f"demand_{k.lower()}"] = pd.to_numeric(x[demand_col], errors="coerce")
    df = df.drop_duplicates()
    valid_code = df["occupation_code"].str.fullmatch(r"\d{2}-\d{4}\.\d{2}", na=False)
    excluded = int((~valid_code).sum())
    if excluded:
        print(f"Excluded {excluded} invalid occupation-code row(s).")
    df = df.loc[valid_code].copy()
    if not df["occupation_code"].is_unique:
        raise ValueError("Duplicate OECD occupation codes found.")
    df["major_group_code"] = df["occupation_code"].str[:2]
    df["major_group"] = df["major_group_code"].map(SOC).fillna("Other / unmapped")
    df["data_source"] = "OECD official workbook"
    return df.sort_values("occupation_code").reset_index(drop=True)

def load_ilo_scores():
    """Task table (ISCO-08 4-digit x task) and occupation table."""
    x = pd.read_excel(RAW/"supplementary/Final_Scores_ISCO08_Gmyrek_et_al_2025.xlsx", dtype={"ISCO_08":str})
    x = x.drop_duplicates()
    x["isco_code"] = x.ISCO_08.str.zfill(4)
    tasks = x[["isco_code","taskID","Task_ISCO","score_2025","source"]].rename(columns={
        "taskID":"task_id","Task_ISCO":"task_text","score_2025":"genai_score","source":"score_source"})
    tasks["task_text"] = tasks.task_text.str.strip()
    occ = x.groupby("isco_code", as_index=False).agg(occupation_title=("Title","first"),
        major_group=("label1d","first"), mean_score=("mean_score_2025","first"),
        sd_score=("SD_2025","first"), exposure_gradient=("potential25","first"), task_count=("taskID","size"))
    return tasks, occ

ILOSTAT_COLS = ["area_identifier","country_name","sex","exposure_identifier","exposure_name","year","employment_thousands",
                "obs_status","survey_source","is_aggregate","is_total_exposure","is_latest"]
def load_ilostat(folder=RAW/"ilostat"):
    """Load ILOSTAT export with either code+label or label-only columns.

    The supplied file is label-only. In that case area_identifier and exposure_identifier
    are explicitly documented fallback labels, not official classification codes.
    """
    files = sorted(folder.glob("*.csv*"))
    if not files:
        raise FileNotFoundError(f"No ILOSTAT CSV found in {folder}")
    x = pd.concat([pd.read_csv(f, low_memory=False) for f in files], ignore_index=True).drop_duplicates()
    x.columns = [str(c).strip().lower().replace(".", "_").replace(" ", "_") for c in x.columns]
    required = {"time", "obs_value"}
    if not required.issubset(x.columns):
        raise ValueError(f"ILOSTAT file missing {sorted(required-set(x.columns))}; found {list(x.columns)}")

    def pick(*names):
        for name in names:
            if name in x.columns:
                return x[name]
        return pd.Series(pd.NA, index=x.index, dtype="string")

    # Use official codes where present; otherwise preserve source labels as fallback identifiers.
    country_code = pick("ref_area", "ref_area_label").astype("string").str.strip()
    country_name = pick("ref_area_label", "ref_area").astype("string").str.strip()
    sex_raw = pick("sex", "sex_label").astype("string").str.strip()
    sex_norm = sex_raw.str.replace(r"^SEX_", "", regex=True).str.upper()
    sex_map = {"T":"Total", "M":"Male", "F":"Female", "O":"Other",
               "TOTAL":"Total", "MALE":"Male", "FEMALE":"Female", "OTHER":"Other"}
    sex = sex_norm.map(sex_map).fillna(sex_raw)
    exposure_code = pick("classif1", "classif1_label").astype("string").str.strip()
    exposure_name = pick("classif1_label", "classif1").astype("string").str.strip()
    df = pd.DataFrame({
        "area_identifier": country_code, "country_name": country_name, "sex": sex,
        "exposure_identifier": exposure_code, "exposure_name": exposure_name,
        "year": pd.to_numeric(pick("time"), errors="coerce"),
        "employment_thousands": pd.to_numeric(pick("obs_value"), errors="coerce"),
        "obs_status": pick("obs_status_label", "obs_status"),
        "survey_source": pick("source_label", "source")
    })
    df = df.dropna(subset=["area_identifier", "sex", "exposure_identifier", "year", "employment_thousands"]).copy()
    df["year"] = df["year"].astype(int)
    key = ["area_identifier", "sex", "exposure_identifier", "year"]
    if df.duplicated(key).any():
        examples = df.loc[df.duplicated(key, keep=False), key].head(10).to_dict("records")
        raise ValueError(f"Duplicate ILOSTAT observations for country/sex/exposure/year: {examples}")
    # Flag aggregate codes only when the source actually provides codes; labels are not guessed.
    if "ref_area" in x.columns:
        df["is_aggregate"] = df["area_identifier"].astype("string").str.match(r"^X\d").fillna(False).astype(int)
    else:
        df["is_aggregate"] = 0
    df["is_total_exposure"] = df["exposure_name"].str.casefold().str.endswith("total").astype(int)
    df["is_latest"] = (df["year"] == df.groupby("area_identifier")["year"].transform("max")).astype(int)
    return df[ILOSTAT_COLS].reset_index(drop=True)

def clean_all():
    oecd, (tasks, isco), emp = load_oecd(), load_ilo_scores(), load_ilostat()
    for name, df in [("oecd_occupations",oecd),("ilo_genai_tasks",tasks),("ilo_genai_occupations",isco),
                     ("ilostat_employment",emp)]:
        df.to_csv(PROC/f"{name}.csv", index=False, lineterminator="\n")
    return oecd, tasks, isco, emp
