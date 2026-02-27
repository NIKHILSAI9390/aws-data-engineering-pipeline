resource "aws_lambda_function" "reference_lambda" {
  function_name = "yt-de-reference-lambda"
  role          = aws_iam_role.lambda_role.arn
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.10"

  filename         = "../lambda/lambda.zip"
  source_code_hash = filebase64sha256("../lambda/lambda.zip")
  layers = [
    "arn:aws:lambda:us-east-1:336392948345:layer:AWSSDKPandas-Python310:9"
  ]
  environment {
    variables = {
      SILVER_BUCKET = aws_s3_bucket.silver.bucket
    }
  }
  memory_size = 512
  timeout     = 120
}
