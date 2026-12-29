# Limitations, assumptions and responsible interpretation

- **Exposure is not job loss.** These measures indicate technical potential or task exposure. Actual outcomes depend on adoption, work redesign, costs, regulation, institutions and worker/employer choices.
- OECD data describes capability gaps against occupation requirements; ILO research uses a separate task-based GenAI exposure methodology. The indices are not numerically equivalent and must not be merged or compared as if they shared a scale.
- OECD occupational descriptions are based on O*NET-SOC; job content differs across countries and employers.
- ILO task scores are mostly model-predicted (3,219 of 3,265 tasks); only 46 are labelled as reconciled with experts in the supplied file.
- O*NET-SOC and ISCO-08 classifications are not joined occupation by occupation because a verified crosswalk is not supplied.
- The ILOSTAT export is label-only. `area_identifier` and `exposure_identifier` preserve labels as stable source identifiers for this extract; they are not official codes. The dataset should be re-exported with codes and labels before any code-based cross-dataset linkage.
- The ILOSTAT extract spans 2009–2026 and its latest available year varies by area. Country comparisons use each area's latest available year and therefore are not a same-year comparison.
- The ILOSTAT extract contains 40 observations marked `Unreliable`, 167 marked `Break in series`, and many blank status fields. The Power BI total-employment measure excludes explicitly unreliable observations; users should inspect status flags before using individual values.
- The export does not supply explicit aggregate-area codes. The project does not invent aggregate flags; the current extract's 125 labels are retained as reporting areas.
- K-Means clusters are exploratory profiles. They are sensitive to feature choice, scaling and cluster count, and are not forecasts or validated worker categories. The 2-cluster solution has the best silhouette among k=2..8; k=3 is retained for interpretability, with this trade-off disclosed.
- Do not use these results to make decisions about individual workers, hiring, pay, performance or redundancy.
