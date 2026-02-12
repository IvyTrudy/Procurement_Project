select
  country_id,
  ltrim(rtrim(country)) as country
from {{ source('procurement_raw', 'cd') }}