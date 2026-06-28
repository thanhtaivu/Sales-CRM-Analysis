from pathlib import Path

from dotenv import load_dotenv


def load_project_env() -> None:
    load_dotenv(dotenv_path=Path(".env"), override=False)

