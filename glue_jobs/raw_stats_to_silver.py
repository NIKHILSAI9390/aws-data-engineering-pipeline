import sys
from awsglue.context import GlueContext
from awsglue.utils import getResolvedOptions
from awsglue.job import Job
from pyspark.context import SparkContext
from pyspark.sql.functions import current_date, lit

args = getResolvedOptions(sys.argv, ["JOB_NAME"])

sc = SparkContext()
glueContext = GlueContext(sc)
spark = glueContext.spark_session
job = Job(glueContext)
job.init(args["JOB_NAME"], args)

# Read from Glue Catalog (Bronze CSV)
datasource = glueContext.create_dynamic_frame.from_catalog(
    database="yt_de_db",
    table_name="raw_statistics_fcb43a5cbfc51390e754612f314aa110",
    transformation_ctx="datasource"
)

df = datasource.toDF()




# Add ingestion_date
df = df.withColumn("ingestion_date", current_date())

# Write to Silver Parquet (partitioned)
df.write \
    .mode("append") \
    .partitionBy("ingestion_date", "region") \
    .parquet("s3://yt-de-silver-dev/silver/youtube/raw_statistics_parquet/")

job.commit()
