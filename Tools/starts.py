"""Starts Kit again and again, and times when the page over Home shows up. Run: python3 starts.py <phone> <app> <rounds> <folder>"""
import pathlib, struct, subprocess, sys, time
phone, app, rounds, folder = sys.argv[1], sys.argv[2], int(sys.argv[3]), pathlib.Path(sys.argv[4])
folder.mkdir(parents=True, exist_ok=True)
MODES = {"picture": ["-open", "balance"], "tapped": ["-tapped", "YES"], "fixed": ["-tapped", "YES", "-fixed", "YES"]}

def simctl(*words):
    return subprocess.run(["xcrun", "simctl", *words], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def brightest():
    """Home's orange is 255 at the top. With a page over it, about 204."""
    simctl("io", phone, "screenshot", "--type=bmp", "shot.bmp")
    b = open("shot.bmp", "rb").read()
    start, w, h, bits = *struct.unpack_from("<I", b, 10), *struct.unpack_from("<ii", b, 18), *struct.unpack_from("<H", b, 28)
    x, y, rows = w // 2, int(abs(h) * .06), abs(h)
    at = start + (y if h < 0 else rows - 1 - y) * (((w * bits + 31) // 32) * 4) + x * (bits // 8)
    return sorted(b[at:at + 3])[-1]

simctl("install", phone, app)
simctl("launch", phone, "app.kit.saver", "-demo")
time.sleep(10)
print("Home is", brightest(), flush=True)
for n in range(rounds):
    for mode, words in MODES.items():
        simctl("launch", "--terminate-running-process", phone, "app.kit.saver", "-AppleLocale", "en_IN", "-demo", *words)
        begin, came = time.time(), None
        while time.time() - begin < 13:
            if brightest() < 225:
                came = time.time() - begin
                break
            time.sleep(.3)
        if came:
            print(f"{mode:8} {n:2} {came:5.1f}", flush=True)
        else:
            simctl("io", phone, "screenshot", str(folder / f"{mode}-{n}.png"))
            time.sleep(max(0, 21 - (time.time() - begin)))
            print(f"{mode:8} {n:2} never, and the next page:", "opens" if brightest() < 225 else "is blocked too", flush=True)
            simctl("io", phone, "screenshot", str(folder / f"{mode}-{n}-next.png"))
