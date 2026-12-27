SELECT
    platform,
    account_id,
    campaign_id,
    campaign_name
FROM {{ ref('meta_campaign') }}

UNION ALL BY NAME

SELECT
    platform,
    account_id,
    campaign_id,
    campaign_name
FROM {{ ref('tiktok_campaign') }}

UNION ALL BY NAME

SELECT
    platform,
    account_id,
    campaign_id,
    campaign_name
FROM {{ ref('google_campaign') }}
