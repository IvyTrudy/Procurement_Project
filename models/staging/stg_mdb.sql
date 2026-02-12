select
 *
from {{ source('procurement_raw', 'mdb') }}