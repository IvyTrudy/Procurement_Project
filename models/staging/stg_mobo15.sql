{{ config(materialized='view') }}

with src as (
    select
         -- Raw table has a typo in ERD: "posring_date"
        cast(posring_date as date) as posting_date,

        nullif(ltrim(rtrim(cast(site as varchar(50)))), '') as site,

        cast(mt as int) as mt,
        nullif(ltrim(rtrim(cast(mt_text as varchar(255)))), '') as mt_text,

        cast(item_document as int) as item_document,
        cast(item_no as int) as item_no,

        nullif(ltrim(rtrim(cast(item_description as varchar(500)))), '') as item_description,

        -- quantity in ERD is int; keep as int unless you later discover decimals
        cast(quantity as int) as quantity,

        nullif(ltrim(rtrim(cast(base_uom as varchar(50)))), '') as base_uom,
        nullif(ltrim(rtrim(cast(user_name as varchar(255)))), '') as user_name,

        cast(storage_location as int) as storage_location,
        cast(purchase_order as int) as purchase_order
    from {{ source('procurement_raw', 'mobo15') }}
),

/*
Dedupe: raw extracts often contain repeats.
We create a stable "movement_id" hash from fields that should identify a movement.
If you later discover a true primary key, replace this with that key.
*/
deduped as (
    select
        convert(varchar(64), hashbytes(
            'SHA2_256',
            concat(
                coalesce(cast(posting_date as varchar(10)), ''),
                '||', coalesce(site, ''),
                '||', coalesce(cast(mt as varchar(20)), ''),
                '||', coalesce(mt_text, ''),
                '||', coalesce(cast(item_document as varchar(50)), ''),
                '||', coalesce(cast(item_no as varchar(50)), ''),
                '||', coalesce(cast(quantity as varchar(50)), ''),
                '||', coalesce(base_uom, ''),
                '||', coalesce(cast(storage_location as varchar(50)), ''),
                '||', coalesce(cast(purchase_order as varchar(50)), '')
            )
        ), 2) as movement_id,

        *
    from src
),

final as (
    select *
    from (
        select
            movement_id,
            posting_date,
            site,
            mt,
            mt_text,
            item_document,
            item_no,
            item_description,
            quantity,
            base_uom,
            user_name,
            storage_location,
            purchase_order,
            row_number() over (
                partition by movement_id
                order by posting_date desc
            ) as rn
        from deduped
        where posting_date is not null
          and site is not null
          and item_no is not null
    ) x
    where rn = 1
)

select * from final;
