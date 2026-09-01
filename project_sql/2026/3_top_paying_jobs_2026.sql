/*
Question: What are the top-paying data analyst/business analyst jobs in 2026?
- Same filters as Query 2 (USD, annualized), plus a title filter narrowing
  down to genuine data/business analyst roles: a broad search term used
  during data collection ("analytics") pulled in unrelated roles (e.g. a
  Board Certified Behavior Analyst, a Regional Sales Manager) that merely
  mentioned the word "analyst" somewhere in the title.
- Why? Direct comparison against the 2023 top-10 highest paying jobs.
*/

SELECT ((salary_min + salary_max) / 2) AS salary_midpoint, job_id, title
FROM job_postings_2026
WHERE salary_min IS NOT NULL
AND salary_max IS NOT NULL
AND salary_currency = 'USD'
AND salary_period = 'yearly'
AND (title ILIKE '%data%' OR title ILIKE '%business%') AND title ILIKE '%analyst%'
ORDER BY ((salary_min + salary_max) / 2) DESC
LIMIT 10;
