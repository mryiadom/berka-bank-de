with source as (
  select * from {{ source('berka_raw', 'loan') }}
),

renamed as (
  select
    loan_id,
    account_id,
    parse_date('%y%m%d', cast(date as string))
      as loan_date,
    amount as loan_amount,
    duration as duration_months,
    payments as monthly_payment,
    status as loan_status_code
  from source
)

select * from renamed
