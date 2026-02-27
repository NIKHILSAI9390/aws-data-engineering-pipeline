data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

# Zip the lambda code automatically
data "archive_file" "producer_zip" {
  type        = "zip"
  source_file = "${path.module}/../lambda/producer_lambda.py"
  output_path = "${path.module}/producer.zip"
}

resource "aws_iam_role" "producer_lambda_role" {
  name = "yt-de-producer-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow",
      Action    = "sts:AssumeRole",
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "producer_lambda_policy" {
  name = "yt-de-producer-lambda-policy"
  role = aws_iam_role.producer_lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      # write to Kinesis
      {
        Effect = "Allow",
        Action = [
          "kinesis:PutRecord",
          "kinesis:PutRecords",
          "kinesis:DescribeStream",
          "kinesis:DescribeStreamSummary"
        ],
        Resource = aws_kinesis_stream.yt_stream.arn
      },
      # logs
      {
        Effect = "Allow",
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        Resource = "*"
      }
    ]
  })
}

resource "aws_lambda_function" "producer" {
  function_name = "yt-de-producer"
  role          = aws_iam_role.producer_lambda_role.arn
  handler       = "producer_lambda.handler"
  runtime       = "python3.12"

  filename         = data.archive_file.producer_zip.output_path
  source_code_hash = data.archive_file.producer_zip.output_base64sha256

  timeout     = 60
  memory_size = 256

  environment {
    variables = {
      STREAM_NAME            = aws_kinesis_stream.yt_stream.name
      RECORDS_PER_INVOCATION = "5000"
    }
  }
}