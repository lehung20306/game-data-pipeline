{{ config(partition_by={'field': 'report_date', 'data_type': 'date', 'granularity': 'day'}) }}

SELECT
    platform,
    account_id,
    campaign_id,
    ad_group_id,
    ad_id,
    report_date,
    country_code,
    spend_usd,
    impressions,
    clicks,
    installs,
    purchases,
    revenue_usd,
    extracted_at
FROM {{ ref('meta_ad_performance_daily') }}

UNION ALL BY NAME

SELECT
    platform,
    account_id,
    campaign_id,
    ad_group_id,
    ad_id,
    report_date,
    country_code,
    spend_usd,
    impressions,
    clicks,
    installs,
    purchases,
    revenue_usd,
    extracted_at
FROM {{ ref('tiktok_ad_performance_daily') }}

UNION ALL BY NAME

SELECT
    platform,
    account_id,
    campaign_id,
    ad_group_id,
    ad_id,
    report_date,
    country_code,
    spend_usd,
    impressions,
    clicks,
    installs,
    purchases,
    revenue_usd,
    extracted_at
FROM {{ ref('google_ad_performance_daily') }}
