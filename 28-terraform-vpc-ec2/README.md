# 28 - Terraform VPC + EC2

**Level:** Intermediate | **Time:** ~30 min | **Cost:** a few cents at most if destroyed straight away (a `t3.micro` and its public IPv4 address bill while they exist; estimate, not checked against a bill) | **Region:** `ap-southeast-2` (Sydney)

**Not left running:** all 8 resources were destroyed after testing ([`cleanup-output.txt`](cleanup-output.txt)).

## What you'll build
A VPC with one small web server, defined entirely in Terraform. You preview it, create it, change something by hand, and watch Terraform detect and reverse the change.

## Architecture
See [architecture.md](architecture.md).

## Files
| File | Contents |
|---|---|
| [`iac/versions.tf`](iac/versions.tf) | Terraform and AWS provider versions, region, default tags |
| [`iac/main.tf`](iac/main.tf) | The 8 resources and the image lookup |
| [`iac/variables.tf`](iac/variables.tf) | Inputs, including a check that only a single `/32` address is accepted |
| [`iac/outputs.tf`](iac/outputs.tf) | Web address and IDs |
| [`iac/.terraform.lock.hcl`](iac/.terraform.lock.hcl) | Locks the exact provider version and its checksums |
| [`src/user-data.sh`](src/user-data.sh) | Starts a small web server on first boot |

## Prerequisites
- [Terraform](https://developer.hashicorp.com/terraform/install) (tested with 1.17.2 and AWS provider 6.74.0, on an Apple silicon Mac)
- AWS CLI configured with EC2 permissions, plus `curl`
- A public IPv4 address that stays the same during the test

## Run it
```bash
cd 28-terraform-vpc-ec2
AWS_PROFILE=lab ./scripts/deploy.sh    # shows the plan and asks before applying
AWS_PROFILE=lab ./scripts/verify.sh    # four checks
AWS_PROFILE=lab ./scripts/cleanup.sh   # Terraform asks before destroying
```
If `terraform` isn't on your `PATH`, set `TF=/path/to/terraform`. The scripts look up your public IP with `checkip.amazonaws.com` and allow only that address. For an unattended run, `AUTO_APPROVE=1` skips the questions in `deploy.sh` and `cleanup.sh`; `verify.sh` applies its one-tag restore without asking.

The recorded run reviewed a plan first, then used `AUTO_APPROVE=1`, so the interactive questions weren't exercised.

## Results
The plan was `8 to add, 0 to change, 0 to destroy` ([`sample-output.txt`](sample-output.txt), shortened to the main lines). All four checks passed ([`verify-output.txt`](verify-output.txt)):

| # | Check | Result |
|---|---|---|
| 1 | The web page answers | Reachable |
| 2 | Plan again straight after creating | No changes |
| 3 | Rename the server with the AWS CLI, then plan | Terraform reports 1 change |
| 4 | Apply, then plan again | Name restored, no changes |

## Look at it in the console
This lab was built and tested from the command line and has no screenshots. These console paths were not walked through. Before cleanup: **VPC → Your VPCs → `lab-28-vpc` → Resource map**, and **EC2 → Instances → `lab-28-web`**.

## Clean up
See [cleanup.md](cleanup.md).

## What I learned / common errors
- **Plan before apply.** Saving the plan and applying that file means you get what you reviewed.
- **Terraform state is sensitive.** It can hold account IDs and other private values, so it is ignored by Git here. A team would use a protected remote backend instead of a local file.
- **Don't commit plan files** for the same reason; the script writes them to a temporary folder.
- **Terraform removes a new security group's default outbound rule** unless you declare one. Replies to web requests still work because security groups are stateful ([Lab 13](../13-security-groups-nacls/README.md)).
- **Drift detection only covers what Terraform manages.** It checks resources in its state; it won't list unrelated things created by hand.
- **`ignore_changes = [ami]`** stops a newly published image from replacing the server. The trade-off is that updating the image becomes a deliberate step.
- **Compare with CloudFormation** in [Lab 27](../27-cloudformation-stack/README.md): there AWS keeps the stack's state; here you are responsible for it.
