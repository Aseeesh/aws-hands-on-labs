# Architecture

```mermaid
sequenceDiagram
  participant W as GitHub Actions job
  participant G as GitHub OIDC provider
  participant S as AWS STS
  participant B as Private S3 bucket
  W->>G: Request a signed token
  G-->>W: Token naming the repository and branch
  W->>S: AssumeRoleWithWebIdentity with the token
  S->>S: Check signature, audience and exact subject
  S-->>W: Temporary credentials (or refusal)
  W->>B: PutObject under site/
```
