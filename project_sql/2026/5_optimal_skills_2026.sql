/*
Question: What are the most optimal skills to learn in 2026 (high demand and
high paying)?
- Two CTEs: skills_demand (mention count across all 2026 postings) and
  average_salary (average salary among USD/yearly, genuinely
  data/business-analyst-titled postings), joined on skill name since the
  2026 dataset has no separate skill_id table.
- Why? Direct comparison against the 2023 top-10 optimal skills.
*/

WITH skills_demand AS (
    SELECT skill, COUNT(skill) AS skill_count
    FROM job_skills_2026
    GROUP BY skill
),
average_salary AS (
    SELECT job_skills_2026.skill, AVG((salary_min + salary_max) / 2) AS salary_avg
    FROM job_postings_2026
    INNER JOIN job_skills_2026 ON job_postings_2026.job_id = job_skills_2026.job_id
    WHERE salary_min IS NOT NULL
    AND salary_max IS NOT NULL
    AND salary_currency = 'USD'
    AND salary_period = 'yearly'
    AND (title ILIKE '%data%' OR title ILIKE '%business%') AND title ILIKE '%analyst%'
    GROUP BY job_skills_2026.skill
    ORDER BY salary_avg DESC
)
SELECT skills_demand.skill, skills_demand.skill_count, average_salary.salary_avg
FROM skills_demand
INNER JOIN average_salary ON skills_demand.skill = average_salary.skill
ORDER BY salary_avg DESC
LIMIT 10;
