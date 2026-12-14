-- One row per customer: how many completed orders, and how much they spent.
select
    c.customer_id,
    c.customer_name,
    c.city,
    count(o.order_id)               as completed_orders,
    coalesce(sum(o.amount_inr), 0)  as total_spent_inr
from {{ ref('stg_customers') }} as c
left join {{ ref('stg_orders') }} as o
    on  o.customer_id = c.customer_id
    and o.status = 'COMPLETED'
group by c.customer_id, c.customer_name, c.city
