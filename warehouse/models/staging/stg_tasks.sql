select
  id as task_id,
  subject,
  type as task_type,
  status,
  priority,
  owner_id,
  who_id,
  what_id,
  activity_date,
  is_closed,
  created_date
from {{ source('crm_raw', 'tasks') }}
