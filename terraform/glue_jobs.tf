resource "aws_glue_job" "bronze_cleaner" {
  name     = "yt-de-bronze-cleaner"
  role_arn = aws_iam_role.glue_role.arn


  glue_version      = "4.0"
  number_of_workers = 2
  worker_type       = "G.1X"

  command {
    script_location = "s3://yt-de-bronze-dev/scripts/bronze_cleaner.py"
    python_version  = "3"

  }

  default_arguments = {
    "--job-bookmark-option" = "job-bookmark-enable"
    "--enable-metrics"      = "true"

  }

  execution_property {
    max_concurrent_runs = 1
  }
}

resource "aws_glue_job" "rawstats_to_silver" {
  name     = "yt-de-rawstats-to-silver"
  role_arn = aws_iam_role.glue_role.arn

  glue_version      = "4.0"
  number_of_workers = 2
  worker_type       = "G.1X"

  command {
    script_location = "s3://yt-de-bronze-dev/scripts/raw_stats_to_silver.py"
    python_version  = "3"

  }
  default_arguments = {
    "--job-bookmark-option" = "job-bookmark-enable"
    "--enable-metrics"      = "true"
  }
  execution_property {
    max_concurrent_runs = 1
  }
}

resource "aws_glue_job" "gold_job" {
  name     = "yt-de-gold-job"
  role_arn = aws_iam_role.glue_role.arn


  glue_version      = "4.0"
  number_of_workers = 2
  worker_type       = "G.1X"
  command {
    script_location = "s3://yt-de-bronze-dev/scripts/gold_job.py"
  }
  default_arguments = {
    "--job-bookmark-option" = "job-bookmark-enable"
    "--enable-metrics"      = "true"
  }
  execution_property {
    max_concurrent_runs = 1
  }



}