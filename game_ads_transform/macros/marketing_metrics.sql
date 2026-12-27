{% macro marketing_metric_totals(table_alias) %}
    {% for metric in ['spend_usd', 'impressions', 'clicks', 'installs', 'purchases', 'revenue_usd'] %}
        SUM({{ table_alias }}.{{ metric }}) AS {{ metric }}{% if not loop.last %},{% endif %}
    {% endfor %}
{% endmacro %}

{% macro marketing_kpis() %}
    SAFE_DIVIDE(clicks, impressions) * 100 AS CTR,
    SAFE_DIVIDE(spend_usd, impressions) * 1000 AS CPM,
    SAFE_DIVIDE(spend_usd, clicks) AS CPC,
    SAFE_DIVIDE(spend_usd, installs) AS CPI,
    SAFE_DIVIDE(spend_usd, purchases) AS CPA,
    SAFE_DIVIDE(revenue_usd, spend_usd) AS ROAS
{% endmacro %}
