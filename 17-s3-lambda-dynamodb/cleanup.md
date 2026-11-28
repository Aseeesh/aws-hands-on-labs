# Cleanup - Lab 17

**This deletes the bucket's files and the table's data.**

```bash
AWS_PROFILE=lab ./scripts/cleanup.sh
```

Verify:
```bash
aws lambda get-function --function-name lab-17-processor          # ResourceNotFoundException
aws dynamodb describe-table --table-name lab-17-file-metadata    # ResourceNotFoundException
aws iam get-role --role-name lab-17-lambda-role                  # NoSuchEntity
aws s3api list-buckets --query "Buckets[?starts_with(Name,'lab-17-')].Name"  # []
```
