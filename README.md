# Introduction
📊 Dive into the data job market! Focusing on data analyst roles, this project explores 💰 top-paying jobs, 🔥 in-demand skills, and 📈 where high demand meets high salary in data analytics.

SQL queries? Check them out here: [project_sql folder](/project_sql/)

# Background
Driven by a quest to navigate the data analyst job market more effectively, this project was born from a desire to pinpoint top-paid and in-demand skills, streamlining others' work to find optimal jobs.

Data hails from a real 2023 dataset of job postings, packed with insights on job titles, salaries, locations, and essential skills.

### The questions I wanted to answer through my SQL queries were:

1. What are the top-paying data analyst jobs?
2. What skills are required for these top-paying jobs?
3. What skills are most in demand for data analysts?
4. Which skills are associated with higher salaries?
5. What are the most optimal skills to learn?

# Tools I Used
For my deep dive into the data analyst job market, I harnessed the power of several key tools:

- **SQL:** The backbone of my analysis, allowing me to query the database and unearth critical insights.
- **PostgreSQL:** The chosen database management system, ideal for handling the job posting data.
- **Visual Studio Code:** My go-to for database management and executing SQL queries, running on WSL (Windows Subsystem for Linux).
- **Git & GitHub:** Essential for version control and sharing my SQL scripts and analysis, ensuring collaboration and project tracking.

# The Analysis
Each query for this project aimed at investigating specific aspects of the data analyst job market. Here's how I approached each question:

### 1. Top Paying Data Analyst Jobs
To identify the highest-paying roles, I filtered data analyst positions by average yearly salary and location, focusing on remote jobs. This query highlights the high paying opportunities in the field.

```sql
SELECT job_id, job_title, job_location, salary_year_avg, c.name
FROM job_postings_fact
INNER JOIN company_dim AS c
ON job_postings_fact.company_id = c.company_id
WHERE job_title_short = 'Data Analyst'
AND job_location = 'Anywhere'
AND salary_year_avg IS NOT NULL
ORDER BY salary_year_avg DESC
LIMIT 10;
```

Here's the breakdown of the top data analyst jobs in 2023:

- **Wide salary range:** Top 10 paying data analyst roles span from $184,000 to $650,000, indicating significant salary potential in the field.
- **Diverse employers:** Companies like Mantys, Meta, and AT&T are among those offering high salaries, showing a broad interest across different industries.
- **Job title variety:** There's a high diversity in job titles, from Data Analyst to Director of Analytics, reflecting varied roles and specializations within data analytics.

| job_title | company | salary_year_avg |
|---|---|---|
| Data Analyst | Mantys | $650,000 |
| Director of Analytics | Meta | $336,500 |
| Associate Director- Data Insights | AT&T | $255,830 |
| Data Analyst, Marketing | Pinterest Job Advertisements | $232,423 |
| Data Analyst (Hybrid/Remote) | Uclahealthcareers | $217,000 |
| Principal Data Analyst (Remote) | SmartAsset | $205,000 |
| Director, Data Analyst - HYBRID | Inclusively | $189,309 |
| Principal Data Analyst, AV Performance Analysis | Motional | $189,000 |
| Principal Data Analyst | SmartAsset | $186,000 |
| ERM Data Analyst | (company) | $184,000 |

### 2. Skills for Top Paying Jobs
To understand what skills are required for the top-paying jobs, I joined the job postings with the skills data, providing insights into what employers value for high-compensation roles.

```sql
WITH top_paying_jobs AS (
    SELECT job_id, job_title, job_location, salary_year_avg, c.name
    FROM job_postings_fact
    INNER JOIN company_dim AS c
    ON job_postings_fact.company_id = c.company_id
    WHERE job_title_short = 'Data Analyst'
    AND job_location = 'Anywhere'
    AND salary_year_avg IS NOT NULL
    ORDER BY salary_year_avg DESC
    LIMIT 10
)
SELECT top_paying_jobs.*, skills_dim.skills
FROM top_paying_jobs
INNER JOIN skills_job_dim ON top_paying_jobs.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id;
```

Here's the breakdown of the most demanded skills for the top 10 highest paying data analyst jobs in 2023:

- **SQL** is leading with a strong presence across nearly every top-paying job.
- **Python** follows closely, showing its versatility and demand across the highest-paid roles.
- Other skills like **Tableau**, **Excel**, and **Power BI** also show significant demand, highlighting the importance of data visualization and spreadsheet expertise alongside programming skills.

> **Note:** the single highest-paying job (Mantys, $650,000) didn't appear in this result — it had no skills recorded in the dataset, so the `INNER JOIN` correctly excluded it.

### 3. In-Demand Skills for Data Analysts
This query helped identify the skills most frequently requested in job postings, directing focus to areas with high demand — across all remote Data Analyst postings, not just the top-paying ones.

```sql
SELECT COUNT(skills_dim.skills) AS skills_total, skills_dim.skills
FROM job_postings_fact
INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE job_title_short = 'Data Analyst' AND job_location = 'Anywhere'
GROUP BY skills_dim.skills
ORDER BY skills_total DESC
LIMIT 5;
```

| Skill | Demand Count |
|---|---|
| SQL | 7,291 |
| Excel | 4,611 |
| Python | 4,330 |
| Tableau | 3,745 |
| Power BI | 2,609 |

SQL and Excel remain fundamental, emphasizing the need for strong foundational skills in data processing and spreadsheet manipulation. Python, Tableau, and Power BI reflect the growing importance of technical skills for data storytelling and decision support.

### 4. Skills Based on Salary
Exploring the average salaries associated with different skills revealed which skills are the highest paying — regardless of how often they're requested.

```sql
SELECT skills_dim.skills, AVG(salary_year_avg) AS avg_salary
FROM job_postings_fact
INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE job_title_short = 'Data Analyst'
AND job_location = 'Anywhere'
AND salary_year_avg IS NOT NULL
GROUP BY skills_dim.skills
ORDER BY avg_salary DESC
LIMIT 5;
```

| Skill | Average Salary |
|---|---|
| PySpark | $208,172 |
| Bitbucket | $189,155 |
| Couchbase | $160,515 |
| Watson | $160,515 |
| DataRobot | $155,486 |

- **Big data & ML tools** (PySpark, Databricks, Watson) command premium salaries, reflecting the industry's high valuation of skills in processing and analyzing large datasets.
- **Development & deployment tools** (Bitbucket, GitLab) show a notable presence, indicating a cross-over value between data analysis and engineering skills.
- These high-paying skills, however, appear much less frequently in job postings than foundational tools like SQL or Excel — a signal that they're specialized rather than universally required.

### 5. Most Optimal Skills to Learn
Combining insights from demand and salary data, this query aimed to pinpoint skills that are both in high demand and have high salaries, offering a strategic focus for skill development — filtering out skills with very low demand to avoid misleading outliers.

```sql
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
```

| Skill | Demand Count | Average Salary |
|---|---|---|
| PySpark | 111 | $208,172 |
| Bitbucket | 38 | $189,155 |
| GitLab | 57 | $154,500 |
| Swift | 32 | $153,750 |
| Jupyter | 83 | $152,777 |
| Pandas | 291 | $151,821 |
| Elasticsearch | 33 | $145,000 |
| NumPy | 171 | $143,513 |
| Databricks | 277 | $141,907 |
| Linux | 115 | $136,508 |

- **PySpark** stands out with both strong demand (111 mentions) and the highest average salary, making it the single most valuable skill in this analysis.
- **Pandas** and **Databricks** combine substantial demand (291 and 277 mentions respectively) with strong salaries — the most "balanced" high-value skills for a working data analyst.
- **Python libraries** (Pandas, NumPy, Jupyter) collectively signal that Python proficiency beyond the basics — specifically for data manipulation — is a major differentiator in pay.

# What I Learned
Throughout this adventure, I turbocharged my SQL toolkit with some serious firepower:

- 🧩 **Complex Query Crafting:** Mastered the art of advanced SQL, merging tables like a pro and using WITH clauses for multiple CTEs chained together.
- 📊 **Data Aggregation:** Got cozy with `GROUP BY` and turned aggregate functions like `COUNT()` and `AVG()` into my data-summarizing sidekicks.
- 💡 **Analytical Wizardry:** Leveled up my real-world puzzle-solving skills, turning questions into actionable, insightful SQL queries.

# Conclusions

### Insights
From the analysis, several general insights emerged:

1. **Top-Paying Data Analyst Jobs:** The highest-paying jobs for data analysts that allow remote work offer a wide range of salaries, the highest at $650,000!
2. **Skills for Top-Paying Jobs:** High-paying data analyst jobs require advanced proficiency in SQL, suggesting it's a critical skill for earning a top salary.
3. **Most In-Demand Skills:** SQL is also the most demanded skill in the data analyst job market, thus making it essential for job seekers.
4. **Skills with Higher Salaries:** Specialized skills, such as PySpark and Bitbucket, are associated with the highest average salaries, indicating a premium on niche expertise.
5. **Optimal Skills for Job Market Value:** SQL and PySpark lead in demand and offer for above-average salaries, positioning them as optimal skills for data analysts to learn to maximize their market value.

### Closing Thoughts
This project enhanced my SQL skills and provided valuable insights into the data analyst job market. The findings from the analysis serve as a guide to prioritizing skill development and job search efforts. Aspiring data analysts can better position themselves in a competitive job market by focusing on high-demand, high-salary skills. This exploration highlights the importance of continuous learning and adaptation to emerging trends in the field of data analytics.
