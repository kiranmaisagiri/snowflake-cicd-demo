# snowflake-cicd-demo

A small, complete CI/CD project for Snowflake. One tool for each job:

| Folder | Tool | Its job |
|---|---|---|
| `dcm/` | Snowflake DCM Projects | Databases, schemas and tables, described as they should look |
| `migrations/` | schemachange | Run-once, in-order changes such as loading or fixing data |
| `dbt/` | dbt Core | Transformations (SELECT logic) and data tests |
| `.github/workflows/` | GitHub Actions | Runs all of the above automatically |
| `setup/` | you, by hand, once | The role, user, warehouse and admin database the pipeline needs |
| `ci/` | GitHub Actions | Installs the tools on the runner |
| `exercise-step9/` | you | The files for the "make a change" exercise. Not part of the project until you copy them in |

## The flow

1. Open a pull request into `main` -> **PR check** shows what would change in PROD. Nothing is changed.
2. Merge it -> **Deploy** builds SHOP_DEV and runs the dbt tests.
3. If DEV passes, the PROD plan is shown, then the PROD job waits for approval.
4. Approve -> the same steps run against SHOP_PROD.

In every environment the order is always: DCM (objects) -> schemachange (data) -> dbt (transformations).

## GitHub settings this repo needs

- Secret `SNOWFLAKE_PRIVATE_KEY`: full contents of `rsa_key.p8`
- Variables `SNOWFLAKE_ACCOUNT` (e.g. `MYORG-MYACCOUNT`) and `SNOWFLAKE_USER` (`GITHUB_CI`)
- Environments `DEV` and `PROD`; on `PROD`, add yourself as a required reviewer

See the step-by-step guide for the full walkthrough.

## Tool versions (pinned in `ci/setup_runner.sh`)

snowflake-cli 3.36.0, schemachange 4.4.0, dbt-core 1.12.8 with dbt-snowflake 1.12.6.
They are installed with pipx, each in its own space, because dbt and Snowflake CLI
need different versions of some shared Python packages.
