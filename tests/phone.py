"""Installs the finished app on an Android emulator and plays it like a person would.

    python3 tests/phone.py Fat_Cat_Chase.apk <folder for the pictures>

Stops with an error if the game crashes, freezes, restarts by itself or will not close.
"""
import os
import subprocess
import sys
import time

APP = "com.fatcat.chase"


def show(folder):
    """Writes all pictures into the log as text, for whoever can only read the log."""
    import base64
    import glob
    import io
    from PIL import Image
    files = sorted(glob.glob(folder + "/*.png"))
    for part in range(0, len(files), 8):
        sheet = Image.new("RGB", (8 * 276, 600), (255, 0, 255))
        for i, name in enumerate(files[part:part + 8]):
            try:
                sheet.paste(Image.open(name).convert("RGB").resize((270, 600), Image.LANCZOS), (i * 276, 0))
            except Exception as why:
                print(name, why)
        data = io.BytesIO()
        sheet.save(data, "JPEG", quality=72)
        text = base64.b64encode(data.getvalue()).decode()
        for i in range(0, len(text), 2000):
            print("#%d# %s" % (part // 8, text[i:i + 2000]))


if sys.argv[1] == "--show":
    show(sys.argv[2])
    sys.exit()
apk, out = sys.argv[1], sys.argv[2]
os.makedirs(out, exist_ok=True)
problems = []
shots = 0
began = time.time()


def say(*words):
    print("%4.0f s " % (time.time() - began), *words, flush=True)


def adb(*args, timeout=120):
    try:
        done = subprocess.run(["adb", *args], capture_output=True, timeout=timeout)
        return done.stdout
    except subprocess.TimeoutExpired:
        problems.append("the phone did not answer: adb " + " ".join(args)[:80])
        return b""


def shell(command, timeout=120):
    return adb("shell", command, timeout=timeout).decode(errors="replace").strip()


def picture(name):
    global shots
    shots += 1
    with open("%s/%02d_%s.png" % (out, shots, name), "wb") as f:
        f.write(adb("exec-out", "screencap", "-p"))
    say("picture", shots, name)


def running():
    return shell("pidof " + APP)


def in_front():
    return APP in shell("dumpsys activity activities | grep -m1 -E 'topResumedActivity|mResumedActivity'")


def start():
    shell("am start -W -n $(cmd package resolve-activity --brief -c android.intent.category.LAUNCHER %s | tail -1)" % APP)


def tap(x, y):
    """x from the left and y up from the bottom, in the game's own units (450 wide)."""
    shell("input tap %d %d" % (x * scale, high - y * scale))


def tap_fast(x, y, times):
    shell("for i in $(seq %d); do input tap %d %d; done" % (times, x * scale, high - y * scale), timeout=300)


def key(name):
    shell("input keyevent KEYCODE_" + name)


def why(when):
    """What Android itself has to say about a game that went away."""
    print("---- " + when)
    for line in adb("logcat", "-d", "-b", "events", "-v", "time").decode(errors="replace").splitlines():
        if ("wm_" in line or "am_" in line) and (APP in line or "config" in line or "relaunch" in line):
            print(line[:300])
    for line in adb("logcat", "-d", "-v", "time").decode(errors="replace").splitlines()[-700:]:
        if any(k in line for k in ("odot", "ActivityTaskManager", "ActivityManager", APP)):
            print(line[:300])
    print("----", flush=True)


heard = 0


def wait_for(name, limit=90, meanwhile=None):
    """Waits until the game says that this screen is open (see _tell() in main.gd)."""
    global heard
    end = time.time() + limit
    while time.time() < end:
        said = adb("logcat", "-d", "-v", "raw", "-s", "godot").decode(errors="replace").splitlines()
        said = [line.split("screen: ", 1)[1].strip() for line in said if line.startswith("screen: ")][heard:]
        if name in said:
            heard += said.index(name) + 1
            say("screen", name)
            return True
        if meanwhile:
            meanwhile()
        time.sleep(0.4)
    problems.append("the screen '%s' did not open within %d seconds" % (name, limit))
    say(problems[-1], "- opened since:", said, "- process:", running(), "- in front:", in_front())
    return False


def same(pid, when):
    now = running()
    if now != pid:
        problems.append("%s: the game %s" % (when, "stopped" if not now else "restarted by itself"))
    return now


adb("wait-for-device", timeout=600)
end = time.time() + 600
while shell("getprop sys.boot_completed") != "1":
    if time.time() > end:
        sys.exit("the pretend phone never started")
    time.sleep(3)
time.sleep(15)
shell("settings put global window_animation_scale 0; settings put global transition_animation_scale 0")
shell("settings put secure immersive_mode_confirmations confirmed")
# the pretend phone draws without a graphics chip, so its screen is kept small
wide, high = 540, 1200
shell("wm size %dx%d; wm density 210" % (wide, high))
time.sleep(3)
scale = wide / 450
say("phone: Android %s, %d x %d, %s" % (shell("getprop ro.build.version.release"), wide, high, shell("getprop ro.product.cpu.abilist")))

say("install:", adb("install", "-r", apk, timeout=400).decode(errors="replace").strip())
# Android reloads whatever is open while it still tells the phone about a new
# app, and a phone that was only just switched on needs a while for that
shell("timeout 150 am wait-for-broadcast-idle", timeout=200)
time.sleep(5)
say("the phone is done with installing")
adb("logcat", "-G", "16M")
adb("logcat", "-c")
start()
if not wait_for("title", meanwhile=lambda: picture("intro")):
    why("the first start")
    start()
    wait_for("title")
pid = running()
say("started, process %s, in front: %s" % (pid, in_front()))
time.sleep(1)
picture("title")

# stroke the cat, then the big button
tap_fast(225, 390, 6)
picture("stroked")
tap(225, 166)
# the first chase begins with the story: tap through it to the red button
wait_for("story")


def turn_the_page():
    tap(225, 500)
    time.sleep(1.5)
    picture("story")
    tap(225, 47)


wait_for("chase", meanwhile=turn_the_page)
picture("chase_begins")
for part in range(4):
    tap_fast(225, 110, 30)
    picture("chase_%d" % (part + 1))
pid = same(pid, "during a chase")

# the back button pauses, and carries on
key("BACK")
wait_for("pause")
time.sleep(1)
picture("back_button")
key("BACK")
wait_for("chase")
tap_fast(225, 110, 10)
picture("carried_on")

# the phone turns dark in the evening, or someone picks bigger letters
shell("cmd uimode night yes")
time.sleep(3)
shell("settings put system font_scale 1.3")
time.sleep(3)
picture("dark_and_big")
pid = same(pid, "after turning the phone dark, with big letters")
shell("cmd uimode night no; settings put system font_scale 1.0")
time.sleep(2)

# leave for the home screen and come back
key("HOME")
time.sleep(4)
picture("home_screen")
start()
time.sleep(4)
picture("came_back")
pid = same(pid, "after going away and coming back")
say("memory:", shell("dumpsys meminfo %s | grep -E 'TOTAL PSS'" % APP))

# swiped away, then opened again: progress must still be there, so no story now
key("HOME")
time.sleep(3)
shell("am force-stop " + APP)
time.sleep(1)
start()
wait_for("title")
time.sleep(1)
pid = running()
picture("opened_again")
tap(225, 166)
wait_for("chase", 20)
tap_fast(225, 110, 12)

# leave a chase with the button, then the back button closes the game
key("BACK")
wait_for("pause")
time.sleep(1)
picture("paused")
tap(225, 140)
wait_for("title")
time.sleep(1)
picture("left_the_chase")
if not in_front():
    problems.append("leaving a chase closed the whole game")
key("BACK")
time.sleep(4)
picture("closed")
if in_front():
    problems.append("the back button on the first screen does not close the game")

# random fingers everywhere
start()
wait_for("title")
say(shell("timeout 240 monkey -p %s --throttle 30 --pct-touch 75 --pct-motion 20 --pct-nav 0 --pct-majornav 0 --pct-syskeys 0 --pct-appswitch 5 --pct-anyevent 0 "
          "--pct-trackball 0 --pct-flip 0 --pct-pinchzoom 0 -s 7 2500 2>&1 | tail -4" % APP, timeout=300))
picture("after_random_fingers")
if not running():
    problems.append("the game stopped while fingers went everywhere")
shell("cmd statusbar collapse")
start()
time.sleep(4)
picture("after_random_fingers_front")

# closed and opened ten times in a row
good = 0
for i in range(10):
    shell("am force-stop " + APP)
    time.sleep(1)
    start()
    good += wait_for("title", 40)
say("opened %d of 10 times" % good)

log = adb("logcat", "-d", "-v", "time", timeout=300).decode(errors="replace")
with open(out + "/log.txt", "w") as f:
    f.write(log)
for line in log.splitlines():
    if ("FATAL EXCEPTION" in line or "ANR in " + APP in line or "SCRIPT ERROR" in line or "Fatal signal" in line or ">>> " + APP in line
            or (" E/godot" in line and "ERROR" in line)):
        problems.append(line[:300])
say(shots, "pictures")
if problems:
    print("\n".join("PROBLEM " + p for p in problems[:60]))
    sys.exit(1)
print("no problems")
