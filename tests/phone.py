"""Installs the finished app on an Android emulator and plays it like a person would.

    python3 tests/phone.py Fat_Cat_Chase.apk <folder for the pictures>

Stops with an error if the game crashes, freezes, restarts by itself or will not close.
"""
import os
import subprocess
import sys
import time

APP = "com.fatcat.chase"
apk, out = sys.argv[1], sys.argv[2]
os.makedirs(out, exist_ok=True)
problems = []
shots = 0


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
wide, high = map(int, shell("wm size").split()[-1].split("x"))
scale = wide / 450
print("phone: Android %s, %d x %d, %s" % (shell("getprop ro.build.version.release"), wide, high, shell("getprop ro.product.cpu.abilist")))

print("install:", adb("install", "-r", apk, timeout=400).decode(errors="replace").strip())
adb("logcat", "-c")
begin = time.time()
start()
time.sleep(12)
pid = running()
print("started, process %s, in front: %s" % (pid, in_front()))
if not pid or not in_front():
    problems.append("the game did not start")
picture("title")
time.sleep(10)
picture("title_later")

# stroke the cat, then the big button
tap_fast(225, 390, 6)
picture("stroked")
tap(225, 166)
time.sleep(5)
picture("chase_begins")
for part in range(4):
    tap_fast(225, 110, 40)
    picture("chase_%d" % (part + 1))
pid = same(pid, "during a chase")

# the back button pauses, and carries on
key("BACK")
time.sleep(2)
picture("back_button")
key("BACK")
time.sleep(1)
tap_fast(225, 110, 10)
picture("carried_on")

# leave for the home screen and come back
key("HOME")
time.sleep(4)
picture("home_screen")
start()
time.sleep(4)
picture("came_back")
pid = same(pid, "after going away and coming back")
print("memory:", shell("dumpsys meminfo %s | grep -E 'TOTAL PSS|TOTAL:' | head -1" % APP))

# swiped away, then opened again: progress must still be there
key("HOME")
time.sleep(3)
shell("am force-stop " + APP)
time.sleep(1)
start()
time.sleep(12)
pid = running()
picture("opened_again")

# random fingers everywhere
print(shell("monkey -p %s --throttle 60 --pct-touch 75 --pct-motion 20 --pct-nav 0 --pct-majornav 0 --pct-syskeys 0 --pct-appswitch 5 --pct-anyevent 0 "
            "--pct-trackball 0 --pct-flip 0 --pct-pinchzoom 0 -s 7 6000 2>&1 | tail -4" % APP, timeout=1200))
picture("after_random_fingers")
if not running():
    problems.append("the game stopped while fingers went everywhere")
start()
time.sleep(4)
picture("after_random_fingers_front")
pid = running()

# the back button must lead out of the game
for i in range(8):
    if not in_front():
        break
    key("BACK")
    time.sleep(1.5)
print("left the game with %d presses of the back button" % i)
picture("left")
if in_front():
    problems.append("the back button does not lead out of the game")

log = adb("logcat", "-d", "-v", "time", timeout=300).decode(errors="replace")
with open(out + "/log.txt", "w") as f:
    f.write(log)
for line in log.splitlines():
    if ("FATAL EXCEPTION" in line or "ANR in " + APP in line or "SCRIPT ERROR" in line or "Fatal signal" in line or ">>> " + APP in line
            or ("godot" in line and ("ERROR" in line or "E/" in line))):
        problems.append(line[:300])
print("%d pictures in %.0f seconds" % (shots, time.time() - begin))
if problems:
    print("\n".join("PROBLEM " + p for p in problems[:60]))
    sys.exit(1)
print("no problems")
