# Power BI dashboard build guide

**Power BI Desktop build status:** source tables, DAX, Power Query, theme and report layout are prepared. A native `.pbix` cannot be generated or validated outside Power BI Desktop; open this guide on Windows to create and save it.

## Load the data
1. Run `python src/star.py` from the repository root. It regenerates all CSV tables under `powerbi/processed_powerbi_data/`.
2. In Power BI Desktop, Get Data > Text/CSV and import each CSV in that folder, or use the M queries in `powerbi/power_query.m`. Create a Text parameter named `DataFolder` containing the full absolute path to `powerbi/processed_powerbi_data/` and include the trailing slash/backslash.
3. Apply `powerbi/theme.json` via View > Themes > Browse for themes.
4. Add measures from `powerbi/measures.dax` to a dedicated measures table.

## Relationships (single direction, one-to-many)
| One side | Many side | Key |
|---|---|---|
| DimOccupationGroup | DimOccupation | major_group_code |
| DimOccupation | FactAICapabilityExposure | occupation_key |
| DimOccupation | FactOccupationalClusters | occupation_key |
| DimCapability | FactAICapabilityExposure | capability_key |
| DimCluster | FactOccupationalClusters | cluster_id |
| DimIscoOccupation | FactGenAIOccupation | isco_key |
| DimIscoOccupation | FactGenAITask | isco_key |
| DimGradient | FactGenAIOccupation | gradient_key |
| DimCountry | FactEmploymentExposure | country_key |
| DimGender | FactEmploymentExposure | gender_key |
| DimExposure | FactEmploymentExposure | exposure_key |
| DimDate | FactEmploymentExposure | date_key |

Do **not** connect OECD O*NET-SOC occupations to ILO ISCO-08 occupations or ILOSTAT employment: these are different classifications and grains. Capability slicers do not filter cluster facts; this is intentional. Hide surrogate key columns. Sort DimGradient[gradient_name] by DimGradient[gradient_key].

## Page 1 — Global GenAI Workforce Overview
- Subtitle: “ILOSTAT employment by sex and GenAI exposure; latest available year per reporting area (years vary). Values in thousands.”
- KPI cards: Total Employment, High Exposure Employment, High Exposure Employment %.
- Bar chart: employment by exposure category.
- Bar chart: top reporting areas by employment.
- Clustered column: employment by exposure category and sex.
- Slicers: year, reporting area, sex, exposure category.
- Add a status note: explicitly `Unreliable` observations are excluded from the Total Employment measure; inspect `obs_status` for break-in-series flags. The supplied export has labels, not official area/exposure codes.

## Page 2 — Occupational AI Exposure & Capability
- Subtitle: “OECD capability gap; lower gap = closer capability match. Not a job-loss forecast.”
- KPI cards: Occupation Count, Total Capability Gap.
- Matrix heatmap: SOC major group by capability domain; value Average Capability Gap; low values highlighted.
- Two bar charts: 10 occupations with smallest and largest total gaps.
- Scatter: PCA PC1 vs PC2; legend cluster_name; detail occupation_title.
- Slicers: major_group, occupation_title, capability_name.

## Page 3 — Workforce & Reskilling Intelligence
- Stacked bar: ISCO major group by GenAI exposure gradient (occupation counts, not employment).
- Table: occupation_title, gradient_name, Mean GenAI Score, sd_score, task_count.
- Cluster profile matrix: cluster_name by capability domain.
- Reskilling-priority text: analytical interpretation, not an official prediction.

## Validation checks
- Occupation Count = 879.
- ISCO Occupation Count = 427.
- Gradient 3–4 occupations = 51 (11.9%).
- K-Means cluster counts = 324 / 222 / 333 for the three named profiles.
- Employment totals should be interpreted in thousands and should not sum total-sex rows together with male/female rows. The DAX measure defaults to Total sex when no sex filter is selected.

## Suggested visual field mapping

### Page 1
- Card: `[Total Employment]` (employment in thousands).
- Card: `[High Exposure Employment]`.
- Card: `[High Exposure Employment %]`.
- Bar: Axis `DimExposure[exposure_name]`; Values `[Total Employment]`.
- Bar: Axis `DimCountry[country_name]`; Values `[Total Employment]`; visual filter Top N = 15 by `[Total Employment]`.
- Clustered column: Axis `DimExposure[exposure_name]`; Legend `DimGender[sex]`; Values `[Total Employment]`.
- Slicers: `DimDate[year]`, `DimCountry[country_name]`, `DimGender[sex]`, `DimExposure[exposure_name]`.

### Page 2
- Card: `[Occupation Count]`.
- Card: `[Total Capability Gap]`.
- Matrix: Rows `DimOccupationGroup[major_group]`; Columns `DimCapability[capability_name]`; Values `[Average Capability Gap]`. Apply conditional background formatting so lower gaps are visually distinct.
- Lowest-gap bar: Axis `DimOccupation[occupation_title]`; Values `[Total Capability Gap]`; ascending; Top 10.
- Highest-gap bar: same fields; descending; Top 10.
- Scatter: X `FactOccupationalClusters[pc1]`; Y `FactOccupationalClusters[pc2]`; Legend `DimCluster[cluster_name]`; Details `DimOccupation[occupation_title]`. Do not sum PC coordinates.

### Page 3
- Stacked bar: Axis `DimIscoOccupation[major_group]`; Legend `DimGradient[gradient_name]`; Values `[ISCO Occupation Count]`.
- Table: `DimIscoOccupation[occupation_title]`, `DimGradient[gradient_name]`, `[Mean GenAI Score]`, `FactGenAIOccupation[sd_score]`, `FactGenAIOccupation[task_count]`.
- Matrix: Rows `DimCluster[cluster_name]`; Columns `DimCapability[capability_name]`; Values `[Average Capability Gap]`. For this matrix, use a separate capability-by-cluster table/query if you want cluster filters to propagate; the provided star schema intentionally keeps capability and cluster facts separate.
- Text callout: “Reskilling priorities are analytical interpretations of occupational patterns, not official forecasts or individual-worker recommendations.”
