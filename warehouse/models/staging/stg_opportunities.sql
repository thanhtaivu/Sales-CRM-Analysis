select
  id as opportunity_id,
  name as opportunity_name,
  account_id,
  owner_id,
  stage_name,
  amount,
  probability,
  close_date,
  lead_source,
  lead_source_id,
  created_date,
  stage_name = 'Closed Won' as is_won,
  stage_name = 'Closed Lost' as is_lost
from {{ source('crm_raw', 'opportunity') }}
