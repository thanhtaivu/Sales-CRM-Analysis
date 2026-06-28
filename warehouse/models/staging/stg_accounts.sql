select
  id as account_id,
  name as account_name,
  account_number,
  owner_id,
  type as account_type,
  industry,
  annual_revenue,
  employee_count,
  billing_city,
  billing_state,
  billing_country,
  created_date,
  is_active
from {{ source('crm_raw', 'account') }}
