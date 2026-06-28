import subprocess
import sys
from pathlib import Path
from dagster import asset

ROOT = Path(__file__).resolve().parents[1]

def run_command(command: list[str]) -> str:
    result = subprocess.run(
        command,
        cwd=ROOT,
        capture_output=True,
        text=True,
    )
    if result.returncode != 0:
        output = "\n".join(part for part in [result.stdout, result.stderr] if part).strip()
        raise RuntimeError(f"Command failed ({' '.join(command)}):\n{output}")
    return result.stdout


@asset
def load_postgres_and_s3() -> str:
    return run_command([sys.executable, "-m", "ingestion.load_csv_to_postgres"])


@asset(deps=[load_postgres_and_s3])
def load_bigquery() -> str:
    return run_command([sys.executable, "-m", "ingestion.load_s3_to_bigquery"])


@asset(deps=[load_bigquery])
def run_dbt() -> str:
    return run_command(
        [
            "dbt",
            "build",
            "--project-dir",
            str(ROOT / "warehouse"),
            "--profiles-dir",
            str(ROOT / "warehouse"),
        ]
    )
