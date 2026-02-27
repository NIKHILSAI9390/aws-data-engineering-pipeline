import os, json, base64, random, time
import boto3
from datetime import datetime, timezone

kinesis = boto3.client("kinesis")

STREAM_NAME = os.environ["STREAM_NAME"]
RECORDS_PER_INVOCATION = int(os.environ.get("RECORDS_PER_INVOCATION", "5000"))
BATCH_SIZE = 500  # Kinesis PutRecords max

REGIONS = ["us", "gb", "de", "fr", "in", "jp", "kr", "mx", "ca", "ru"]
CATEGORIES = [1, 2, 10, 15, 17, 19, 20, 22, 23, 24, 25, 26, 27, 28]

def rand_video_id():
    alphabet = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_"
    return "".join(random.choice(alphabet) for _ in range(11))

def make_event(i: int):
    video_id = rand_video_id()
    region = random.choice(REGIONS)
    category_id = random.choice(CATEGORIES)

    views = random.randint(1_000, 2_000_000)
    likes = int(views * random.uniform(0.01, 0.15))
    comment_count = int(views * random.uniform(0.001, 0.02))

    return {
        "event_time": datetime.now(timezone.utc).isoformat(),
        "video_id": video_id,
        "region": region,
        "category_id": category_id,
        "views": views,
        "likes": likes,
        "dislikes": 0,
        "comment_count": comment_count,
        "source": "lambda-producer",
        "batch_id": f"{int(time.time())}",
    }

def handler(event, context):
    total = RECORDS_PER_INVOCATION
    sent = 0
    failures = 0

    # PutRecords requires bytes; we store JSON lines
    for start in range(0, total, BATCH_SIZE):
        chunk = []
        for i in range(start, min(start + BATCH_SIZE, total)):
            payload = json.dumps(make_event(i)).encode("utf-8")
            chunk.append({
                "Data": payload,
                "PartitionKey": payload[:11].decode("utf-8", errors="ignore") or "pk"
            })

        resp = kinesis.put_records(StreamName=STREAM_NAME, Records=chunk)
        sent += len(chunk)
        failures += resp.get("FailedRecordCount", 0)

    return {
        "status": "ok",
        "stream": STREAM_NAME,
        "records_attempted": total,
        "records_sent": sent,
        "failed_records": failures
    }