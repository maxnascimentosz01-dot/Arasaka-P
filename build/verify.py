import os, glob, hashlib

base = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
mods_dir = os.path.join(base, "src", "modules")
full_path = os.path.join(base, "src", "ArasakaBoot.full.lua")

mod_files = sorted(glob.glob(os.path.join(mods_dir, "*.lua")))
# exclude manifest
mod_files = [f for f in mod_files if os.path.basename(f) != "manifest.txt"]
data = b""
for mf in mod_files:
    with open(mf, "rb") as f:
        data += f.read()

with open(full_path, "rb") as f:
    original = f.read()

print("modules:", len(mod_files))
print("modules bytes:", len(data))
print("full bytes:   ", len(original))
print("modules sha256:", hashlib.sha256(data).hexdigest())
print("full   sha256:", hashlib.sha256(original).hexdigest())
print("MATCH" if data == original else "MISMATCH")
PY