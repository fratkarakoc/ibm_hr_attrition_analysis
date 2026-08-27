# IBM HR Attrition Analysis

SQL-focused portfolio project on the [IBM HR Analytics Employee Attrition & Performance dataset](https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset), built on **PostgreSQL** with a self-designed normalized schema, manual DDL and bulk loading, and a SQL-driven analysis layer (CTEs, window functions, subqueries). A **Power BI** dashboard sits on top of the SQL layer as a secondary, complementary view.

The analysis asks: which employee segments carry a higher attrition risk, and what drives it? Two sub-questions guide the SQL work: (1) is there a systematic relationship between pay band and attrition, and (2) at what point in an employee's tenure does attrition risk peak?

> 📄 For the narrative write-up with findings and dashboard visuals, see **[REPORT.pdf](./REPORT.pdf)**.
> This README focuses on the technical implementation — schema, loading, and query design.

---

## Project Structure

```
├── data/
│   └── raw/                              # Raw IBM HR CSV (not tracked, see .gitignore)
├── sql/
│   ├── 01_schema.sql                     # Staging table + normalized schema DDL
│   ├── 02_load.sql                       # CSV -> staging bulk load, staging -> normalized tables
│   ├── 03_data_quality.sql               # Row count reconciliation, null/duplicate/range checks
│   ├── 04_queries.sql                    # Exploratory + advanced analytical queries
│   └── 05_bi_view.sql                    # vw_employee_attrition_risk (Power BI data source)
├── dashboard/
│   ├── attrition_risk_overview.pbix      # Power BI report file
│   ├── attrition_risk_overview.pdf       # Exported PDF version
│   └── screenshots/                      # Individual panel exports, used in the report
├── .gitignore
├── README.md
├── README_TR.md
└── REPORT.pdf                            # Narrative report with dashboard visuals
```

## Tech Stack

- **Database:** PostgreSQL
- **Client:** pgAdmin
- **BI:** Power BI Desktop (secondary/complementary layer, see [Workflow](#workflow) step 7)
- **Version control:** Git / GitHub

## Schema Design

The project uses a normalized schema designed from scratch rather than analyzing the flat CSV directly — the goal was to practice deliberate schema design and manual DDL, not just querying.

- `staging_hr_raw` — a flat staging table matching the raw CSV column-for-column, used only as a bulk-load landing zone.
- `departments(department_id PK, department_name UNIQUE)` and `job_roles(job_role_id PK, job_role_name UNIQUE)` — small lookup tables extracted from the raw `department` / `job_role` text columns.
- `employees(employee_number PK, department_id FK, job_role_id FK, ...)` — one row per employee, using the source's own `EmployeeNumber` as a natural primary key.
- `satisfaction_scores(employee_number PK/FK, ...)` — survey-style scored attributes (satisfaction, involvement, performance rating, etc.) split into their own table.

Two deliberate simplifications:
- `employee_count`, `over_18`, and `standard_hours` were **not** carried into the normalized schema — each holds a single constant value across all 1,470 rows (confirmed in `03_data_quality.sql`), so they carry no information.
- Binary categoricals (`attrition`, `gender`, `over_time`) were kept as plain columns on `employees` rather than extracted into their own lookup tables — with only two possible values each, a separate table wouldn't add anything.

## Workflow

1. Download the raw dataset into `data/raw/` (not tracked, see `.gitignore`)
2. `sql/01_schema.sql` — creates `staging_hr_raw` and the normalized schema (`departments`, `job_roles`, `employees`, `satisfaction_scores`)
3. `sql/02_load.sql` — `\copy` loads the CSV into `staging_hr_raw`, then `INSERT INTO ... SELECT` populates the normalized tables (`DISTINCT` for the two lookup tables, `JOIN` back to `staging_hr_raw` to resolve foreign keys for `employees`). Note: `\copy` without an explicit column list matches CSV columns to the table by **position**, not by header name — the header row is only skipped, not used for mapping — so `staging_hr_raw`'s column order has to match the raw CSV's column order.
4. `sql/03_data_quality.sql` — row-count reconciliation between staging and normalized tables, duplicate `employee_number` check, null checks across all columns, and distinct-value/range checks on categorical and scored columns
5. `sql/04_queries.sql` — exploratory and advanced analytical queries: attrition rate by department/role/overtime, CTE + `CASE` bucketing (age and tenure bands), `NTILE(4)` salary quartiles, department/role profile tables (including a scalar subquery), a multi-step CTE chain for multi-factor risk scoring, and a watch-list query for currently active high-risk employees
6. `sql/05_bi_view.sql` — `vw_employee_attrition_risk`, a view that wraps the risk-scoring CTE chain from `04_queries.sql` as a stable data source for Power BI
7. `dashboard/` — a Power BI report built on top of the view

## Setup & Reproduction

1. Clone the repository
2. Download the [dataset](https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset) and place the CSV under `data/raw/`
3. Create a PostgreSQL database (e.g. via pgAdmin)
4. Run `sql/01_schema.sql` against it
5. Run `sql/02_load.sql` — the `\copy` command's path is relative to where you run it (the `psql`/pgAdmin query tool's working directory), not the server, so adjust it if your working directory differs
6. Run `sql/03_data_quality.sql` to verify the load
7. Run `sql/04_queries.sql` for the analysis queries
8. Run `sql/05_bi_view.sql` to create the view, then optionally open `dashboard/attrition_risk_overview.pbix` in Power BI Desktop and point it at the same database

## SQL Techniques

- **Window functions:** `NTILE(4)` splits employees into salary quartiles, both as a standalone breakdown and as an input to the risk score.
- **CTEs:** continuous variables (age, tenure) are bucketed with a CTE + `CASE WHEN`; the risk score is built as a multi-step CTE chain (`main → flag → score → label`), each step doing a single transformation to keep the query readable.
- **Subquery:** the role-level profile query includes an uncorrelated scalar subquery — `(SELECT AVG(monthly_income) FROM employees)` — as a constant, company-wide reference column alongside each role's own average.

## Risk Scoring Methodology

Three binary flags are combined into a single `risk_score` (0–3): `over_time = 'Yes'`, `years_at_company < 3`, and salary in the bottom quartile (`NTILE(4) = 1`). The score is labeled `No / Low / Medium / High Risk`.

A few variables were tested individually but deliberately left out of the score:
- `job_satisfaction`, `work_life_balance`, and `job_involvement` — self-reported survey measures rather than structural/objective ones. `job_involvement` showed the cleanest, most monotonic relationship with attrition of the three, but was still excluded on conceptual grounds: it isn't a concrete, structural variable like overtime, tenure, or salary.
- `num_companies_worked` — no consistent directional relationship with attrition.

`gender`, `marital_status`, and `education_field` were not explored at all — they fall outside the project's two sub-questions.

## Data Quality Notes

- Row counts reconcile across all tables after load (`staging_hr_raw` vs. `departments` / `job_roles` / `employees` / `satisfaction_scores`)
- No duplicate `employee_number` values, no unexpected nulls
- `performance_rating` only takes values 3 and 4 in this dataset — 1, 2, and 5 never appear. This is a known characteristic of this synthetic IBM dataset, not a load issue.

## Limitations

- The dataset is a synthetic, single-company snapshot with no time dimension — attrition is a status flag, not something observed over time, so no trend or seasonality analysis is possible.
- `performance_rating`'s restricted value range (see above) limits how much can be said about performance-linked attrition.
- Aggregation level matters: some patterns visible at the job-role level are obscured at the department level, or vice versa — see the report for a concrete example. The analysis deliberately works across more than one level of granularity for this reason.
