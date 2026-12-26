# ArasakaBoot

Modularized Roblox Luau script (ArasakaBoot). The original 804 KB single file was split
into per-module files under `src/modules/`, each corresponding to a feature/module:

- `00_bootstrap.lua` — services, Core, Utils, UI, i18n, module tables (shared header)
- `01_calculator.lua` — Calculator
- `02_chat.lua` — Chat
- `03_farms.lua` — Farms (FARM FORÇA, FARM REBIRTH, FARM BOSS, NATAL, etc.)
- `04_enchantments.lua` — Enchantments
- `05_teleports.lua` — Teleports
- `06_pets.lua` — Pets
- `07_visual.lua` — Visual
- `08_system.lua` — System
- `09_dashboard.lua` — Dashboard
- `10_processpanel.lua` — Process Panel
- `11_systemui.lua` — System UI
- `12_tail.lua` — UI stop, memory, lifecycle, registration, finalize

Concatenating them in order reproduces the original byte-for-byte (see `build/verify.py`).

## Single file (no loader)
`ArasakaBoot.lua` at repo root is the full script in one file.

## Using the modular loader
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/maxnascimentosz01-dot/Arasaka-P/main/loader.lua"))()
```
The loader downloads every module from `src/modules/` and runs them as one chunk
(shared locals stay in scope).

## Pushing updates
```powershell
$env:GITHUB_TOKEN = "ghp_..."
$env:GITHUB_USER  = "maxnascimentosz01-dot"
$env:GITHUB_REPO  = "Arasaka-P"
python tools\push_github.py
```

## Verifying the split
```powershell
python build\verify.py
```
Should print `MATCH`.
PY