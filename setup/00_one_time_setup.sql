/*=============================================================================
  00_one_time_setup.sql

  Run this ONCE, by hand, in a Snowsight worksheet, as ACCOUNTADMIN.
  It creates everything the pipeline needs BEFORE the pipeline can run:
    - a role the pipeline works as        (SHOP_DEPLOYER)
    - a small warehouse for the pipeline  (SHOP_CICD_WH)
    - a "robot" user GitHub logs in as    (GITHUB_CI)
    - an admin database for bookkeeping   (SHOP_ADMIN)
    - one DCM project object per environment

  Why by hand? The pipeline cannot create the user it logs in as, or the
  role it runs as. Something has to exist first. This is that something.

  Before running: replace PASTE_YOUR_PUBLIC_KEY_HERE in section 4 with your
  public key (see Step 1 of the guide).
=============================================================================*/

USE ROLE ACCOUNTADMIN;

------------------------------------------------------------------------------
-- 1. The role the pipeline works as
------------------------------------------------------------------------------
CREATE ROLE IF NOT EXISTS SHOP_DEPLOYER
    COMMENT = 'Used by the CI/CD pipeline to deploy the shop project';

-- Let admins (and you) see and use everything this role builds.
GRANT ROLE SHOP_DEPLOYER TO ROLE SYSADMIN;
SET MY_USER = CURRENT_USER();
GRANT ROLE SHOP_DEPLOYER TO USER IDENTIFIER($MY_USER);

------------------------------------------------------------------------------
-- 2. What the role may do at account level
--    It needs to create the SHOP_DEV / SHOP_PROD databases (DCM does this).
------------------------------------------------------------------------------
GRANT CREATE DATABASE ON ACCOUNT TO ROLE SHOP_DEPLOYER;

------------------------------------------------------------------------------
-- 3. A small warehouse (compute) for the pipeline
--    X-SMALL + auto-suspend after 60 seconds keeps the cost tiny.
------------------------------------------------------------------------------
CREATE WAREHOUSE IF NOT EXISTS SHOP_CICD_WH
    WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE
    COMMENT = 'Compute used by the CI/CD pipeline';

GRANT USAGE, OPERATE ON WAREHOUSE SHOP_CICD_WH TO ROLE SHOP_DEPLOYER;

------------------------------------------------------------------------------
-- 4. The robot user GitHub Actions logs in as
--    TYPE = SERVICE means: no password, no browser login, key pair only.
--    Paste the public key as ONE line, without the BEGIN/END lines.
------------------------------------------------------------------------------
CREATE USER IF NOT EXISTS GITHUB_CI
    TYPE = SERVICE
    DEFAULT_ROLE = SHOP_DEPLOYER
    DEFAULT_WAREHOUSE = SHOP_CICD_WH
    RSA_PUBLIC_KEY = 'PASTE_YOUR_PUBLIC_KEY_HERE'
    COMMENT = 'Service user for GitHub Actions';

GRANT ROLE SHOP_DEPLOYER TO USER GITHUB_CI;

------------------------------------------------------------------------------
-- 5. Admin database, owned by the deployer role
--    PROJECTS     holds the DCM project objects
--    SCHEMACHANGE holds schemachange's history tables (which scripts ran)
--    Kept apart from SHOP_DEV / SHOP_PROD so no tool ever touches it by accident.
------------------------------------------------------------------------------
USE ROLE SHOP_DEPLOYER;
USE WAREHOUSE SHOP_CICD_WH;

CREATE DATABASE IF NOT EXISTS SHOP_ADMIN
    COMMENT = 'Bookkeeping for the CI/CD pipeline';
CREATE SCHEMA IF NOT EXISTS SHOP_ADMIN.PROJECTS
    COMMENT = 'DCM project objects';
CREATE SCHEMA IF NOT EXISTS SHOP_ADMIN.SCHEMACHANGE
    COMMENT = 'schemachange change history tables';

------------------------------------------------------------------------------
-- 6. One DCM project object per environment
--    These names must match project_name in dcm/manifest.yml.
------------------------------------------------------------------------------
CREATE DCM PROJECT IF NOT EXISTS SHOP_ADMIN.PROJECTS.SHOP_DEV
    COMMENT = 'Deploys the shop objects to DEV';
CREATE DCM PROJECT IF NOT EXISTS SHOP_ADMIN.PROJECTS.SHOP_PROD
    COMMENT = 'Deploys the shop objects to PROD';

------------------------------------------------------------------------------
-- 7. Copy this value. It goes into dcm/manifest.yml and into GitHub.
------------------------------------------------------------------------------
SELECT CURRENT_ORGANIZATION_NAME() || '-' || CURRENT_ACCOUNT_NAME() AS ACCOUNT_IDENTIFIER;

-- Check the key was saved (RSA_PUBLIC_KEY_FP should have a value):
-- USE ROLE ACCOUNTADMIN; DESC USER GITHUB_CI;
