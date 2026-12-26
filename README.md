# NetSentinel

**C++17 packet analysis engine with a local network-intelligence dashboard.**

NetSentinel inspects classic Ethernet PCAP files, extracts IPv4/TCP/UDP metadata, aggregates protocol and flow statistics, and presents the results in a responsive local web dashboard. It is intended as a defensive networking, C++ systems-programming, and traffic-analysis portfolio project.

> **Important scope note:** This build analyzes offline PCAP files. Its IP/port indicators flag matching records for review; they do not block traffic, change firewall rules, or monitor a live network interface.

## Features

### C++ analysis engine
- Reads classic PCAP captures with Ethernet link-layer frames.
- Parses Ethernet, IPv4, TCP, and UDP packet metadata.
- Reports packet totals, decoded packets, parse errors, captured bytes, and protocol totals.
- Exports packet-level CSV through the `netsentinel` executable.
- Exports structured JSON analytics through `netsentinel-analyze`.
- Aggregates directional TCP/UDP five-tuple flows, packet counts, byte totals, and observed duration.
- Reports protocol distribution, packet-size buckets, and top observed hosts.

### Professional dashboard
- Dark responsive security-operations interface.
- Upload a `.pcap` / `.cap` file (up to 64 MB) for local analysis.
- Load the bundled sample capture.
- KPI cards for packets, bytes, tracked flows, and parse errors.
- Protocol distribution doughnut chart and packet-size profile.
- Top network hosts with relative activity bars.
- Flow explorer with source/destination, protocol, packets, bytes, and duration.
- Packet explorer with search and protocol filters.
- Offline IP and port indicators to highlight matching packet records.
- Export visible packet records as CSV.

## Architecture

```text
Classic Ethernet PCAP
        |
        v
   PcapReader (C++)
        |
        v
  PacketParser (C++)
        |
        +----------------------+
        |                      |
        v                      v
netsentinel              netsentinel-analyze
CSV packet export        JSON traffic analytics
                               |
                               v
                       Flask local web app
                               |
                               v
                     HTML / CSS / JavaScript
                               |
                               v
                  Charts, hosts, flows, packets,
                     filters and CSV export
```

## Requirements

- CMake 3.16 or newer
- C++17 compiler (GCC, Clang, or MSVC)
- Python 3.10 or newer
- Flask (installed from `dashboard/requirements.txt`)
- Internet access in the browser for the dashboard's CDN-hosted Chart.js and Google Fonts; the analysis engine itself runs locally

## 1. Build the C++ analyzers

### Linux / macOS

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j
```

### Windows (Visual Studio Build Tools)

```powershell
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release
```

This builds two executables:
- `netsentinel`: packet-by-packet CLI with CSV export.
- `netsentinel-analyze`: structured JSON analytics engine used by the dashboard.

## 2. Run the command-line analyzer

Linux / macOS:

```bash
./build/netsentinel samples/test_dpi.pcap
./build/netsentinel samples/test_dpi.pcap --max 20 --csv reports/first-20.csv
./build/netsentinel-analyze samples/test_dpi.pcap
./build/netsentinel-analyze samples/test_dpi.pcap --json reports/analysis.json
```

Windows:

```powershell
.\build\Release\netsentinel.exe samples\test_dpi.pcap --csv reports\packets.csv
.\build\Release\netsentinel-analyze.exe samples\test_dpi.pcap
```

The packet CSV includes packet ID, timestamp, source/destination IP, protocol, ports, captured frame bytes, payload bytes, TTL, and TCP flags. The JSON analyzer includes overall counters, protocol totals, packet-size buckets, top hosts, directional flows, and up to 1,000 packet records for the dashboard.

## 3. Launch the dashboard

### Linux / macOS

```bash
chmod +x run_dashboard.sh
./run_dashboard.sh
```

### Windows PowerShell

```powershell
.\run_dashboard.ps1
```

The scripts build the C++ targets, create a Python virtual environment, install Flask, and launch the local dashboard. Alternatively, run the steps manually:

```bash
python -m venv .venv
# Windows: .venv\\Scripts\\activate
# Linux/macOS: source .venv/bin/activate
pip install -r dashboard/requirements.txt
python dashboard/app.py
```

Open `http://127.0.0.1:5000` in your browser. Select **Load demo** or upload your own authorized PCAP capture.

## Deploy to Render

The root `Dockerfile` builds the C++ analyzer, installs the Flask and Gunicorn requirements, and serves the dashboard on `0.0.0.0` using Render's `PORT` environment variable. The root `render.yaml` describes a Docker-backed Render Web Service.

1. Push the complete project, including `src/`, `include/`, `dashboard/`, `CMakeLists.txt`, `Dockerfile`, and `render.yaml`, to the GitHub branch you want to deploy.
2. In Render, create a **Web Service** from that repository and select the branch containing the Dockerfile. Render detects the Docker runtime from the repository configuration.
3. Deploy the service and open its Render URL.

Local file uploads are held temporarily during analysis and deleted afterward. The bundled demo capture is part of the image; files or generated data written to a Render instance's local filesystem are not guaranteed to persist across deploys or restarts.

## 4. Dashboard workflow

1. Build the C++ analyzers.
2. Start the Flask dashboard.
3. Load the bundled demo capture or upload a `.pcap` / `.cap` file.
4. Review packet, byte, flow, and parse-error KPIs.
5. Inspect protocol and packet-size charts.
6. Review top hosts and directional network flows.
7. Search by IP or filter by protocol.
8. Enter IP addresses or ports under *Flag IPs* / *Flag ports* to highlight matching packet records.
9. Export the visible packet records as CSV.

## Repository layout

```text
NetSentinel/
├── dashboard/
│   ├── app.py                 # Flask backend
│   ├── templates/index.html   # Dashboard structure
│   ├── static/style.css       # Responsive dark theme
│   ├── static/app.js          # Charts, filters, and interactions
│   └── requirements.txt
├── docs/
│   ├── DEVELOPMENT_PLAN.md
│   └── ORIGINAL_PROJECT_GUIDE.md
├── include/                   # C++ interfaces and data structures
├── src/                       # Packet parsing, analytics, and DPI modules
├── samples/                   # Sample PCAP
├── tests/                     # CLI and JSON smoke tests
├── CMakeLists.txt
├── run_dashboard.sh
└── run_dashboard.ps1
```

## Development status and limitations

- The default CLI and JSON analytics targets are built and smoke-tested against the bundled sample capture.
- The dashboard is an offline PCAP visualization tool, not a production IDS/IPS.
- The flow key currently represents directional five-tuples; reverse-direction traffic is not merged into a single bidirectional conversation.
- The JSON response keeps at most 1,000 packet records for browser rendering; summary counters and flow aggregation cover the full capture.
- The codebase contains additional DPI, SNI, rule-management, fast-path, and multithreading modules. They are not all linked into these two default executables; do not represent those modules as dashboard-integrated features.
- IPv6, VLAN, non-Ethernet PCAP link types, live capture, and active firewall enforcement are not supported by this dashboard build.

## Tests

After building, run:

```bash
python -m pytest -q tests
```

The tests validate the sample capture's JSON analytics and the CSV export schema / packet count.

## Responsible use and privacy

Analyze only captures you own or are explicitly authorized to inspect. PCAPs may contain private IP addresses, DNS metadata, and application information. Do not commit private captures, credentials, or personal traffic data. Keep uploaded captures local and handle generated reports securely.

## Attribution and project ownership

NetSentinel is an extended and reworked version of an existing Packet Analyzer codebase. Review the original repository's licence and attribution requirements before publishing or distributing derivative source. Preserve all required notices. In your portfolio, accurately identify the original foundation and describe the features you personally implemented, tested, and can explain. Do not claim inherited modules as entirely original work.

## Portfolio checklist

- Add your name and contact details to the README.
- Verify and document the original licence and attribution requirements.
- Add screenshots of the dashboard using a non-sensitive capture.
- Explain the PCAP parsing, protocol classification, flow aggregation, and dashboard pipeline in your own words.
- Record reproducible test results and performance measurements.
