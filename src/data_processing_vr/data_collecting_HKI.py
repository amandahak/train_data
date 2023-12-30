#Importit

import requests
import json
from datetime import datetime
import os

# Tallentaa junien tiedot JSON-tiedostoihin
def save_individual_train_data(data, output_folder):
    os.makedirs(output_folder, exist_ok=True)

    for train in data:
        try:
            train_number = train.get("trainNumber", "unknown")
            filename = os.path.join(output_folder, f"train_{train_number}.json")

            with open(filename, 'w') as f:
                print(f'Saving to: {filename}')
                json.dump(train, f)
                print(f"Train data for train {train_number} saved successfully.")
        except Exception as e:
            print(f'Error saving data for train {train_number}: {e}')
#Pääohjelma
def load_data_from():
    # Määritä API:n perusosoite ja loppupiste
    base_url = "https://rata.digitraffic.fi/api/v1"
    endpoint = "/live-trains/station/HKI"

    # Noudetaan data
    response = requests.get(base_url + endpoint)
    bronze_data = response.json()
    print(f"Received data: {bronze_data}")

    # Luodaan kansio nykyisen päivämäärän perusteella
    today = datetime.now().strftime("%Y-%m-%d")
    output_folder = f'../../data_vr/datalake/bronze/individual_trains/{today}'

    save_individual_train_data(bronze_data, output_folder)

if __name__ == "__main__":
    load_data_from()