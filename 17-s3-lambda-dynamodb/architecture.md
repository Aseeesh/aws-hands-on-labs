# Architecture - Lab 17

```
 upload ──▶ S3 lab-17-uploads-*  ──ObjectCreated (uploads/ only)──▶ Lambda lab-17-processor
            (private)           ◀──────── HeadObject ─────────────         │            │
                                                                       PutItem        logs
                                                                           ▼            ▼
                                                        DynamoDB lab-17-file-metadata  CloudWatch Logs
```

The Lambda role can only read `uploads/*`, put items in this one table, and write logs.
