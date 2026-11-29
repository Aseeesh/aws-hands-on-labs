# 20 - Step Functions Workflow

**Level:** Intermediate | **Cost:** expected to be about $0 for a few test runs | **Region:** `ap-southeast-2` (Sydney)

**Status: draft, not deployed.** The template and scripts are written, but the workflow has not run in AWS. Deployment is waiting on Step Functions permissions.

## What you'll build
An order workflow: validate with Lambda, flag amounts over 1000 for review, approve the rest, reject invalid orders, and retry a temporary error.

```
ValidateOrder ──▶ CheckAmount ──▶ FlagForReview (amount > 1000)
   │  (retry TransientError x2)  └─▶ AutoApprove
   ├─ InvalidOrder ──▶ OrderRejected
   └─ other errors ──▶ ProcessingFailed
```

## Permissions needed first
An account administrator should review [`iam/lab-user-policy.json`](iam/lab-user-policy.json), replace `<ACCOUNT_ID>`, and attach it to the lab user. It is a starting point that hasn't been tested. The deployment also needs permission to pass the workflow role to Step Functions (`iam:PassRole`), which hasn't been checked.

## Run
- Deploy: `AWS_PROFILE=lab ./scripts/deploy.sh` ([template](iac/template.yaml))
- Test five paths: `AWS_PROFILE=lab ./scripts/verify.sh`
- Delete: `AWS_PROFILE=lab ./scripts/cleanup.sh` (removes the stack, including the function's log group)
