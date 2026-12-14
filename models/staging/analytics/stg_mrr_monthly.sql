
 · SQL
-- Staging: one-to-one with analytics.mrr_monthly, columns cast to fixed types.
-- No business logic here. it's the first dbt layer over an external table and does no logic, so it's staging, however processed the table is upstream.
 
select
    customer_id::varchar        as customer_id,
    month_end::date             as month_end,
    motion::varchar             as motion,
    mrr_usd::number(12,2)       as mrr_usd
from {{ source('analytics', 'mrr_monthly') }}
 
