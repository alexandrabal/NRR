{{ config(materialized='table') }}

-- One row per month end, with its calendar quarter (Q1 = Jan-Mar ... Q4 = Oct-Dec).
-- Join on month_end.

select distinct
    month_end,
    'Q' || quarter(month_end) || ' ' || year(month_end)   as quarter_label   -- e.g. 'Q3 2026'
from {{ ref('stg_mrr_monthly') }}

