WITH daily_totals AS (
    SELECT
        fapd.report_date,
        fapd.platform,
        daa.account_name,
        fapd.country_code,
        {{ marketing_metric_totals('fapd') }}
    FROM {{ ref('fact_ad_performance_daily') }} AS fapd
    LEFT JOIN {{ ref('dim_ad_account') }} AS daa
        ON daa.platform = fapd.platform
        AND daa.account_id = fapd.account_id
    GROUP BY
        fapd.report_date,
        fapd.platform,
        daa.account_name,
        fapd.country_code
)
SELECT
    report_date,
    platform,
    account_name,
    country_code,
    spend_usd,
    impressions,
    clicks,
    installs,
    purchases,
    revenue_usd,
    {{ marketing_kpis() }}
FROM daily_totals
