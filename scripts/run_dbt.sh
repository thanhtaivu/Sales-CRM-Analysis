set -euo pipefail

docker compose run --rm \
  -v "$(pwd)/warehouse:/usr/app/warehouse" \
  -e DBT_PROFILES_DIR=/usr/app/warehouse \
  loader \
  dbt build --project-dir /usr/app/warehouse
