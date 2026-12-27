# Game Ads Data Pipeline

A marketing data pipeline that brings Meta Ads, TikTok Ads, and Google Ads
sandbox data into BigQuery for campaign and game performance analysis.
Python handles API ingestion, dbt builds the warehouse models and runs data
tests, and Apache Airflow orchestrates the pipeline in Docker Compose.

![Airflow orchestrates three parallel Python ingestion tasks, dbt models in BigQuery Bronze, Silver and Gold, and three data quality checks.](docs/pipeline-flow.svg)

## Successful Airflow run

All seven tasks in `marketing_daily` succeeded in Docker Compose, from
preparing the report window through ingestion, transformation and data quality.

![Airflow Grid showing all seven marketing_daily tasks in the Success state.](docs/airflow-run-success.png)

## Warehouse

| Layer | Output |
| --- | --- |
| Bronze | Raw JSON with source, account ID and extraction timestamp. Account tables hold the latest snapshot. Other raw tables append. |
| Silver | 15 models standardizing accounts, campaigns, ad groups, ads and daily performance. Performance models merge a rolling three-day reporting window. |
| Gold | 3 dimensions, 1 daily performance fact and 3 daily aggregates for game and country, campaign, and creative format. |

The Gold table `fact_ad_performance_daily` held **15,426 fact records** in
BigQuery as of December 27, 2026, with one row per report date, platform,
account, ad and country. Gold aggregates sum spend, impressions, clicks,
installs, purchases and revenue before calculating ratios such as CTR, CPI
and ROAS.

The `marketing_daily` DAG runs one ingestion task per platform, followed by
Silver, Gold and data quality checks. The checks verify date and platform
coverage, uniqueness at the fact grain, and reconciliation of spend, installs
and revenue between the fact and each aggregate.

## Run locally with Docker

1. Copy `.env.example` to `.env` and fill in your sandbox configuration.
2. Copy `game_ads_transform/profiles.example.yml` to
   `game_ads_transform/profiles.yml`. Set its BigQuery project to the same
   value as `GCP_PROJECT_ID` and set the location to match your datasets.
3. Make Google Application Default Credentials available to the container,
   then start Airflow with the [Docker setup instructions](docker/README.md).
4. Open [Airflow](http://localhost:8080), unpause `marketing_daily` and trigger
   it with a `run_date` that has sandbox data for the previous three days.
   The run writes to `bronze`, `silver` and `gold` in the configured project.
