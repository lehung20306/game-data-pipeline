{{ config(tags=['marketing_quality']) }}
{% set window = marketing_report_window() %}

SELECT
    platform,
    account_id,
    ad_id,
    report_date,
    country_code,
    COUNT(*) AS row_count
FROM {{ ref('fact_ad_performance_daily') }}
WHERE report_date BETWEEN DATE '{{ window.since }}' AND DATE '{{ window.until }}'
GROUP BY platform, account_id, ad_id, report_date, country_code
HAVING COUNT(*) > 1
