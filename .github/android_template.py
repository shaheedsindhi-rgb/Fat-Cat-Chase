"""Changes three things in Godot's Android template before the app is built.

    python3 .github/android_template.py android_release.apk 150c26

The template is ready-made, so the export settings can't reach these:

1. Right after an app has been installed, Android sometimes tells whatever
   is open that the places of its files have changed, and starts it again on
   the spot. Godot doesn't survive that: the game just closes. An app can say
   that it doesn't need the restart (configChanges, assetsPaths).
2. On Android 11 and older, tapping the icon could open a second copy of a
   game that was already running, and then both closed. That happened to
   everybody who first opened it with the "Open" button after installing. The
   template asks for "singleInstancePerTask", which those phones don't know;
   "singleTask" does the same and every phone knows it (launchMode).
3. The start screen of the phone itself is white, or black at night. Here it
   gets the colour of the game's own first picture, so nothing flashes.
"""
import struct
import sys
import zipfile

CONFIG_CHANGES = 0x0101001F
ASSETS_PATHS = 0x80000000
LAUNCH_MODE = 0x0101001D
SINGLE_TASK, SINGLE_INSTANCE_PER_TASK = 2, 4
SPLASH_BACKGROUND = 0x0101062C              # android:windowSplashScreenBackground
REFERENCE, ATTRIBUTE, COLOR = 0x01, 0x02, 0x1C


def chunks(data, at, end):
    while at < end:
        kind, head, size = struct.unpack_from("<HHI", data, at)
        yield kind, head, size, at
        at += size


def patch_manifest(data):
    """Returns the manifest with both switches set, and which ones were found."""
    data = bytearray(data)
    kind, head, size = struct.unpack_from("<HHI", data, 0)
    assert kind == 0x0003 and size == len(data), "this is no Android manifest"
    ids, done = [], set()
    for kind, head, size, at in chunks(data, head, len(data)):
        if kind == 0x0180:                                  # the numbers that belong to the names
            ids = struct.unpack_from("<%dI" % ((size - head) // 4), data, at + head)
        elif kind == 0x0102:                                # <something ...>
            start, step, count = struct.unpack_from("<HHH", data, at + head + 8)
            for i in range(count):
                a = at + head + start + i * step
                name = struct.unpack_from("<I", data, a + 4)[0]
                what = ids[name] if name < len(ids) else 0
                value = struct.unpack_from("<I", data, a + 16)[0]
                if what == CONFIG_CHANGES:
                    struct.pack_into("<I", data, a + 16, value | ASSETS_PATHS)
                    print("configChanges %08x -> %08x" % (value, value | ASSETS_PATHS))
                    done.add("the restart")
                elif what == LAUNCH_MODE and value == SINGLE_INSTANCE_PER_TASK:
                    struct.pack_into("<I", data, a + 16, SINGLE_TASK)
                    print("launchMode %d -> %d" % (value, SINGLE_TASK))
                    done.add("the second copy")
    return bytes(data), done


def words(data, at):
    """The names in a list of names."""
    head = struct.unpack_from("<H", data, at + 2)[0]
    count, _, flags, start = struct.unpack_from("<IIII", data, at + 8)
    out = []
    for i in range(count):
        a = at + start + struct.unpack_from("<I", data, at + head + 4 * i)[0]
        if flags & 0x100:
            a += 2 if data[a] & 0x80 else 1
            size = data[a]
            a += 1
            if size & 0x80:
                size = (size & 0x7F) << 8 | data[a]
                a += 1
            out.append(bytes(data[a:a + size]).decode("utf8", "replace"))
        else:
            size = struct.unpack_from("<H", data, a)[0]
            out.append(bytes(data[a + 2:a + 2 + 2 * size]).decode("utf-16-le", "replace"))
    return out


def patch_colours(data, colour):
    """Returns the table of colours and styles with the start screen in this colour."""
    data = bytearray(data)
    done = 0
    for kind, head, size, package in chunks(data, struct.unpack_from("<H", data, 2)[0], len(data)):
        if kind != 0x0200:
            continue
        number = struct.unpack_from("<I", data, package + 8)[0]
        types, _, keys = struct.unpack_from("<III", data, package + 268)
        types, keys = words(data, package + types), words(data, package + keys)
        entries = []
        for kind, head, size, at in chunks(data, package + head, package + size):
            if kind != 0x0201:
                continue
            what, flags = types[data[at + 8] - 1], data[at + 9]
            count, start = struct.unpack_from("<II", data, at + 12)
            for i in range(count):
                if flags & 1:
                    n, off = struct.unpack_from("<HH", data, at + head + 4 * i)
                    off *= 4
                else:
                    n, off = i, struct.unpack_from("<I", data, at + head + 4 * i)[0]
                    if off == 0xFFFFFFFF:
                        continue
                e = at + start + off
                entries.append((what, keys[struct.unpack_from("<I", data, e + 4)[0]], number << 24 | data[at + 8] << 16 | n, e))
        # the same thing under the name that the helper for older phones uses
        ours = {i for what, name, i, _ in entries if what == "attr" and name == "windowSplashScreenBackground"}
        for what, name, _, e in entries:
            if what != "style" or name not in ("GodotAppSplashTheme", "Theme.SplashScreen"):
                continue
            for i in range(struct.unpack_from("<I", data, e + 12)[0]):
                a = e + 16 + 12 * i
                attribute, _, _, kind, value = struct.unpack_from("<IHBBI", data, a)
                if attribute == SPLASH_BACKGROUND and kind == REFERENCE or attribute in ours:
                    struct.pack_into("<IHBBI", data, a, attribute, 8, 0, COLOR, 0xFF000000 | colour)
                    print("%s: background %02x %08x -> %08x" % (name, kind, value, 0xFF000000 | colour))
                    done += 1
    return bytes(data), done


if __name__ == "__main__":
    apk, colour = sys.argv[1], int(sys.argv[2], 16)
    with zipfile.ZipFile(apk) as z:
        files = [(i, z.read(i)) for i in z.infolist()]
    done = set()
    with zipfile.ZipFile(apk, "w") as z:
        for info, data in files:
            if info.filename == "AndroidManifest.xml":
                data, found = patch_manifest(data)
                done |= found
            elif info.filename == "resources.arsc":
                data, found = patch_colours(data, colour)
                done |= {"the start screen"} if found else set()
            z.writestr(info, data, info.compress_type)
    missing = {"the restart", "the second copy", "the start screen"} - done
    if missing:
        sys.exit("this template is different: nothing found for " + " and ".join(sorted(missing)))
