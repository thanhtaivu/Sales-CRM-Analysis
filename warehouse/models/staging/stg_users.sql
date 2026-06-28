select
  id as user_id,
  first_name,
  last_name,
  name as user_name,
  title,
  role,
  manager_id,
  department,
  email,
  is_active,
  hire_date
from {{ source('crm_raw', 'user') }}
