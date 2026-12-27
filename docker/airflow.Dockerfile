FROM apache/airflow:3.4.0-python3.12

COPY --chown=airflow:root requirements.txt /tmp/game-data-requirements.txt
RUN pip install --no-cache-dir -r /tmp/game-data-requirements.txt && pip check
