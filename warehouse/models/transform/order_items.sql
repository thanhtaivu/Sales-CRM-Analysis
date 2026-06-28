select
  oi.order_item_id,
  oi.order_id,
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
  o.total_amount as order_total_amount,
  o.contract_term_months,
  oi.product_code,
  oi.product_name,
  oi.quantity,
  oi.unit_price,
  oi.discount_pct,
  oi.line_total,
  cast(oi.service_start_date as date) as service_start_date
from {{ ref('stg_order_items') }} oi
left join {{ ref('stg_orders') }} o
  on oi.order_id = o.order_id
left join {{ ref('stg_accounts') }} a
  on o.account_id = a.account_id
left join {{ ref('stg_users') }} u
  on o.owner_id = u.user_id
