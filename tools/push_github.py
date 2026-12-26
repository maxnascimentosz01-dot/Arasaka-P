import os, base64, json, urllib.request, urllib.error, sys

TOKEN = os.environ.get("GITHUB_TOKEN") or (sys.argv[1] if len(sys.argv) > 1 else None)
USER = os.environ.get("GITHUB_USER") or (sys.argv[2] if len(sys.argv) > 2 else None)
REPO = os.environ.get("GITHUB_REPO") or (sys.argv[3] if len(sys.argv) > 3 else "Arasaka-P")
BRANCH = os.environ.get("GITHUB_BRANCH") or "main"

if not TOKEN or not USER:
    print("Usage: python push_github.py <token> <github_user> [repo]  (or set GITHUB_TOKEN/GITHUB_USER env)")
    sys.exit(1)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def api(method, path, data=None):
    url = "https://api.github.com" + path
    body = json.dumps(data).encode() if data is not None else None
    req = urllib.request.Request(url, data=body, method=method)
    req.add_header("Authorization", "token " + TOKEN)
    req.add_header("Accept", "application/vnd.github+json")
    req.add_header("User-Agent", "arasaka-boot-pusher")
    if body:
        req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(req) as r:
            return r.status, json.loads(r.read().decode())
    except urllib.error.HTTPError as e:
        try:
            return e.code, json.loads(e.read().decode())
        except Exception:
            return e.code, {"message": str(e)}

status, resp = api("POST", "/user/repos", {"name": REPO, "private": False, "auto_init": False})
print("create repo:", status, resp.get("full_name", resp.get("message")))

files = []
local_set = set()
for dirpath, _, filenames in os.walk(ROOT):
    for fn in filenames:
        if fn.endswith(".pyc") or "__pycache__" in dirpath:
            continue
        full = os.path.join(dirpath, fn)
        rel = os.path.relpath(full, ROOT).replace("\\", "/")
        files.append((rel, full))
        local_set.add(rel)

for rel, full in files:
    with open(full, "rb") as f:
        content = f.read()
    b64 = base64.b64encode(content).decode()
    st, existing = api("GET", f"/repos/{USER}/{REPO}/contents/{rel}")
    payload = {"message": f"add {rel}", "content": b64, "branch": BRANCH}
    if st == 200 and isinstance(existing, dict) and "sha" in existing:
        payload["sha"] = existing["sha"]
        payload["message"] = f"update {rel}"
    st2, resp2 = api("PUT", f"/repos/{USER}/{REPO}/contents/{rel}", payload)
    print(f"{rel}: {st2} {resp2.get('content', {}).get('sha', resp2.get('message'))}")

st_tree, tree_resp = api("GET", f"/repos/{USER}/{REPO}/git/trees/{BRANCH}?recursive=1")
if st_tree == 200 and isinstance(tree_resp.get("tree"), list):
    for item in tree_resp["tree"]:
        if item.get("type") != "blob":
            continue
        rel = item["path"]
        if rel not in local_set:
            st_del, resp_del = api("DELETE", f"/repos/{USER}/{REPO}/contents/{rel}",
                                   {"message": f"remove {rel}", "sha": item["sha"], "branch": BRANCH})
            print(f"removed {rel}: {st_del} {resp_del.get('commit', {}).get('sha', resp_del.get('message'))}")
else:
    print("tree listing failed:", st_tree, tree_resp.get("message"))

print("done. Repo: https://github.com/%s/%s" % (USER, REPO))
