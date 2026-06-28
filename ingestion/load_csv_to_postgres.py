import os
from datetime import date
from io import StringIO
from pathlib import Path

import boto3
import pandas as pd
from sqlalchemy import create_engine, text

from ingestion.env import load_project_env
from ingestion.cleaning import clean_dataframe


load_project_env()

ROOT = Path("/app")
DATASET_DIR = ROOT / "data" / "raw"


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


def db_url() -> str:
    user = os.getenv("POSTGRES_USER", "salescrm")
    password = os.getenv("POSTGRES_PASSWORD", "salescrm")
    host = os.getenv("POSTGRES_HOST", "postgres")
    port = os.getenv("POSTGRES_PORT", "5432")
    db = os.getenv("POSTGRES_DB", "sales_crm")
    return f"postgresql+psycopg2://{user}:{password}@{host}:{port}/{db}"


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


def upload_raw_to_s3(client, table: str, df: pd.DataFrame) -> str:
    run_date = date.today().isoformat()
    object_key = f"{s3_prefix()}/{table}/dt={run_date}/{table}.csv"
    buffer = StringIO()
    df.to_csv(buffer, index=False)
    client.put_object(
        Bucket=s3_bucket_name(),
        Key=object_key,
        Body=buffer.getvalue().encode("utf-8"),
        ContentType="text/csv",
    )
    return object_key


def main() -> None:
    engine = create_engine(db_url())
    s3 = s3_client()
    ddl_path = ROOT / "docker" / "postgres" / "sql" / "create-raw-tables.sql"

    with engine.begin() as conn:
        conn.execute(text(ddl_path.read_text()))
        conn.execute(
            text(
                """
                TRUNCATE TABLE
                    raw.account,
                    raw.contact,
                    raw.event,
                    raw.lead,
                    raw.opportunity,
                    raw."order",
                    raw.order_items,
                    raw.tasks,
                    raw."user"
                RESTART IDENTITY;
                """
            )
        )

        for table in TABLES:
            csv_path = DATASET_DIR / f"{table}.csv"
            df = pd.read_csv(csv_path)
            df = clean_dataframe(table, df)
            s3_key = upload_raw_to_s3(s3, table, df)
            df.to_sql(
                table,
                conn,
                schema="raw",
                if_exists="append",
                index=False,
                method="multi",
                chunksize=1000,
            )
            print(f"Uploaded {table} to s3://{s3_bucket_name()}/{s3_key}")
            print(f"Loaded {table}: {len(df)} rows into Postgres")

    print("CSV files loaded into Postgres and uploaded to S3.")


if __name__ == "__main__":
    main()
