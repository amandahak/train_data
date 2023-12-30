# Junatiedot päivämäärittäin

import requests
import json
from datetime import datetime, timedelta
import os

#datan tallentaminen (kansio päivämäärän mukaan, jsonit junittain)
def save_individual_train_data(data, output_folder, date):
    os.makedirs(output_folder, exist_ok=True)

    for train in data:
        try:
            train_number = train.get("trainNumber", "unknown")
            filename = os.path.join(output_folder, f"train_{train_number}_{date}.json")

            with open(filename, 'w') as f:
                print(f'Saving to: {filename}')
                json.dump(train, f)
                print(f"Train data for train {train_number} saved successfully.")
        except Exception as e:
            print(f'Error saving data for train {train_number}: {e}')

def main():
    base_url = "https://rata.digitraffic.fi/api/v1"
    
    # määritä alku- ja loppupäivämäärät noudettavalle 'train' datalle
    start_date = datetime(2023, 12, 1)
    end_date = datetime(2023, 12, 30)
    delta = timedelta(days=1)

    while start_date <= end_date:
        date_str = start_date.strftime("%Y-%m-%d")
        endpoint = f"/trains/{date_str}"

        # Fetch data
        response = requests.get(base_url + endpoint)
        bronze_data = response.json()
        print(f"Received data for {date_str}: {bronze_data}")

        # luodaan kansiot
        output_folder = f'../../data_vr/datalake/bronze/individual_trains/{date_str}'

        # tallennetaan funktiolla
        save_individual_train_data(bronze_data, output_folder, date_str)

        # seuraavan päivän käsittelyyn
        start_date += delta

if __name__ == "__main__":
    main()
