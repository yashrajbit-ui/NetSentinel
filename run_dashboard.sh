#!/usr/bin/env bash
set -e
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r dashboard/requirements.txt
python dashboard/app.py
