/*
Question: Which skills are associated with the highest salaries in 2026?
- Joins job postings to their detected skills, applying the same
  USD/yearly/title filters as Query 3.
- Why? Direct comparison against the 2023 top-5 highest-paying skills.
*/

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
LIMIT 5;
