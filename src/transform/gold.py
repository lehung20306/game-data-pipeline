import logging

from src.pipeline_logging import error_context
from src.transform.dbt_runner import run_dbt

logger = logging.getLogger(__name__)


def run_gold():
    run_dbt("run", "path:models/gold")


if __name__ == "__main__":
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s | %(levelname)s | %(name)s | %(message)s",
    )
    try:
        run_gold()
    except Exception as error:
        logger.error("Gold failed | %s", error_context(error))
        raise SystemExit(1) from None
