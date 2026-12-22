"""Posila zdrojaky z teto slozky do otevreneho okna Roblox Studia.
python tools/studio.py sync | world | run <soubor.luau> [Edit|Server|Client] | play | stop | shot <jmeno> [x y z lx ly lz] | log | save
Pracuje jen s oknem Cluny, jine hry se nedotkne."""
import base64, json, os, pathlib, queue, subprocess, sys, threading, time
sys.stdout.reconfigure(encoding="utf-8")
ROOT = pathlib.Path(__file__).resolve().parent.parent
SHOTS = pathlib.Path(os.environ.get("SHOTS", ROOT / "tools" / "shots"))

class Studio:
    def __init__(self):
        self.p = subprocess.Popen(["cmd.exe", "/c", os.path.expandvars(r"%LOCALAPPDATA%\Roblox\mcp.bat")], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        self.q, self.n = queue.Queue(), 0
        threading.Thread(target=lambda: [self.q.put(l) for l in self.p.stdout], daemon=True).start()
        self.send("initialize", {"protocolVersion": "2025-06-18", "capabilities": {}, "clientInfo": {"name": "cluny-tools", "version": "1"}})
        self.write({"jsonrpc": "2.0", "method": "notifications/initialized", "params": {}})
        for _ in range(20):
            time.sleep(0.5)
            text = self.raw("list_roblox_studios", {})[0]["text"]
            found = [s for s in json.loads(text)["studios"] if (s["name"] or "").startswith("Cluny")]
            if len(found) == 1: self.id = found[0]["id"]; return
        sys.exit("Nenasel jsem prave jedno okno Cluny: " + text)
    def write(self, d): self.p.stdin.write((json.dumps(d) + "\n").encode()); self.p.stdin.flush()
    def send(self, m, params):
        self.n += 1; self.write({"jsonrpc": "2.0", "id": self.n, "method": m, "params": params})
        while True:
            r = json.loads(self.q.get(timeout=100))
            if r.get("id") == self.n and "method" not in r: return r
    def raw(self, name, args):
        r = self.send("tools/call", {"name": name, "arguments": args})
        return r["result"]["content"] if "result" in r else [{"type": "text", "text": "ERROR " + json.dumps(r["error"])}]
    def call(self, name, **args): return self.raw(name, {"studio_id": self.id, **args})
    def lua(self, code, dm="Edit"): return "\n".join(c.get("text", "") for c in self.call("execute_luau", datamodel_type=dm, code=code))
    def shot(self, name, cam=None, dm="Client"):
        a = dict(camera_position=cam[:3], look_at_position=cam[3:]) if cam else {}
        SHOTS.mkdir(parents=True, exist_ok=True)
        for c in self.call("screen_capture", datamodel_type=dm, capture_id=name, **a):
            if c["type"] == "image":
                f = SHOTS / f"{name}.{c['mimeType'].split('/')[-1]}"; f.write_bytes(base64.b64decode(c["data"])); print("obrazek", f)
            else: print(c.get("text"))
    def close(self):
        self.p.stdin.close()
        try: self.p.wait(5)
        except Exception: self.p.kill()

WHERE = {"shared": 'folder(game.ReplicatedStorage,"Shared")', "server": 'folder(game.ServerScriptService,"Server")', "client": 'folder(game.StarterPlayer.StarterPlayerScripts,"Client")'}
def sync(s):
    code = ['local function folder(p,n) local f=p:FindFirstChild(n) or Instance.new("Folder") f.Name=n f.Parent=p return f end',
            'local function put(p,n,c,src) local o=p:FindFirstChild(n) if o and o.ClassName~=c then o:Destroy() o=nil end o=o or Instance.new(c) o.Name=n o.Source=src o.Parent=p end']
    for d, where in WHERE.items():
        for f in sorted((ROOT / "src" / d).glob("*.luau")):
            parts = f.name.split("."); cls = {"server": "Script", "client": "LocalScript"}.get(parts[1], "ModuleScript")
            src = f.read_text(encoding="utf-8")
            assert "]===]" not in src
            code.append(f'put({where},"{parts[0]}","{cls}",[===[\n{src}]===])')
    code.append('return "synced"')
    print(s.lua("\n".join(code)))

if __name__ == "__main__":
    s = Studio()
    try:
        a = sys.argv[1:]
        if a[0] == "sync": sync(s)
        elif a[0] == "world":
            for f in ("build_plants", "build_world", "build_stands", "build_fence", "build_pier", "build_water"):
                r = s.lua((ROOT / f"tools/{f}.luau").read_text(encoding="utf-8")); print(f, r[:300])
                if "Failed to parse" in r: sys.exit("CHYBA v " + f)
        elif a[0] == "run": print(s.lua(pathlib.Path(a[1]).read_text(encoding="utf-8"), a[2] if len(a) > 2 else "Edit"))
        elif a[0] in ("play", "stop"): print(s.call("start_stop_play", is_start=a[0] == "play"))
        elif a[0] == "shot": s.shot(a[1], [float(v) for v in a[2:8]] or None, a[8] if len(a) > 8 else "Client")
        elif a[0] == "log": print(s.call("get_console_output")[0].get("text"))
        elif a[0] == "save": print(s.call("save_place"))
    finally: s.close()
