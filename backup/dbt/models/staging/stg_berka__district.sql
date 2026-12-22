with source as (
  select * from {{ source('berka_raw', 'district') }}
),

renamed as (
  select
    a1 as district_id,
    a2 as district_name,
    a3 as region,
    a4 as population,
    a5 as municipalities_under_500,
    a6 as municipalities_500_1999,
    a7 as municipalities_2000_9999,
    a8 as municipalities_over_10000,
    a9 as num_cities,
    a10 as urban_ratio_pct,
    a11 as avg_salary,
    cast(nullif(a12, '?') as float64)
      as unemployment_rate_1995,
    a13 as unemployment_rate_1996,
    a14 as entrepreneurs_per_1000,
    cast(nullif(a15, '?') as int64) as crimes_1995,
    a16 as crimes_1996
  from source
)

select * from renamed
