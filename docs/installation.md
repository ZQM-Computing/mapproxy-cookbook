# Installation and runtime prerequisites

## Current scope

All four MapProxy patterns are design-only and none has a runtime-validated quickstart. The README records MapProxy 7.0.0 as a historical fleet observation; verify the target release and dependencies before use.

## Python environment

Requirements:
- Python 3.11 or newer.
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

## Optional native dependencies and services

MapProxy's exact raster/format support can depend on optional Python/native libraries. Add only the libraries required by a specific example, declare them in a manifest, and document their platform-specific installation and version checks. A live WMS source is external and must be authorized and its service terms reviewed.

## Status

**MapProxy 7.0.0 isolated package install documented; example configurations remain design-only and unverified.** Deactivate and remove only the local `.venv` for cleanup.
