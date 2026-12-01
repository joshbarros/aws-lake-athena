-- Run in Athena (replace __BUCKET__ with your lake bucket).
CREATE DATABASE IF NOT EXISTS portfolio;

CREATE EXTERNAL TABLE IF NOT EXISTS portfolio.repos (
    full_name string,
    name      string,
    language  string,
    size_kb   bigint,
    stars     bigint,
    forks     bigint,
    pushed_at string
)
PARTITIONED BY (lang string)
STORED AS PARQUET
LOCATION 's3://__BUCKET__/repos/';

MSCK REPAIR TABLE portfolio.repos;
