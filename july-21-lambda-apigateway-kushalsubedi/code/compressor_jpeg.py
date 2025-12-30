import boto3
import os
from PIL import Image
import io

s3 = boto3.client("s3")


def lambda_handler(event, context):
    for record in event["Records"]:
        bucket = record["s3"]["bucket"]["name"]
        key = record["s3"]["object"]["key"]

        if not key.endswith(".jpeg") or not key.startswith("uncompressed/"):
            print("Not a JPEG or not in the uncompressed/ folder. Skipping.")
            return

        obj = s3.get_object(Bucket=bucket, Key=key)
        image_content = obj["Body"].read()

        image = Image.open(io.BytesIO(image_content))
        buffer = io.BytesIO()
        image.save(buffer, "JPEG", optimize=True, quality=70)
        buffer.seek(0)

        compressed_key = key.replace("uncompressed/", "compressed/", 1)
        s3.put_object(
            Bucket=bucket, Key=compressed_key, Body=buffer, ContentType="image/jpeg"
        )

        print(f"Compressed image saved to {compressed_key}")
