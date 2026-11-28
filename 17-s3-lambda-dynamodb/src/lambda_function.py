import json
import os
from urllib.parse import unquote_plus

import boto3

s3 = boto3.client("s3")
table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])


def lambda_handler(event, context):
    """Runs when a file lands under uploads/. Saves the file's metadata to DynamoDB."""
    saved = []
    # S3 sends a one-off "s3:TestEvent" with no Records when a notification is created.
    for record in event.get("Records", []):
        bucket = record["s3"]["bucket"]["name"]
        key = unquote_plus(record["s3"]["object"]["key"])  # keys arrive URL-encoded
        head = s3.head_object(Bucket=bucket, Key=key)
        item = {
            "object_key": key,  # partition key: a repeated event overwrites, never duplicates
            "bucket": bucket,
            "size_bytes": head["ContentLength"],
            "content_type": head.get("ContentType", "unknown"),
            "etag": head["ETag"].strip('"'),
            "uploaded_at": record["eventTime"],
        }
        table.put_item(Item=item)
        print(json.dumps({"job": "lab-17-processor", "saved": item}))
        saved.append(key)
    return {"saved": saved}
