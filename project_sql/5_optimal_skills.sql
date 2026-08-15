/*
Question: What are the most optimal skills to learn (aka high demand and high paying)?
- Identify skills in high demand and associated with high average salaries for
  Data Analyst roles.
- Filters for roles with specified salaries and skills mentioned more than 10 times,
  to avoid outliers skewing the results.
- Why? Targets skills that offer job security (high demand) and financial benefits
  (high salaries), offering strategic insights for career development in data analysis.
*/

WITH skills_demand AS (
    SELECT COUNT(skills_dim.skill_id) AS skills_total, skills_dim.skill_id
    FROM job_postings_fact
    INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
    INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE job_title_short = 'Data Analyst' AND job_location = 'Anywhere'
    GROUP BY skills_dim.skill_id
    ORDER BY skills_total DESC
),
average_salary AS (
    SELECT skills_dim.skill_id, AVG(salary_year_avg) AS avg_salary
    FROM job_postings_fact
    INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
    INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE job_title_short = 'Data Analyst'
    AND job_location = 'Anywhere'
    AND salary_year_avg IS NOT NULL
    GROUP BY skills_dim.skill_id
    ORDER BY avg_salary DESC
)

SELECT skills_demand.skill_id, skills_demand.skills_total, average_salary.avg_salary, skills_dim.skills
FROM skills_demand
INNER JOIN average_salary ON skills_demand.skill_id = average_salary.skill_id
INNER JOIN skills_dim ON average_salary.skill_id = skills_dim.skill_id
WHERE skills_demand.skills_total > 10
ORDER BY avg_salary DESC
LIMIT 10;
