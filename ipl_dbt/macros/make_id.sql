{% macro make_id(column_name) -%}
    md5({{ column_name }})
{%- endmacro %}