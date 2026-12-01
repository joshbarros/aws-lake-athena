# Architecture

```mermaid
flowchart LR
    API[GitHub API<br/>/users/:user/repos] --> GEN[parquet_to_s3.py]
    GEN -->|Parquet, lang= partitions| S3[(S3 lake<br/>s3://bucket/repos/lang=...)]
    S3 --> GLUE[[Glue Data Catalog<br/>portfolio.repos]]
    GLUE --> ATH[Athena SQL]
    ATH --> Q[Queries<br/>partition pruning]
    TF[Terraform] -.-> S3
    TF -.-> GLUE
    TF -.-> ATH
    BUD[AWS Budget $10] -. guardrail .-> ATH
```

## Flow
- **Ingest**: GitHub API → pandas → **Parquet** files written per language partition
  (`repos/lang=<safe>/part-0.parquet`).
- **Lake**: S3 with versioning + public access blocked (Terraform).
- **Catalog**: Athena external table `portfolio.repos`, `PARTITIONED BY (lang string)`,
  `MSCK REPAIR TABLE` discovers partitions.
- **Query**: serverless Athena with partition pruning (`WHERE lang='...'`).

## Cost
- S3: KBs → effectively $0.
- Athena: pay per TB scanned; partition pruning + columnar Parquet keep scans tiny.
- Budget alert `portfolio-aws-guardrail` ($10/mo).
