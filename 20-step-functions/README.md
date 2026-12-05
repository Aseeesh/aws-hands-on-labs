# 20 - Step Functions Workflow

**Level:** Intermediate | **Cost:** expected to be about $0 for a few test runs | **Region:** `ap-southeast-2` (Sydney)

**Status: done.** Deployed with CloudFormation, all 5 test paths passed ([saved output](verify-output.txt)), then the stack was deleted and checked (no state machine, function, role or log group left). Not left running. No screenshots: the AWS console was not available, so console steps were not walked through. Cost not checked against a bill.

## What you'll build
An order workflow in AWS Step Functions: validate an order with a Lambda function, flag amounts over 1000 for review, approve the rest, reject invalid orders, and retry a temporary error. Everything is created by one CloudFormation template ([`iac/template.yaml`](iac/template.yaml)).

## Architecture
```mermaid
flowchart LR
  S([Start execution]) --> V[ValidateOrder<br/>Lambda task]
  V -->|ok| C{CheckAmount}
  C -->|amount > 1000| F[FlagForReview<br/>NEEDS_REVIEW]
  C -->|otherwise| A[AutoApprove<br/>APPROVED]
  V -->|InvalidOrder| R[OrderRejected<br/>Fail]
  V -->|any other error| P[ProcessingFailed<br/>Fail]
  V -.->|TransientError: retry 2 times<br/>wait 2s then 4s| V
```

## Services used
Step Functions (state machine), Lambda (validation function), IAM (one role for Lambda, one for the workflow that may only invoke that function), CloudWatch Logs (14-day retention), CloudFormation.

## Steps
1. Read the template: the workflow definition is the JSON inside `StateMachine`. `Retry` handles `TransientError`, and `Catch` sends `InvalidOrder` to `OrderRejected` and everything else to `ProcessingFailed`.
2. Deploy: `AWS_PROFILE=<your profile> ./scripts/deploy.sh` (creates the stack `lab-20-stack`; needs `CAPABILITY_IAM` because it creates roles).
3. Run the five test executions: `./scripts/verify.sh`. Each starts an execution, waits for it to end, then checks the final status, the last state reached and how many times the Lambda ran.
4. Delete everything: `./scripts/cleanup.sh`.

## Results
Saved output: [`verify-output.txt`](verify-output.txt).

| Input | Expected | Result |
|---|---|---|
| `amount` 250 | Succeeds, auto-approved, 1 Lambda call | Passed |
| `amount` 1000 (the limit) | Succeeds, auto-approved (over 1000 is needed to flag) | Passed |
| `amount` 5000 | Succeeds, flagged for review | Passed |
| `amount` -5 | Fails at OrderRejected, no retry | Passed |
| Simulated temporary error | Lambda runs 3 times (1 + 2 retries), then ProcessingFailed | Passed |

Note that the two "Fail" results are the **expected** outcome of those tests, not bugs.

## Look at it in the console (not walked through)
The console was not available when this lab was built, so there are no screenshots. In the console: **Step Functions → State machines → `lab-20-order-workflow` → Executions**, open an execution, and the graph view colours each state it passed through.

## Clean up
`./scripts/cleanup.sh` deletes the stack (state machine, function, both roles and the log group). It was run and checked afterwards: no state machine, function, role or log group named `lab-20-*` remained.

## What I learned / common errors
- `Retry` runs before `Catch`: the temporary error was retried twice and only then caught.
- A workflow's `Fail` state makes the execution status FAILED, so tests must check the status you expect, not just "no error".
- The workflow role can only invoke this one function, so it can't call anything else even if the definition is edited.
- `AccessDenied` on `states:*` means the calling user lacks Step Functions permissions (see Permissions).
- The Lambda code uses the exception class name (`TransientError`, `InvalidOrder`) as the error name that Step Functions matches in `Retry` and `Catch`.

## Permissions
The lab was run with an administrator user, because the everyday lab user is denied Step Functions. [`iam/lab-user-policy.json`](iam/lab-user-policy.json) is a proposed least-privilege policy for that user (replace `<ACCOUNT_ID>`). It has **not been tested**, including whether it allows passing the workflow role to Step Functions (`iam:PassRole`).

