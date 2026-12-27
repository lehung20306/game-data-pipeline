{{ config(tags=['marketing_quality']) }}
{% set window = marketing_report_window() %}

WITH expected_days AS (
    SELECT report_date, platform
    FROM UNNEST(GENERATE_DATE_ARRAY(DATE '{{ window.since }}', DATE '{{ window.until }}')) AS report_date
    CROSS JOIN UNNEST(['meta', 'tiktok', 'google']) AS platform
),
actual_days AS (
    SELECT DISTINCT report_date, platform
    FROM {{ ref('fact_ad_performance_daily') }}
    WHERE report_date BETWEEN DATE '{{ window.since }}' AND DATE '{{ window.until }}'
)
SELECT expected.report_date, expected.platform
FROM expected_days AS expected
LEFT JOIN actual_days AS actual USING (report_date, platform)
WHERE actual.report_date IS NULL
