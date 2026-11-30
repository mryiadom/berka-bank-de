with source as (
  select *
  from {{ source('berka_raw', 'card') }}
),

renamed as (
  select
    card_id,
    disp_id,
    type as card_type,
    safe.parse_date(
      '%y%m%d',
      split(cast(issued as string), ' ')[offset(0)]
    ) as issued_date
  from source
)

select *
from renamed
