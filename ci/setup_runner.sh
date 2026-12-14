#!/usr/bin/env bash
# Runs at the start of every pipeline job, on the fresh GitHub machine.
#   1. installs the three tools (each in its own isolated space, so their
#      Python packages can't clash with each other)
#   2. writes the private key from the GitHub secret into a temporary file
set -euo pipefail

echo "Installing tools..."
pipx install snowflake-cli==3.36.0
pipx install schemachange==4.4.0
pipx install dbt-core==1.12.8
pipx inject dbt-core dbt-snowflake==1.12.6

echo "Writing the private key to a temporary file..."
KEY_FILE="$RUNNER_TEMP/rsa_key.p8"
printf '%s\n' "$SNOWFLAKE_PRIVATE_KEY" > "$KEY_FILE"
chmod 600 "$KEY_FILE"

# Make the key file's path available to every later step in this job.
echo "SNOWFLAKE_PRIVATE_KEY_FILE=$KEY_FILE" >> "$GITHUB_ENV"

snow --version
schemachange --help > /dev/null && echo "schemachange OK"
dbt --version
