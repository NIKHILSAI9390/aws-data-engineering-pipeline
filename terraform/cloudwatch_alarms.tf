

resource "aws_cloudwatch_metric_alarm" "glue_job_failure" {
  alarm_name          = "yt-de-glue-job-failure"
  namespace           = "Aws/Glue"
  metric_name         = "Failed"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"


  dimensions = {
    JobName = "yt-de-rawstats-to-silver"
  }

  alarm_actions = [aws_sns_topic.pipeline_alerts.arn]
}




resource "aws_cloudwatch_metric_alarm" "stepfn_failure" {
  alarm_name          = "yt-de-stepfn-failure"
  namespace           = "Aws/States"
  metric_name         = "ExecutionFailed"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"


  dimensions = {
    StateMachineArn = aws_sfn_state_machine.yt_pipeline.arn
  }

  alarm_actions = [aws_sns_topic.pipeline_alerts.arn]
}




resource "aws_cloudwatch_metric_alarm" "lambda_error_alarm" {
  alarm_name          = "yt-de-lambda-error"
  namespace           = "Aws/Lambda"
  metric_name         = "Errors"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"


  dimensions = {
    StateMachineArn = aws_lambda_function.reference_lambda.function_name
  }

  alarm_actions = [aws_sns_topic.pipeline_alerts.arn]
}



resource "aws_cloudwatch_metric_alarm" "glue_dpu_alarm" {
  alarm_name          = "yt-de-glue-dpu-usage"
  namespace           = "Aws/Glue"
  metric_name         = "DPUSeconds"
  statistic           = "Sum"
  period              = 3600
  evaluation_periods  = 1
  threshold           = 10000
  comparison_operator = "GreaterThanThreshold"




  alarm_actions = [aws_sns_topic.pipeline_alerts.arn]
}



