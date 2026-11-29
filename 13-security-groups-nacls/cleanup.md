# Cleanup

```bash
AWS_PROFILE=lab ./scripts/cleanup.sh
```
It deletes only the IDs recorded in `scripts/.state`: the server (its disk is deleted with it), then the security group, subnet, custom NACL, route table, internet gateway and VPC. Termination can't be undone. If a delete fails, `.state` is kept.

Verify that nothing tagged for this lab remains:
```bash
aws ec2 describe-instances --filters Name=tag:Lab,Values=13 --query 'Reservations[].Instances[].State.Name'  # empty or "terminated"
aws ec2 describe-vpcs --filters Name=tag:Lab,Values=13 --query 'Vpcs[]'        # []
aws ec2 describe-volumes --filters Name=tag:Lab,Values=13 --query 'Volumes[]'  # []
```
The recorded run and its checks are in [`cleanup-output.txt`](cleanup-output.txt).
