"""Opens a freshly installed app on a freshly started phone and tells what Android did with it."""
import subprocess
import sys
import time

APP = "com.fatcat.chase"
mode, apk = sys.argv[1], sys.argv[2]
began = time.time()


def say(*words):
    print("%5.1f s " % (time.time() - began), *words, flush=True)


def adb(*args, timeout=200):
    try:
        return subprocess.run(["adb", *args], capture_output=True, timeout=timeout).stdout.decode(errors="replace")
    except subprocess.TimeoutExpired:
        return "(no answer)"


def shell(command):
    return adb("shell", command).strip()


adb("wait-for-device", timeout=600)
while shell("getprop sys.boot_completed") != "1":
    time.sleep(2)
time.sleep(15)
shell("settings put global window_animation_scale 0; settings put global transition_animation_scale 0")
shell("settings put secure immersive_mode_confirmations confirmed")
if mode == "size":
    shell("wm size 540x1200; wm density 210")
    time.sleep(3)
say("phone clock", shell("date +%H:%M:%S"), "awake for", shell("cat /proc/uptime"))
say("install", adb("install", "-r", apk, timeout=400).strip())


def look(seconds, what):
    """Watches the app for a while; True if it stayed open."""
    pid = ""
    for i in range(int(seconds / 0.7)):
        now = shell("pidof " + APP)
        front = APP in shell("dumpsys activity activities | grep -m1 -E 'topResumedActivity|mResumedActivity'")
        if not pid and now:
            pid = now
        if now != pid or not front:
            say(what, "WENT AWAY after look", i, "pid was", pid, "is", now, "front", front)
            return False
        time.sleep(0.5)
    say(what, "stayed open, pid", pid)
    return True


def tell(when):
    print("---- events, " + when)
    for line in adb("logcat", "-d", "-b", "events", "-v", "time").splitlines():
        if any(k in line for k in ("wm_", "am_proc", "configuration_changed", "am_kill", "am_crash", "am_anr", "am_wtf", "am_low")):
            print(line[:260])
    print("---- log")
    for line in adb("logcat", "-d", "-v", "time").splitlines():
        if any(k in line for k in ("odot", "ActivityTaskManager", "ActivityManager", APP, "Overlay", "overlay", "Wallpaper", "AndroidRuntime", "DEBUG", "PackageManager")):
            print(line[:260])
    print("----", flush=True)


name = shell("cmd package resolve-activity --brief -c android.intent.category.LAUNCHER %s | tail -1" % APP)
adb("logcat", "-c")
shell("am start -W -n " + name)
ok = look(20, "first start")
if not ok:
    tell("first start")
    shell("am start -W -n " + name)
    look(20, "second start")
adb("logcat", "-c")
shell("cmd uimode night yes")
if not look(8, "dark mode"):
    tell("dark mode")
    shell("am start -W -n " + name)
    time.sleep(15)
adb("logcat", "-c")
shell("settings put system font_scale 1.3")
if not look(8, "big letters"):
    tell("big letters")
    shell("am start -W -n " + name)
    time.sleep(15)
say("RESULT", mode, "first start", "good" if ok else "BAD")
