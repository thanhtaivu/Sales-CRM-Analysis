select
  id as order_item_id,
  order_id,
  product_code,
  product_name,
  quantity,
  unit_price,
  discount_pct,
  line_total,
  service_start_date
from {{ source('crm_raw', 'order_items') }}
