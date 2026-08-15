/*
Question: What are the top-paying data analyst jobs?
- Identify the top 10 highest-paying Data Analyst roles that are available remotely.
- Focuses on job postings with specified salaries (remove nulls).
- Why? Highlight the top-paying opportunities for Data Analysts, offering insights
  into employment options and location flexibility.
*/

SELECT job_id, job_title, job_location, salary_year_avg, c.name
FROM job_postings_fact
INNER JOIN company_dim AS c
ON job_postings_fact.company_id = c.company_id
WHERE job_title_short = 'Data Analyst'
AND job_location = 'Anywhere'
AND salary_year_avg IS NOT NULL
ORDER BY salary_year_avg DESC
LIMIT 10;
