with source as (
    select *
    from
        {{ source('berka_raw', 'account') }}
),

renamed as (
    select
        account_id,
        district_id,
        frequency as statement_frequency_code,
        parse_date('%y%m%d', cast(date as string)) as opened_date
    from
        source
)

select *
from
    renamed
