WITH daily_totals AS (
    SELECT
        fapd.report_date,
        fapd.platform,
        daa.account_name,
        da.creative_format,
        {{ marketing_metric_totals('fapd') }}
    FROM {{ ref('fact_ad_performance_daily') }} AS fapd
    LEFT JOIN {{ ref('dim_ad_account') }} AS daa
        ON daa.platform = fapd.platform
        AND daa.account_id = fapd.account_id
    LEFT JOIN {{ ref('dim_ad') }} AS da
        ON da.platform = fapd.platform
        AND da.account_id = fapd.account_id
        AND da.ad_id = fapd.ad_id
    GROUP BY
        fapd.report_date,
        fapd.platform,
        daa.account_name,
        da.creative_format
)
SELECT
    report_date,
    platform,
    account_name,
    creative_format,
    spend_usd,
    impressions,
    clicks,
    installs,
    purchases,
    revenue_usd,
    {{ marketing_kpis() }}
FROM daily_totals
