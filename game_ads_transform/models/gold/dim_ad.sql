SELECT
    platform,
    account_id,
    ad_id,
    ad_name,
    creative_format
FROM {{ ref('meta_ad') }}

UNION ALL BY NAME

SELECT
    platform,
    account_id,
    ad_id,
    ad_name,
    creative_format
FROM {{ ref('tiktok_ad') }}

UNION ALL BY NAME

SELECT
    platform,
    account_id,
    ad_id,
    ad_name,
    creative_format
FROM {{ ref('google_ad') }}
