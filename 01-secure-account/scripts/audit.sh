#!/usr/bin/env bash
# Read-only account security check. Changes nothing. Needs IAM and Budgets read access.
# Names are not printed (users are numbered) and 12-digit account IDs are masked.
set -uo pipefail
export AWS_REGION="${AWS_REGION:-ap-southeast-2}"
ACCT=$(aws sts get-caller-identity --query Account --output text)
mask() { sed -E 's/[0-9]{12}/<ACCOUNT_ID>/g'; }
{
echo "== Root account"
read -r mfa keys < <(aws iam get-account-summary --query 'SummaryMap.[AccountMFAEnabled,AccountAccessKeysPresent]' --output text)
echo "root MFA enabled (1 = yes): $mfa"
echo "root access keys present (0 = good): $keys"
echo
echo "== Password policy"
aws iam get-account-password-policy --query 'PasswordPolicy.[MinimumPasswordLength,RequireSymbols,RequireNumbers,MaxPasswordAge]' --output text 2>/dev/null || echo "none set (AWS defaults apply)"
echo
echo "== IAM users (numbered)"
i=0
for u in $(aws iam list-users --query 'Users[].UserName' --output text); do
  i=$((i+1))
  m=$(aws iam list-mfa-devices --user-name "$u" --query 'length(MFADevices)' --output text)
  k=$(aws iam list-access-keys --user-name "$u" --query 'length(AccessKeyMetadata[?Status==`Active`])' --output text)
  l=$(aws iam get-login-profile --user-name "$u" >/dev/null 2>&1 && echo yes || echo no)
  echo "user $i: console login=$l, MFA devices=$m, active access keys=$k"
done
echo
echo "== Budgets (limits only)"
aws budgets describe-budgets --account-id "$ACCT" --query 'Budgets[].[BudgetLimit.Amount,BudgetLimit.Unit,TimeUnit]' --output text 2>&1 | head -5 | sed 's/^/budget: /'
} 2>&1 | mask
