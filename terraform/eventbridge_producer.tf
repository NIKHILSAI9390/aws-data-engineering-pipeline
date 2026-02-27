resource "aws_cloudwatch_event_rule" "producer_every_minute" {
  name                = "yt-de-producer-every-minute"
  schedule_expression = "rate(1 minute)"
}

resource "aws_cloudwatch_event_target" "producer_target" {
  rule = aws_cloudwatch_event_rule.producer_every_minute.name
  arn  = aws_lambda_function.producer.arn
}

resource "aws_lambda_permission" "allow_eventbridge_invoke_producer" {
  statement_id  = "AlloweventBridgeInvokeProducer"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.producer.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.producer_every_minute.arn
}
