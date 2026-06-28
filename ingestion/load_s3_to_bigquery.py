import json
import os
from io import StringIO
from pathlib import Path

import boto3
import pandas as pd
from google.cloud import bigquery
from google.oauth2 import service_account

from ingestion.env import load_project_env
from ingestion.cleaning import clean_dataframe


load_project_env()

TABLES = [
    "account",
    "contact",
    "event",
    "lead",
    "opportunity",
    "order",
    "order_items",
    "tasks",
    "user",
]


def s3_client():
    return boto3.client(
        "s3",
        aws_access_key_id=os.getenv("AWS_ACCESS_KEY_ID"),
        aws_secret_access_key=os.getenv("AWS_SECRET_ACCESS_KEY"),
        region_name=os.getenv("AWS_REGION") or os.getenv("AWS_DEFAULT_REGION"),
    )


def s3_bucket_name() -> str:
    return os.getenv("S3_BUCKET_NAME") or os.getenv("S3_BUCKET", "sales-crm-raw-dev")


def s3_prefix() -> str:
    return os.getenv("S3_RAW_PREFIX", "raw/postgres").strip("/")


def bq_client():
    project = os.getenv("BQ_PROJECT_ID")
    credentials_path = os.getenv("GOOGLE_APPLICATION_CREDENTIALS")
    credentials_json = os.getenv("GOOGLE_APPLICATION_CREDENTIALS_JSON")

    if credentials_json:
        info = json.loads(credentials_json)
        creds = service_account.Credentials.from_service_account_info(info)
        return bigquery.Client(project=project, credentials=creds)

    if credentials_path:
        candidate = Path(credentials_path)
        if not candidate.exists():
            relative_fallback = Path("/app/secrets/bq_key.json")
            if relative_fallback.exists():
                credentials_path = str(relative_fallback)
    if credentials_path and Path(credentials_path).exists():
        creds = service_account.Credentials.from_service_account_file(credentials_path)
        return bigquery.Client(project=project, credentials=creds)

    raise FileNotFoundError("BigQuery credentials were not found")


def bq_dataset_name() -> str:
    return os.getenv("BQ_DATASET", "sales_crm_dev")


def bq_location() -> str:
    return os.getenv("BQ_LOCATION", "US")


def ensure_dataset(client: bigquery.Client) -> None:
    dataset_id = f"{os.getenv('BQ_PROJECT_ID')}.{bq_dataset_name()}"
    dataset = bigquery.Dataset(dataset_id)
    dataset.location = bq_location()
    client.create_dataset(dataset, exists_ok=True)


def load_latest_csv_from_s3(client, table: str) -> pd.DataFrame:
    prefix = f"{s3_prefix()}/{table}/"
    response = client.list_objects_v2(Bucket=s3_bucket_name(), Prefix=prefix)
    contents = response.get("Contents", [])
    if not contents:
        raise FileNotFoundError(f"No S3 objects found for table '{table}' under prefix '{prefix}'")
    latest_key = max(item["Key"] for item in contents if item["Key"].endswith(".csv"))
    obj = client.get_object(Bucket=s3_bucket_name(), Key=latest_key)
    df = pd.read_csv(StringIO(obj["Body"].read().decode("utf-8")))
    return clean_dataframe(table, df)


def load_to_bigquery(client, table: str, df: pd.DataFrame) -> None:
    dataset = bq_dataset_name()
    table_id = f"{os.getenv('BQ_PROJECT_ID')}.{dataset}.{table}"
    job_config = bigquery.LoadJobConfig(
        write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE,
        autodetect=True,
    )
    job = client.load_table_from_dataframe(df, table_id, job_config=job_config)
    job.result()
    print(f"Loaded {table}: {len(df)} rows into {table_id}")


def main() -> None:
    s3 = s3_client()
    bq = bq_client()
    ensure_dataset(bq)
    for table in TABLES:
        df = load_latest_csv_from_s3(s3, table)
        load_to_bigquery(bq, table, df)
    print("S3 raw files loaded into BigQuery.")


if __name__ == "__main__":
    main()
