# 17 - S3 Upload to Lambda to DynamoDB

**Level:** Intermediate | **Time:** ~30 min | **Cost:** about $0 at this scale (a few requests and tiny files) | **Region:** `ap-southeast-2` (Sydney)

**Live in AWS:** function `lab-17-processor`, table `lab-17-file-metadata`, and a private `lab-17-uploads-*` bucket (verify with the checklist below)

## What you'll build
An event-driven pipeline: upload a file to S3 and a Lambda function records its name, size, type and upload time in DynamoDB. No server and no polling.

## Architecture
See [architecture.md](architecture.md).

## Services used
- [Amazon S3](https://docs.aws.amazon.com/AmazonS3/latest/userguide/EventNotifications.html) - stores files and sends the event
- [AWS Lambda](https://docs.aws.amazon.com/lambda/latest/dg/with-s3.html) - processes the event ([Lab 09](../09-lambda-function/README.md))
- [Amazon DynamoDB](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/Introduction.html) - stores the metadata ([Lab 16](../16-dynamodb-crud/README.md))

## Prerequisites
AWS CLI configured, plus `zip` and `openssl`. Code: [`src/lambda_function.py`](src/lambda_function.py). [`scripts/deploy.sh`](scripts/deploy.sh) runs all the steps; output is in [`sample-output.txt`](sample-output.txt).

## Steps
1. **Bucket:** create `lab-17-uploads-<random>` with *Block all public access* on.
2. **Table:** `lab-17-file-metadata`, partition key `object_key` (String), on-demand billing.
3. **Role:** `lab-17-lambda-role` with `AWSLambdaBasicExecutionRole` (logs) and an inline policy allowing only `s3:GetObject` on `uploads/*` and `dynamodb:PutItem` on this table.
4. **Function:** `lab-17-processor` (Python 3.13), environment variable `TABLE_NAME`.
5. **Permission:** let `s3.amazonaws.com` invoke it, limited by both source bucket ARN and source account.
6. **Trigger:** bucket → Properties → Event notifications → *All object create events*, prefix `uploads/`, destination the function.

The permission (step 5) must exist before the notification (step 6), or S3 rejects the notification.

## Screenshots
Account name and ID are redacted.

![S3 event notification limited to uploads/](screenshots/01-s3-event-notification.png)
![Lambda function with its S3 trigger](screenshots/02-lambda-s3-trigger.png)
![Metadata rows in DynamoDB](screenshots/03-dynamodb-items.png)
![Least-privilege inline policy](screenshots/04-role-inline-policy.png)

## Verify in AWS
Run [`scripts/verify.sh`](scripts/verify.sh). Results are in [`verify-output.txt`](verify-output.txt).
- [ ] A file under `uploads/` appears in the table
- [ ] A file name containing a space is stored correctly
- [ ] A file outside `uploads/` is ignored
- [ ] Uploading the same file again does not add a row

## Clean up
See [cleanup.md](cleanup.md).

## What I learned / common errors
- **Object keys arrive URL-encoded** (a space becomes `+`). Decode with `unquote_plus`, or reading the file fails.
- **Events can be delivered more than once.** Using the object key as the partition key means a repeat overwrites the row. The table keeps only the latest upload per key, not a history.
- **Avoid recursive triggers.** This function never writes to S3. If yours does, write outside the trigger prefix.
- **Setting the bucket notification replaces the whole configuration,** so include any existing notifications.
