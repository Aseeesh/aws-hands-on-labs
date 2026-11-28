# 27 - CloudFormation Stack

**Level:** Intermediate | **Time:** ~30 min | **Cost:** about $0 while the bucket and table are empty | **Region:** `ap-southeast-2` (Sydney)

**Live in AWS:** stack `lab-27-stack` (verify with the checklist below)

## What you'll build
A private S3 bucket and a DynamoDB table from one YAML file. You create them, update them after previewing the change, check for drift, and delete them together.

## Architecture
See [architecture.md](architecture.md).

## Services used
- [AWS CloudFormation](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/Welcome.html) - creates resources from a template
- [Amazon S3](https://docs.aws.amazon.com/AmazonS3/latest/userguide/Welcome.html) and [DynamoDB](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/Introduction.html) - the resources it creates

## Prerequisites
AWS CLI configured. Template: [`iac/template.yaml`](iac/template.yaml).

## Steps
Set your profile first, for example `export AWS_PROFILE=lab`.

### 1. Create
```bash
./scripts/deploy.sh Suspended
```
The script makes a **change set**, prints what will happen, then applies it **without pausing**. To review before applying, use the console (CloudFormation → Create stack → upload the template), which shows the change set first.

### 2. Update
```bash
./scripts/deploy.sh Enabled
```
This turns on S3 versioning. The change set shows `Modify Bucket`, with Replacement `False`: the bucket is changed in place.

### 3. Check for drift
```bash
./scripts/verify.sh
```
`IN_SYNC` means drift detection found no differences in the properties it checks.

## Results
- [`sample-output.txt`](sample-output.txt): create and update of the live stack
- [`verify-output.txt`](verify-output.txt): resources and drift status
- [`lifecycle-output.txt`](lifecycle-output.txt): create, update, no-change update and delete on a temporary stack. Its final checks show the bucket request failing and the table not found. It was recorded before the script was changed to remove no-change change sets; that fix was then checked on the live stack (0 failed change sets left).

## Screenshots
Account name and ID are redacted.

![Stack updated and in sync](screenshots/01-stack-info-in-sync.png)
![The two resources the stack manages](screenshots/02-stack-resources.png)
![Create and update events](screenshots/03-stack-events.png)

## Verify in AWS
- [ ] CloudFormation → `lab-27-stack` shows `UPDATE_COMPLETE`
- [ ] **Resources** tab lists one bucket and one table
- [ ] Bucket → Properties shows versioning enabled; Permissions shows all public access blocked
- [ ] `./scripts/verify.sh` reports `IN_SYNC`

## Clean up
See [cleanup.md](cleanup.md).

## What I learned / common errors
- **Check Replacement before updating.** Replacing a resource can lose its data.
- **A bucket with objects or old versions blocks stack deletion.** Empty it, including versions, first. The delete test used an empty bucket.
- **Generated names** let two copies of the stack exist side by side.
- **An update with no changes** produces a failed change set. The script deletes it and exits with an error.
- **A failed first deployment can leave a stack that can't be updated.** Check its status and events, then delete it before retrying.
