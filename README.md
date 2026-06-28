# Sales CRM Analysis Pipeline

## Project Overview

As a practical exercise in modern analytics engineering, this project builds an end-to-end pipeline for a Sales CRM dataset. The pipeline ingests raw operational CSV files, loads them into PostgreSQL and Amazon S3, promotes the latest raw extracts into BigQuery, and transforms them with dbt into analytics-ready models.

The goal is to turn fragmented CRM activity, lead, opportunity, order, customer, and user data into a clean warehouse layer that supports sales performance analysis, customer activity tracking, and executive reporting.

## System Architecture & Data Flow


### Data Flow

Below is the end-to-end process flow for the **Sales CRM Analysis Pipeline**, showing how raw CRM files move through ingestion, storage, transformation, orchestration, and reporting.

<p align="center">
  <img src="data/img/process_diagram.png" width="900" alt="Sales CRM Analysis Pipeline process flow">
</p>

---

### Project Structure

```text
sales-crm-analysis/
├── data/
│   └── raw/                     <- Source CRM CSV files
├── docker/
│   ├── postgres/                <- PostgreSQL schema and raw table SQL
│   └── python/                  <- Python loader image and dependencies
├── docs/                        <- Reports, screenshots, and documentation
├── ingestion/                   <- CSV cleaning, Postgres/S3 load, and BigQuery load code
├── orchestration/               <- Dagster assets, job, and schedule definitions
├── scripts/                     <- Local helper scripts for running the pipeline
├── secrets/                     <- Local credentials placeholder
├── warehouse/                   <- dbt project, models, macros, and profiles
├── docker-compose.yml           <- Local service orchestration
├── .env.example                 <- Environment variable template
├── .gitignore                   <- Ignored secrets, logs, caches, and generated artifacts
└── README.md                    <- Project overview and setup instructions
```


## Dataset Overview

The project uses 9 CRM source tables: `account`, `contact`, `event`, `lead`, `opportunity`, `order`, `order_items`, `tasks`, `user`

Data source: CRM operational CSV exports from [Kaggle](https://www.kaggle.com/datasets/sushicatsan/sample-sales-crm-data/data).

Dataset size: approximately **257K raw records** across account, contact, event, lead, opportunity, order, order item, task, and user files.

## Key Features

-  **End-to-End ELT Pipeline:** Moves raw CRM CSV files through PostgreSQL, S3, BigQuery, and dbt-managed warehouse models.

-  **Local Reproducibility with Docker:** Uses Docker Compose to run PostgreSQL, the Python loader environment, and Adminer for local database inspection.

-  **Cloud Storage and Warehouse Loading:** Publishes cleaned raw extracts to S3 and loads the latest object for each table into BigQuery.

-  **Analytics Engineering with dbt:** Builds staging views and transformed tables for customers, orders, order items, leads, opportunities, customer activities, and calendar analysis.

-  **Data Quality Checks:** Defines dbt tests for key model constraints such as non-null dates, unique identifiers, and core analytical grains.

-  **Dagster Orchestration:** Provides Dagster assets for the full sequence: Postgres/S3 ingestion, BigQuery loading, and dbt transformation.

## Reports & Artifacts


| Phase | Focus |
|---|---|
| Business Overview | Revenue, orders, AOV, units sold, lead conversion, open pipeline, overall business trend|
| Customer Insight | Customer growth, ordering customers, repeat purchasing, customer value concentration, market mix, customer pipeline|
| Customer Care | Task workload, event activity, closed task rate, customer touchpoints, employee workload|
| Lead Acquisition | Lead volume, converted leads, lead source performance, open lead workload, conversion quality|
| Product & Order | Product revenue, units sold, order trend, AOV movement, pricing behavior, discount review|
| Pipeline & Opportunity | Open pipeline, won/lost value, opportunity stage, industry-level opportunity quality, future revenue potential|

## Dashboard & Report


| Tool | Description | Links |
|---|---|---|
| Looker Studio Dashboard | Interactive monitoring layer | [View Dashboard](https://datastudio.google.com/reporting/26f000f3-87d6-4b2c-b913-00d2fa37eca2) |
| Google Slides Report | Executive narrative report | [View Report](https://docs.google.com/presentation/d/1Z5XNUy_Yx7OMvW1lM4hFb8FrHpXlG7bdOHfTQjv1CMA/edit?usp=sharing) |