# Introduction
📊 Dive into the data job market! Focusing on data analyst roles, this project explores 💰 top-paying jobs, 🔥 in-demand skills, and 📈 where high demand meets high salary in data analytics — and then asks a harder question: **how has this market shifted between 2023 and 2026?**

SQL queries? Check them out here: [project_sql folder](/project_sql/)

# Background
Driven by a quest to navigate the data analyst job market more effectively, this project was born from a desire to pinpoint top-paid and in-demand skills, streamlining others' work to find optimal jobs.

The 2023 analysis is built on a real dataset of job postings from that year, packed with insights on job titles, salaries, locations, and essential skills. Rather than let that snapshot go stale, this project later grew a second phase: a fresh, self-collected 2026 dataset, analyzed with the same five questions, side by side with the original.

### The questions I wanted to answer through my SQL queries were:

1. What are the top-paying data analyst jobs?
2. What skills are required for these top-paying jobs?
3. What skills are most in demand for data analysts?
4. Which skills are associated with higher salaries?
5. What are the most optimal skills to learn?

...and then, for the 2026 update: **has the answer to any of these changed?**

# Data Sources & Credits

**2023 dataset:** the job postings dataset and the original 5-question analysis structure are based on the free ["SQL for Data Analytics"](https://www.lukebarousse.com/sql) course by **Luke Barousse** on YouTube ([full course video](https://www.youtube.com/watch?v=7mz73uXD9DA), channel: [youtube.com/@LukeBarousse](https://www.youtube.com/@LukeBarousse)). The course itself, its course files, and its capstone project structure are what made the 2023 half of this project possible — full credit to Luke (and course producer Kelly Adams) for building and freely sharing it.

**2026 dataset:** job postings for the 2026 comparison were collected via the [Jobicy](https://jobicy.com) public remote-jobs API. Per Jobicy's API terms, this project credits Jobicy as the data source and links back to individual postings via their original Jobicy URLs (see the `url` column in `job_postings_2026`).

# Tools I Used

**For the 2023 analysis:**
- **SQL:** The backbone of my analysis, allowing me to query the database and unearth critical insights.
- **PostgreSQL:** The chosen database management system, ideal for handling the job posting data.
- **Visual Studio Code (WSL):** My go-to for database management and executing SQL queries, running on WSL (Windows Subsystem for Linux), connected via the DBCode extension.
- **Git & GitHub:** Essential for version control and sharing my SQL scripts and analysis.

**For the 2026 update, added on top of the above:**
- **Python (standard library only):** to build a small collection pipeline against a public job-postings API — no external dependencies required.
- **Jobicy API** (jobicy.com/api/v2/remote-jobs): the data source for 2026 postings — free, no authentication, and unlike several alternatives tried first, returns full untruncated job descriptions.
- **`.env` + `.gitignore`:** to keep any credentials (used during earlier exploration of other APIs) out of version control.

# The 2023 Analysis
Each query for this project aimed at investigating specific aspects of the data analyst job market. Here's how I approached each question:

### 1. Top Paying Data Analyst Jobs
To identify the highest-paying roles, I filtered data analyst positions by average yearly salary and location, focusing on remote jobs.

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

- **Wide salary range:** Top 10 paying data analyst roles span from $184,000 to $650,000.
- **Diverse employers:** Companies like Mantys, Meta, and AT&T are among those offering high salaries.

| job_title | company | salary_year_avg |
|---|---|---|
| Data Analyst | Mantys | $650,000 |
| Director of Analytics | Meta | $336,500 |
| Associate Director- Data Insights | AT&T | $255,830 |
| Data Analyst, Marketing | Pinterest Job Advertisements | $232,423 |
| Data Analyst (Hybrid/Remote) | Uclahealthcareers | $217,000 |

### 2. Skills for Top Paying Jobs
Joining the top-paying job postings with the skills data reveals what employers value for high-compensation roles.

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

**SQL** leads with a strong presence across nearly every top-paying job, followed by **Python**, **Tableau**, **Excel**, and **Power BI**.

### 3. In-Demand Skills for Data Analysts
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

### 4. Skills Based on Salary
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

Big data and cloud/ML tools command premium salaries — but appear far less frequently than foundational tools like SQL or Excel, signaling specialization rather than universal demand.

### 5. Most Optimal Skills to Learn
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

---

# 2026 Update: Has the Market Changed?

Three years after the original dataset, I wanted to ask the same five questions again — this time against real, current job postings — to see what actually shifted in the data analyst job market.

## Getting fresh 2026 data: not as simple as it sounds

The original 2023 dataset came pre-cleaned and ready to query. Building a comparable 2026 dataset from scratch turned out to be its own small project. A few things worth being transparent about:

- **Several free job APIs were dead ends.** Adzuna (a solid, well-documented free API) truncates every job description to 500 characters — useless for reliably detecting skills mentioned further down in a posting. RemoteOK and Remotive, two curated remote-jobs boards, had essentially zero "Data Analyst" postings in their live feeds at the time of collection (both skew heavily toward software engineering roles). LinkedIn has no public job-search API at all.
- **Jobicy** (jobicy.com/api/v2/remote-jobs) turned out to be the right fit: free, no authentication, and — critically — returns the full, untruncated job description (several thousand characters per posting, vs. Adzuna's hard 500-character cap).
- **Sample size:** 226 unique postings, collected by searching four related terms ("data analyst", "data analytics", "business analyst", "analytics") and deduplicating by job ID. This is nowhere near the ~787,000 postings in the original 2023 dataset — so every 2026 figure below should be read as **directional**, not statistically equivalent to 2023.
- **Broad search terms introduced noise.** Searching "analytics" alone pulled in unrelated roles (Regional Sales Manager, Research Scientist, even a Board Certified Behavior Analyst) that merely mentioned the word somewhere. Every 2026 query below filters job titles down to genuine data/business analyst roles using `title ILIKE` pattern matching, to keep the comparison fair.
- **Salary comparability:** 2026 postings come in a mix of currencies (USD, EUR, GBP, AUD, CAD) and pay periods (yearly, hourly). To stay comparable with the 2023 dataset (all USD, all annualized), every 2026 salary query below filters to `salary_currency = 'USD' AND salary_period = 'yearly'` only — and where a posting gives a salary range instead of one number, the midpoint `(salary_min + salary_max) / 2` is used.

Full attribution: job posting data for the 2026 analysis is sourced from [Jobicy](https://jobicy.com), used in accordance with their public API terms.

## 1. Top In-Demand Skills, 2026

```sql
SELECT skill, COUNT(skill) AS times
FROM job_skills_2026
GROUP BY skill
ORDER BY times DESC
LIMIT 5;
```

| Skill | Demand Count |
|---|---|
| SQL | 71 |
| Python | 58 |
| Salesforce | 45 |
| AWS | 33 |
| Azure | 27 |

**What changed:** SQL holds the #1 spot in both years — it remains the single most fundamental data analyst skill. But Excel, Tableau, and Power BI — all top-5 in 2023 — are gone from the 2026 top 5, replaced by Salesforce, AWS, and Azure. The shift points toward data analyst roles becoming more entangled with cloud infrastructure and CRM/business platforms, and less defined by desktop visualization tools alone.

## 2. Average Salary, 2026

```sql
SELECT AVG((salary_min + salary_max) / 2) AS salary_midpoint
FROM job_postings_2026
WHERE salary_min IS NOT NULL
AND salary_max IS NOT NULL
AND salary_currency = 'USD'
AND salary_period = 'yearly'
AND title ILIKE '%analyst%';
```

**Result: $115,129.55** average annual salary across 97 USD/yearly postings with "analyst" in the title.

## 3. Top Paying Jobs, 2026

```sql
SELECT ((salary_min + salary_max) / 2) AS salary_midpoint, job_id, title
FROM job_postings_2026
WHERE salary_min IS NOT NULL
AND salary_max IS NOT NULL
AND salary_currency = 'USD'
AND salary_period = 'yearly'
AND (title ILIKE '%data%' OR title ILIKE '%business%') AND title ILIKE '%analyst%'
ORDER BY ((salary_min + salary_max) / 2) DESC
LIMIT 10;
```

| salary_midpoint | title |
|---|---|
| $165,000 | Lead Data Analyst, Product Analytics |
| $157,500 | Principal Analyst, Data Integration |
| $118,650 | Costpoint Cognos Report Writer and General Ledger Business Analyst |
| $118,500 | Business Analyst, Clinical & Reimbursement Policy |
| $112,750 | Business Systems Analyst |
| $110,500 | Data Analyst, Value-Based Care Analytics |
| $91,000 | Business Systems Analyst - Salesforce, Gainsight Admin |
| $88,500 | Data Analyst, Clinical Data Effectiveness |

(Only 8 postings met the filter — the sample simply isn't large enough to fill a top 10.)

**What changed:** the 2023 ceiling was $650,000 (Mantys); the 2026 ceiling in this sample is $165,000. This is very likely a sample-size artifact rather than a real market drop — 226 postings versus 787,000 is far less likely to capture the rare outlier salary that pulled 2023's top result so high.

## 4. Top Paying Skills, 2026

```sql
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
```

| Skill | Average Salary |
|---|---|
| Looker | $165,000 |
| dbt | $165,000 |
| Redshift | $165,000 |
| AWS | $157,500 |
| VBA | $157,500 |

**What changed:** in 2023, PySpark topped the list at $208,172. In 2026, the top-paying skills are Looker, dbt, and Redshift — all modern cloud data-stack tools. The theme is the same across both years: cloud/infrastructure-adjacent data tools outpay desktop tools.

## 5. Most Optimal Skills, 2026

```sql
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
```

| Skill | Demand Count | Average Salary |
|---|---|---|
| dbt | 22 | $165,000 |
| Redshift | 10 | $165,000 |
| Looker | 16 | $165,000 |
| AWS | 33 | $157,500 |
| VBA | 1 | $157,500 |
| BigQuery | 22 | $137,750 |
| Snowflake | 26 | $137,750 |
| Jira | 8 | $135,125 |
| R | 25 | $134,000 |
| SQL | 71 | $128,030 |

**What changed:** in 2023, Pandas (291 mentions, $151,821) and Databricks (277 mentions, $141,907) were the standout "optimal" picks — high demand and high salary together. In 2026, that role is filled by Snowflake (26 mentions, $137,750) and BigQuery (22 mentions, $137,750) — smaller absolute demand counts (expected, given the much smaller 2026 sample), but the same underlying pattern: modern cloud data-warehouse tools sit at the sweet spot of demand and pay. SQL remains by far the most-mentioned skill (71) but sits at a comparatively modest average salary ($128,030) — a foundational, near-universal requirement rather than a differentiator.

# What I Learned

Beyond the original 2023 SQL techniques (CTEs, joins, aggregation, window-style comparisons), the 2026 update pushed into new territory:

- 🔌 **Working with a live public API:** pagination, rate limits, and — critically — learning to actually read a data source's documented limitations (Adzuna's 500-character description cap) before building on top of it.
- 🧹 **Data quality triage on self-collected data:** unlike the pre-cleaned 2023 dataset, the 2026 data needed active noise-filtering (`ILIKE` title matching) to exclude irrelevant roles that a broad search term pulled in.
- 🔐 **Secrets hygiene:** structuring a small pipeline with `.env` / `.gitignore` from the start, so credentials never risk landing in a public repo.
- ⚖️ **Honest comparison methodology:** deciding what *not* to compare (currency conversion was skipped rather than approximated) and being explicit about sample-size limitations rather than letting a striking number speak for itself.

# Conclusions

### Insights

1. **SQL is the constant.** It's the #1 most in-demand skill in both 2023 and 2026 — the one truly durable requirement across the whole window.
2. **The toolset shifted toward the cloud.** Desktop-era staples (Excel, Tableau, Power BI) dropped out of the 2026 top-demand list, replaced by Salesforce, AWS, and Azure. The top-paying and "optimal" skills tell the same story: PySpark/Databricks (2023) gave way to dbt/Redshift/Snowflake/Looker (2026) — different specific tools, same underlying trend toward cloud-native data infrastructure.
3. **Salary ceilings look lower in 2026 — likely a sample artifact, not a real decline.** The 2026 dataset (226 postings) is orders of magnitude smaller than the 2023 dataset (787,686 postings), making it far less likely to capture rare, extreme outlier salaries. This is flagged explicitly rather than presented as a real market conclusion.
4. **Foundational skills stay foundational, specialized skills stay well-paid.** In both years, the most-demanded skill (SQL) pays less on average than the top-paying niche skills — demand and pay pull in different directions, and the "optimal" skill is the one that manages to sit at the intersection of both.

### Closing Thoughts

This project started as a SQL portfolio piece and grew into something closer to a real analytics workflow: sourcing new data, hitting real limitations in that data, working around them transparently, and drawing a comparison that's honest about its own limits. The 2023 half demonstrates core SQL fluency against a large, clean dataset; the 2026 half demonstrates the messier, more realistic skill of building and vetting a dataset from scratch. Together, they're a more complete picture of what working with real-world data actually looks like.
