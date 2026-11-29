# 13 - Security Groups vs NACLs

**Level:** Intermediate | **Time:** ~30 min | **Cost:** a few cents at most if you clean up straight away (a `t3.micro` and its public IPv4 address bill while they exist; estimate, not checked against a bill) | **Region:** `ap-southeast-2` (Sydney)

**Not left running:** everything was deleted after testing ([`cleanup-output.txt`](cleanup-output.txt)).

## What you'll build
One small web server in its own VPC. You change one firewall rule at a time and see whether the page can still be reached.

## Architecture
See [architecture.md](architecture.md).

## The difference in one table
| | Security group | Network ACL (NACL) |
|---|---|---|
| Applies to | A network interface (here, the server's) | A subnet |
| Rules | Allow only | Allow and deny |
| Replies | **Stateful:** replies to allowed traffic are let through automatically | **Stateless:** replies need their own rule |
| Order | All rules are considered together | Lowest number first; the first match wins |
| New custom one (as created by the API) | No inbound rules; allows all outbound | Denies everything in both directions |

AWS reference: [security groups](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-security-groups.html), [network ACLs](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-network-acls.html).

## Prerequisites
- AWS CLI configured with EC2 permissions, plus `curl`
- A public IPv4 address that stays the same during the test. A VPN or network that rotates addresses can make tests fail.

## Run it
```bash
cd 13-security-groups-nacls
AWS_PROFILE=lab ./scripts/deploy.sh    # the server starts billing
AWS_PROFILE=lab ./scripts/verify.sh    # seven tests
AWS_PROFILE=lab ./scripts/cleanup.sh   # delete everything
```
`deploy.sh` creates the VPC (`10.13.0.0/16`), a public subnet, an internet gateway, a route table, a security group and the server. The server has no key pair and no IAM role. Port 80 is opened **only to your own public IP**, which is looked up with `checkip.amazonaws.com`. The web server is [`src/user-data.sh`](src/user-data.sh). `verify.sh` creates the custom NACL.

## Results
All seven passed ([`verify-output.txt`](verify-output.txt)):

| # | Setup | Page |
|---|---|---|
| 1 | Default NACL; security group allows 80 in | Reachable |
| 2 | Custom NACL allows 80 in, nothing out | Blocked |
| 3 | Add NACL outbound allow for ports 1024-65535 | Reachable |
| 4 | NACL deny 80 at rule 90, allow at rule 100 | Blocked |
| 5 | Same deny moved to rule 110 | Reachable |
| 6 | NACL allows; security group inbound rule removed | Blocked |
| 7 | Inbound rule restored; **all** security group outbound rules removed | Reachable |

Tests 3 and 7 are the point of the lab: the NACL needed a rule for the reply, but the security group did not.

The final rules are in [`rules-output.txt`](rules-output.txt), with the IP address replaced.

## Look at it in the console
This lab was built and tested with the CLI. It has no screenshots, and these console paths were not walked through. Before cleanup: **VPC → Network ACLs → `lab-13-nacl`** (inbound and outbound rules) and **EC2 → Security Groups → `lab-13-web-sg`**.

## Clean up
See [cleanup.md](cleanup.md).

## What I learned / common errors
- **A NACL timeout often means a missing outbound rule.** The reply goes to a temporary port chosen by the client, so allowing only port 80 outbound is not enough. The right port range depends on the client.
- **A blocked connection times out.** It does not tell you which of the two firewalls dropped it, so check both.
- **Leave gaps between NACL rule numbers** (100, 110, ...) so you can insert a deny in front later.
- **Security group outbound rules still matter** for connections the server *starts*, such as downloading updates. Test 7 only shows that replies do not need one.
- **Rule changes are not instant,** so the tests retry and wait.
