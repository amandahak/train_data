#Funktiot datan tauluun viemiseksi (data_load.py)

import polars as pl
import duckdb
from pathlib import Path

def create_schema():
  SCHEMA = {
    "trainNumber": pl.Int32,
    "departureDate": pl.Utf8,
    "operatorUICCode": pl.Int32,
    "operatorShortCode": pl.Utf8,
    "trainType": pl.Utf8,
    "trainCategory": pl.Utf8,
    "commuterLineID": pl.Utf8,
    "runningCurrently": pl.Boolean,
    "cancelled": pl.Boolean,
    "deleted": pl.Boolean,
    "version": pl.Int64,
    "timetableType": pl.Utf8,
    "timetableAcceptanceDate": pl.Utf8,
    "timeTableRows": pl.List(
        pl.Struct({
            "stationShortCode": pl.Utf8,
            "stationUICCode": pl.Int32,
            "countryCode": pl.Utf8,
            "type": pl.Utf8,
            "trainStopping": pl.Boolean,
            "commercialStop": pl.Boolean,
            "commercialTrack": pl.Utf8,
            "cancelled": pl.Boolean,
            "scheduledTime": pl.Utf8,
            "liveEstimateTime": pl.Utf8,
            "estimateSource": pl.Utf8,
            "unknownDelay": pl.Boolean,
            "actualTime": pl.Utf8,
            "differenceInMinutes": pl.Int32,
            "causes": pl.List(
                pl.Struct({
                    "passengerTerm": 
                        pl.Struct({
                            "fi": pl.Utf8,
                            "en": pl.Utf8,
                            "sv": pl.Utf8,
                        }),
                    "categoryCode": pl.Utf8,
                    "categoryName": pl.Utf8,
                    "validFrom": pl.Utf8,
                    "validTo": pl.Utf8,
                    "id": pl.Int32,
                    "detailedCategoryCode": pl.Utf8,
                    "detailedCategoryName": pl.Utf8,
                    "thirdCategoryCode": pl.Utf8,
                    "thirdCategoryName": pl.Utf8,                    
                    "description": pl.Utf8,
                    "thirdCategoryCodeId": pl.Int32,                   
                    "categoryCodeId": pl.Int32, 
                    "detailedCategoryCodeId": pl.Int32,                     
                }),
            ),
            "trainNumber": pl.Int32,
            "trainReady": pl.Struct({
                "source": pl.Utf8,
                "accepted": pl.Boolean,
                "timestamp": pl.Utf8,
            }),
        })
    ),
  }
  return SCHEMA


def json_files_to_pl():
    staging_tool_path = Path().absolute().parent.parent / "data_vr" / "datalake" / "bronze" / "individual_trains"
    vr_full_load_jsons = list(staging_tool_path.glob("*/*.json"))
    polars_df = pl.DataFrame()

    for i in range(0, len(vr_full_load_jsons)):
        row = pl.read_json(vr_full_load_jsons[i], schema=create_schema())
        polars_df.vstack(row, in_place=True)
    return polars_df

def write_data():

    duckdb_path = Path().absolute().parent.parent  / "data_vr" / "warehouse" / "example.duckdb"
     # Luo yhteys DuckDB-tietokantaan
    conn = duckdb.connect(database=str(duckdb_path), read_only=False)

    # Kirjoita polars_df tietokantaan
    polars_df = json_files_to_pl()

    conn.sql("""
    CREATE SCHEMA IF NOT EXISTS medallion_bronze;

    CREATE OR REPLACE TABLE example.medallion_bronze.bronze_load_b AS (
        
        WITH data AS (
        SELECT
            md5(
            trainNumber || departureDate || operatorUICCode  
            ) as train_sk, -- Surrogate Key
            *
        FROM polars_df
        )

        SELECT * FROM data
    );
    """)

    print(conn.sql("SELECT * FROM medallion_bronze.bronze_load_b"))
    
    conn.close()

if __name__ == "__main__":
 
# Kirjoitetaan data tietokantaan Bronzelle
    write_data()