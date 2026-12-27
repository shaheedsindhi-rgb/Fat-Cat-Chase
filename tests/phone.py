"""Installs the finished app on an Android emulator and plays it like a person would.

    python3 tests/phone.py Fat_Cat_Chase.apk <folder for the pictures> [540x1200] [210]

The last two are the size of the screen and how fine it is. It plays the
story up to 1-3, a round of the endless mode, types a name for the
leaderboard, and then does what people do with a phone: goes away, comes
back, turns it dark, picks bigger letters, swipes the game away.

Stops with an error if the game crashes, freezes, restarts by itself,
forgets something or will not close.
"""
import os
import re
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
        row = []
        for name in files[part:part + 8]:
            try:
                picture = Image.open(name).convert("RGB")
                row.append(picture.resize((round(picture.width * 600 / picture.height), 600), Image.LANCZOS))
            except Exception as why:
                print(name, why)
        sheet = Image.new("RGB", (max(1, sum(p.width + 6 for p in row)), 600), (255, 0, 255))
        x = 0
        for p in row:
            sheet.paste(p, (x, 0))
            x += p.width + 6
        data = io.BytesIO()
        sheet.save(data, "JPEG", quality=70)
        text = base64.b64encode(data.getvalue()).decode()
        for i in range(0, len(text), 2000):
            print("#%d# %s" % (part // 8, text[i:i + 2000]))


if sys.argv[1] == "--show":
    show(sys.argv[2])
    sys.exit()
apk, out = sys.argv[1], sys.argv[2]
wide, high = [int(n) for n in (sys.argv[3] if len(sys.argv) > 3 else "540x1200").split("x")]
density = sys.argv[4] if len(sys.argv) > 4 else "210"
os.makedirs(out, exist_ok=True)
problems = []
shots = 0
began = time.time()


def say(*words):
    print("%4.0f s " % (time.time() - began), *words, flush=True)


def problem(text):
    problems.append(text)
    say("PROBLEM", text)


def adb(*args, timeout=120):
    try:
        done = subprocess.run(["adb", *args], capture_output=True, timeout=timeout)
        return done.stdout
    except subprocess.TimeoutExpired:
        problem("the phone did not answer: adb " + " ".join(args)[:80])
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
    # with a limit: an old Android keeps waiting when the game is already in front
    shell("timeout 40 am start -W -n $(cmd package resolve-activity --brief -c android.intent.category.LAUNCHER %s | tail -1)" % APP)


def tap_the_icon():
    """What the home screen does. Not quite the same as start(), which is like "Open" after installing."""
    shell("timeout 40 am start -W -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -f 0x10200000 "
          "-n $(cmd package resolve-activity --brief -c android.intent.category.LAUNCHER %s | tail -1)" % APP)


def key(name):
    shell("input keyevent KEYCODE_" + name)


# ---------------- what the game itself says ----------------

heard = 0                   # lines of the game's own log dealt with so far
view = [450.0, 1000.0, 0.0, 0.0]     # the game's own units: width, height, kept free at the top and bottom


def follow():
    """Copies the game's own lines into a file for as long as the test runs."""
    subprocess.Popen(["adb", "logcat", "-v", "raw", "-s", "godot"], stdout=open(out + "/game.txt", "wb"), stderr=subprocess.DEVNULL)


def said():
    with open(out + "/game.txt", "rb") as f:
        return f.read().decode(errors="replace").splitlines()


def listen():
    """New lines since the last time, after noting the size of the screen."""
    global heard, view
    lines = said()
    fresh = lines[heard:]
    for line in lines:
        m = re.match(r"size: (\S+) (\S+) (\S+) (\S+)", line)
        if m:
            view = [float(n) for n in m.groups()]
    return fresh


def wait_for(names, limit=90, meanwhile=None):
    """Waits until the game says that one of these screens is open (see _tell() in main.gd)."""
    global heard
    names = [names] if isinstance(names, str) else names
    end = time.time() + limit
    fresh = []
    while time.time() < end:
        fresh = listen()
        for i, line in enumerate(fresh):
            if line.startswith("screen: ") and line[8:].strip() in names:
                heard += i + 1
                say("screen", line[8:].strip())
                return line[8:].strip()
        if meanwhile:
            meanwhile()
        time.sleep(0.4)
    problem("the screen %s did not open within %d seconds; opened since: %s; process %s, in front: %s" % (
        " or ".join(names), limit, [line[8:] for line in fresh if line.startswith("screen: ")], running(), in_front()))
    return ""


def last(what):
    """The latest line that starts with this."""
    found = [line for line in said() if line.startswith(what)]
    return found[-1] if found else ""


# ---------------- fingers ----------------
# x in the game's own units: from the left, from the right if negative, None is the middle.
# y goes up from the bottom.

def spot(x, y):
    k = high / view[1]
    across = view[0] / 2 if x is None else (x if x >= 0 else view[0] + x)
    return across * k, high - (y + view[3]) * k


def tap(x, y):
    shell("input tap %d %d" % spot(x, y))


def tap_top(x, y):
    """The same, with y going down from the top."""
    tap(x, view[1] - view[2] - view[3] - y)


def play(seconds, jump=1.0):
    """Nine taps a second, and a jump every so often, all started on the phone itself."""
    if sdk >= 34:
        # here "input" is quick enough by itself, and "monkey" pretends to be another touch screen
        rounds = max(1, round(seconds / 1.05))
        shell("for n in $(seq %d); do for i in 1 2 3 4 5 6 7 8; do input tap %d %d; sleep 0.06; done; input tap %d %d; sleep 0.06; done"
              % ((rounds,) + spot(None, 110) + spot(64, 100)), timeout=int(seconds * 6 + 60))
        return
    # line by line: otherwise a hundred touches carry the same time, and newer
    # phones only believe the first of them
    lines = ["type= raw events", "count= 1", "speed= 1.0", "linebyline", "start data >>"]
    t = 0.0
    since = 0.0
    while t < seconds:
        since += 0.11
        if since >= jump:
            since = 0.0
            lines.append("Tap(%d,%d,20)" % spot(64, 100))
        else:
            lines.append("Tap(%d,%d,20)" % spot(None, 110))
        lines.append("UserWait(90)")
        t += 0.11
    with open(out + "/play.txt", "w") as f:
        f.write("\n".join(lines) + "\n")
    adb("push", out + "/play.txt", "/data/local/tmp/play.txt")
    told = shell("monkey -f /data/local/tmp/play.txt 1 2>&1 | tail -5", timeout=int(seconds * 4 + 60))
    if "injected" not in told:
        say("fingers:", told.replace("\n", " | "))


def chase_until(names, name, most=30):
    """Plays until one of these screens opens. Takes a picture now and then."""
    global heard
    for part in range(most):
        play(4)
        if part in (0, 2, 5):
            picture("%s_%d" % (name, part + 1))
        fresh = listen()
        for i, line in enumerate(fresh):
            if line.startswith("screen: ") and line[8:].strip() in names:
                heard += i + 1
                say("screen", line[8:].strip(), "|", last("chase over"))
                return line[8:].strip()
        if not running():
            problem("%s: the game stopped" % name)
            return ""
    problem("%s: never came to an end" % name)
    return ""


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


def same(pid, when):
    now = running()
    if now != pid:
        problem("%s: the game %s" % (when, "stopped" if not now else "restarted by itself"))
    return now


# ---------------- the phone ----------------

adb("wait-for-device", timeout=600)
end = time.time() + 600
while shell("getprop sys.boot_completed") != "1":
    if time.time() > end:
        sys.exit("the pretend phone never started")
    time.sleep(3)
time.sleep(15)
shell("settings put global window_animation_scale 0; settings put global transition_animation_scale 0")
shell("settings put secure immersive_mode_confirmations confirmed; settings put secure show_ime_with_hard_keyboard 1")
# a pretend phone is slow, and then its own apps start to complain in the middle of the screen
shell("settings put global hide_error_dialogs 1")
sdk = int(shell("getprop ro.build.version.sdk") or 0)
# the pretend phone draws without a graphics chip, so its screen is kept small
shell("wm size %dx%d; wm density %s" % (wide, high, density))
time.sleep(3)
say("phone: Android %s, %d x %d, %s" % (shell("getprop ro.build.version.release"), wide, high, shell("getprop ro.product.cpu.abilist")))

say("install:", adb("install", "-r", apk, timeout=400).decode(errors="replace").strip())
adb("logcat", "-G", "16M")
adb("logcat", "-c")
follow()

# ---------------- the first start, right after installing ----------------

start()
if not wait_for("title", meanwhile=lambda: picture("intro")):
    why("the first start")
    start()
    wait_for("title")
listen()
pid = running()
say("started, process %s, in front: %s, screen in the game's units: %s" % (pid, in_front(), view))
time.sleep(1.5)
picture("title")

# stroke the cat, then the big button
for i in range(4):
    tap(None, 390)
picture("stroked")
tap(None, 217)


def turn_the_page():
    tap(None, 500)
    time.sleep(1.5)
    picture("story")
    tap(None, 47)


# ---------------- the first three levels, with the story ----------------

level = 1
tries = 0
while level <= 3 and tries < 14:
    tries += 1
    if not wait_for("chase", meanwhile=turn_the_page):
        break
    pid = same(pid, "before 1-%d" % level)
    if not chase_until(["result"], "chase_1-%d" % level):
        break
    time.sleep(3.5)
    picture("result_1-%d" % level)
    won = " cleared" in last("chase over")
    if won:
        level += 1
    if level <= 3:
        tap(-115, 50)          # Next chase, or Try again
if level <= 3:
    problem("got no further than 1-%d in %d tries" % (level, tries))
pid = same(pid, "during the first levels")

# ---------------- the endless mode, a name, the leaderboard ----------------

tap(43, 50)
wait_for("title")
time.sleep(1)
picture("title_later")
tap(150, 141)
wait_for("card")
time.sleep(0.7)
picture("feast_card")
tap(None, 50)
wait_for("chase")
if chase_until(["name", "result"], "feast", 60) == "result":
    wait_for("name", 20)
time.sleep(2)
picture("asks_for_a_name")
shell("input text Robot")
time.sleep(1.5)
picture("name_typed")
tap_top(-150, 226)          # Put it on the board
wait_for("result", 20)
time.sleep(1.5)
picture("on_the_board")
tap(130, 50)
wait_for("board", 20)
time.sleep(1.5)
picture("leaderboard")
key("BACK")
wait_for("result", 20)
pid = same(pid, "after the endless mode")

# the back button pauses, and carries on
tap(-115, 50)
wait_for("chase")
play(4)
key("BACK")
wait_for("pause")
time.sleep(1)
picture("back_button")
key("BACK")
wait_for("chase")
play(3)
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
tap_the_icon()
time.sleep(4)
picture("came_back")
pid = same(pid, "after going away and coming back with the icon")
if not in_front():
    problem("tapping the icon doesn't bring the game back")
say("memory:", shell("dumpsys meminfo %s | grep -E 'TOTAL'" % APP))

# ---------------- swiped away, then opened again: nothing is lost ----------------

key("HOME")
time.sleep(3)
shell("am force-stop " + APP)
time.sleep(1)
heard = len(said())
start()
wait_for("title")
time.sleep(1.5)
pid = running()
picture("opened_again")
tap(-46, 141)
wait_for("board", 20)
time.sleep(1.5)
picture("still_on_the_board")
kept = last("kept: ")
say(kept)
if " 3 levels" not in kept or "Robot" not in kept:
    problem("after closing the game this was left: '%s'" % kept)
key("BACK")
wait_for("title", 20)
tap(None, 217)
wait_for("chase", 40, meanwhile=turn_the_page)
play(3)

# leave a chase with the button, then the back button closes the game
key("BACK")
wait_for("pause")
time.sleep(1)
picture("paused")
tap(None, 140)
wait_for("title")
time.sleep(1)
picture("left_the_chase")
if not in_front():
    problem("leaving a chase closed the whole game")
key("BACK")
time.sleep(4)
picture("closed")
if in_front():
    problem("the back button on the first screen does not close the game")

# ---------------- random fingers everywhere ----------------

heard = len(said())
start()
wait_for("title")
say(shell("timeout 240 monkey -p %s --throttle 30 --pct-touch 75 --pct-motion 20 --pct-nav 0 --pct-majornav 0 --pct-syskeys 0 --pct-appswitch 5 --pct-anyevent 0 "
          "--pct-trackball 0 --pct-flip 0 --pct-pinchzoom 0 -s 7 2500 2>&1 | tail -4" % APP, timeout=300))
picture("after_random_fingers")
if not running():
    problem("the game stopped while fingers went everywhere")
was = running()
shell("cmd statusbar collapse")
say("in front:", in_front())
start()
time.sleep(4)
picture("after_random_fingers_front")
if not in_front():
    # leaving by the back button is allowed, falling over is not
    why("after random fingers: process %s, now %s" % (was, running()))
    start()
    time.sleep(6)
    picture("after_random_fingers_again")
    if not in_front():
        problem("the game doesn't come back after random fingers")

# closed and opened six times in a row
good = 0
for i in range(6):
    shell("am force-stop " + APP)
    time.sleep(1)
    heard = len(said())
    start()
    good += bool(wait_for("title", 40))
say("opened %d of 6 times" % good)

log = adb("logcat", "-d", "-v", "time", timeout=300).decode(errors="replace")
with open(out + "/log.txt", "w") as f:
    f.write(log)
for line in log.splitlines():
    if ("FATAL EXCEPTION" in line or "ANR in " + APP in line or "SCRIPT ERROR" in line or "Fatal signal" in line or ">>> " + APP in line
            or (" E/godot" in line and "ERROR" in line)):
        problems.append(line[:300])
subprocess.run(["pkill", "-f", "logcat -v raw"], capture_output=True)
say(shots, "pictures")
if problems:
    print("\n".join("PROBLEM " + p for p in problems[:60]))
    sys.exit(1)
print("no problems")
