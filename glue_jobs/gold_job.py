import sys
from awsglue.context import GlueContext
from awsglue.utils import getResolvedOptions
from awsglue.job import Job
from pyspark.context import SparkContext
from pyspark.sql.functions import current_date, col, round

args = getResolvedOptions(sys.argv, ["JOB_NAME"])

sc = SparkContext()
glueContext = GlueContext(sc)
spark = glueContext.spark_session
job = Job(glueContext)
job.init(args["JOB_NAME"], args)

# Read Clean Raw Stats (Parquet from bronze_clean)
raw_df = glueContext.create_dynamic_frame.from_catalog(
    database="yt_de_db",
    table_name="raw_statistics_fcb43a5cbfc51390e754612f314aa110"
).toDF()

# Read Reference Parquet
ref_df = glueContext.create_dynamic_frame.from_catalog(
    database="yt_de_db",
    table_name="reference_parquet"
).toDF()
ref_df = ref_df.drop("region")
# Rename id to avoid conflict
ref_df = ref_df.withColumnRenamed("id", "ref_category_id")

# Join
gold_df = raw_df.join(
    ref_df,
    raw_df["category_id"] == ref_df["ref_category_id"],
    "left"
)

# Derived metric
gold_df = gold_df.withColumn(
    "engagement_rate",
    round((col("likes") + col("comment_count")) / col("views"), 4)
)

# Add ingestion date
gold_df = gold_df.withColumn("ingestion_date", current_date())

# Write Gold
gold_df.write \
    .mode("append") \
    .partitionBy("ingestion_date", "region") \
    .parquet("s3://yt-de-gold-dev/gold/youtube/analytics/")

job.commit()