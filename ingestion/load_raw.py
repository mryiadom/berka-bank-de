from datetime import date
from pathlib import Path

from google.cloud import storage
from google.cloud import bigquery
from google.api_core.exceptions import PreconditionFailed

client = bigquery.Client()


BUCKET_NAME = "berka-bank-de-raw"
SOURCE = "berka"
PROJECT_ID = "berka-bank-de"
DATASET_ID = "berka_raw"
todays_date = date.today().isoformat()


def build_blob_name(table_name, file_name):
    return f"{SOURCE}/{table_name}/{todays_date}/{file_name}"


def upload_blob(source_file_name, destination_blob_name):
    """Upload one local file to the raw bucket. Fails if the object already exists."""
    storage_client = storage.Client()
    bucket = storage_client.bucket(BUCKET_NAME)
    blob = bucket.blob(destination_blob_name)
    # 0 = only create the object if it does not exist yet (never overwrite)
    blob.upload_from_filename(source_file_name, if_generation_match=0)
    print(f"File {source_file_name} uploaded to {destination_blob_name}.")

def load_to_bq(table_id, uri):
    job_config = bigquery.LoadJobConfig(
        write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE,
        source_format=bigquery.SourceFormat.CSV,
        skip_leading_rows=1,
        field_delimiter=';',
        autodetect=True
    )

    load_job = client.load_table_from_uri(
        uri, table_id, job_config=job_config
    )  # Make an API request.

    load_job.result()  # Waits for the job to complete.

    destination_table = client.get_table(table_id)
    print(f"{table_id}: {destination_table.num_rows} rows")

if __name__ == "__main__":
    for source_path in Path("data/raw").glob("*.csv"):
        
        table_name = source_path.stem

        if source_path.stem == 'order':
            table_name = 'permanent_order'
          
        blob_name = build_blob_name(table_name, file_name=source_path.name)

        try:
            upload_blob(source_path, blob_name)
        except PreconditionFailed:
            print(f"{blob_name} already exists, skipping upload")
            
        table_id = f"{PROJECT_ID}.{DATASET_ID}.{table_name}"
        #eg.berka-bank-de.berka_raw.district
        uri = f"gs://{BUCKET_NAME}/{blob_name}"
        #eg.gs://berka-bank-de-raw/berka/district/2026-12-11/district.csv
        load_to_bq(table_id, uri)
