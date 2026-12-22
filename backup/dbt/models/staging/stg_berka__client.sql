with source as (
  select * from {{ source('berka_raw', 'client') }}
),

month_calc as (
  select
    *,
    mod(div(birth_number, 100), 100) as birth_month
  from source
),

renamed as (
  select
    client_id,
    district_id,
    safe.parse_date(
      '%Y%m%d',
      concat(
        '19',
        cast(
          if(
            birth_month > 50,
            birth_number - 5000,
            birth_number
          )
          as string
        )
      )
    ) as birth_date,
    if(birth_month > 50, 'female', 'male') as gender
  from month_calc
)

select * from renamed
