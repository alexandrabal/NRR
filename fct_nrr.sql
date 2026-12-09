{{ config(materialized='table') }}

-- NRR, year over year, for every closed month. One row per month end.
-- Dashboards filter on month_end. For a quarter: reporting_quarter + is_quarter_end = true.
-- Each month end is compared with the same month end one year earlier,
-- e.g. 2026-09-30 (latest) vs 2025-09-30 (base).
-- is_quarter_end shows true,false as assitant indicator for correct nrr quarter end
-- NRR = latest MRR / base MRR, for customers who were paying in the base month.

with qtr_months as (

    -- every closed month, and the month it is compared with
    select
        month_end                       as latest_month_end,          -- e.g. 2026-09-30
        dateadd(year, -1, month_end)    as base_month_end,            -- e.g. 2025-09-30
        quarter_label                   as reporting_quarter,         -- e.g. 'Q3 2026'
        month(month_end) in (3, 6, 9, 12) as is_quarter_end           -- true for Mar, Jun, Sep, Dec
    from {{ ref('dim_months_qtr') }}
    where month_end <= current_date                                   -- includes today if it is a month end

),

base as (

    -- paying customers per month (used as the year-ago side)
    select month_end as base_month_end, customer_id, sum(mrr_usd) as total_mrr   -- sum per customer, motion removed
    from {{ ref('stg_mrr_monthly') }}
    group by month_end, customer_id
    having sum(mrr_usd) > 0                                                      -- paying customers only

),

latest as (

    -- MRR per customer per month (used as the present side)
    select month_end as latest_month_end, customer_id, sum(mrr_usd) as total_mrr -- sum per customer, motion removed
    from {{ ref('stg_mrr_monthly') }}
    group by month_end, customer_id

)

select
    qtr.latest_month_end                                              as month_end,
    qtr.reporting_quarter,
    qtr.is_quarter_end,                                               -- quarterly NRR: filter on this = true
    qtr.base_month_end,
    sum(b.total_mrr)                                                  as base_mrr,
    sum(coalesce(l.total_mrr, 0))                                     as latest_mrr,   -- churned = 0
    100 * sum(coalesce(l.total_mrr, 0)) / nullif(sum(b.total_mrr), 0) as nrr_pct
from qtr_months qtr
inner join base b                                         -- customers paying a year ago
    on b.base_month_end = qtr.base_month_end
left join latest l                                        -- their MRR now; churned customers show 0
    on  l.latest_month_end = qtr.latest_month_end
    and l.customer_id      = b.customer_id                -- motion removed from the join
group by qtr.latest_month_end, qtr.reporting_quarter, qtr.is_quarter_end, qtr.base_month_end
