import argparse
import logging

from src.pipeline_logging import error_context
from src.transform.dbt_runner import run_dbt

logger = logging.getLogger(__name__)


def run_marketing_quality(since, until):
    run_dbt("test", "tag:marketing_quality", since=since, until=until)


if __name__ == "__main__":
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s | %(levelname)s | %(name)s | %(message)s",
    )
    parser = argparse.ArgumentParser(description="Check Gold Marketing data quality")
    parser.add_argument("--since", required=True, help="First report date (YYYY-MM-DD)")
    parser.add_argument("--until", required=True, help="Last report date (YYYY-MM-DD)")
    args = parser.parse_args()
    try:
        run_marketing_quality(args.since, args.until)
    except Exception as error:
        logger.error("Marketing quality failed | %s", error_context(error))
        raise SystemExit(1) from None
