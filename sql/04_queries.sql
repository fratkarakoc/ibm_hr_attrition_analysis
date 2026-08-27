
-- Attrition rate

SELECT
	COUNT(*) FILTER(WHERE attrition = 'Yes') AS attrition_number,
	COUNT(*) AS total_employees,
	ROUND(COUNT(*) FILTER(WHERE attrition = 'Yes')::numeric
	/ COUNT(*) * 100,3) AS attrition_rate
FROM employees
;


-- Attrition rate by department

SELECT 
	e.department_id,
	d.department_name,
	COUNT(*) AS total_employeees,
	COUNT(*) FILTER(WHERE e.attrition = 'Yes') AS attrition_count,
	ROUND(COUNT(*) FILTER(WHERE e.attrition = 'Yes')::numeric
	/ COUNT(*) * 100,3) AS attrition_rate
FROM employees AS e
JOIN departments AS d
	ON e.department_id = d.department_id
GROUP BY e.department_id, d.department_name
ORDER BY attrition_rate DESC
;

-- Attrition rate by job role

SELECT 
	e.job_role_id,
	j.job_role_name,
	COUNT(*) AS total_employeees,
	COUNT(*) FILTER(WHERE e.attrition = 'Yes') AS attrition_count,
	ROUND(COUNT(*) FILTER(WHERE e.attrition = 'Yes')::numeric
	/ COUNT(*) * 100,3) AS attrition_rate
FROM employees AS e
JOIN job_roles AS j
	ON e.job_role_id = j.job_role_id
GROUP BY e.job_role_id, j.job_role_name
ORDER BY attrition_rate DESC
;

-- Attrition rate by over time

SELECT 
	over_time,
	COUNT(*),
	COUNT(*) FILTER(WHERE attrition = 'Yes') AS over_time_attrition,
	ROUND(COUNT(*) FILTER(WHERE attrition = 'Yes')::numeric
	/ COUNT(*) * 100,3) AS over_time_attrition_rate
FROM employees
GROUP BY over_time
ORDER BY over_time_attrition_rate DESC
;


-- Attrition rate by age group

WITH age_cte AS(
	SELECT
		age,
		attrition,
		CASE
			WHEN age < 26 THEN '18-25'
			WHEN age < 36 THEN '26-35'
			WHEN age < 51 THEN '36-50'
			ELSE '50+'
		END AS age_group
	FROM employees
)
SELECT
	age_group,
	COUNT(*) AS employees,
	COUNT(*) FILTER(WHERE attrition = 'Yes') AS attritions,
	ROUND(COUNT(*) FILTER(WHERE attrition = 'Yes')::numeric
	/COUNT(*)*100,2) AS attrition_rate
FROM age_cte
GROUP BY age_group
ORDER BY attrition_rate DESC
;



-- Attrition rate compared to seniority

WITH seniority_cte AS (
	SELECT
		attrition,
		CASE
			WHEN years_at_company < 3 THEN  '0-2'
			WHEN years_at_company < 6 THEN '2-5'
			WHEN years_at_company < 11 THEN '5-10'
			ELSE '10+'
		END AS seniority_years
	FROM employees
	)
SELECT
	seniority_years,
	COUNT(*) AS employees,
	COUNT(*) FILTER(WHERE attrition = 'Yes') AS attritions,
	ROUND(COUNT(*) FILTER(WHERE attrition = 'Yes')::numeric
	/COUNT(*)*100,2) AS attrition_rate
FROM seniority_cte
GROUP BY seniority_years
ORDER BY attrition_rate DESC
;

-- Attrition rate compared to salary

WITH salary_cte AS(
	SELECT 
		monthly_income,
		attrition,
		NTILE(4)OVER(ORDER BY monthly_income) AS salary_quantile
	FROM employees
)
SELECT
	salary_quantile,
	CASE
		WHEN salary_quantile = 1 THEN '%0-25'
		WHEN salary_quantile = 2 THEN '%25-50'
		WHEN salary_quantile = 3 THEN '%50-75'
		ELSE '%75-100'
	END AS salary_percentage,
	COUNT(*) AS employees,
	COUNT(*) FILTER(WHERE attrition = 'Yes') AS attrition,
	ROUND(COUNT(*) FILTER(WHERE attrition = 'Yes')::numeric
	/COUNT(*)*100,2) AS attrition_rate
FROM salary_cte
GROUP BY salary_quantile
ORDER BY salary_quantile ASC
;


-- A general look on departments and job roles

SELECT
	d.department_name,
	COUNT(e.employee_number) AS employees,
	ROUND(AVG(e.monthly_income),2) AS salary_average,
	ROUND(AVG(e.age),2) AS age_average,
	ROUND(COUNT(*) FILTER(WHERE over_time = 'Yes')::numeric
	/COUNT(*)*100,2) AS over_time_rate
FROM employees AS e
JOIN departments AS d
	ON e.department_id = d.department_id
GROUP BY e.department_id, d.department_name
ORDER BY salary_average DESC
;

SELECT
	j.job_role_name,
	COUNT(*) AS employees,
	ROUND(AVG(e.monthly_income),2) AS salary_average,
	ROUND((SELECT AVG(monthly_income) FROM employees),2) AS salary_avg_overall,
	ROUND(AVG(e.age),2) AS age_average,
	ROUND(COUNT(*) FILTER(WHERE over_time = 'Yes')::numeric
	/COUNT(*)*100,2) AS over_time_rate
FROM employees AS e
JOIN job_roles AS j
	ON e.job_role_id = j.job_role_id
GROUP BY e.job_role_id, j.job_role_name
ORDER BY salary_average DESC
;


-- Attrition rate based on satisfaction scores and work life balance scores

SELECT
	s.job_satisfaction,
	COUNT(*) AS employees,
	COUNT(*) FILTER(WHERE e.attrition = 'Yes') AS attritions,
	ROUND(COUNT(*) FILTER(WHERE e.attrition = 'Yes')::numeric
	/COUNT(*)*100,2) AS attrition_rate
FROM satisfaction_scores AS s
JOIN employees AS e
	ON e.employee_number = s.employee_number
GROUP BY s.job_satisfaction
ORDER BY s.job_satisfaction ASC
;


SELECT
	s.work_life_balance,
	COUNT(*) AS employees,
	COUNT(*) FILTER(WHERE e.attrition = 'Yes') AS attritions,
	ROUND(COUNT(*) FILTER(WHERE e.attrition = 'Yes')::numeric
	/COUNT(*)*100,2) AS attrition_rate
FROM satisfaction_scores AS s
JOIN employees AS e
	ON e.employee_number = s.employee_number
GROUP BY s.work_life_balance
ORDER BY s.work_life_balance ASC
;


-- Since these two values does not give us a monotone raise on attrition rate, we did not include them as a risk flag parameter

SELECT
	s.job_involvement,
	COUNT(*) AS employees,
	COUNT(*) FILTER(WHERE e.attrition = 'Yes') AS attritions,
	ROUND(COUNT(*) FILTER(WHERE e.attrition = 'Yes')::numeric
	/COUNT(*)*100,2) AS attrition_rate
FROM satisfaction_scores AS s
JOIN employees AS e
	ON e.employee_number = s.employee_number
GROUP BY s.job_involvement
ORDER BY s.job_involvement ASC
;

-- Although job involvement gives a more reliable result, it is not a concrete parameter as salary or seniority.
-- In conclusion we do not consider using it as a risk flag

-- Creating risk flags to correct the attrition criterias
-- Our risk criterias are Q1 salary percentage, 0-2 years of seniority and having worked over time

WITH main_cte AS (
	SELECT
		employee_number,
		department_id,
		job_role_id,
		attrition,
		over_time,
		years_at_company,
		NTILE(4)OVER(ORDER BY monthly_income) AS salary_quantile
	FROM employees
), flag_cte AS (
	SELECT
		*,
		CASE
			WHEN over_time = 'Yes' THEN 1
			ELSE 0
		END AS over_time_flag,
		CASE
			WHEN years_at_company < 3 THEN 1
			ELSE 0
		END AS seniority_flag,
		CASE
			WHEN salary_quantile = 1 THEN 1
			ELSE 0
		END AS salary_flag
	FROM main_cte
), score_cte AS(
	SELECT
		*,
		(over_time_flag + seniority_flag + salary_flag) AS risk_score
	FROM flag_cte
), risk_label_cte AS(
SELECT
	employee_number,
	department_id,
	job_role_id,
	attrition,
	CASE
		WHEN risk_score = 0 THEN 'No Risk'
		WHEN risk_score = 1 THEN 'Low Risk'
		WHEN risk_score = 2 THEN 'Medium Risk'
		ELSE 'High Risk'
	END AS attrition_risk
FROM score_cte
)
SELECT
	attrition_risk,
	COUNT(*) AS employees,
	COUNT(*) FILTER(WHERE attrition = 'Yes') AS attritions,
	ROUND(COUNT(*) FILTER(WHERE attrition = 'Yes')::numeric
	/COUNT(*)*100,2) AS attrition_rate
FROM risk_label_cte
GROUP BY attrition_risk
ORDER BY attrition_rate DESC
;



-- We can also have a watch list for high risk, still working employees

WITH main_cte AS (
	SELECT
		employee_number,
		department_id,
		job_role_id,
		attrition,
		over_time,
		years_at_company,
		NTILE(4)OVER(ORDER BY monthly_income) AS salary_quantile
	FROM employees
), flag_cte AS (
	SELECT
		*,
		CASE
			WHEN over_time = 'Yes' THEN 1
			ELSE 0
		END AS over_time_flag,
		CASE
			WHEN years_at_company < 3 THEN 1
			ELSE 0
		END AS seniority_flag,
		CASE
			WHEN salary_quantile = 1 THEN 1
			ELSE 0
		END AS salary_flag
	FROM main_cte
), score_cte AS(
	SELECT
		*,
		(over_time_flag + seniority_flag + salary_flag) AS risk_score
	FROM flag_cte
), risk_label_cte AS(
SELECT
	employee_number,
	department_id,
	job_role_id,
	attrition,
	CASE
		WHEN risk_score = 0 THEN 'No Risk'
		WHEN risk_score = 1 THEN 'Low Risk'
		WHEN risk_score = 2 THEN 'Medium Risk'
		ELSE 'High Risk'
	END AS attrition_risk
FROM score_cte
WHERE attrition = 'No'
)
SELECT
	r.employee_number,
	d.department_name,
	j.job_role_name
FROM risk_label_cte AS r
JOIN departments AS d
	ON r.department_id = d.department_id
JOIN job_roles AS j
	ON r.job_role_id = j.job_role_id
WHERE attrition_risk = 'High Risk'
;




