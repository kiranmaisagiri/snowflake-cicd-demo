-- Clean up the raw order rows: one spelling for status.
select
    order_id,
    customer_id,
    order_date,
    amount_inr,
    upper(status) as status,
    channel                      -- NEW in step 9
from {{ source('raw', 'orders') }}
