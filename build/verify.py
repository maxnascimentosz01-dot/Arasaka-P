import os, hashlib, glob

base = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
chunks_dir = os.path.join(base, "src", "chunks")
full_path = os.path.join(base, "src", "ArasakaBoot.full.lua")

# read chunks in order
chunk_files = sorted(glob.glob(os.path.join(chunks_dir, "chunk_*.lua")))
data = b""
for cf in chunk_files:
    with open(cf, "rb") as f:
        data += f.read()

with open(full_path, "rb") as f:
    original = f.read()

print("chunks:", len(chunk_files))
print("chunks bytes:", len(data))
print("full bytes:  ", len(original))
print("chunks sha256:", hashlib.sha256(data).hexdigest())
print("full   sha256:", hashlib.sha256(original).hexdigest())
print("MATCH" if data == original else "MISMATCH")
