--Creating a staging table schema for the dataset

CREATE TABLE staging_hr_raw 
(
    age INT,
    attrition TEXT,
    business_travel TEXT,
    daily_rate INT,
    department TEXT,
    distance_from_home INT,
    education INT,
    education_field TEXT,
    employee_count INT,
    employee_number INT,
    environment_satisfaction INT,
    gender TEXT,
    hourly_rate  INT,
    job_involvement INT,
    job_level INT,
    job_role TEXT,
    job_satisfaction INT,
    marital_status TEXT,
    monthly_income INT,
    monthly_rate INT,
    num_companies_worked INT,
    over_18  TEXT,
    over_time TEXT,
    percent_salary_hike INT,
    performance_rating INT,
    relationship_satisfaction INT,
    standard_hours INT,
    stock_option_level INT,
    total_working_years INT,
    training_times_last_year INT,
    work_life_balance INT,
    years_at_company INT,
    years_in_current_role INT,
    years_since_last_promotion INT,
    years_with_curr_manager INT
)
;



-- Creating normalize table schemas

CREATE TABLE departments
(
	department_id SERIAL PRIMARY KEY,
	department_name TEXT NOT NULL UNIQUE
)
;

CREATE TABLE job_roles
(
	job_role_id SERIAL PRIMARY KEY,
	job_role_name TEXT NOT NULL UNIQUE
)
;

CREATE TABLE employees
(
	employee_number INT PRIMARY KEY,
	department_id INT REFERENCES departments(department_id),
	job_role_id INT REFERENCES job_roles(job_role_id),
	age INT,
	attrition TEXT,
	business_travel TEXT,
	daily_rate INT,
	distance_from_home INT,
	education_field TEXT,
	gender TEXT,
	hourly_rate INT,
    marital_status TEXT,
    monthly_income INT,
    monthly_rate INT,
    num_companies_worked INT,
    over_time TEXT,
    percent_salary_hike  INT,
    total_working_years INT,
    training_times_last_year INT,
    years_at_company INT,
    years_in_current_role INT,
    years_since_last_promotion INT,
    years_with_curr_manager INT
)
;


CREATE TABLE satisfaction_scores
(
    employee_number INT PRIMARY KEY REFERENCES employees(employee_number),
    education INT,
    environment_satisfaction INT,
    job_involvement INT,
    job_level INT,
    job_satisfaction INT,
    performance_rating INT,
    relationship_satisfaction INT,
    stock_option_level INT,
    work_life_balance INT
)
;


















