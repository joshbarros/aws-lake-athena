"""GitHub API -> Parquet (partitioned by language) -> S3 lake (Athena-friendly)."""
import io
import json
import os
import re
import urllib.request

import boto3
import pandas as pd
import pyarrow as pa
import pyarrow.parquet as pq

REGION = os.environ.get("AWS_REGION", "us-east-1")
BUCKET = os.environ["LAKE_BUCKET"]
GH_USER = os.environ.get("GH_USER", "joshbarros")


def fetch_repos():
    repos, page = [], 1
    while page <= 5:
        url = f"https://api.github.com/users/{GH_USER}/repos?per_page=100&page={page}&sort=updated"
        req = urllib.request.Request(url, headers={"Accept": "application/vnd.github+json", "User-Agent": "aws-lake"})
        with urllib.request.urlopen(req, timeout=30) as r:
            batch = json.load(r)
        repos.extend(batch)
        if len(batch) < 100:
            break
        page += 1
    return repos


def safe(lang):
    # '#' and spaces break Hive/Athena partition paths -> sanitize
    return re.sub(r"[^A-Za-z0-9_+-]", "_", lang)


def main():
    rows = [
        {"full_name": r.get("full_name"), "name": r.get("name"), "language": r.get("language") or "Unknown",
         "size_kb": r.get("size") or 0, "stars": r.get("stargazers_count") or 0,
         "forks": r.get("forks_count") or 0, "pushed_at": r.get("pushed_at")}
        for r in fetch_repos()
    ]
    df = pd.DataFrame(rows)
    s3 = boto3.client("s3", region_name=REGION)
    for lang, g in df.groupby("language"):
        buf = io.BytesIO()
        pq.write_table(pa.Table.from_pandas(g, preserve_index=False), buf)
        s3.put_object(Bucket=BUCKET, Key=f"repos/lang={safe(lang)}/part-0.parquet", Body=buf.getvalue())
    print(f"uploaded {len(df)} rows in {df['language'].nunique()} partitions to s3://{BUCKET}/repos/")


if __name__ == "__main__":
    main()
