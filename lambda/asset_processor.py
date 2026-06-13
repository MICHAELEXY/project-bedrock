import json
import urllib.parse
import logging

logger = logging.getLogger()
logger.setLevel(logging.INFO)

def lambda_handler(event, context):
    """
    Triggered by S3 when a file is uploaded to the assets bucket.
    Logs the filename to CloudWatch Logs.
    """
    for record in event['Records']:
        bucket = record['s3']['bucket']['name']
        # S3 URL-encodes filenames with spaces; decode them back to readable form
        key = urllib.parse.unquote_plus(record['s3']['object']['key'])
        logger.info(f"Image received: {key}")
        logger.info(f"Bucket: {bucket}")

    return {
        'statusCode': 200,
        'body': json.dumps('File processed successfully')
    }
