select
  id as order_id,
  order_number,
  account_id,
  opportunity_id,
  owner_id,
  status,
  effective_date,
  total_amount,
  contract_term_months,
  created_date
from {{ source('crm_raw', 'order') }}
