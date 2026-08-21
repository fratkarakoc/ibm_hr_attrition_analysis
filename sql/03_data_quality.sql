-- Looking at the tables row counts

SELECT COUNT(*) AS staging_rows
FROM staging_hr_raw
;

SELECT 
	COUNT(*) AS departments,
	(SELECT COUNT(DISTINCT(department)) AS staging_departments
	FROM staging_hr_raw)
FROM departments
;

SELECT 
	COUNT(*) AS employees,
	(SELECT COUNT(*) AS staging_rows
	FROM staging_hr_raw)
FROM employees
;

SELECT 
	COUNT(*) AS job_roles,
	(SELECT COUNT(DISTINCT(job_role)) AS staging_job_roles
	FROM staging_hr_raw)
FROM job_roles
;

SELECT 
	COUNT(*) AS rows_count,
	(SELECT COUNT(*) AS staging_rows
	FROM staging_hr_raw)
FROM satisfaction_scores
;


-- Seeing that they contain only a single value, we didn't include these columns in normalized tables. 

SELECT DISTINCT(employee_count)
FROM staging_hr_raw
;

SELECT DISTINCT(standard_hours)
FROM staging_hr_raw
;

SELECT DISTINCT(over_18)
FROM staging_hr_raw
;


-- Checking duplicates

SELECT employee_number, COUNT(*) AS duplicates
FROM staging_hr_raw
GROUP BY employee_number
HAVING COUNT(*) > 1
;


-- Checking for null values


SELECT
	COUNT(*) FILTER(WHERE department_id IS NULL) AS department_id_null,
	COUNT(*) FILTER(WHERE job_role_id IS NULL) AS job_role_id_null,
	COUNT(*) FILTER(WHERE age IS NULL) AS age_null,
	COUNT(*) FILTER(WHERE attrition IS NULL) AS attrition_null,
	COUNT(*) FILTER(WHERE business_travel IS NULL) AS business_travel_null,
	COUNT(*) FILTER(WHERE daily_rate IS NULL) AS daily_rate_null,
	COUNT(*) FILTER(WHERE distance_from_home IS NULL) AS home_distance_null,
	COUNT(*) FILTER(WHERE education_field IS NULL) AS education_field_null,
	COUNT(*) FILTER(WHERE gender IS NULL) AS gender_null,
	COUNT(*) FILTER(WHERE hourly_rate IS NULL) AS hourly_rate,
	COUNT(*) FILTER(WHERE marital_status IS NULL) AS marrige_null,
	COUNT(*) FILTER(WHERE monthly_income IS NULL) AS monthly_income_null,
	COUNT(*) FILTER(WHERE monthly_rate IS NULL) AS monthly_rate_null,
	COUNT(*) FILTER(WHERE num_companies_worked IS NULL) AS companies_worked_null,
	COUNT(*) FILTER(WHERE over_time IS NULL) AS over_time_null,
	COUNT(*) FILTER(WHERE percent_salary_hike IS NULL) AS salary_hike_null,
	COUNT(*) FILTER(WHERE total_working_years IS NULL) AS working_years_null,
	COUNT(*) FILTER(WHERE training_times_last_year IS NULL) AS training_times_null,
	COUNT(*) FILTER(WHERE years_at_company IS NULL) AS company_years_null ,
	COUNT(*) FILTER(WHERE years_in_current_role IS NULL) AS years_in_role_null,
	COUNT(*) FILTER(WHERE years_since_last_promotion IS NULL) AS last_promotion_null,
	COUNT(*) FILTER(WHERE years_with_curr_manager IS NULL) AS curr_manager_null
FROM employees
;

SELECT
	COUNT(*) FILTER(WHERE education IS NULL) AS education_null,
	COUNT(*) FILTER(WHERE environment_satisfaction IS NULL) AS env_satisfaction_null,
	COUNT(*) FILTER(WHERE job_involvement IS NULL) AS job_involvement_null,
	COUNT(*) FILTER(WHERE job_level IS NULL) AS job_level_null,
	COUNT(*) FILTER(WHERE job_satisfaction IS NULL) AS job_satisfaction_null,
	COUNT(*) FILTER(WHERE performance_rating IS NULL) AS performance_null,
	COUNT(*) FILTER(WHERE relationship_satisfaction IS NULL) AS relationship_null,
	COUNT(*) FILTER(WHERE stock_option_level IS NULL) AS stock_option_null,
	COUNT(*) FILTER(WHERE work_life_balance IS NULL) AS wl_balance_null
FROM satisfaction_scores
;

-- Checking values and scoring ranges are correct

SELECT DISTINCT(attrition)
FROM staging_hr_raw
;

SELECT DISTINCT(over_time)
FROM staging_hr_raw
;

SELECT DISTINCT(gender)
FROM staging_hr_raw
;

SELECT DISTINCT(business_travel)
FROM staging_hr_raw
;

SELECT DISTINCT(marital_status)
FROM staging_hr_raw
;

SELECT DISTINCT(environment_satisfaction)
FROM staging_hr_raw
;

SELECT DISTINCT(education)
FROM staging_hr_raw
;

SELECT DISTINCT(performance_rating)
FROM staging_hr_raw
;

SELECT DISTINCT(relationship_satisfaction)
FROM staging_hr_raw
;

SELECT DISTINCT(job_satisfaction)
FROM staging_hr_raw
;

SELECT DISTINCT(job_involvement)
FROM staging_hr_raw
;

SELECT DISTINCT(job_level)
FROM staging_hr_raw
;

SELECT DISTINCT(stock_option_level)
FROM staging_hr_raw
;

SELECT DISTINCT(work_life_balance)
FROM staging_hr_raw
;







