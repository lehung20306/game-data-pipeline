SELECT
    platform,
    account_id,
    account_name
FROM {{ ref('meta_account') }}

UNION ALL BY NAME

SELECT
    platform,
    account_id,
    account_name
FROM {{ ref('tiktok_account') }}

UNION ALL BY NAME

SELECT
    platform,
    account_id,
    account_name
FROM {{ ref('google_account') }}
