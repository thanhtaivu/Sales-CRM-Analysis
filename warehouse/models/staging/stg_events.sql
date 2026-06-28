select
  id as event_id,
  subject,
  type as event_type,
  owner_id,
  who_id,
  what_id,
  location,
  start_datetime,
  end_datetime,
  is_all_day_event,
  created_date
from {{ source('crm_raw', 'event') }}
