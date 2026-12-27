{% macro marketing_report_window() %}
    {% if execute %}
        {% set since = modules.datetime.date.fromisoformat(var('since')) %}
        {% set until = modules.datetime.date.fromisoformat(var('until')) %}
        {% if since > until %}
            {{ exceptions.raise_compiler_error("since must be on or before until") }}
        {% endif %}
        {{ return({'since': since.isoformat(), 'until': until.isoformat()}) }}
    {% endif %}
    {# Placeholder dates let dbt parse refs without requiring vars for model-only commands. #}
    {{ return({'since': '1970-01-01', 'until': '1970-01-01'}) }}
{% endmacro %}
