import logging

from src.pipeline_logging import error_context
from src.transform.dbt_runner import run_dbt

logger = logging.getLogger(__name__)


def run_silver(since=None, until=None):
    run_dbt(
        "run", "path:models/silver",
        since=since, until=until,
        full_refresh=since is None and until is None,
    )


if __name__ == "__main__":
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s | %(levelname)s | %(name)s | %(message)s"
    )
    try:
        run_silver()
    except Exception as error:
        logger.error("Silver failed | %s", error_context(error))
        raise SystemExit(1) from None
