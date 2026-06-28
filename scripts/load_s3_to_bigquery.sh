set -euo pipefail

docker compose run --rm \
  -e DBT_PROFILES_DIR=/usr/app/warehouse \
  loader \
  python -m ingestion.load_s3_to_bigquery
