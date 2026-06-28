from dagster import Definitions, define_asset_job, ScheduleDefinition
from orchestration.assets import load_postgres_and_s3, load_bigquery, run_dbt

customer_pipeline_job = define_asset_job(
    name="customer_pipeline_job",
)

customer_pipeline_schedule = ScheduleDefinition(
    job=customer_pipeline_job,
    cron_schedule="*/5 * * * *",
)

defs = Definitions(
    assets=[load_postgres_and_s3, load_bigquery, run_dbt],
    jobs=[customer_pipeline_job],
    schedules=[customer_pipeline_schedule],
)
