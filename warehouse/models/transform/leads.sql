select
  l.lead_id,
  l.lead_name,
  l.company,
  l.email,
  l.phone,
  l.status as lead_status,
  l.lead_source,
  l.owner_id,
  u.user_name as owner_name,
  u.role as owner_role,
  cast(l.created_date as date) as lead_created_date,
  l.is_converted,
  not l.is_converted as is_open,
  l.converted_account_id,
  l.converted_contact_id,
  l.converted_opportunity_id
from {{ ref('stg_leads') }} l
left join {{ ref('stg_users') }} u
  on l.owner_id = u.user_id
