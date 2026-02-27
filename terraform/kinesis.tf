# NOTE:
# Kinesis Data Streams requires full AWS subscription.
# Student AWS account blocks creation (SubscriptionRequiredException).
# Architecture fully defined via Terraform for production deployment.

resource "aws_kinesis_stream" "yt_stream" {
  name             = "yt-de-stream"
  shard_count      = 2
  retention_period = 24

  shard_level_metrics = [
    "IncomingRecords",
    "OutgoingRecords",
    "IteratorAgeMilliseconds"
  ]

  tags = {
    Environment = "dev"
    Project     = "yt-de-pipeline"
  }
}