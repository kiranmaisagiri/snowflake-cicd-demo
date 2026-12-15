-- Step 9: revenue from completed orders, split by sales channel.
select
    channel,
    count(order_id)   as completed_orders,
    sum(amount_inr)   as revenue_inr
from {{ ref('stg_orders') }}
where status = 'COMPLETED'
group by channel
