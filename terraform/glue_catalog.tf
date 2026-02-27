resource "aws_glue_catalog_database" "yt_db" {
  name = "yt_de_db"
}

resource "aws_glue_crawler" "silver_crawler" {
  name          = "yt-de-silver-crawler"
  role          = aws_iam_role.glue_role.arn
  database_name = aws_glue_catalog_database.yt_db.name

  s3_target {
    path = "s3://${aws_s3_bucket.silver.bucket}/silver/youtube/reference_parquet/"
  }

  depends_on = [
    aws_iam_role.glue_role
  ]
}