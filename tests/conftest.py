import sys
from pathlib import Path

# Let the tests import app.py, config.py and file_loader.py from ../app
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "app"))
