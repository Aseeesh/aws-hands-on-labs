# Cleanup

These steps have not been run; the lab is still live.

1. Remove the workflow so it can't run again, then commit and push:
   ```bash
   git rm .github/workflows/lab-29-deploy.yml
   ```
2. Remove the repository settings:
   ```bash
   gh secret delete LAB29_ROLE_ARN
   gh variable delete LAB29_BUCKET
   ```
3. **Check before deleting:** the stack created the account's GitHub identity provider, and deleting the stack removes it. Make sure no other role has come to rely on it.
4. Empty the bucket, then delete the stack (this can't be undone):
   ```bash
   BUCKET=$(aws cloudformation describe-stacks --stack-name lab-29-stack \
     --query "Stacks[0].Outputs[?OutputKey=='BucketName'].OutputValue" --output text)
   aws s3 rm "s3://$BUCKET" --recursive
   aws cloudformation delete-stack --stack-name lab-29-stack
   aws cloudformation wait stack-delete-complete --stack-name lab-29-stack
   ```
5. Verify: `aws cloudformation describe-stacks --stack-name lab-29-stack` should report that the stack does not exist.
