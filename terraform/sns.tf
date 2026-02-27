resource "aws_sns_topic" "pipeline_alerts" {
  name = "yt-de-pipeline-alerts"
}

resource "aws_sns_topic_subscription" "email_subscription" {
  topic_arn = aws_sns_topic.pipeline_alerts.arn
  protocol  = "email"
  endpoint  = "nikhilsairaishetty@gmail.com"
}
