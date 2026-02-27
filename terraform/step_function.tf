resource "aws_sfn_state_machine" "yt_pipeline" {
  name     = "yt-de-pipeline"
  role_arn = aws_iam_role.step_functions_role.arn

  definition = jsonencode({
    Comment = "youtube Data Pipeline"
    StartAt = "BronzeCleaner"
    States = {
      BronzeCleaner = {
        Type     = "Task"
        Resource = "arn:aws:states:::glue:startJobRun.sync"
        Parameters = {
          JobName = "yt-de-bronze-cleaner"
        }
        Next = "RawStatsToSilver"
        Catch = [{
          ErrorEquals = ["States.ALL"]

          Next = "NotifyFailure"
        }]
      }

      RawStatsToSilver = {
        Type     = "Task"
        Resource = "arn:aws:states:::glue:startJobRun.sync"
        Parameters = {
          JobName = "yt-de-rawstats-to-silver"
        }
        Next = "GoldJob"
        Catch = [{
          ErrorEquals = ["States.ALL"]

          Next = "NotifyFailure"
        }]
      }

      GoldJob = {
        Type     = "Task"
        Resource = "arn:aws:states:::glue:startJobRun.sync"
        Parameters = {
          JobName = "yt-de-gold-job"
        }
        Next = "NotifySuccess"
        Catch = [{
          ErrorEquals = ["States.ALL"]

          Next = "NotifyFailure"
        }]

      }

      NotifySuccess = {
        Type     = "Task"
        Resource = "arn:aws:states:::sns:publish"
        Parameters = {
          TopicArn = aws_sns_topic.pipeline_alerts.arn
          Message  = "Youtube Pipepline completed Successfully"
          Subject  = "YT-DE Pipeline Success"
        }
        End = true

      }
      NotifyFailure = {
        Type     = "Task"
        Resource = "arn:aws:states:::sns:publish"
        Parameters = {
          TopicArn = aws_sns_topic.pipeline_alerts.arn
          Message  = "Youtube Pipepline failed"
          Subject  = "YT-DE Pipeline Failure"
        }
        End = true
      }



    }
  })
  logging_configuration {
    level                  = "ALL"
    include_execution_data = true
    log_destination        = "${aws_cloudwatch_log_group.stepfn_logs.arn}:*"
  }

  tracing_configuration {
    enabled = false
  }

}


resource "aws_cloudwatch_log_group" "stepfn_logs" {
  name              = "/aws/states/yt-de-pipeline"
  retention_in_days = 7
}
