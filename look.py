import base64, io, subprocess, sys, time
def adb(*a, t=300):
    return subprocess.run(["adb", *a], capture_output=True, timeout=t).stdout
sh = lambda c, t=300: adb("shell", c, t=t).decode(errors="replace").strip()
adb("wait-for-device", t=600)
for i in range(200):
    if sh("getprop sys.boot_completed") == "1": break
    time.sleep(3)
time.sleep(12)
sh("wm size 540x1200; wm density 210; settings put secure immersive_mode_confirmations confirmed")
time.sleep(2)
print("gl:", sh("getprop ro.hardware.egl; getprop ro.opengles.version; dumpsys SurfaceFlinger | grep GLES"))
pics = []
def run(name, apk, abi, pkg, wait, more=None):
    sh("pm uninstall " + pkg)
    print(name, adb("install", "--abi", abi, apk).decode().strip().splitlines()[-1:])
    adb("logcat", "-c")
    sh("am start -W -n $(cmd package resolve-activity --brief -c android.intent.category.LAUNCHER %s | tail -1)" % pkg)
    time.sleep(wait)
    if more: more(name)
    else: pics.append((name, adb("exec-out", "screencap", "-p")))
    log = adb("logcat", "-d", "-v", "brief").decode(errors="replace").splitlines()
    pid = sh("pidof " + pkg)
    seen = {}
    for l in log:
        if pid and "(%s)" % pid.rjust(5) in l or "(%5s)" % pid in l:
            if any(k in l for k in ("godot", "GL", "gl", "PROBE", "EGL", "emugl", "eglCodec")):
                seen[l[:260]] = seen.get(l[:260], 0) + 1
    print("---- log of", name)
    for l, n in list(seen.items())[:70]: print("%4d x %s" % (n, l))
def play(name):
    sh("input tap 270 1001"); time.sleep(4)
    sh("for i in $(seq 25); do input tap 270 1068; done")
    pics.append((name, adb("exec-out", "screencap", "-p")))
run("probe release arm64", "probe/release.apk", "arm64-v8a", "com.fatcat.probe", 9)
run("probe release x86_64", "probe/release.apk", "x86_64", "com.fatcat.probe", 7)
run("probe debug arm64", "probe/probe.apk", "arm64-v8a", "com.fatcat.probe", 9)
run("game debug x86_64", "game/build/game.apk", "x86_64", "com.fatcat.chase", 12, play)
run("game debug arm64", "game/build/game.apk", "arm64-v8a", "com.fatcat.chase", 14, play)
subprocess.run([sys.executable, "-m", "pip", "install", "-q", "--break-system-packages", "pillow"])
from PIL import Image
sheet = Image.new("RGB", (len(pics) * 336, 720), (255, 0, 255))
for i, (n, d) in enumerate(pics):
    try: sheet.paste(Image.open(io.BytesIO(d)).convert("RGB").resize((330, 733), Image.LANCZOS).crop((0, 0, 330, 720)), (i * 336, 0))
    except Exception as e: print(n, e)
b = io.BytesIO(); sheet.save(b, "JPEG", quality=80); t = base64.b64encode(b.getvalue()).decode()
for i in range(0, len(t), 2000): print("#0# " + t[i:i + 2000])
