select
  o.order_id,
  o.order_number,
  o.account_id,
  a.account_name,
  a.account_type,
  a.industry,
  a.billing_city,
  a.billing_state,
  a.billing_country,
  o.owner_id,
  u.user_name as owner_name,
  u.role as owner_role,
  o.opportunity_id,
  o.status as order_status,
  cast(o.effective_date as date) as order_date,
  cast(o.created_date as date) as order_created_date,
  o.total_amount,
  o.contract_term_months
from {{ ref('stg_orders') }} o
left join {{ ref('stg_accounts') }} a
  on o.account_id = a.account_id
left join {{ ref('stg_users') }} u
  on o.owner_id = u.user_id
