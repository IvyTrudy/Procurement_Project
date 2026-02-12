select
  sid,
  fm_cur,
  to_cur,
  TRY_CAST((rate)AS decimal) as rate
from {{ source('procurement_raw', 'cx') }}