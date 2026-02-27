import json
import urllib.parse
import os
import awswrangler as wr
import pandas as pd

SILVER_BUCKET=os.environ["SILVER_BUCKET"]
def lambda_handler(event,context):
    bucket=event["Records"][0]["s3"]["bucket"]["name"]
    key=urllib.parse.unquote_plus(event["Records"][0]["s3"]["object"]["key"])
    
    #readjson file
    df_raw=wr.s3.read_json(f"s3://{bucket}/{key}")
    
    #noramlize items 
    df_items=pd.json_normalize(df_raw["items"])
    
#exracting region from path
    region=key.split("region=")[1].split("/")[0]
    ingestion_date=pd.Timestamp.today().strftime("%Y-%m-%d")
    #path
    output_path = f"s3://{SILVER_BUCKET}/silver/youtube/reference_parquet/ingestion_date={ingestion_date}/region={region}/"
    
    wr.s3.to_parquet(df_items,path=output_path,dataset=True,mode="append")
    
    return {"status":"success"}

