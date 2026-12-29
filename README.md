# Global AI Workforce Intelligence & Occupational Exposure Analysis

An end-to-end analytics project examining how current AI capabilities relate to occupational requirements and how generative-AI task exposure is distributed across occupations and employment groups.


<p align="center">
  <img src="images/executive_overview.png" width="100%">
</p>

## 📊 Project Dashboard

### 1. Global Workforce Overview
![Global Workforce Overview](images/executive_overview.png)

### 2. Occupational AI Exposure
![Occupational AI Exposure](images/occupational_exposure.png)

### 3. Workforce & Reskilling Intelligence
![Workforce and Reskilling](images/workforce_reskilling.png)

> **Important:** AI exposure is not a prediction of job loss. These measures describe technical capability or task exposure; real employment outcomes depend on adoption, regulation, costs, work redesign and organisational choices.

## Technology stack

- **Python:** pandas, NumPy, SciPy, Matplotlib, Seaborn, scikit-learn, Jupyter
- **Machine learning:** standardised K-Means clustering, PCA visualisation, silhouette analysis and resampling stability (adjusted Rand index)
- **SQL:** MySQL 8-compatible star schema, analytical queries, CTEs, window functions and views
- **BI:** Power BI-ready CSV star schema, DAX measures, Power Query M and dark navy theme

## Current build status

| Component | Status |
|---|---|
| Official OECD workbook | Loaded and validated: 879 valid O*NET-SOC occupations, 9 capability domains |
| ILO GenAI research scores | Loaded: 3,265 task rows and 427 ISCO-08 occupations |
| ILOSTAT employment extract | Loaded: 2,592 non-missing observations, 125 reporting areas, 2009–2026 |
| Python notebooks | 8 notebooks executed successfully in the prepared environment |
| Data processing and tests | Cleaning pipeline and automated input tests pass |
| K-Means | 3-cluster solution, evaluation and stability outputs generated |
| SQL | Schema, loader and analytical scripts prepared; run against your own MySQL Server to validate server compatibility |
| Power BI | 15 import tables, DAX, M queries, theme and 3-page layout prepared; native `.pbix` must be saved from Power BI Desktop |

## Main findings

- Mean OECD total capability gap: **3.64** across 879 occupations; 241 have a gap below 2.
- Lowest mean gaps by SOC major group: Office and Administrative Support (0.75) and Production (1.75).
- Highest mean gaps: Community and Social Service (6.37), Legal (5.85) and Educational Instruction and Library (5.80).
- 51 of 427 ILO ISCO-08 occupations (11.9%) are in GenAI exposure Gradient 3 or 4; 20 of 29 clerical support occupations are.
- K-Means retained three interpretable profiles: close to current AI capability (324 occupations), mainly physical/sensorimotor gaps (222), and mainly cognitive/social gaps (333).
- The 2-cluster model has the best silhouette (0.411); 3 clusters are retained for interpretability (silhouette 0.352). This trade-off is documented.

## Project structure

```text
data/raw/                 Original OECD, ILOSTAT and supplementary files
data/processed/           Cleaned analytical CSVs and cluster assignments
src/                      Reusable cleaning, acquisition, clustering and SQL loader code
notebooks/                Eight executed Jupyter notebooks
models/                   Trained model and statistical / clustering outputs
images/                   EDA, statistical and clustering figures
sql/                      Database setup, DDL, loading, validation, analysis and views
powerbi/                  Power Query, DAX, theme and 15 Power BI import CSVs
documentation/             Data sources, methodology, limitations, findings and BI guide
tests/                     Automated input and parser tests
```

## Run locally on Windows

Open a terminal at the repository root. Use the Python environment you created for this project.

```powershell
python -m pip install --upgrade pip
pip install -r requirements.txt
python -m py_compile src/clean.py src/star.py src/cluster.py src/load_mysql.py
python tests/test_pipeline.py
python src/star.py
```

The eight notebooks are in `notebooks/` and should be executed in numerical order with the project's `.venv` kernel. Run them from the notebook folder so their `../src` import path resolves. If using VS Code, open the project folder, select `.venv`, and run each notebook sequentially.

## MySQL setup

1. Open MySQL Workbench and connect to your MySQL Server.
2. Execute `sql/01_database_setup.sql`.
3. Execute `sql/02_table_creation.sql` (this drops and recreates the project tables; only use it for a fresh/reset project database).
4. Set `DB_URL` in your local terminal. Do not commit credentials:

```powershell
$env:DB_URL = "mysql+pymysql://YOUR_USER:YOUR_PASSWORD@localhost/global_ai_workforce_db"
python src/load_mysql.py
```

5. Execute `sql/04_data_validation.sql`, then `05_analytical_queries.sql`, `06_advanced_sql_analysis.sql` and `07_views.sql` in Workbench.

`src/load_mysql.py` appends rows. Run it once after creating empty tables; do not run it repeatedly without clearing/recreating the tables.

## Power BI

See [`documentation/dashboard_guide.md`](documentation/dashboard_guide.md). Import CSVs from `powerbi/processed_powerbi_data/`, create the documented relationships, add `powerbi/measures.dax`, apply `powerbi/theme.json`, and build the three pages. The project package contains the full Power BI source assets but not a native `.pbix`; save the report from Power BI Desktop after loading and validating the model.

## Data sources and important caveats

- OECD official AI Capability Gap workbook: https://www.oecd.org/en/about/projects/artificial-intelligence-and-future-of-skills.html
- ILO Working Paper 140 task/occupation score companion data: https://github.com/pgmyrek/2025_GenAI_scores_ISCO08
- ILOSTAT employment by sex and GenAI exposure: https://ilostat.ilo.org/data/

The supplied ILOSTAT CSV is label-only. `area_identifier` and `exposure_identifier` are labels preserved from the export, **not official classification codes**. The OECD O*NET-SOC data, ILO ISCO-08 research scores and ILOSTAT employment data are maintained as separate analytical perspectives; no unsupported occupation mapping is performed. See `documentation/limitations.md` before interpreting or publishing findings.
