# Data dictionary

| Field | Meaning |
|---|---|
| occupation_code / occupation_title | O*NET-SOC code and occupation name from the OECD workbook |
| major_group_code / major_group | SOC 2018 major group; in ISCO tables, ISCO-08 major group |
| gap_total | OECD AI Capability Gap Index total as published; lower = closer capability match |
| exposure_reversed | OECD reversed normalised index; higher = more exposed |
| gap_<domain> / demand_<domain> | OECD capability-domain gap and occupation demand |
| cluster_id / cluster_name | Exploratory K-Means profile created by this project |
| pc1 / pc2 | PCA coordinates for 2D visualisation only |
| isco_code | ISCO-08 four-digit occupation identifier |
| genai_score / mean_score / sd_score | ILO task score, occupation-level mean and spread |
| exposure_gradient | ILO research exposure category (Not Exposed, Minimal Exposure, Gradient 1–4) |
| score_source | Task-score provenance label (predicted or reconciled) |
| area_identifier | ILOSTAT reference-area identifier; in the supplied label-only export this is the area label, not an official code |
| exposure_identifier | ILOSTAT exposure classification identifier; in the supplied label-only export this is the exposure label, not an official code |
| employment_thousands | ILOSTAT employment count in thousands |
| obs_status | ILOSTAT observation status, e.g. Unreliable or Break in series; blank means no status label was supplied |
| is_aggregate / is_total_exposure / is_latest | Flags for explicit aggregate codes (only when supplied), total exposure category and latest year per area |
