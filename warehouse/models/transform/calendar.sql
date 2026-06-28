with source_dates as (
  select cast(effective_date as date) as date_day from {{ ref('stg_orders') }}
  union all
  select cast(created_date as date) from {{ ref('stg_leads') }}
  union all
  select cast(created_date as date) from {{ ref('stg_opportunities') }}
  union all
  select cast(activity_date as date) from {{ ref('stg_tasks') }}
  union all
  select date(start_datetime) from {{ ref('stg_events') }}
  union all
  select cast(created_date as date) from {{ ref('stg_accounts') }}
),
date_bounds as (
  select min(date_day) as min_date, max(date_day) as max_date
  from source_dates
  where date_day is not null
)
select
  date_day,
  extract(year from date_day) as year_number,
  extract(quarter from date_day) as quarter_number,
  concat('Q', cast(extract(quarter from date_day) as string), ' ', cast(extract(year from date_day) as string)) as year_quarter,
  extract(month from date_day) as month_number,
  format_date('%B', date_day) as month_name,
  format_date('%Y-%m', date_day) as year_month,
  extract(week from date_day) as week_number,
  format_date('%A', date_day) as day_name
from date_bounds,
unnest(generate_date_array(min_date, max_date)) as date_day
