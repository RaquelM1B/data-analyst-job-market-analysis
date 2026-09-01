/*
Question: What are the most in-demand skills for data analysts, in 2026?
- Same question as the original 2023 analysis, run against the self-collected
  2026 dataset (see /project_sql/2026/README or the main README for how this
  dataset was built).
- Why? Compare against the 2023 top-5 to see how in-demand skills shifted.
*/

SELECT skill, COUNT(skill) AS times
FROM job_skills_2026
GROUP BY skill
ORDER BY times DESC
LIMIT 5;
