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
```
cd dbt_vr
```


**Run the script:**

```
python ../src/data_collecting.py
```

The script will fetch live train data from the specified API endpoint and save individual train data to a folder named with the current date in the individual_trains directory.


## Data Loading with dbt: data_load.py

### Description
The src/data_load.py script processes the individual train data saved by the data collection script using the Polars and DuckDB libraries. It defines a schema for the data and stores it in a DuckDB database. This script is designed to be used as a dbt model.

### Usage
Open a terminal and navigate to the project directory.

**Run the script:**

```
python src/data_load.py
```

The script will read individual train data from JSON files, process it according to the defined schema, and store it in a DuckDB database.

## dbt Commands
To run the dbt transformations and models, use the following commands:

```
# Run the dbt transformations
dbt run

# Generate documentation
dbt docs generate

# Serve the documentation
dbt docs serve
```

