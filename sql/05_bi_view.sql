CREATE VIEW vw_employee_attrition_risk AS
WITH main_cte AS (
    SELECT
        e.employee_number,
        d.department_name,
        jr.job_role_name,
        e.age,
        e.gender,
        e.marital_status,
        e.education_field,
        e.business_travel,
        e.attrition,
        e.over_time,
        e.years_at_company,
        e.monthly_income,
        e.total_working_years,
        e.num_companies_worked
    FROM employees e
    JOIN departments d ON e.department_id = d.department_id
    JOIN job_roles jr ON e.job_role_id = jr.job_role_id
),
flag_cte AS (
    SELECT
        *,
        CASE WHEN over_time = 'Yes' THEN 1 ELSE 0 END AS over_time_flag,
        CASE WHEN years_at_company < 3 THEN 1 ELSE 0 END AS seniority_flag,
        NTILE(4) OVER (ORDER BY monthly_income) AS salary_quantile
    FROM main_cte
),
score_cte AS (
    SELECT
        *,
        CASE WHEN salary_quantile = 1 THEN 1 ELSE 0 END AS salary_flag,
        CASE WHEN over_time = 'Yes' THEN 1 ELSE 0 END
        + CASE WHEN years_at_company < 3 THEN 1 ELSE 0 END
        + CASE WHEN salary_quantile = 1 THEN 1 ELSE 0 END AS risk_score
    FROM flag_cte
),
label_cte AS(
    SELECT
        *,
        CASE
            WHEN risk_score = 0 THEN 'No Risk'
            WHEN risk_score = 1 THEN 'Low Risk'
            WHEN risk_score = 2 THEN 'Medium Risk'
            WHEN risk_score = 3 THEN 'High Risk'
        END AS risk_label
    FROM score_cte
)
SELECT *
FROM label_cte;

