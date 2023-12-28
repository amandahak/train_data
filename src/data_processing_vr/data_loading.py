import requests
import json
from datetime import datetime

def save_bronze_data(data, filename):
    with open(filename, 'w') as f:
        json.dump(data, f)
        print(f"Bronze data for {filename} saved successfully.")

def main():
    base_url = "https://rata.digitraffic.fi/api/v1"
    endpoint = "/live-trains/station/HKI"

    # Haetaan eilisen tiedot
    response = requests.get(base_url + endpoint)
    bronze_data = response.json()

    # Luo tiedostonimi päivämäärän perusteella
    today = datetime.now().strftime("%Y-%m-%d")
    filename = f'../../data_vr/datalake/bronze/bronze_data_{today}.json'

    # Tallenna tiedosto
    save_bronze_data(bronze_data, filename)

if __name__ == "__main__":
    main()
