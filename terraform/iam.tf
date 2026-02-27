# Lambda Execution Role

resource "aws_iam_role" "lambda_role" {
  name = "yt-de-lambda-role"

  assume_role_policy = jsonencode({
    "Version" = "2012-10-17",
    "Statement" = [{

      "Effect" = "Allow",
      "Principal" = {
        Service = "lambda.amazonaws.com"
      },
      "Action" = "sts:AssumeRole"
    }]
  })
}


resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "lambda_s3" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}

resource "aws_iam_role_policy_attachment" "lambda_glue" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/AWSGlueConsoleFullAccess"
}


# Glue Execution Role 


resource "aws_iam_role" "glue_role" {
  name = "yt-de-glue-role"
  assume_role_policy = jsonencode({
    "Version" = "2012-10-17",
    "Statement" = [{

      "Effect" = "Allow",
      "Principal" = {
        Service = "glue.amazonaws.com"
      },
      "Action" = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "glue_service" {
  role       = aws_iam_role.glue_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"

}

resource "aws_iam_role_policy_attachment" "glue_s3" {
  role       = aws_iam_role.glue_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}