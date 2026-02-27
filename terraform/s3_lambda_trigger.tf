resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.reference_lambda.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.bronze.arn

}

resource "aws_s3_bucket_notification" "bronze_notification" {
  bucket = aws_s3_bucket.bronze.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.reference_lambda.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "bronze/youtube/raw_statistics/reference/"
    filter_suffix       = ".json"
  }


  depends_on = [aws_lambda_permission.allow_s3]
}

