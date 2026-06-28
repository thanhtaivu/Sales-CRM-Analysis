import numpy as np
import pandas as pd


def normalize_text(value):
    if pd.isna(value):
        return np.nan
    text = str(value).strip()
    return np.nan if text == "" else text


def parse_date(value):
    if pd.isna(value):
        return np.nan
    parsed = pd.to_datetime(value, errors="coerce", utc=False)
    if pd.isna(parsed):
        return np.nan
    return parsed.date()


def parse_bool(value):
    if pd.isna(value):
        return True
    if isinstance(value, bool):
        return value
    text = str(value).strip().lower()
    if text in {"true", "t", "1", "yes", "y"}:
        return True
    if text in {"false", "f", "0", "no", "n"}:
        return False
    return True


def parse_int(value):
    if pd.isna(value) or str(value).strip() == "":
        return np.nan
    numeric = pd.to_numeric(value, errors="coerce")
    return np.nan if pd.isna(numeric) else int(numeric)


def parse_float(value):
    if pd.isna(value) or str(value).strip() == "":
        return np.nan
    numeric = pd.to_numeric(value, errors="coerce")
    return np.nan if pd.isna(numeric) else float(numeric)


def clean_dataframe(table: str, df: pd.DataFrame) -> pd.DataFrame:
    cleaned = df.copy()
    cleaned.columns = [str(column).strip().lower() for column in cleaned.columns]
    cleaned = cleaned.dropna(how="all")
    cleaned = cleaned.drop_duplicates()
    cleaned = cleaned.replace(r"^\s*$", np.nan, regex=True)

    for column in cleaned.columns:
        if cleaned[column].dtype == "object":
            cleaned[column] = cleaned[column].map(normalize_text)

    if table == "account":
        for column in ["name", "account_number", "type", "industry", "billing_city", "billing_state", "billing_country"]:
            if column in cleaned.columns:
                cleaned[column] = cleaned[column].map(normalize_text)
        if "created_date" in cleaned.columns:
            cleaned["created_date"] = cleaned["created_date"].map(parse_date)
        if "annual_revenue" in cleaned.columns:
            cleaned["annual_revenue"] = cleaned["annual_revenue"].map(parse_float)
        if "employee_count" in cleaned.columns:
            cleaned["employee_count"] = cleaned["employee_count"].map(parse_int)
        if "is_active" in cleaned.columns:
            cleaned["is_active"] = cleaned["is_active"].map(parse_bool)
    else:
        if "created_date" in cleaned.columns:
            cleaned["created_date"] = cleaned["created_date"].map(parse_date)

    return cleaned
