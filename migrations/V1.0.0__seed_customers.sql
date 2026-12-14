-- schemachange runs this file exactly ONCE per environment, then records it
-- in its history table. Never edit this file after it has run: make a new one.
-- The env variable comes from --schemachange-vars in the pipeline (DEV or PROD).
-- The messy capitals are on purpose: dbt cleans them up later.

INSERT INTO SHOP_{{ env }}.RAW.CUSTOMERS (CUSTOMER_ID, FULL_NAME, EMAIL, CITY, SIGNUP_DATE) VALUES
    (1, 'asha rao',      'Asha.Rao@example.com',      'Bengaluru', '2026-01-05'),
    (2, 'vikram singh',  'vikram.singh@example.com',  'Delhi',     '2026-01-18'),
    (3, 'meera iyer',    'MEERA.IYER@example.com',    'Chennai',   '2026-02-02'),
    (4, 'rohan das',     'rohan.das@example.com',     'Kolkata',   '2026-02-20'),
    (5, 'priya nair',    'priya.nair@example.com',    'Kochi',     '2026-03-11');
