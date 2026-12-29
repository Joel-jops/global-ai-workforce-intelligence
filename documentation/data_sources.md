# Data sources and provenance

## OECD AI Capability Gap Index
- Publisher: OECD, *AI Capability Indicators* / *AI and the Future of Skills*.
- File: `data/raw/oecd/OECD AI Capability Gap Index_public data.xlsx` (official workbook supplied for this project).
- Workbook sheets: README, Data, Scenario, Codebook. The Data sheet uses its third Excel row as the column header; the first data row is a descriptive placeholder and is excluded.
- Analytical grain: 879 valid O*NET-SOC occupations across nine capability domains. Lower capability gap means the capability is farther from meeting the occupation's stated demand; the OECD total index is used as published. This is a technical capability comparison, not an employment-loss estimate.
- Official project page: https://www.oecd.org/en/about/projects/artificial-intelligence-and-future-of-skills.html

## ILO GenAI task and occupation scores
- Source: Gmyrek et al. (2025), ILO Working Paper 140, *Generative AI and Jobs: A Refined Global Index of Occupational Exposure*.
- File: `data/raw/supplementary/Final_Scores_ISCO08_Gmyrek_et_al_2025.xlsx`, from the paper authors' companion repository.
- Analytical grain: 3,265 task rows and 427 ISCO-08 four-digit occupation summaries. In the task data, 3,219 scores are model-predicted and 46 are reconciled with experts.
- Repository: https://github.com/pgmyrek/2025_GenAI_scores_ISCO08
- Licence file is included under `data/raw/supplementary/ILO_scores_LICENSE_CC-BY-4.0`. This project is an adaptation; it is not prepared, reviewed or endorsed by the ILO.
- Official paper page: https://www.ilo.org/publications/generative-ai-and-jobs-refined-global-index-occupational-exposure

## ILOSTAT employment data
- Indicator: *Employment by sex and generative AI exposure (thousands)*, annual.
- File: `data/raw/ilostat/EMP_TEMP_SEX_GAI_NB_A-20261223T1354.csv`.
- Supplied export contains labels but not classification codes. Therefore the pipeline stores source labels in `area_identifier` and `exposure_identifier`; these are **not official codes**. Do not interpret them as ISO or ILO classification codes.
- Coverage in this extract: 125 reference areas, 2009–2026 (12 distinct years), 2,592 non-missing employment observations after cleaning. The latest year differs by reference area.
- Observation-status values: 40 `Unreliable`, 167 `Break in series`, and 2,385 blank. The Power BI Total Employment measure excludes observations explicitly marked `Unreliable`; blank status is retained because the source does not provide a status flag for those rows.
- Employment values are in thousands. The export has no explicit aggregate-area codes; the supplied area labels are treated as reporting areas, not assigned invented codes.
- Data explorer: https://ilostat.ilo.org/data/

## Classification and comparability
OECD O*NET-SOC occupational records and ILO ISCO-08 research scores are maintained as separate analytical perspectives. No unverified occupation-name join is performed. ILOSTAT employment exposure categories are a third grain and are not joined to the OECD occupation table.
