{#
  By default dbt would name the schemas "public_silver" and "public_gold".
  This macro makes it use the plain names "silver" and "gold" instead.
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
