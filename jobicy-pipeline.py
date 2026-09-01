"""
Collection pipeline: Jobicy public API -> CSVs ready to load with \\copy in PostgreSQL

What it does:
1. Calls the Jobicy API (https://jobicy.com/api/v2/remote-jobs) with several
   related search tags to maximize coverage of Data Analyst postings, since
   a single call caps at 100 results and there is no pagination parameter.
2. Deduplicates postings across those calls by their Jobicy job id.
3. Unlike Adzuna, Jobicy's `jobDescription` field is the FULL, untruncated
   HTML description (confirmed: several thousand characters per posting,
   ending naturally, not cut off). No manual review sample is needed here.
4. Detects skills by scanning the full plain-text description against the
   same keyword list used in the 2023 analysis and the Adzuna pipeline, so
   all three datasets are scanned with identical criteria.
5. Writes two CSV files:
   - jobs_2026_jobicy.csv        -> one row per job posting
   - job_skills_2026_jobicy.csv  -> one row per (job, skill) match found

Usage:
    python3 jobicy_pipeline.py

Only uses Python standard library (no pip install needed, no credentials).

Fair use (per Jobicy's own terms): do not redistribute listings to competing
job aggregation platforms, do not poll more than once per hour in normal use,
and keep the `url` field intact if you ever display individual postings.
"""

import csv
import json
import re
import time
import urllib.parse
import urllib.request

BASE_URL = "https://jobicy.com/api/v2/remote-jobs"

# Multiple related search tags, since one call maxes out at 100 results and
# there is no offset/page parameter. Results are deduplicated afterward.
SEARCH_TAGS = [
    "data analyst",
    "data analytics",
    "business analyst",
    "analytics",
]

# Same skill list used for the Adzuna and RemoteOK pipelines, so all three
# years/sources are scanned with identical criteria.
SKILLS_TO_DETECT = [
    "sql", "python", "r", "excel", "tableau", "power bi", "sas",
    "javascript", "html", "css", "qlik", "looker", "airflow", "azure",
    "aws", "gcp", "google cloud", "databricks", "pyspark", "spark",
    "pandas", "numpy", "jupyter", "bitbucket", "gitlab", "git", "github",
    "oracle", "snowflake", "sheets", "vba", "power query", "dax",
    "matplotlib", "seaborn", "scikit-learn", "sklearn", "tensorflow",
    "pytorch", "hadoop", "hive", "kafka", "linux", "bash", "shell",
    "powerpoint", "word", "sap", "salesforce", "jira", "confluence",
    "postgresql", "postgres", "mysql", "sql server", "nosql", "mongodb",
    "redshift", "bigquery", "dbt", "elasticsearch", "docker", "kubernetes",
]

HTML_TAG_PATTERN = re.compile(r"<[^>]+>")


def fetch_by_tag(tag: str) -> list[dict]:
    """Calls the Jobicy API for a single search tag, up to 100 results."""
    params = {"count": 100, "tag": tag}
    url = f"{BASE_URL}?{urllib.parse.urlencode(params)}"
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req) as response:
        data = json.loads(response.read().decode("utf-8"))
    return data.get("jobs", [])


def strip_html(text: str) -> str:
    """Removes HTML tags so the description can be scanned as plain text."""
    return HTML_TAG_PATTERN.sub(" ", text or "")


def detect_skills(description: str) -> list[str]:
    """Searches for mentions of known skills within the plain-text description."""
    text = description.lower()
    found = []
    for skill in SKILLS_TO_DETECT:
        pattern = r"\b" + re.escape(skill) + r"\b"
        if re.search(pattern, text):
            found.append(skill)
    return sorted(set(found))


def main():
    all_jobs = {}  # keyed by job id, to dedupe across the multiple tag searches

    for tag in SEARCH_TAGS:
        print(f"Searching tag: '{tag}'...")
        jobs = fetch_by_tag(tag)
        print(f"  -> {len(jobs)} results")
        for job in jobs:
            all_jobs[job["id"]] = job  # later tags overwrite duplicates harmlessly
        time.sleep(2)  # be well within the "don't poll too often" fair-use guidance

    unique_jobs = list(all_jobs.values())
    print(f"\nTotal unique postings across all tags: {len(unique_jobs)}")

    # ── Write jobs_2026_jobicy.csv ──────────────────────────────────────
    with open("jobs_2026_jobicy.csv", "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow([
            "job_id", "title", "company", "geo", "job_level", "job_type",
            "salary_min", "salary_max", "salary_currency", "salary_period",
            "publication_date", "url",
        ])
        for job in unique_jobs:
            job_types = ",".join(job.get("jobType", []) or [])
            writer.writerow([
                job.get("id"),
                job.get("jobTitle"),
                job.get("companyName"),
                job.get("jobGeo"),
                job.get("jobLevel"),
                job_types,
                job.get("salaryMin"),
                job.get("salaryMax"),
                job.get("salaryCurrency"),
                job.get("salaryPeriod"),
                job.get("pubDate"),
                job.get("url"),
            ])

    # ── Write job_skills_2026_jobicy.csv ────────────────────────────────
    with open("job_skills_2026_jobicy.csv", "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(["job_id", "skill"])
        skills_found_count = 0
        for job in unique_jobs:
            plain_description = strip_html(job.get("jobDescription", ""))
            for skill in detect_skills(plain_description):
                writer.writerow([job.get("id"), skill])
                skills_found_count += 1

    print(f"Files generated: jobs_2026_jobicy.csv ({len(unique_jobs)} rows), "
          f"job_skills_2026_jobicy.csv ({skills_found_count} rows)")


if __name__ == "__main__":
    main()