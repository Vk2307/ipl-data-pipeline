select distinct
    {{ make_id('venue') }} as venue_id,
    venue      as venue_name
from {{ ref('stg_deliveries') }}
where venue is not null