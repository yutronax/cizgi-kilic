import runpy
from pathlib import Path

runpy.run_path(str(Path(__file__).resolve().parents[1] / "yz-global" / "hooks" / "claude_kod_kilidi.py"), run_name="__main__")
