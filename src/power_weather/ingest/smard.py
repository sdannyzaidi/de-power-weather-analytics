import requests

SMARD_BASE_URL = "https://www.smard.de/app/chart_data"
SMARD_SERIES_IDS = {
    "price": 4169,
    "solar": 4068,
    "wind_onshore": 4067,
    "wind_offshore": 1225,
    "demand": 410,
}


def fetch_week_starts(series_id):
    # build the index URL: {base}/{series_id}/DE/index_hour.json
    # download it, stop if it failed
    # return the "timestamps" list
    index_url =f"{SMARD_BASE_URL}/{series_id}/DE/index_hour.json"
    
    response = requests.get(index_url, timeout=30)
    response.raise_for_status()
    
    return response.json()["timestamps"]

def fetch_hourly_values(series_id, week_start_ms):
    week_url = f"{SMARD_BASE_URL}/{series_id}/DE/{series_id}_DE_hour_{week_start_ms}.json"
    
    response = requests.get(week_url, timeout=30)
    response.raise_for_status()
    
    return response.json()["series"]

def main():
    
    for name, series_id in SMARD_SERIES_IDS.items():
        week_starts = fetch_week_starts(series_id)
        hourly_values = fetch_hourly_values(series_id, week_starts[-2])
        print(name, len(week_starts), len(hourly_values), hourly_values[0])

if __name__ == "__main__":
    main()