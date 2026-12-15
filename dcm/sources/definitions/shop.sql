-- What the shop's Snowflake objects SHOULD look like.
-- DCM compares this file with the account and works out the
-- CREATE / ALTER statements itself. You never write ALTER here.
--
-- SHOP_ followed by the env variable becomes SHOP_DEV or SHOP_PROD.
-- The value comes from the templating section of manifest.yml.
-- (Templates are filled in before SQL runs, even inside comments,
-- so keep curly braces out of comments.)

DEFINE DATABASE SHOP_{{ env }}
    COMMENT = 'Online shop data';

DEFINE SCHEMA SHOP_{{ env }}.RAW
    COMMENT = 'Raw data as it arrives. Tables defined by DCM, rows loaded by schemachange';

DEFINE TABLE SHOP_{{ env }}.RAW.CUSTOMERS (
    CUSTOMER_ID  NUMBER,
    FULL_NAME    VARCHAR,
    EMAIL        VARCHAR,
    CITY         VARCHAR,
    SIGNUP_DATE  DATE
)
COMMENT = 'One row per customer';

DEFINE TABLE SHOP_{{ env }}.RAW.ORDERS (
    ORDER_ID     NUMBER,
    CUSTOMER_ID  NUMBER,
    ORDER_DATE   DATE,
    AMOUNT_INR   NUMBER(10, 2),
    STATUS       VARCHAR,
    CHANNEL      VARCHAR      -- NEW in step 9: WEB or APP
)
COMMENT = 'One row per order';
