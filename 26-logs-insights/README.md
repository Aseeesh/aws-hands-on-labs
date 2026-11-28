# 26 - CloudWatch Logs Insights Queries

**Level:** Intermediate | **Time:** ~20 min | **Cost:** about $0 here (billed by data scanned; each query in the saved run scanned about 156 KB) | **Region:** `ap-southeast-2` (Sydney)

**Creates no AWS resources.** It queries the logs from labs [09](../09-lambda-function/README.md), [10](../10-lambda-api-gateway/README.md), [17](../17-s3-lambda-dynamodb/README.md) and [19](../19-eventbridge-scheduled-lambda/README.md).

## What you'll build
A small set of reusable queries that answer: any errors? how fast are my functions? how often do they cold start? did the scheduled job run on time?

## Prerequisites
AWS CLI configured, `python3`, and the four log groups listed in [`scripts/run-queries.sh`](scripts/run-queries.sh). If you've deleted one of those labs, remove its log group from the script.

## Queries
| File | Question |
|---|---|
| [01-recent-errors](queries/01-recent-errors.txt) | Do any messages mention errors, exceptions or timeouts? |
| [02-performance](queries/02-performance.txt) | Invocations, average and p95 duration, peak memory |
| [03-cold-starts](queries/03-cold-starts.txt) | How many invocations were cold starts? |
| [04-runs-per-hour](queries/04-runs-per-hour.txt) | Is the 5-minute job running 12 times an hour? |
| [05-json-fields](queries/05-json-fields.txt) | What did lab 17 save? |

## Run them
- **Console:** CloudWatch → Logs Insights → select the log groups → set the time range → paste a query → **Run query**
- **CLI:** `AWS_PROFILE=lab ./scripts/run-queries.sh` (last 24 hours; `HOURS=48` for longer)

## Results from the saved run
Full output: [`verify-output.txt`](verify-output.txt), with account IDs redacted. These are a snapshot of the previous 24 hours.

| Function | Invocations | Avg / p95 duration | Peak memory | Cold starts (avg init) |
|---|---|---|---|---|
| lab-19-heartbeat | 288 | 30 ms / 66 ms | 32 MB | 14 (78 ms) |
| lab-17-processor | 3 | 444 ms / 535 ms | 96 MB | 2 (511 ms) |

Three samples are too few to draw performance conclusions about lab 17. Labs 09 and 10 returned no invocation records in this window. The error search matched nothing, so it hasn't yet been tested against a real error.

## In the console
The console may open this as **Log Analytics**, which combines Logs Insights with other tools. This runs-per-hour query matched 288 records over one day. It searched all Standard log groups, and its `filter job` line limited the results to the heartbeat. The first and last hours are partial. Account name and ID are redacted.

![Heartbeat runs per hour](screenshots/01-runs-per-hour.png)

## Verify it works
- [ ] 288 heartbeat runs in 24 hours matches one every 5 minutes
- [ ] The three lab 17 rows match its three uploads under `uploads/` (this ages out of the 24-hour window)

## Clean up
Nothing to delete.

## What I learned / common errors
- **JSON log lines become fields** such as `job` and `saved.size_bytes`, with no parsing step.
- **`REPORT` lines give performance data** through `@duration`, `@maxMemoryUsed` and `@initDuration`.
- **The first and last hour can be partial,** so a count below 12 there doesn't necessarily mean a missed run.
- **Narrow the time range and log groups** to scan less data.
- **These log groups had no retention period set,** so logs are kept until deleted. Consider setting one.
