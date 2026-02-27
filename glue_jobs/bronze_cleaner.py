import sys
from awsglue.context import GlueContext
from awsglue.utils import getResolvedOptions
from awsglue.job import Job
from pyspark.context import SparkContext
from pyspark.sql.functions import lit

args = getResolvedOptions(sys.argv, ["JOB_NAME"])

sc = SparkContext()
glueContext = GlueContext(sc)
spark = glueContext.spark_session
job = Job(glueContext)
job.init(args["JOB_NAME"], args)

regions = ["us","jp","ru","ca","de","fr","gb","in","kr","mx"]  # adjust if needed

df_list = []

for r in regions:
    temp_df = spark.read \
        .option("header","true") \
        .option("multiLine","true") \
        .option("quote", '"') \
        .option("escape", '"') \
        .option("mode","PERMISSIVE") \
        .csv(f"s3://yt-de-bronze-dev/bronze/youtube/raw_statistics/region={r}/") \
        .withColumn("region", lit(r))
    
    df_list.append(temp_df)

df = df_list[0]
for d in df_list[1:]:
    df = df.unionByName(d)

df.write \
    .mode("overwrite") \
    .partitionBy("region") \
    .parquet("s3://yt-de-bronze-dev/bronze_clean/youtube/raw_statistics/")

job.commit()