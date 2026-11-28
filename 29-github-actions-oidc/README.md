# 29 - GitHub Actions to AWS with OIDC

**Level:** Intermediate | **Cost:** expected to be about $0 for one tiny file | **Region:** `ap-southeast-2` (Sydney)

**Not deployed yet.** No lab 29 AWS resources have been created, and the workflow has never run.

## What you'll build
GitHub Actions uploads a file to a private S3 bucket using short-lived credentials, with no stored AWS access keys. The AWS role trusts one repository and branch, and its policy allows only `s3:PutObject` under `site/`.

## Files
- [`iac/template.yaml`](iac/template.yaml): GitHub identity provider, role and bucket
- [`workflow/deploy.yml`](workflow/deploy.yml): copy to `.github/workflows/` at the repository root. The repository root is the `aws-hands-on-labs` folder.
- [`src/index.html`](src/index.html): the file to upload

## Setup
The repository already exists: `Aseeesh/aws-hands-on-labs` (public, default branch `main`), and its top folder is this one.

1. Before pushing, check all new files and screenshots for secrets and account details. Never commit `.env` or access-key files.
2. Set `GitHubSubject`. The repository was created on 2026-11-21 (UTC), so according to [GitHub's OIDC reference](https://docs.github.com/en/actions/reference/security/oidc) it should default to the format with ID numbers:
   `repo:Aseeesh@5917431/aws-hands-on-labs@1466938494:ref:refs/heads/main`
   The IDs came from the GitHub API. This value hasn't been tested with a workflow run.
3. Deploy the template with that value as `GitHubSubject` (needs `CAPABILITY_IAM`).
4. In the repository, add secret `LAB29_ROLE_ARN` and variable `LAB29_BUCKET` from the stack outputs.
5. Copy the workflow, push, and run it. Because the repository is public, the files and workflow logs are visible to others.

See [GitHub's AWS guide](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws). For stronger supply-chain protection, pin the actions to full commit SHAs.

## To verify
- [ ] The workflow succeeds and `site/index.html` appears in the bucket
- [ ] A run from another branch is refused when it requests the role (start it manually on that branch)

## Clean up
Remove the workflow first. Empty the bucket, then delete the stack. If the stack created the GitHub provider, deleting it removes the provider too, so first check that no other role has come to rely on it.
