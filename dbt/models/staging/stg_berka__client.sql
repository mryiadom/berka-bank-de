with source as (select * from {{ source('berka_raw', 'client') }}),

renamed as (
    select
        client_id,
        birth_number,
        district_id
    from
        source
)

select *
from
    renamed
        selec
