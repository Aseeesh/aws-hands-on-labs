# Cleanup - Lab 27

**This deletes the bucket and the table, including any table data.** If the bucket holds objects or old versions, deletion fails until you remove them. The table may already be gone when that happens.

```bash
AWS_PROFILE=lab ./scripts/cleanup.sh
```

Verify:
```bash
aws cloudformation describe-stacks --stack-name lab-27-stack   # "does not exist"
```
