import calendar
import time
import requests

URL = "https://api.frankfurter.dev/v2/rates"
BASE = "czk"
QUOTES = "gbp"


def get_month_dates(year, month):
    """Return the first and last day of a month as 'YYYY-MM-DD' text."""
    last_day = calendar.monthrange(year, month)[1]
    from_date = f"{year}-{month:02d}-01"
    to_date = f"{year}-{month:02d}-{last_day:02d}"
    return from_date, to_date


def fetch_month_rates(year, month):
    """Return the daily rates for one month as a list of rows."""
    from_date, to_date = get_month_dates(year, month)
    params = {"from": from_date, "to": to_date, "base": BASE, "quotes": QUOTES}
    response = requests.get(URL, params=params, timeout=10)
    response.raise_for_status()
    return response.json()


if __name__ == "__main__":
    all_rates = []
    for month in range(1, 13):
        all_rates.extend(fetch_month_rates(2026, month))
        # time.sleep(5)
    print(len(all_rates))
