# 01 - Secure a New AWS Account

**Level:** Beginner | **Cost:** $0 | **Region:** account-wide (IAM) and `us-east-1` (budgets)

**Status: audit done, fixes not applied.** I ran a read-only check of a real account and saved the result. The fixes below (root MFA, password policy) were **not** made, because this account is shared with other projects and the console was not available. The console steps are written from AWS's documented flow and **were not walked through**.

## What you'll do
Check the four things every new AWS account should have before anything else, then fix what's missing:
1. Multi-factor authentication (MFA) on the root user.
2. No access keys on the root user.
3. Day-to-day work done with IAM users or roles, not root, each with MFA if they can sign in to the console.
4. A budget alarm so unexpected charges are noticed.

## Architecture
```mermaid
flowchart LR
  R[Root user<br/>MFA, no access keys, rarely used] --> A[AWS account]
  U[IAM users and roles<br/>least privilege, MFA for console] --> A
  A --> B[AWS Budgets<br/>monthly limit, email alert]
```

## Run the check
[`scripts/audit.sh`](scripts/audit.sh) only reads settings and changes nothing. It numbers users instead of printing names and masks 12-digit account IDs.

```bash
AWS_PROFILE=<an admin profile> ./scripts/audit.sh
```

## Results
Saved output: [`sample-output.txt`](sample-output.txt).

| Check | Result | Verdict |
|---|---|---|
| Root MFA | Not enabled | **Fix** (see below) |
| Root access keys | None | Good |
| Password policy | None set | Optional: only matters if people sign in with passwords |
| IAM users | 3, none can sign in to the console, each has 1 or 2 active access keys, no MFA | MFA is for console sign-in, so not needed here. Keys should be rotated and unused ones deleted |
| Budgets | 2 monthly budgets already exist (10 USD and 20 USD) | Good |

Note: the account belongs to an AWS Organization, so AWS may manage root sign-in and MFA centrally. If so, "root MFA not enabled" here may be handled by the organization. I could not confirm that.

## Fix what is missing (console steps, not walked through)
1. **Root MFA:** sign in as root, open **Security credentials**, choose **Assign MFA device**, pick an authenticator app or a security key, and follow the prompts. Keep a backup method.
2. **Budget alarm:** **Billing and Cost Management → Budgets → Create budget → Monthly cost budget**, set an amount, and add an email alert at 80 percent of actual spend.
3. **Password policy (only if people use passwords):** **IAM → Account settings → Password policy**.
4. **Old access keys:** **IAM → Users → Security credentials**, deactivate unused keys, then delete them after a few days with nothing breaking.

## Clean up
Nothing was created, so there is nothing to clean up.

## What I learned
- An empty result can still be a finding: "no password policy" and "no root MFA" are different risks and need different fixes.
- Users that only use access keys never see MFA prompts, so protect those keys instead: least privilege, rotation and never committing them.
- A security check should be read-only and safe to rerun, and its output should hide names and IDs before it goes in a public repo.
