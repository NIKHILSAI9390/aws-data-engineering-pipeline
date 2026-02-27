resource "aws_cloudwatch_event_rule" "s3_upload_trigger" {
  name        = "yt-de-s3-upload-trigger"
  description = "Trigger Pipeline when new Raw stats file is uploaded"

  event_pattern = jsonencode({
    source      = ["aws.s3"]
    detail-type = ["Object Created"]
    detail = {
      bucket = {
        name = ["yt-de-bronze-dev"]
      }
      object = {
        key = [{
          prefix = "bronze/youtube/raw_statistics/"

        }]
      }
    }
  })







}


resource "aws_cloudwatch_event_target" "step_functions_target" {
  rule      = aws_cloudwatch_event_rule.s3_upload_trigger.name
  target_id = "TriggerPipeline"
  arn       = aws_sfn_state_machine.yt_pipeline.arn

  role_arn = aws_iam_role.eventbridge_role.arn
}