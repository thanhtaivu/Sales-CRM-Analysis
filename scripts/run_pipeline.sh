set -euo pipefail

echo "Load CSV data into Postgres and S3"
./scripts/load_raw_to_postgres_s3.sh

echo "Load S3 raw files into BigQuery"
./scripts/load_s3_to_bigquery.sh

echo "Run dbt transformations"
./scripts/run_dbt.sh

echo "Pipeline completed successfully"
