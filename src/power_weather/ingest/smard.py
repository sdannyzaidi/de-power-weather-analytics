import requests
from db import get_connection

SMARD_BASE_URL = "https://www.smard.de/app/chart_data"
SMARD_SERIES_IDS = {
    "price": 4169,
    "solar": 4068,
    "wind_onshore": 4067,
    "wind_offshore": 1225,
    "demand": 410,
}

def save_hourly_values(conn, series_id, hourly_values):
    # build a list of rows: (series_id, timestamp, value) for each pair
    rows = [(series_id, timestamp, value) for timestamp, value in hourly_values]
    INSERT_HOULRLY_VALUES = """
        INSERT INTO raw.smard_hourly (series_id, ts_utc, value)
        VALUES (%s, to_timestamp(%s / 1000.0), %s)
        ON CONFLICT (series_id, ts_utc)
        DO UPDATE SET value = EXCLUDED.value, loaded_at = now()
    """ 
    with conn.cursor() as cur:
        cur.executemany(INSERT_HOULRLY_VALUES, rows)

def fetch_week_starts(series_id):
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
        with get_connection() as conn:
            save_hourly_values(conn, series_id, hourly_values)
        break  # stage 1: only load prices

if __name__ == "__main__":
    main()