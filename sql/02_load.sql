-- Inserting raw data into staging table

\copy staging_hr_raw FROM 'data/raw/IBM-HR-Employee-Attrition.csv' WITH (FORMAT csv, HEADER true);

-- Inserting data into normalized tables

INSERT INTO departments 
	(department_name)
SELECT DISTINCT(department)
FROM staging_hr_raw
;



INSERT INTO job_roles
	(job_role_name)
SELECT DISTINCT(job_role)
FROM staging_hr_raw
;



INSERT INTO employees (
    employee_number, department_id, job_role_id, age, attrition,
    business_travel, daily_rate, distance_from_home, education_field,
    gender, hourly_rate, marital_status, monthly_income, monthly_rate,
    num_companies_worked, over_time, percent_salary_hike,
    total_working_years, training_times_last_year, years_at_company,
    years_in_current_role, years_since_last_promotion, years_with_curr_manager
)
SELECT
    s.employee_number, d.department_id, j.job_role_id, s.age, s.attrition,
    s.business_travel, s.daily_rate, s.distance_from_home, s.education_field,
    s.gender, s.hourly_rate, s.marital_status, s.monthly_income, s.monthly_rate,
    s.num_companies_worked, s.over_time, s.percent_salary_hike,
    s.total_working_years, s.training_times_last_year, s.years_at_company,
    s.years_in_current_role, s.years_since_last_promotion, s.years_with_curr_manager
FROM staging_hr_raw s
JOIN departments d ON s.department = d.department_name
JOIN job_roles j ON s.job_role = j.job_role_name
;




INSERT INTO satisfaction_scores (  
    employee_number, education, environment_satisfaction, job_involvement,
    job_level, job_satisfaction, performance_rating, relationship_satisfaction,
    stock_option_level, work_life_balance  
)
SELECT
    employee_number, education, environment_satisfaction, job_involvement,
    job_level, job_satisfaction, performance_rating, relationship_satisfaction,
    stock_option_level, work_life_balance
FROM staging_hr_raw
;




