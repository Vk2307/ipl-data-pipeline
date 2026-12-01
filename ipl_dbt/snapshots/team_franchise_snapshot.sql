{% snapshot team_franchise_snapshot %}

{{
    config(
        target_schema = 'snapshots',
        unique_key = 'team_name',
        strategy = 'check',
        check_cols = ['franchise_name', 'short_name']
    )
}}

select * from {{ ref('team_franchise_map') }}

{% endsnapshot %}
