set -euo pipefail

POSTGRES_USER="${POSTGRES_USER:-salescrm}"
POSTGRES_DB="${POSTGRES_DB:-sales_crm}"

docker compose run --rm loader
