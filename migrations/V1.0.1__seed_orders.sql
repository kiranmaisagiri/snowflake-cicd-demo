-- Version 1.0.1 runs after 1.0.0, because orders belong to customers.

INSERT INTO SHOP_{{ env }}.RAW.ORDERS (ORDER_ID, CUSTOMER_ID, ORDER_DATE, AMOUNT_INR, STATUS) VALUES
    (101, 1, '2026-03-01', 1499.00, 'completed'),
    (102, 1, '2026-03-15',  899.00, 'completed'),
    (103, 2, '2026-03-16', 2599.00, 'cancelled'),
    (104, 3, '2026-03-20',  499.00, 'completed'),
    (105, 3, '2026-04-02', 3299.00, 'completed'),
    (106, 4, '2026-04-05', 1199.00, 'pending'),
    (107, 5, '2026-04-09',  799.00, 'completed'),
    (108, 2, '2026-04-12', 1899.00, 'completed');
