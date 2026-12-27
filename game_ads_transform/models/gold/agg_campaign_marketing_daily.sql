WITH daily_totals AS (
    SELECT
        fapd.report_date,
        fapd.platform,
        fapd.account_id,
        fapd.campaign_id,
        daa.account_name,
        dc.campaign_name,
        {{ marketing_metric_totals('fapd') }}
    FROM {{ ref('fact_ad_performance_daily') }} AS fapd
    LEFT JOIN {{ ref('dim_ad_account') }} AS daa
        ON daa.platform = fapd.platform
        AND daa.account_id = fapd.account_id
    LEFT JOIN {{ ref('dim_campaign') }} AS dc
        ON dc.platform = fapd.platform
        AND dc.account_id = fapd.account_id
        AND dc.campaign_id = fapd.campaign_id
    GROUP BY
        fapd.report_date,
        fapd.platform,
        fapd.account_id,
        fapd.campaign_id,
        daa.account_name,
        dc.campaign_name
)
SELECT
    report_date,
    platform,
    account_id,
    campaign_id,
    account_name,
    campaign_name,
    spend_usd,
    impressions,
    clicks,
    installs,
    purchases,
    revenue_usd,
    {{ marketing_kpis() }}
FROM daily_totals
