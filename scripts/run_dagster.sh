set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

docker compose --project-directory "${PROJECT_ROOT}" run --rm \
  --name sales-crm-dagster \
  -p 3000:3000 \
  -v "${PROJECT_ROOT}:/app" \
  -e PYTHONPATH=/app \
  -w /app \
  loader \
  dagster dev -m orchestration.definitions -h 0.0.0.0 -p 3000
