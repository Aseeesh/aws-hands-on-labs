# 20 - Step Functions Workflow

**Level:** Intermediate | **Cost:** expected to be about $0 for a few test runs | **Region:** `ap-southeast-2` (Sydney)

**Status: done.** Deployed with CloudFormation, all 5 test paths passed ([saved output](verify-output.txt)), then the stack was deleted and checked (no state machine, function, role or log group left). Not left running. No screenshots: the AWS console was not available, so console steps were not walked through. Cost not checked against a bill.

## What you'll build
An order workflow: validate with Lambda, flag amounts over 1000 for review, approve the rest, reject invalid orders, and retry a temporary error.

```
ValidateOrder ──▶ CheckAmount ──▶ FlagForReview (amount > 1000)
   │  (retry TransientError x2)  └─▶ AutoApprove
   ├─ InvalidOrder ──▶ OrderRejected
   └─ other errors ──▶ ProcessingFailed
```

## Permissions
The lab was run with an administrator user, because the everyday lab user is denied Step Functions. [`iam/lab-user-policy.json`](iam/lab-user-policy.json) is a proposed least-privilege policy for that user (replace `<ACCOUNT_ID>`). It has **not been tested**, including whether it allows passing the workflow role to Step Functions (`iam:PassRole`).

## Run
- Deploy: `AWS_PROFILE=lab ./scripts/deploy.sh` ([template](iac/template.yaml))
- Test five paths: `AWS_PROFILE=lab ./scripts/verify.sh`
- Delete: `AWS_PROFILE=lab ./scripts/cleanup.sh` (removes the stack, including the function's log group)
