# VR Data Processing with dbt
This repository contains Python scripts for processing and storing train-related data from the Finnish railway system (VR) using dbt (data build tool). The scripts are organized into a dbt project with separate files for data collection and data loading.

## Installation

### Prerequisites

- Python 3.x
- [Virtualenv](https://virtualenv.pypa.io/en/latest/)
- Required Python packages (install with `pip install -r requirements_vr.txt`):
  - dbt-duckdb==1.7.*
  - duckdb==0.9.*
  - ipykernel
  - polars==0.19.*
  - pyarrow==14.0.*
  - requests

### Set Up a Virtual Environment

1. Open a terminal and navigate to the project directory.

2. Create a virtual environment:

   ```bash
   python -m venv venv
   ```
3. Activate the virtual environment:

    ```bash
    .\venv\Scripts\activate
    ```

### Clone the Repository:

_Lisää tähän omasta reposta tiedot (klooni tehtäväreposta)_

## Data Collection with dbt: data_collecting.py

### Description
The src/data_collecting.py script fetches live train data from the Digitraffic API and saves individual train data to separate JSON files. This script is designed to be used as a dbt source.

### Usage

Open a terminal and navigate to the dbt_vr -project directory.

```bash
cd dbt_vr
```


**Run the script:**

```bash
python ../src/data_collecting.py
```

The script will fetch train data from the specified API endpoint and save individual train data to a folder named with the current date in the individual_trains directory.
_Note_ data is currently feched 1.-30.12.2023, change the dates from _data_collecting.py_ if needed. 


## Data Loading with dbt: data_load.py

### Description

The src/data_load.py script processes the individual train data saved by the data collection script, using the Polars and DuckDB libraries. It defines a schema for the data and stores it in a DuckDB database. In this case, there are only 3 days worth of data in the database (for demo -purposes only). Rest of the data can be found in _data_vr/datalake/bronze/uusidata_.

### Usage
Open a terminal and navigate to the project directory.

**Run the script:**

```bash
python src/data_load.py
```

The script will read individual train data from JSON files, process it according to the defined schema, and store it in a DuckDB database.

## dbt Commands
To run the dbt transformations and models, use the following bash-commands in _dbt_vr_ -project -file:

```bash
# Run the dbt transformations
dbt run

# Generate documentation
dbt docs generate

# Serve the documentation
dbt docs serve
```

## Bronze Level Data Processing
To process raw train data at the bronze level, the following scripts are used:

1. **Data Transformation and loading (method b):** `../src/data_processing_vr/data_load.py`

Collects raw data from JSON files and transforms it into a dbt source called _bronze_load_b_.

2. **Data Transformation and loading (method a):** `models/bronze/bronze_load.sql` and `models/bronze/_dbt_vr_Bronze__models.yml`

Collects raw data from JSON files and transforms it into a dbt source called _bronze_load_

## Silver Level Data Processing
To process data at the silver level: 
`models/silver/d_train.sql` and `models/silver/f_stop.sql`

**method b, for transforming the data to silver -level**

This script is not currently working
_`src/playground_vr/sql_kopiot/silver_load.py`_


## Gold Level Data Processing
To process data at the gold level:
`models/gold/hki_stops.sql`

Where the d_train and f_stop-datas are combined and filtered. 



## Data Analyse
`analyse_hki_stops.ipynb` is a Jupiter notebook - where you can see how the data is distributed in terms of days and times. 



