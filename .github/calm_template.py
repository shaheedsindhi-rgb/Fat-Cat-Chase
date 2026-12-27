"""Changes one number in Godot's Android template before the app is built.

    python3 .github/calm_template.py android_release.apk

Right after an app has been installed, Android sometimes tells whatever is
open that the places of its files have changed, and starts it again on the
spot. Godot doesn't survive that: the game just closes. An app can say that
it doesn't need the restart, but the template has no switch for this one
reason, so it is added here (configChanges, assetsPaths).
"""
import struct
import sys
import zipfile

CONFIG_CHANGES = 0x0101001F
ASSETS_PATHS = 0x80000000


def patch(data):
    """Returns the manifest with the switch on, and how often it was set."""
    data = bytearray(data)
    kind, head, size = struct.unpack_from("<HHI", data, 0)
    assert kind == 0x0003 and size == len(data), "this is no Android manifest"
    at, ids, done = head, [], 0
    while at < len(data):
        kind, head, size = struct.unpack_from("<HHI", data, at)
        if kind == 0x0180:                                  # the numbers that belong to the names
            ids = struct.unpack_from("<%dI" % ((size - head) // 4), data, at + head)
        elif kind == 0x0102:                                # <something ...>
            start, step, count = struct.unpack_from("<HHH", data, at + head + 8)
            for i in range(count):
                a = at + head + start + i * step
                name = struct.unpack_from("<I", data, a + 4)[0]
                if name < len(ids) and ids[name] == CONFIG_CHANGES:
                    value = struct.unpack_from("<I", data, a + 16)[0]
                    struct.pack_into("<I", data, a + 16, value | ASSETS_PATHS)
                    print("configChanges %08x -> %08x" % (value, value | ASSETS_PATHS))
                    done += 1
        at += size
    return bytes(data), done


if __name__ == "__main__":
    apk = sys.argv[1]
    with zipfile.ZipFile(apk) as z:
        files = [(i, z.read(i)) for i in z.infolist()]
    done = 0
    with zipfile.ZipFile(apk, "w") as z:
        for info, data in files:
            if info.filename == "AndroidManifest.xml":
                data, done = patch(data)
            z.writestr(info, data, info.compress_type)
    if not done:
        sys.exit("no configChanges in " + apk)
