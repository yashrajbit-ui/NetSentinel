$ErrorActionPreference = 'Stop'
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release
if (!(Test-Path .venv)) { py -m venv .venv }
.\.venv\Scripts\Activate.ps1
python -m pip install -r dashboard/requirements.txt
python dashboard/app.py
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\run_dashboard.ps1