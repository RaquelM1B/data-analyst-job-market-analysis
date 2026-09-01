/*
Question: What is the average salary for a data analyst role, in 2026?
- Filters to USD, annualized salaries only, for comparability with the
  all-USD, all-annualized 2023 dataset.
- Uses the midpoint of the posted salary range, since 2026 postings give a
  min/max range rather than a single averaged figure.
- Why? A single comparable number against the 2023 dataset's salary_year_avg.
*/

SELECT AVG((salary_min + salary_max) / 2) AS salary_midpoint
FROM job_postings_2026
WHERE salary_min IS NOT NULL
AND salary_max IS NOT NULL
AND salary_currency = 'USD'
AND salary_period = 'yearly'
AND title ILIKE '%analyst%';
