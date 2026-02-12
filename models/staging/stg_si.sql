select
    *
from {{ source('procurement_raw','si') }}