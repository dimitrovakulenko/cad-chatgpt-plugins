"""Install with the real Codex client, then start twice without system Node."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

windows = os.name == "nt"
codex = next(Path("client").resolve().glob("**/vendor/*/bin/" + ("codex.exe" if windows else "codex")))
home = Path(tempfile.mkdtemp(prefix="Drawing test ")).resolve()
work = home / "my drawings"
work.mkdir()
(home / ".codex").mkdir()
env = dict(os.environ, HOME=str(home), CODEX_HOME=str(home / ".codex"), RUST_LOG="codex_rmcp_client::stdio_server_launcher=info")
if windows:
    env["USERPROFILE"] = str(home)
    env["PATH"] = str(Path(shutil.which("git")).parent) + ";" + os.environ["SYSTEMROOT"] + r"\System32"
else:
    tools = home / "bin"
    tools.mkdir()
    for name in "git sh uname mkdir mktemp curl sha256sum shasum tar gzip mv rm dirname".split():
        if path := shutil.which(name):
            (tools / name).symlink_to(path)
    env["PATH"] = str(tools)
assert not shutil.which("node", path=env["PATH"])

for args in (["marketplace", "add", str(Path.cwd())], ["add", "cad-drawing@cad-chatgpt-plugins"]):
    subprocess.run([codex, "plugin", *args], env=env, cwd=work, check=True)

def launch():
    with subprocess.Popen([codex, "app-server"], env=env, cwd=home, text=True,
                          stdin=subprocess.PIPE, stdout=subprocess.PIPE) as client:
        def rpc(method, **params):
            print(json.dumps(dict(id=method, method=method, params=params)), file=client.stdin, flush=True)
            for line in client.stdout:
                msg = json.loads(line)
                if msg.get("id") == method:
                    assert "result" in msg, msg
                    return msg["result"]
            raise RuntimeError("Codex stopped")
        rpc("initialize", clientInfo=dict(name="check", version="1"), capabilities=dict(experimentalApi=True))
        print('{"method":"initialized","params":{}}', file=client.stdin, flush=True)
        thread = rpc("thread/start", cwd=str(work), ephemeral=True)["thread"]
        result = rpc("mcpServer/tool/call", threadId=thread["id"], server="cad-drawing",
                     tool="cad.list_roots", arguments={})
        print(result)
        assert not result.get("isError")
        assert Path(result["structuredContent"]["roots"][0]["path"]).samefile(work)

launch()
cache = home / (".codex/cache/cad-drawing" if windows else ".cache/cad-drawing")
node = next(cache.glob("node-*/node.exe" if windows else "node-*/bin/node"))
print(node)
if windows:
    assert node.parent.name.endswith("win-" + os.environ["RUNNER_ARCH"].lower())
stamp = node.stat().st_ctime_ns
launch()
assert node.stat().st_ctime_ns == stamp
