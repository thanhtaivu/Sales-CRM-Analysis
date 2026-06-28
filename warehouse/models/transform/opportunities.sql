select
  o.opportunity_id,
  o.opportunity_name,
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
  o.stage_name,
  o.amount as opportunity_amount,
  o.probability,
  cast(o.close_date as date) as close_date,
  o.lead_source,
  o.lead_source_id,
  cast(o.created_date as date) as opportunity_created_date,
  o.is_won,
  o.is_lost,
  not o.is_won and not o.is_lost as is_open,
  if(o.is_won, o.amount, 0) as won_opportunity_amount,
  if(o.is_lost, o.amount, 0) as lost_opportunity_amount,
  if(not o.is_won and not o.is_lost, o.amount, 0) as open_opportunity_amount,
  o.amount * o.probability / 100 as weighted_pipeline_amount
from {{ ref('stg_opportunities') }} o
left join {{ ref('stg_accounts') }} a
  on o.account_id = a.account_id
left join {{ ref('stg_users') }} u
  on o.owner_id = u.user_id
