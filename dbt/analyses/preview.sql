select *
from
    {{ source('berka_raw', 'district') }}
