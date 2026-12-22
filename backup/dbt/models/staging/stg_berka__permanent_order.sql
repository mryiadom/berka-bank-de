with source as (
  select * from {{ source('berka_raw', 'permanent_order') }}
),

renamed as (
  select
    order_id,
    account_id,
    bank_to as recipient_bank,
    account_to as recipient_account,
    amount as order_amount,
    nullif(trim(k_symbol), '') as purpose_code
  from source
)

select * from renamed
