# AWS Hands-On Labs

Practical AWS projects covering storage, compute, networking, databases, serverless, monitoring and infrastructure as code. Each lab marked **Done** was built in a real AWS account and has a written guide and cleanup instructions. Most include console screenshots, and many include scripts and saved test output. **Planned** labs are not started.

## Highlights

| Lab | What it shows |
|---|---|
| [GitHub Actions → AWS via OIDC](29-github-actions-oidc/README.md) | Deployment with no stored AWS keys, limited to one branch; tested that another branch is refused |
| [Terraform VPC + EC2](28-terraform-vpc-ec2/README.md) | Plan, apply, drift detection and destroy, with a deletion check |
| [Security groups vs NACLs](13-security-groups-nacls/README.md) | Seven scripted tests of stateful and stateless filtering and rule order, then cleanup with a deletion check |
| [S3 upload → Lambda → DynamoDB](17-s3-lambda-dynamodb/README.md) | Event-driven pipeline with a least-privilege role and a repeat-upload test |
| [CloudFormation stack](27-cloudformation-stack/README.md) | Change sets, updates and drift detection |
| [CloudWatch dashboard and alarms](25-cloudwatch-dashboard-alarms/README.md) | A dashboard, plus an alarm test showing ALARM and then OK |

**Live demos** (all responded on 30 November 2026; they may be taken down later to control costs):
[HTTPS site on CloudFront](https://d23hiuudbdw9h9.cloudfront.net/) ([lab 06](06-cloudfront-s3/README.md)) ·
[REST API](https://rdsu03czfa.execute-api.ap-southeast-2.amazonaws.com/prod/hello?name=Visitor) ([lab 10](10-lambda-api-gateway/README.md)) ·
[S3 static website](http://lab-04-static-site-c1f231.s3-website-ap-southeast-2.amazonaws.com) ([lab 04](04-s3-static-website/README.md))

> Region used: `ap-southeast-2` (Sydney). All resources are prefixed `lab-` and tagged `Project=aws-hands-on-labs`.

## How to use this repo

Lab folders follow the layout below; not every lab needs every part.

```
NN-lab-name/
├── README.md        # step-by-step guide (console + CLI)
├── architecture.md  # diagram
├── screenshots/     # numbered console screenshots
├── scripts/         # deploy, verify, cleanup, if any
├── iac/             # CloudFormation, if any
├── src/             # code, if any
└── cleanup.md       # delete everything, avoid charges
```

Start from [`_template/`](_template/README.md) to add a lab.

## Labs

| # | Track | Lab | Services | Level | Status |
|---|---|---|---|---|---|
| 01 | Foundations | [Secure a new account (MFA, budget alarm)](01-secure-account/README.md) | IAM, Budgets | Beginner | Audit only: fixes not applied |
| 02 | Foundations | IAM users, groups, roles, least-privilege | IAM | Beginner | Planned (blocked: the account's organization policy denies creating IAM groups) |
| 03 | Foundations | AWS CLI setup | CLI, STS | Beginner | Planned |
| 04 | Storage | [S3 static website](04-s3-static-website/README.md) | S3 | Beginner | Done |
| 05 | Storage | [S3 versioning and lifecycle rules](05-s3-versioning-lifecycle/README.md) | S3 | Beginner | Done |
| 06 | Storage | [CloudFront in front of S3](06-cloudfront-s3/README.md) | CloudFront, S3 | Beginner | Done |
| 07 | Compute | [EC2 web server](07-ec2-web-server/README.md) | EC2 | Beginner | Done |
| 08 | Compute | ALB + Auto Scaling | ELB, ASG | Intermediate | Planned |
| 09 | Compute | [Lambda function](09-lambda-function/README.md) | Lambda, IAM | Beginner | Done |
| 10 | Compute | [Lambda + API Gateway REST API](10-lambda-api-gateway/README.md) | Lambda, API Gateway | Beginner | Done |
| 11 | Compute | Container on ECS Fargate | ECS, ECR | Intermediate | Planned |
| 12 | Networking | [Custom VPC](12-custom-vpc/README.md) | VPC | Intermediate | Done |
| 13 | Networking | [Security groups vs NACLs](13-security-groups-nacls/README.md) | VPC, EC2 | Intermediate | Done (no screenshots) |
| 14 | Networking | Route 53 custom domain | Route 53 | Intermediate | Planned |
| 15 | Databases | RDS in a private subnet | RDS | Intermediate | Planned |
| 16 | Databases | [DynamoDB CRUD with Python](16-dynamodb-crud/README.md) | DynamoDB | Beginner | Done |
| 17 | Serverless | [S3 upload → Lambda → DynamoDB](17-s3-lambda-dynamodb/README.md) | S3, Lambda, DynamoDB | Intermediate | Done |
| 18 | Serverless | [SNS to SQS fan-out with filtering and DLQ](18-sqs-sns-fanout/README.md) | SQS, SNS | Intermediate | Done |
| 19 | Serverless | [Scheduled job with EventBridge and Lambda](19-eventbridge-scheduled-lambda/README.md) | EventBridge, Lambda | Beginner | Done |
| 20 | Serverless | [Step Functions workflow](20-step-functions/README.md) | Step Functions | Intermediate | Done |
| 21 | Security | KMS encryption | KMS | Intermediate | Planned |
| 22 | Security | Secrets Manager with Lambda | Secrets Manager | Intermediate | Planned |
| 23 | Security | WAF | WAF | Intermediate | Planned |
| 24 | Security | GuardDuty + CloudTrail | GuardDuty, CloudTrail | Intermediate | Planned |
| 25 | Monitoring | [CloudWatch dashboard and alarms](25-cloudwatch-dashboard-alarms/README.md) | CloudWatch | Beginner | Done |
| 26 | Monitoring | [Logs Insights queries](26-logs-insights/README.md) | CloudWatch Logs | Intermediate | Done |
| 27 | IaC / CI-CD | [CloudFormation stack](27-cloudformation-stack/README.md) | CloudFormation | Intermediate | Done |
| 28 | IaC / CI-CD | [Terraform VPC + EC2](28-terraform-vpc-ec2/README.md) | Terraform, VPC, EC2 | Intermediate | Done |
| 29 | IaC / CI-CD | [GitHub Actions → AWS via OIDC](29-github-actions-oidc/README.md) | IAM, GitHub Actions | Intermediate | Done |
| 30 | IaC / CI-CD | CodePipeline | CodePipeline | Intermediate | Planned |
| 31 | AI | Bedrock chatbot | Bedrock | Intermediate | Planned |
| 32 | Capstone | Three-tier app | Many | Advanced | Planned |

## Ground rules

- No secrets, keys, or account IDs committed. Screenshots are redacted.
- Every completed lab documents how to delete its resources. Some are left running as demos; each lab's README says what was live when it was written.
- Cost for each lab is stated at the top of its README.
