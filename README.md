models/
│   ├── staging/
│   │   ├── sources.yml                 # declares analytics.mrr_monthly + source tests
│   │   ├── stg_mrr_monthly.sql         # one-to-one with the source, types cast, no logic
│   │   └── stg_mrr_monthly.yml         # column descriptions
│   └── marts/
│       ├── dim_months_qtr.sql          # month end → calendar quarter (e.g. 'Q3 2026')
│       ├── dim_months_qtr.yml          # descriptions + tests (unique month_end)
│       ├── fct_nrr.sql                 # NRR, year over year, one row per closed month
│       └── fct_nrr.yml                 # NRR definition, owner, column descriptions + tests
└── tests/
