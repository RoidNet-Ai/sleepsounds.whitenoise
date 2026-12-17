#!/usr/bin/env python3
"""Release-emulator proof walk for Sleep Sounds.

Drives the installed release APK (built with Google test ad units via
AD_TEST_MODE/AD_PROOF) through onboarding, paywall + discount close,
rewarded unlock, playback, save-mix interstitial and app-open on return,
taking screenshots and checking ADPROOF log lines. Exits non-zero when a
required proof is missing.
"""
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET

PKG = "com.roidnet.sleepsounds.whitenoise"
failures = []


def sh(*args, timeout=60):
    return subprocess.run(args, capture_output=True, text=True, timeout=timeout)


def adb(*args, timeout=60):
    return sh("adb", *args, timeout=timeout)


def dump():
    adb("shell", "uiautomator", "dump", "/sdcard/ui.xml")
    out = adb("exec-out", "cat", "/sdcard/ui.xml").stdout
    nodes = []
    try:
        root = ET.fromstring(out)
    except ET.ParseError:
        return nodes
    for n in root.iter("node"):
        nodes.append(n.attrib)
    return nodes


def find(text=None, desc=None, contains=False):
    for a in dump():
        for key, want in (("text", text), ("content-desc", desc)):
            if want is None:
                continue
            got = a.get(key, "")
            if (want in got) if contains else (got == want):
                m = re.match(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", a.get("bounds", ""))
                if m:
                    x1, y1, x2, y2 = map(int, m.groups())
                    return ((x1 + x2) // 2, (y1 + y2) // 2)
    return None


def tap_xy(x, y):
    adb("shell", "input", "tap", str(x), str(y))
    time.sleep(1.5)


def tap_text(text, timeout=30, contains=False, required=True):
    end = time.time() + timeout
    while time.time() < end:
        pos = find(text=text, contains=contains) or find(desc=text, contains=contains)
        if pos:
            print(f"TAP {text!r} at {pos}", flush=True)
            tap_xy(*pos)
            return True
        time.sleep(2)
    print(f"NOT FOUND {text!r}", flush=True)
    if required:
        failures.append(f"tap:{text}")
    return False


def tap_text_last(text, timeout=15):
    end = time.time() + timeout
    while time.time() < end:
        hits = []
        for a in dump():
            if a.get("text") == text or a.get("content-desc") == text:
                m = re.match(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", a.get("bounds", ""))
                if m:
                    x1, y1, x2, y2 = map(int, m.groups())
                    hits.append(((x1 + x2) // 2, (y1 + y2) // 2))
        if hits:
            print(f"TAP-LAST {text!r} at {hits[-1]} of {len(hits)}", flush=True)
            tap_xy(*hits[-1])
            return True
        time.sleep(2)
    failures.append(f"tap-last:{text}")
    return False


def wait_text(text, timeout=30, contains=False):
    end = time.time() + timeout
    while time.time() < end:
        if find(text=text, contains=contains) or find(desc=text, contains=contains):
            print(f"SEEN {text!r}", flush=True)
            return True
        time.sleep(2)
    print(f"NOT SEEN {text!r}", flush=True)
    return False


def shot(name):
    adb("shell", "screencap", "-p", f"/sdcard/{name}.png")
    adb("pull", f"/sdcard/{name}.png", f"{name}.png")
    print(f"SHOT {name}.png", flush=True)


def swipe_up():
    adb("shell", "input", "swipe", "540", "1800", "540", "700", "400")
    time.sleep(2)


def swipe_down():
    adb("shell", "input", "swipe", "24", "1500", "24", "2100", "300")
    time.sleep(2)


def close_ad(name, wait=45):
    """Wait for a full-screen test ad, screenshot, then close it."""
    time.sleep(6)
    shot(name)
    end = time.time() + wait
    while time.time() < end:
        if find(text="All sounds are open now. Enjoy your night."):
            return True
        # Test ads expose a Close button (text or content-desc) after the
        # countdown; also try the top corners where the X usually sits.
        if tap_text("Continue to app", timeout=3, required=False):
            time.sleep(3)
            return True
        if tap_text("Close", timeout=3, required=False):
            time.sleep(3)
            return True
        # Full-screen test ads put their X at the top-right corner.
        tap_xy(1019, 190)
        time.sleep(3)
        if find(text="Sounds"):
            return True
        adb("shell", "input", "keyevent", "4")  # back, once per loop
        time.sleep(3)
        if find(text="Sounds") or find(text="Unlock all sounds tonight") or find(
            text="All sounds are open now. Enjoy your night."
        ):
            return True
    failures.append(f"close-ad:{name}")
    return False


def main():
    adb("shell", "logcat", "-c")
    adb("shell", "monkey", "-p", PKG, "-c", "android.intent.category.LAUNCHER", "1")
    time.sleep(8)
    shot("proof01_onboarding")
    # Onboarding -> paywall (gated). Skip is top-end.
    tap_text("Skip", timeout=30)
    time.sleep(6)  # let offers load
    shot("proof02_paywall")
    # Close first paywall -> discount (welcome) offer when it loaded.
    tap_text("Close", timeout=20)
    time.sleep(4)
    shot("proof03_after_paywall_close")
    if wait_text("welcome offer", timeout=5, contains=True) or find(desc="Close"):
        # Discount paywall (or still on a paywall): close it to go home.
        if not find(text="Sounds"):
            tap_text("Close", timeout=15, required=False)
            time.sleep(4)
    if not wait_text("Sounds", timeout=30):
        failures.append("home-not-reached")
    shot("proof04_sounds")
    # Native ad sits after the first 12 sounds.
    swipe_up()
    swipe_up()
    time.sleep(4)
    shot("proof05_native_scroll")
    for _ in range(6):
        swipe_down()
    time.sleep(3)
    shot("proof06_sounds_top")
    # Rewarded: entry card -> confirm -> video -> unlock.
    if tap_text("Watch video", timeout=30):
        time.sleep(2)
        shot("proof07_rewarded_confirm")
        # Confirm dialog button has the same label; it is the last match.
        tap_text_last("Watch video", timeout=15)
        close_ad("proof08_rewarded_ad", wait=120)
        time.sleep(3)
        shot("proof09_rewarded_done")
        if not wait_text("All sounds are open", timeout=15, contains=True):
            failures.append("rewarded-unlock-not-visible")
    # Play a free sound; media session must report playing.
    tap_text("White Noise", timeout=30, contains=True)
    # First play asks notification permission (media notification).
    tap_text("Allow", timeout=10, required=False)
    time.sleep(3)
    time.sleep(6)
    shot("proof10_playing_banner")
    media = adb("shell", "dumpsys", "media_session").stdout
    for line in media.splitlines():
        if "state=" in line or PKG in line:
            print("MEDIA>", line.strip()[:200], flush=True)
    playing = "state=3" in media or "STATE_PLAYING" in media
    print("MEDIA playing:", playing, flush=True)
    if not playing:
        failures.append("playback-not-active")
    # Pause from the now-playing bar, open the mixer, save a mix:
    # the interstitial shows at this natural break (not while playing).
    tap_text("Pause", timeout=20, required=False)
    time.sleep(2)
    tap_text("Mixer", timeout=20, required=False, contains=True)  # now-playing bar
    time.sleep(3)
    shot("proof11_mixer")
    if tap_text("Save mix", timeout=20, required=False):
        time.sleep(2)
        adb("shell", "input", "text", "Proof")
        time.sleep(1)
        tap_text("Save", timeout=15)
        close_ad("proof12_interstitial", wait=45)
        time.sleep(3)
        shot("proof13_after_interstitial")
    else:
        failures.append("save-mix-not-found")
    # App-open: wait out the 30s full-screen cooldown, go home, return.
    print("waiting 35s cooldown before app-open check", flush=True)
    time.sleep(35)
    adb("shell", "input", "keyevent", "3")  # home
    time.sleep(8)
    adb("shell", "monkey", "-p", PKG, "-c", "android.intent.category.LAUNCHER", "1")
    close_ad("proof14_appopen", wait=45)
    time.sleep(3)
    shot("proof15_home_again")
    # Launcher icon proof.
    adb("shell", "input", "keyevent", "3")
    time.sleep(2)
    swipe_up()
    time.sleep(3)
    shot("proof16_launcher")
    if not wait_text("Sleep Sounds", timeout=10, contains=True):
        print("launcher label not on this drawer page (screenshot kept)", flush=True)
    # Logs.
    log = adb("shell", "logcat", "-d").stdout
    open("logcat_full.txt", "w").write(log)
    for tag in [
        "banner loaded",
        "native loaded",
        "rewarded shown",
        "rewarded earned",
        "interstitial shown",
        "appopen shown",
    ]:
        ok = f"ADPROOF {tag}" in log
        print(f"LOG {tag}: {'OK' if ok else 'MISSING'}", flush=True)
        if not ok:
            failures.append(f"log:{tag}")
    if "FATAL EXCEPTION" in log:
        failures.append("fatal-exception")
        print("FATAL EXCEPTION in logcat", flush=True)
    alive = adb("shell", "pidof", PKG).stdout.strip()
    print("PID", alive, flush=True)
    if failures:
        print("PROOF FAILURES:", failures, flush=True)
        return 1
    print("AD PROOF PASS", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
