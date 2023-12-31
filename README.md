# PROJECT DESCRIPTION: 
*The Data-Alustat 2023 - nadinalehtonen* -project has been implemented as part of Kajaani University of Applied Sciences' (KAMK) "Data to artificial intelligence" engineering education. The project belongs to the Data platforms course. The goal of the project is to retrieve data from the VR Rail Transport API and modify it via Bronze, Silver and Gold into a format that can be used for data visualization.


## VR Data Processing with dbt
This repository contains Python scripts for processing and storing train-related data from the Finnish railway system (VR) using dbt (data build tool). The scripts are organized into a dbt project with separate files for data collection and data loading.


## Infos: 
* Name: Data-Alustat 2023 - nadinalehtonen
* Autor(s): Lehtonen, Nadina
* Group ID: TTM22SAI
* Organization: Kajaani University of Applied Sciences (KAMK)
* Temporal coverage of target data: 2023/12/01 - 2023/12/30

## Repository contents

![Repositorys directory stucture](image.png)

## Database contents

![Tables in Database](image-1.png)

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
  - pandas
  - seaborn

### Set Up a Virtual Environment

1. Open a terminal and navigate to the projects root -directory.

2. Create a virtual environment:

   ```bash
   python -m venv venv
   ```
3. Activate the virtual environment:

    ```bash
    .\venv\Scripts\activate
    ```

4. Install requirements:

  ```bash
  pip install -r requirements_vr.txt
  ```


## Data Collection  

_src/data_processing_vr/data_collecting.py_


### Description

The _data_collecting.py_ script fetches live train data from the Digitraffic API and saves individual train data to separate JSON files in date -named files. 


### Usage

Open a terminal and navigate to the dbt_vr -project directory:

```bash
cd dbt_vr
```


**Run the script:**

```bash
python ../src/data_processing_vr/data_collecting.py
```

*_save_individual_train_data_*: 

is designed to save train data in individual JSON files. It takes a list of train data, an output folder path, and a date parameter. For each train in the provided data, the function creates a JSON file named based on the train number and date, and then saves the corresponding train data in that file. 

*_main_*:

function fetches train data for a specified date range from a REST API, organizes the data into individual folders based on dates, and saves each train's information in separate JSON files using the save_individual_train_data function. The process iterates through each date within the range, creating a folder for each date and storing the corresponding train data within the designated folders.

**_Note_ data is currently feched 1.-30.12.2023, change the dates from _data_collecting.py_ if needed.**


## Data Loading to duckdb

_src/data_processing_vr/data_load.py_

(_src/data_processing_vr/data_load.py_ if for loading more data to database, without swiping the table first)

### Description

The data_load.py script processes the individual train data saved by the data collection script, using the Polars and DuckDB libraries. It defines a schema for the data and stores it in a DuckDB database. _In this case, there are only 3 days worth of data in the database (for demo -purposes only). 

### Usage

Open a terminal and navigate to the dbt_vr -project directory:

**Run the script:**

```bash
python ../src/data_processing_vr/data_load.py
```

*_create_schema_*: 

function defines a Polars schema for the train data, specifying data types and structures for various attributes. The schema includes information about trains, timetable rows, and causes of delays, using nested structures and lists. This schema is utilized when reading JSON files into a Polars DataFrame.

*_json_files_to_pl_*: 

eads JSON files containing individual train data into a Polars DataFrame. It constructs a schema using the create_schema function and iteratively appends each JSON file's data to the DataFrame. The function assumes a specific directory structure for the JSON files within the "individual_trains" folder.

*_write_data_*: 

function writes the train data from the Polars DataFrame into a DuckDB database. It establishes a connection to the DuckDB database, creates the necessary schema, inserts data into the "bronze_load_b" table, and prints the contents of the table. The DuckDB database path is defined, and the connection is closed after writing the data. The entire process is triggered when the script is executed 


## dbt Commands
To run the dbt transformations and models (silver & gold), use the following bash-commands in _dbt_vr_ -project -file:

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

Data is extracted from the Bronze table into two different database tables

`models/silver/d_train.sql` and `models/silver/f_stop.sql`

a summary of information about stations and trains


**method b, for transforming the data to silver -level**

This script is not currently working
_`src/playground_vr/sql_kopiot/silver_load.py`_


## Gold Level Data Processing
To process data at the gold level:
`models/gold/hki_stops.sql`

Where the d_train and f_stop-datas are combined and filtered by station name 'HKI'.  

![Lineage Graph](image-2.png)


## Data Analyse
`analyse_hki_stops.ipynb` is a Jupiter notebook - where you can see how the data is distributed in terms of days and times. 
