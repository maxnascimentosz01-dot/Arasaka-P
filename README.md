# ArasakaBoot

Modularized Roblox Luau script (ArasakaBoot), split from a single ~804 KB file into
chunks hosted on GitHub and reassembled at runtime by `loader.lua`.

## Structure

- `src/ArasakaBoot.full.lua` - original single-file script (reference / backup).
- `src/chunks/chunk_01.lua` .. `chunk_12.lua` - contiguous slices of the original.
  Concatenating them in order reproduces `ArasakaBoot.full.lua` byte-for-byte
  (see `build/verify.py`).
- `loader.lua` - Roblox-side loader. Downloads every chunk from GitHub raw and runs
  them as one chunk (so shared locals stay in scope).
- `tools/push_github.py` - uploads the project to GitHub using a personal access token.

## Using the loader in Roblox

1. Push this folder to a GitHub repo (see below).
2. Edit `loader.lua`: set `BASE` to your raw URL, e.g.
   `https://raw.githubusercontent.com/YOURUSER/YOURREPO/main/src/chunks/`
3. Run `loader.lua` in your executor. It fetches all chunks and executes them.

## Pushing to GitHub

No git binary is required; the pusher uses the GitHub REST API.

```powershell
$env:GITHUB_TOKEN = "ghp_..."
$env:GITHUB_USER  = "youruser"
python tools\push_github.py
```

Or pass args: `python tools\push_github.py <token> <user> [repo]`.

## Verifying the split

```powershell
python build\verify.py
```

Should print `MATCH`.

## Notes

The original script is a single Luau function (`ArasakaBoot`). Splitting into
independent modules that do not share scope would require refactoring shared locals
into a context table. This project keeps byte-identical chunks so behavior is unchanged;
true per-module separation is a follow-up refactor.
PY