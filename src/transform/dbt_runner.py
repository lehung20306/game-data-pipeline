import json
import logging
import os
import subprocess
from datetime import date
from pathlib import Path

from dotenv import load_dotenv

BASE_DIR = Path(__file__).resolve().parents[2]
DBT_PROJECT_DIR = BASE_DIR / "game_ads_transform"
logger = logging.getLogger(__name__)


def run_dbt(command, selector, *, since=None, until=None, full_refresh=False):
    if (since is None) != (until is None):
        raise ValueError("since and until must be provided together")

    load_dotenv(BASE_DIR / ".env")
    target = os.environ.get("DBT_TARGET", "prod")
    args = [
        "dbt", "--no-send-anonymous-usage-stats", command,
        "--target", target, "--select", selector,
    ]

    if since is not None:
        start = date.fromisoformat(since)
        end = date.fromisoformat(until)
        if start > end:
            raise ValueError("since must be on or before until")
        report_window = {"since": start.isoformat(), "until": end.isoformat()}
        args.extend(["--vars", json.dumps(report_window)])
    if full_refresh:
        args.append("--full-refresh")

    logger.info("dbt started | command=%s target=%s select=%s", command, target, selector)
    subprocess.run(args, cwd=DBT_PROJECT_DIR, check=True)
    logger.info("dbt completed | command=%s target=%s select=%s", command, target, selector)
