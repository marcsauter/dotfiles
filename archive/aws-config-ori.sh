#!/usr/bin/env bash
set -e

export AWS_REGION=eu-central-2
unset AWS_PROFILE

TEMP_CONFIG=$(mktemp)
trap "rm -f $TEMP_CONFIG" EXIT

cat >"$TEMP_CONFIG" <<EOF
[sso-session earth]
sso_start_url = https://pfcloud-earth.awsapps.com/start
sso_region = $AWS_REGION

[sso-session moon]
sso_start_url = https://pfcloud-moon.awsapps.com/start
sso_region = $AWS_REGION
EOF

echo "Which SSO environment(s) do you want to configure?"
echo "1) earth (default, also includes dev environment)"
echo "2) moon (experimental, for cloud-infra team only)"
echo "3) both"
read -p "Choice [1/2/3]: " ENV_CHOICE

case "$ENV_CHOICE" in
2)
  SSO_SESSIONS=(moon)
  ;;
3)
  SSO_SESSIONS=(earth moon)
  ;;
*)
  SSO_SESSIONS=(earth)
  ;;
esac

CONFIG=$(cat "$TEMP_CONFIG")
CONFIG+=$'\n'
CONFIG+=$'\n'

for SSO_SESSION in "${SSO_SESSIONS[@]}"; do
  SSO_START_URL=https://pfcloud-$SSO_SESSION.awsapps.com/start

  echo ""
  echo "Processing $SSO_SESSION..."
  AWS_CONFIG_FILE="$TEMP_CONFIG" aws sso login --sso-session $SSO_SESSION
  TOKEN=$(cat ~/.aws/sso/cache/*.json | jq -r --arg url "$SSO_START_URL" 'select(.startUrl == $url) | .accessToken')

  ACCOUNTS=$(aws sso list-accounts --access-token "$TOKEN" --output json)
  ACCOUNT_COUNT=$(echo "$ACCOUNTS" | jq -r '.accountList | length')

  echo "Found $ACCOUNT_COUNT accounts in $SSO_SESSION"
  echo "Do you want to add all accounts or select specific ones?"
  echo "1) Add all accounts"
  echo "2) Select specific accounts (requires fzf)"
  read -p "Choice [1/2]: " CHOICE

  if [ "$CHOICE" = "1" ]; then
    SELECTED=$(echo "$ACCOUNTS" | jq -r '.accountList[] | "\(.accountId) \(.accountName)"')
  else
    SELECTED=$(echo "$ACCOUNTS" | jq -r '.accountList[] | "\(.accountId) \(.accountName)"' |
      fzf --multi --prompt="Select accounts for $SSO_SESSION (use tab to select/deselect, enter to confirm): " --height=40% --reverse)

    if [ -z "$SELECTED" ]; then
      echo "No accounts selected for $SSO_SESSION, skipping..."
      continue
    fi
  fi

  while read -r ACCOUNT_ID ACCOUNT_NAME; do
    echo "Fetching roles for $ACCOUNT_NAME ($ACCOUNT_ID)..." >&2
    ROLES=$(aws sso list-account-roles --access-token "$TOKEN" --account-id "$ACCOUNT_ID" --output json)

    ACCOUNT_PROFILE=$(echo "$ACCOUNT_NAME" | tr '[:upper:]' '[:lower:]' | tr -d ' ')

    while read -r ROLE_NAME; do
      ROLE_PROFILE=$(echo "$ROLE_NAME" | tr '[:upper:]' '[:lower:]' | tr -d ' ' | sed 's/access$//')
      CONFIG+="[profile ${SSO_SESSION}-${ACCOUNT_PROFILE}-${ROLE_PROFILE}]"$'\n'
      CONFIG+="sso_session = $SSO_SESSION"$'\n'
      CONFIG+="sso_account_id = ${ACCOUNT_ID}"$'\n'
      CONFIG+="sso_role_name = ${ROLE_NAME}"$'\n'
      CONFIG+="region = ${AWS_REGION}"$'\n'
      CONFIG+=$'\n'
    done < <(echo "$ROLES" | jq -r '.roleList[] | .roleName')
  done <<<"$SELECTED"
done

echo "$CONFIG"
echo ""

CONFIG_FILE="${AWS_CONFIG_FILE:-$HOME/.aws/config}"
read -p "Save to $CONFIG_FILE? [y/N]: " SAVE

if [ "$SAVE" = "y" ] || [ "$SAVE" = "Y" ]; then
  echo "$CONFIG" >"$CONFIG_FILE"
  echo "Config saved to $CONFIG_FILE"
else
  echo "Config not saved"
fi

echo ""
echo "To quickly switch between profiles, add this to your shell dotfile:"
echo "alias ap='export AWS_PROFILE=\$(grep \"^\\[profile\" $CONFIG_FILE | sed \"s/\\[profile \\(.*\\)\\]/\\1/\" | fzf)'"
echo ""
echo "Usage:"
echo "  1. Run 'aws sso login --sso-session earth' to authenticate (valid for all configured accounts)"
echo "  2. Use 'ap' to select and switch between profiles"
echo "  3. Run AWS commands with the selected profile"
