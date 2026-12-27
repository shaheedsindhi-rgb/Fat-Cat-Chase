"""Which ways of tapping does the newest Android pass on to the game?"""
import base64
import io
import subprocess
import sys
import time

APP = "com.fatcat.chase"
W, H = 600, 960


def adb(*args, timeout=200):
    try:
        return subprocess.run(["adb", *args], capture_output=True, timeout=timeout).stdout
    except subprocess.TimeoutExpired:
        return b"(no answer)"


def shell(command):
    return adb("shell", command).decode(errors="replace").strip()


shots = []


def picture(name):
    shots.append((name, adb("exec-out", "screencap", "-p")))
    print("picture", len(shots), name, flush=True)


adb("wait-for-device", timeout=600)
while shell("getprop sys.boot_completed") != "1":
    time.sleep(2)
time.sleep(15)
shell("settings put secure immersive_mode_confirmations confirmed")
shell("wm size %dx%d; wm density 120" % (W, H))
time.sleep(3)
print(adb("install", "-r", sys.argv[1], timeout=400).decode())
adb("logcat", "-c")
log = open("game.txt", "wb")
subprocess.Popen(["adb", "logcat", "-v", "raw", "-s", "godot"], stdout=log)
shell("am start -W -n $(cmd package resolve-activity --brief -c android.intent.category.LAUNCHER %s | tail -1)" % APP)


def said():
    return open("game.txt", "rb").read().decode(errors="replace").splitlines()


def until(name, meanwhile=None):
    end = time.time() + 100
    while time.time() < end:
        if ("screen: " + name) in said()[len(done):]:
            done.extend(said()[len(done):])
            print("screen", name, flush=True)
            return True
        if meanwhile:
            meanwhile()
        time.sleep(0.4)
    print("never saw", name)
    return False


done = []
k = H / 900
run = (W // 2, int(H - 110 * k))
until("title")
time.sleep(1)
shell("input tap %d %d" % (W // 2, H - 217 * k))


def page():
    shell("input tap %d %d" % (W // 2, H - 500 * k))
    time.sleep(1.5)
    shell("input tap %d %d" % (W // 2, H - 47 * k))


until("chase", page)
time.sleep(2.2)
picture("begin")
adb("logcat", "-b", "all", "-c")
t = time.time()
shell("for i in 1 2 3 4 5 6 7 8 9 10 11 12; do input tap %d %d; done" % run)
print("12 x input tap took %.1f s" % (time.time() - t))
picture("input_tap")
print("\n".join(l for l in adb("logcat", "-d", "-v", "time").decode(errors="replace").splitlines() if "nputDispatcher" in l or "nputManager" in l or "ouch" in l)[:3000])


def script(name, lines, extra=()):
    with open("s.txt", "w") as f:
        f.write("\n".join(["type= raw events", "count= 1", "speed= 1.0", *extra, "start data >>", *lines]) + "\n")
    adb("push", "s.txt", "/data/local/tmp/s.txt")
    adb("logcat", "-c")
    t = time.time()
    told = shell("monkey -v -v -v -f /data/local/tmp/s.txt 1")
    print("==", name, "%.1f s" % (time.time() - t))
    print("\n".join(told.splitlines()[-14:]))
    picture(name)
    print("\n".join(l for l in adb("logcat", "-d", "-v", "time").decode(errors="replace").splitlines() if "nputDispatcher" in l or "nputManager" in l or "ouch" in l)[:3000], flush=True)


script("tap", ["Tap(%d,%d,20)\nUserWait(90)" % run] * 15)
script("tap_line_by_line", ["Tap(%d,%d,20)\nUserWait(90)" % run] * 15, ["linebyline"])
script("dispatch", ["DispatchPointer(0,0,0,%d,%d,0.5,0.1,0,1.0,1.0,0,0)\nUserWait(20)\nDispatchPointer(0,0,1,%d,%d,0.5,0.1,0,1.0,1.0,0,0)\nUserWait(90)" % (run + run)] * 15)
t = time.time()
shell("for n in 1 2 3; do (for i in 1 2 3 4 5 6 7 8; do input tap %d %d; done) & done; wait" % run)
print("3 x 8 at the same time took %.1f s" % (time.time() - t))
picture("three_at_once")
t = time.time()
shell("input swipe %d %d %d %d 3000" % (run + run))
print("a held finger took %.1f s" % (time.time() - t))
picture("held")

from PIL import Image
row = [Image.open(io.BytesIO(d)).convert("RGB") for _, d in shots]
row = [i.resize((round(i.width * 600 / i.height), 600)) for i in row]
sheet = Image.new("RGB", (sum(i.width + 6 for i in row), 600), (255, 0, 255))
x = 0
for i in row:
    sheet.paste(i, (x, 0))
    x += i.width + 6
data = io.BytesIO()
sheet.save(data, "JPEG", quality=72)
text = base64.b64encode(data.getvalue()).decode()
for i in range(0, len(text), 2000):
    print("#0# " + text[i:i + 2000])
