{% macro marketing_performance_candidates() %}
    SELECT *
    FROM normalized
    WHERE ad_id IS NOT NULL
      AND report_date IS NOT NULL
    {% if is_incremental() %}
      {% set window = marketing_report_window() %}
      AND report_date BETWEEN DATE '{{ window.since }}' AND DATE '{{ window.until }}'
    {% endif %}
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY platform, account_id, ad_id, report_date, country_code
        ORDER BY extracted_at DESC
    ) = 1
{% endmacro %}

{% macro marketing_exclude_stale_performance_rows() %}
    {% if is_incremental() %}
    WHERE NOT EXISTS (
        SELECT 1
        FROM {{ this }} AS existing
        WHERE existing.platform = candidate.platform
          AND existing.account_id IS NOT DISTINCT FROM candidate.account_id
          AND existing.ad_id = candidate.ad_id
          AND existing.report_date = candidate.report_date
          AND existing.country_code IS NOT DISTINCT FROM candidate.country_code
          AND (candidate.extracted_at IS NULL OR existing.extracted_at >= candidate.extracted_at)
    )
    {% endif %}
{% endmacro %}
