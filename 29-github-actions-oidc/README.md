# 29 - GitHub Actions to AWS with OIDC

**Level:** Intermediate | **Time:** ~30 min | **Cost:** about $0 expected for one tiny file (not checked against a bill) | **Region:** `ap-southeast-2` (Sydney)

**Live in AWS:** stack `lab-29-stack` (GitHub identity provider, deploy role and private bucket)

## What you'll build
GitHub Actions uploads a file to a private S3 bucket using **short-lived credentials, with no AWS access keys stored in GitHub**. The AWS role trusts one repository and one branch, and can only upload under `site/`.

## Architecture
See [architecture.md](architecture.md).

## Files
- [`iac/template.yaml`](iac/template.yaml): GitHub identity provider, role and bucket
- [`workflow/deploy.yml`](workflow/deploy.yml): copy of the live workflow, [`.github/workflows/lab-29-deploy.yml`](../.github/workflows/lab-29-deploy.yml)
- [`src/index.html`](src/index.html): the file that gets uploaded

## How access is limited
| Control | Setting |
|---|---|
| Who can assume the role | `aud` must be `sts.amazonaws.com` and `sub` must **exactly** match this repository's `main` branch |
| Wildcards | The template rejects a `*` in the subject |
| What the role can do | `s3:PutObject` on `site/*` in one bucket; no other policy is attached |
| Bucket | All public access blocked |
| Third-party actions | Pinned to full commit SHAs, so a moved tag can't change the code that runs |
| Logs | Role ARN stored as a secret; account ID masking turned on |

## Setup
Replace the owner, repository, stack and ID values with your own.

1. Find your repository's subject prefix:
   ```bash
   gh api repos/OWNER/REPO/actions/oidc/customization/sub
   ```
   This repository reports `repo:Aseeesh@5917431/aws-hands-on-labs@1466938494`, a format that includes ID numbers. Other repositories may use the older `repo:OWNER/REPO` form. See [GitHub's OIDC reference](https://docs.github.com/en/actions/reference/security/oidc).
2. Deploy the template:
   ```bash
   aws cloudformation deploy --stack-name lab-29-stack --template-file iac/template.yaml \
     --capabilities CAPABILITY_IAM --tags Project=aws-hands-on-labs Lab=29 \
     --parameter-overrides GitHubSubject='<prefix>:ref:refs/heads/main'
   ```
   An account can have only one provider for this URL. If yours already has one, pass `ExistingProviderArn`.
3. From the stack outputs, add repository secret `LAB29_ROLE_ARN` and variable `LAB29_BUCKET`.
4. Copy the workflow to `.github/workflows/` at the repository root and push it.
5. Run it from the **Actions** tab, or push a change under `29-github-actions-oidc/src/`.

AWS guide from GitHub: [OIDC in AWS](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws).

## Verify it works
All three checks passed ([`verify-output.txt`](verify-output.txt), with links to the runs). GitHub removes old run logs after a while.

- [x] A manual run on `main` assumes the role and uploads the file
- [x] The same workflow on another branch is refused with `Not authorized to perform sts:AssumeRoleWithWebIdentity`, and the upload is skipped
- [x] Pushing a change to `src/` on `main` starts the workflow and updates the file

## Screenshots
The repository's Actions page after the three test runs (GitHub screenshot, cropped to the run list). Run #2 is the **intentional failure**: the same workflow started from a different branch (`lab-29-denied-test`) is refused by AWS, which is what the limit is meant to do. Runs #1 (main, manual) and #3 (a push to `main`) succeeded.

![GitHub Actions runs for lab 29](screenshots/01-actions-runs.png)

There are no AWS console screenshots for this lab; the console was not available when it was built.

## Clean up
See [cleanup.md](cleanup.md).

## What I learned / common errors
- **The `sub` claim must match exactly.** Check the format your repository uses before writing the trust policy.
- **`id-token: write` is needed** so the job can request an OIDC token.
- **A success is only half the test.** Running from another branch shows that the trust condition really refuses it.
- **A refused role takes a while to fail,** because the AWS action retried 12 times in this test.
- **The bucket name appears in public logs** because it is a repository variable, not a secret. The bucket blocks public access.
