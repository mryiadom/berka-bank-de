# Week 1: Python notes (ingestion/load_raw.py)

## What the script does
For each CSV in `data/raw/`: upload it to the bucket, then load it into `berka_raw`.

- Bucket path: `berka/<table>/<load date>/<file>`
- Example blob name: `berka/district/2026-12-12/district.csv`
- Example table ID: `berka-bank-de.berka_raw.district`
- Example URI: `gs://berka-bank-de-raw/berka/district/2026-12-12/district.csv`

## Things to remember
- A function should only use what it is given as parameters (plus the fixed constants).
- A parameter is something that changes from one call to the next.
- Indentation decides what belongs to `for`, `if` and `except`.
- `glob("*.csv")` finds every CSV in a folder; `.stem` is the file name without `.csv`.
- `order` is a reserved word in SQL, so the table and folder are `permanent_order`.
  The file is still `order.csv`.
- `if_generation_match=0` means "only upload if nothing is there yet".
  `try / except PreconditionFailed` skips the upload on a re-run.
- `WRITE_TRUNCATE` replaces the table, so a re-run never duplicates rows.

## First experiment: just list the files
```python
for source_path in Path("data/raw").glob("*.csv"):
    print(source_path)
```

## Starting point: one file only
```python
source_path = Path("data/raw/district.csv")
```
