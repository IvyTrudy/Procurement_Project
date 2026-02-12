{{ config(materialized='view') }}

with src as (
    select
        nullif(ltrim(rtrim(cast(site as varchar(50)))), '') as site,
        nullif(ltrim(rtrim(cast(site_name as varchar(255)))), '') as site_name,

        cast(item_no as int) as item_no,
        nullif(ltrim(rtrim(cast(item_description as varchar(500)))), '') as item_description,

        cast(Storage_Location as int) as storage_location,
        nullif(ltrim(rtrim(cast(Base_Unit_of_Measure as varchar(50)))), '') as base_uom,

        -- Treat null quantities as 0 so arithmetic is safe
        coalesce(cast(Unrestricted as int), 0) as qty_unrestricted,
        coalesce(cast('In_Quality_Insp.' as int), 0) as qty_in_quality_insp,
        coalesce(cast(Restricted_Use_Stock as int), 0) as qty_restricted_use,
        coalesce(cast(blocked as int), 0) as qty_blocked,

        -- Value may be int in raw; cast to decimal for financial maths
        cast(coalesce(value_unrestricted, 0) as decimal(18, 2)) as value_unrestricted,

        nullif(ltrim(rtrim(cast(currency as varchar(10)))), '') as currency
    from {{ source('procurement_raw', 'mobo25') }}
),

final as (
    select
        site,
        site_name,
        item_no,
        item_description,
        storage_location,
        base_uom,

        qty_unrestricted,
        qty_in_quality_insp,
        qty_restricted_use,
        qty_blocked,

        -- handy derived measures (safe + reusable downstream)
        (qty_unrestricted + qty_in_quality_insp + qty_restricted_use + qty_blocked) as qty_on_hand_total,

        value_unrestricted,
        currency
    from src
    where site is not null
      and item_no is not null
)

select * from final;
