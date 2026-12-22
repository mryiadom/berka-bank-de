with source as (
  select * from {{ source('berka_raw', 'trans') }}
),

renamed as (
  select
    trans_id as transaction_id,
    account_id,
    safe.parse_date('%y%m%d', cast(date as string))
      as transaction_date,
    type as transaction_type_code,
    nullif(trim(operation), '') as operation_code,
    amount,
    balance as balance_after,
    nullif(trim(k_symbol), '') as purpose_code,
    nullif(trim(bank), '') as partner_bank,
    nullif(account, 0) as partner_account
  from source
)

select * from renamed
