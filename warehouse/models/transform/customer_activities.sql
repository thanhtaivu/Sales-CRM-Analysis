with task_activity as (
  select
    'task' as activity_type,
    task_id as activity_id,
    what_id as account_id,
    owner_id,
    subject as activity_subject,
    task_type as activity_subtype,
    status as activity_status,
    priority,
    cast(activity_date as date) as activity_date,
    cast(created_date as date) as activity_created_date,
    is_closed
  from {{ ref('stg_tasks') }}
),
event_activity as (
  select
    'event' as activity_type,
    event_id as activity_id,
    what_id as account_id,
    owner_id,
    subject as activity_subject,
    event_type as activity_subtype,
    cast(null as string) as activity_status,
    cast(null as string) as priority,
    date(start_datetime) as activity_date,
    cast(created_date as date) as activity_created_date,
    cast(null as bool) as is_closed
  from {{ ref('stg_events') }}
)
select
  x.activity_type,
  x.activity_id,
  concat(x.activity_type, ':', x.activity_id) as activity_key,
  x.account_id,
  a.account_name,
  a.account_type,
  a.industry,
  a.billing_country,
  x.owner_id,
  u.user_name as owner_name,
  u.role as owner_role,
  x.activity_subject,
  x.activity_subtype,
  x.activity_status,
  x.priority,
  x.activity_date,
  x.activity_created_date,
  x.is_closed
from (
  select * from task_activity
  union all
  select * from event_activity
) x
left join {{ ref('stg_accounts') }} a
  on x.account_id = a.account_id
left join {{ ref('stg_users') }} u
  on x.owner_id = u.user_id
