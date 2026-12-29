# Build and validation report

**Build date:** 2026-12-27

## Automated checks completed

| Check | Result | Evidence |
|---|---|---|
| Python source compilation | PASS | `python -m py_compile src/*.py scripts/validate_project.py` |
| Input/parser test groups | PASS | `python tests/test_pipeline.py` — 3 test groups passed |
| Data validation | PASS | `python scripts/validate_project.py` |
| Notebook 01–08 execution | PASS | All code cells executed; no error outputs saved |
| Power BI star-schema generation | PASS | `python src/star.py` — 15 tables generated |
| CSV-to-MySQL DDL column alignment | PASS | All 15 CSV headers match corresponding table column order |
| SQL server execution | NOT RUN | No MySQL Server is available in the build environment; execute scripts in the user's MySQL Workbench |
| Native Power BI `.pbix` | NOT BUILT | Power BI Desktop is not available in the build environment; report sources and build guide are included |

## Final data counts

| Dataset / table | Rows |
|---|---:|
| OECD O*NET-SOC occupations | 879 |
| ILO GenAI task scores | 3,265 |
| ILO GenAI ISCO-08 occupations | 427 |
| ILOSTAT employment observations | 2,592 |
| Power BI / SQL import tables | 15 |

## Power BI / SQL table row counts

| Table | Rows |
|---|---:|
| DimOccupationGroup | 22 |
| DimOccupation | 879 |
| DimCapability | 9 |
| FactAICapabilityExposure | 7,911 |
| DimCluster | 3 |
| FactOccupationalClusters | 879 |
| DimIscoOccupation | 427 |
| DimGradient | 6 |
| FactGenAIOccupation | 427 |
| FactGenAITask | 3,265 |
| DimCountry | 125 |
| DimGender | 4 |
| DimExposure | 7 |
| DimDate | 12 |
| FactEmploymentExposure | 2,592 |

## Data quality notes

- OECD workbook: 880 data-sheet rows were read; one explanatory placeholder row with an invalid occupation code was excluded, leaving 879 valid unique occupations.
- ILOSTAT: 2,598 source rows; 2,592 rows retained with non-missing year and employment. There are 2,385 blank observation-status fields, 167 `Break in series` flags and 40 `Unreliable` flags.
- ILOSTAT export is label-only. `area_identifier` and `exposure_identifier` contain labels, not official codes. No codes are fabricated.
- ILO task scores: 3,219 predicted task scores and 46 expert-reconciled task scores.
- The ILOSTAT latest year differs by reporting area; cross-area latest-year comparisons are not same-year comparisons.

## Model evaluation

- K-Means k=2 silhouette: 0.4109.
- K-Means k=3 silhouette: 0.3524.
- K-Means k=3 mean adjusted Rand stability: 0.9491; minimum: 0.8688 across 30 resampling runs.
- Three clusters are retained for interpretability, not because k=3 has the best silhouette. See `machine_learning_report.md` and `limitations.md`.

## External desktop validation still required

1. Run `sql/01_database_setup.sql` and `sql/02_table_creation.sql` in MySQL Workbench.
2. Set `DB_URL` locally and run `python src/load_mysql.py` once.
3. Run SQL validation and analysis scripts `04` through `07`.
4. Open Power BI Desktop, import `powerbi/processed_powerbi_data/`, create relationships, add DAX measures, apply the theme and build the three report pages.
5. Save `powerbi/Global_AI_Workforce_Intelligence.pbix` and export the three page screenshots.
