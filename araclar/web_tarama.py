import os
import runpy
import sys
from pathlib import Path

kok = Path(os.environ.get("YZ_ARACLAR", Path.home() / ".yz-araclar"))
sys.path.insert(0, str(kok))
runpy.run_path(str(kok / "web_tarama.py"), run_name="__main__")
