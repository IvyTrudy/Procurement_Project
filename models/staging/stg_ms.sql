select
    site,
    item_no,
    minimum_level,
    reorder_point,
    TRY_CAST(NULLIF(LTRIM(RTRIM(fixed_lot)), '') AS float) as fixed_lot,
    maximum_level,
    NULLIF(LTRIM(RTRIM(deletion_indicator)), '') as deletion_indicator,
    NULLIF(LTRIM(RTRIM(item_status)), '') as item_status,
    mrp_type,
    lot_size
from {{ source('procurement_raw','ms') }}
