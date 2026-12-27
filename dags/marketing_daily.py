from datetime import date, timedelta

import pendulum
from airflow.sdk import Param, dag, get_current_context, task


@dag(
    dag_id="marketing_daily",
    schedule="20 7 * * *",
    start_date=pendulum.datetime(2026, 11, 27, tz="Asia/Ho_Chi_Minh"),
    catchup=False,
    max_active_runs=1,
    params={"run_date": Param(None, type=["null", "string"], format="date")},
)
def marketing_daily():
    @task
    def prepare_window():
        context = get_current_context()
        requested_date = context["params"]["run_date"]

        if requested_date:
            run_date = date.fromisoformat(requested_date)
        else:
            interval_end = context.get("data_interval_end")
            if interval_end is None:
                raise ValueError("Set run_date when triggering manually")
            run_date = pendulum.instance(interval_end).in_timezone("UTC").date()

        return {
            "since": (run_date - timedelta(days=3)).isoformat(),
            "until": (run_date - timedelta(days=1)).isoformat(),
        }

    @task
    def load_bronze(platform, window):
        from src.load.bronze import (
            run_google_pipeline,
            run_meta_pipeline,
            run_tiktok_pipeline,
        )

        runners = {
            "meta": run_meta_pipeline,
            "tiktok": run_tiktok_pipeline,
            "google": run_google_pipeline,
        }
        runners[platform](**window)

    @task
    def transform_silver(window):
        """Build Silver dbt models with this run's report-date window."""
        from src.transform.silver import run_silver

        run_silver(**window)

    @task
    def transform_gold():
        """Build Gold dbt models from the Silver models for the same target."""
        from src.transform.gold import run_gold

        run_gold()

    @task
    def check_data_quality(window):
        """Run the dbt Gold tests and fail this task if a check fails."""
        from src.quality.check_marketing_gold import run_marketing_quality

        run_marketing_quality(**window)

    window = prepare_window()
    bronze_tasks = [
        load_bronze.override(task_id=f"bronze_{platform}")(platform, window)
        for platform in ("meta", "tiktok", "google")
    ]
    silver = transform_silver(window)
    gold = transform_gold()
    quality = check_data_quality(window)

    bronze_tasks >> silver >> gold >> quality


marketing_daily_dag = marketing_daily()
