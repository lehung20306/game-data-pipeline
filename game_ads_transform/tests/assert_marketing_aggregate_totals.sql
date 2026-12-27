{{ config(tags=['marketing_quality']) }}
{% set window = marketing_report_window() %}
{% set aggregate_models = [
    'agg_game_country_daily',
    'agg_campaign_marketing_daily',
    'agg_creative_format_daily'
] %}

WITH fact_totals AS (
    SELECT
        report_date,
        platform,
        SUM(spend_usd) AS spend_usd,
        SUM(installs) AS installs,
        SUM(revenue_usd) AS revenue_usd
    FROM {{ ref('fact_ad_performance_daily') }}
    WHERE report_date BETWEEN DATE '{{ window.since }}' AND DATE '{{ window.until }}'
    GROUP BY report_date, platform
),
aggregate_totals AS (
    {% for model in aggregate_models %}
    SELECT
        '{{ model }}' AS table_name,
        report_date,
        platform,
        SUM(spend_usd) AS spend_usd,
        SUM(installs) AS installs,
        SUM(revenue_usd) AS revenue_usd
    FROM {{ ref(model) }}
    WHERE report_date BETWEEN DATE '{{ window.since }}' AND DATE '{{ window.until }}'
    GROUP BY report_date, platform
    {% if not loop.last %}
    UNION ALL
    {% endif %}
    {% endfor %}
),
expected_totals AS (
    SELECT table_name, report_date, platform, spend_usd, installs, revenue_usd
    FROM fact_totals
    CROSS JOIN UNNEST({{ aggregate_models | tojson }}) AS table_name
)
SELECT
    CASE
        WHEN expected.table_name IS NULL THEN 'unexpected_aggregate_group'
        WHEN actual.table_name IS NULL THEN 'missing_aggregate_group'
        ELSE 'metric_mismatch'
    END AS check_name,
    report_date,
    platform,
    table_name,
    expected.spend_usd AS expected_spend_usd,
    actual.spend_usd AS actual_spend_usd,
    expected.installs AS expected_installs,
    actual.installs AS actual_installs,
    expected.revenue_usd AS expected_revenue_usd,
    actual.revenue_usd AS actual_revenue_usd
FROM expected_totals AS expected
FULL OUTER JOIN aggregate_totals AS actual USING (table_name, report_date, platform)
WHERE expected.table_name IS NULL
    OR actual.table_name IS NULL
    OR expected.spend_usd IS DISTINCT FROM actual.spend_usd
    OR expected.installs IS DISTINCT FROM actual.installs
    OR expected.revenue_usd IS DISTINCT FROM actual.revenue_usd
