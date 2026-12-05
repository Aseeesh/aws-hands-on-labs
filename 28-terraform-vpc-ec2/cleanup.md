# Cleanup

```bash
AWS_PROFILE=lab ./scripts/cleanup.sh
```
Terraform lists what it will destroy and asks you to type `yes`. It works from the local state file, so **keep `iac/terraform.tfstate` until cleanup succeeds**. If you lose it, find the resources by the tag `Lab=28` and delete them by hand. Destroying can't be undone.

Verify that nothing tagged for this lab remains:
```bash
aws ec2 describe-instances --filters Name=tag:Lab,Values=28 --query 'Reservations[].Instances[].State.Name'  # empty or "terminated"
aws ec2 describe-vpcs --filters Name=tag:Lab,Values=28 --query 'Vpcs[]'        # []
aws ec2 describe-volumes --filters Name=tag:Lab,Values=28 --query 'Volumes[]'  # []
```
The recorded run and its checks are in [`cleanup-output.txt`](cleanup-output.txt).
