-- Clean up the raw customer rows: tidy names, lower-case emails.
select
    customer_id,
    initcap(full_name)  as customer_name,
    lower(email)        as email,
    city,
    signup_date
from {{ source('raw', 'customers') }}
