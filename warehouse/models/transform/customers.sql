with contacts as (
  select
    account_id,
    count(*) as contact_count,
    countif(is_primary) as primary_contact_count
  from {{ ref('stg_contacts') }}
  group by account_id
)
select
  a.account_id,
  a.account_name,
  a.account_number,
  a.account_type,
  a.industry,
  a.annual_revenue,
  a.employee_count,
  a.billing_city,
  a.billing_state,
  a.billing_country,
  a.owner_id,
  u.user_name as owner_name,
  u.role as owner_role,
  cast(a.created_date as date) as customer_created_date,
  a.is_active,
  coalesce(c.contact_count, 0) as contact_count,
  coalesce(c.primary_contact_count, 0) as primary_contact_count
from {{ ref('stg_accounts') }} a
left join contacts c
  on a.account_id = c.account_id
left join {{ ref('stg_users') }} u
  on a.owner_id = u.user_id
