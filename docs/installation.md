# Installation and runtime prerequisites

## Current scope

All four MapProxy patterns are design-only and none has a runtime-validated quickstart. The README records MapProxy 7.0.0 as a historical fleet observation; verify the target release and dependencies before use.

## Python environment

Requirements:
- Python 3.11 or newer.
- Bash and curl for the local smoke/dry-run scripts (Git Bash is suitable on Windows).
- MapProxy 7.0.0 is the documented target; verify that release is available for the selected Python/platform before installing.
- A WMS source is needed only when exercising a live proxy configuration.

Linux/macOS:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install "MapProxy==7.0.0"
mapproxy-util --version
```

Windows PowerShell:

```powershell
py -3 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install "MapProxy==7.0.0"
mapproxy-util --version
```

This is a package-install procedure, not validation of the cookbook's configuration examples. If installation fails on the selected Python/platform, do not silently substitute another version; record the incompatibility and update the supported matrix.

## Local configuration checks (not yet runtime-verified)

After installing MapProxy, run the following from the repository root. The first, second, and fourth scripts start a temporary development server bound to `127.0.0.1`, require a successful HTTP response, and fail if the expected layer is absent from capabilities. They remove their temporary log directory and stop the server on exit. The scripts do not fetch or seed tiles.

```bash
(cd examples/01-first-config && bash run.sh)
(cd examples/02-wms-wmts && bash run.sh)
(cd examples/04-geoserver-pairing && bash run.sh)
```

The seeding example requires a reviewed `mapproxy.yaml` copied into `examples/03-seeding/`; its script runs `--summary` and `--dry-run` only:

```bash
cp examples/01-first-config/mapproxy.yaml examples/03-seeding/mapproxy.yaml
(cd examples/03-seeding && bash run.sh)
```

Override `MAPPROXY_UTIL`, `MAPPROXY_SEED`, or `PORT` when needed. The shared smoke helper uses `curl` and a loopback-only listener. A successful script run would validate only the local config/capabilities path, not a live WMS source, tile rendering, cache seeding, or production behavior. These commands have not been executed in this audit.

## Optional native dependencies and services

MapProxy's exact raster/format support can depend on optional Python/native libraries. Add only the libraries required by a specific example, declare them in a manifest, and document their platform-specific installation and version checks. A live WMS source is external and must be authorized and its service terms reviewed.

## Status

**MapProxy 7.0.0 isolated package install documented; example configurations remain design-only and unverified.** Deactivate and remove only the local `.venv` for cleanup.
