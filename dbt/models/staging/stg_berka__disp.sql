with source as (
  select * from {{ source('berka_raw', 'disp') }}
),

renamed as (
  select
    disp_id,
    client_id,
    account_id,
    type as disposition_type
  from source
)

select * from renamed
