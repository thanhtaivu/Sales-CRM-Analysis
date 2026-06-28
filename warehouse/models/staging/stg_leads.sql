select
  id as lead_id,
  first_name,
  last_name,
  first_name || ' ' || last_name as lead_name,
  company,
  email,
  phone,
  status,
  lead_source,
  owner_id,
  created_date,
  is_converted,
  converted_account_id,
  converted_contact_id,
  converted_opportunity_id
from {{ source('crm_raw', 'lead') }}
