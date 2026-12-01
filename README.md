# aws-lake-athena

Serverless **data lake on AWS**: GitHub API → **Parquet** (partitioned by language) → **S3** →
**Glue Catalog** → **Athena** SQL. Infrastructure in **Terraform**, cost-aware.

## What it proves
- **Parquet + Hive-style partition pruning** on S3 (columnar + predicate pushdown)
- **Glue Data Catalog** external table over S3 (`MSCK REPAIR` partition discovery)
- **Athena** serverless SQL (pay per TB scanned; this dataset scans KBs)
- **Terraform** (S3 w/ versioning + public-access-block, Glue DB, Athena workgroup)
- **Cost guardrail**: AWS Budget `portfolio-aws-guardrail` ($10/mo)

## Evidence (captured live)
| Check | Result |
| --- | --- |
| Rows ingested | **217** repos |
| Partitions | **15** (`lang=...`, Hive-style) |
| `count(*)` | **217** |
| Top languages | Unknown 72 · Java 31 · Python 28 · Go 21 · **C# 20** · TypeScript 16 (3★) |
| Partition pruning | `WHERE lang='C_'` → **20** (C#) |

> Note: `#` in `C#` breaks Hive/Athena partition paths, so partition values are sanitized
> (`C#` → `C_`); the real `language` column keeps `C#` for grouping.

## Run
```bash
export AWS_REGION=us-east-1
export LAKE_BUCKET=portfolio-aws-<account>-lake
pip install -r requirements.txt
python load/parquet_to_s3.py
# then in Athena: run athena/setup.sql (set LOCATION bucket) and athena/queries.sql
```

## Infra
```bash
cd infra && terraform init && terraform apply   # S3 + Glue DB + Athena workgroup
```

## Architecture
See [`ARCHITECTURE.md`](ARCHITECTURE.md).
