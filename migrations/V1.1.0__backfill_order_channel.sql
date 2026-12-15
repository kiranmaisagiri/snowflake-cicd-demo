-- Step 9: the new CHANNEL column is empty for old orders. Fill it in once.
-- For this demo, even order numbers came from the app, odd ones from the website.
-- This is a one-time data fix, which is exactly the job schemachange is for.

UPDATE SHOP_{{ env }}.RAW.ORDERS
SET CHANNEL = IFF(MOD(ORDER_ID, 2) = 0, 'APP', 'WEB')
WHERE CHANNEL IS NULL;
