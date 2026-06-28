select
  id as contact_id,
  account_id,
  owner_id,
  first_name,
  last_name,
  first_name || ' ' || last_name as contact_name,
  email,
  phone,
  title,
  department,
  lead_source,
  created_date,
  is_primary
from {{ source('crm_raw', 'contact') }}
