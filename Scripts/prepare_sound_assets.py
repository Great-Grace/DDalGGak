#!/usr/bin/env python3
import os
import subprocess
import urllib.parse
import urllib.request

BASE_URL = "https://raw.githubusercontent.com/dusklinux/wayclick_soundpacks/master"

PROFILES = {
    "blue": {
        "folder": "kailh_box_white",
        "standard": [
            "kboxwh - 01.mp3",
            "kboxwh - 02.mp3",
            "kboxwh - 03.mp3",
            "kboxwh - 04.mp3",
            "kboxwh - 05.mp3",
            "kboxwh - 06.mp3",
        ],
        "spacebar": "Untitled Clip.mp3",
        "enterBackspace": "enter.mp3",
        "modifier": "alt.mp3",
    },
    "brown": {
        "folder": "cherry_mx_brown_pbt",
        "standard": [
            "key_30.ogg",
            "key_31.ogg",
            "key_32.ogg",
            "key_33.ogg",
            "key_34.ogg",
            "key_35.ogg",
        ],
        "spacebar": "key_57.ogg",
        "enterBackspace": "key_28.ogg",
        "modifier": "key_42.ogg",
    },
    "red": {
        "folder": "cherry_mx_red_pbt",
        "standard": [
            "key_30.ogg",
            "key_31.ogg",
            "key_32.ogg",
            "key_33.ogg",
            "key_34.ogg",
            "key_35.ogg",
        ],
        "spacebar": "key_57.ogg",
        "enterBackspace": "key_28.ogg",
        "modifier": "key_42.ogg",
    },
    "thock": {
        "folder": "nk_cream",
        "standard": [
            "a.wav",
            "b.wav",
            "c.wav",
            "d.wav",
            "e.wav",
            "f.wav",
        ],
        "spacebar": "space.wav",
        "enterBackspace": "enter.wav",
        "modifier": "shift.wav",
    },
}

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
REPO_ROOT = os.path.dirname(SCRIPT_DIR)
NATIVE_SOUNDS_DIR = os.path.join(REPO_ROOT, "Sources", "DDalGGakMac", "Resources", "Sounds")
ASSETS_SOUNDS_DIR = os.path.join(REPO_ROOT, "Assets", "Sounds")
WEB_SOUNDS_DIR = os.path.join(REPO_ROOT, "web", "public", "sounds")
CACHE_DIR = os.path.join("/tmp", "ddalggak_sound_cache")

def download_file(url, target_path):
    os.makedirs(os.path.dirname(target_path), exist_ok=True)
    if os.path.exists(target_path) and os.path.getsize(target_path) > 0:
        return
    req = urllib.request.Request(url, headers={"User-Agent": "DDalGGak-Sound-Fetcher"})
    with urllib.request.urlopen(req) as resp, open(target_path, "wb") as f:
        f.write(resp.read())

def convert_to_wav(src_path, dst_wav):
    os.makedirs(os.path.dirname(dst_wav), exist_ok=True)
    cmd = [
        "ffmpeg", "-y", "-i", src_path,
        "-ar", "44100",
        "-ac", "1",
        "-c:a", "pcm_s16le",
        dst_wav
    ]
    subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True)

def convert_to_mp3(src_path, dst_mp3):
    os.makedirs(os.path.dirname(dst_mp3), exist_ok=True)
    cmd = [
        "ffmpeg", "-y", "-i", src_path,
        "-ar", "44100",
        "-ac", "1",
        "-b:a", "128k",
        dst_mp3
    ]
    subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True)

def main():
    os.makedirs(CACHE_DIR, exist_ok=True)
    print("Preparing high-fidelity studio mechanical switch soundpacks...")

    for profile_id, cfg in PROFILES.items():
        folder = cfg["folder"]
        print(f"Processing profile [{profile_id}] from {folder}...")

        # Process standard variants
        for idx, filename in enumerate(cfg["standard"], start=1):
            encoded_name = urllib.parse.quote(filename)
            url = f"{BASE_URL}/{folder}/{encoded_name}"
            cached_src = os.path.join(CACHE_DIR, f"{folder}_{filename}")
            download_file(url, cached_src)

            # Native WAV (44.1kHz 16-bit mono)
            wav_name = f"standard_{idx:02d}.wav"
            dst_native_wav = os.path.join(NATIVE_SOUNDS_DIR, profile_id, wav_name)
            dst_assets_wav = os.path.join(ASSETS_SOUNDS_DIR, profile_id, wav_name)
            convert_to_wav(cached_src, dst_native_wav)
            convert_to_wav(cached_src, dst_assets_wav)

            # Web MP3
            mp3_name = f"standard_{idx:02d}.mp3"
            dst_web_mp3 = os.path.join(WEB_SOUNDS_DIR, profile_id, mp3_name)
            convert_to_mp3(cached_src, dst_web_mp3)

        # Process special categories
        for cat in ["spacebar", "enterBackspace", "modifier"]:
            filename = cfg[cat]
            encoded_name = urllib.parse.quote(filename)
            url = f"{BASE_URL}/{folder}/{encoded_name}"
            cached_src = os.path.join(CACHE_DIR, f"{folder}_{filename}")
            download_file(url, cached_src)

            wav_name = f"{cat}.wav"
            dst_native_wav = os.path.join(NATIVE_SOUNDS_DIR, profile_id, wav_name)
            dst_assets_wav = os.path.join(ASSETS_SOUNDS_DIR, profile_id, wav_name)
            convert_to_wav(cached_src, dst_native_wav)
            convert_to_wav(cached_src, dst_assets_wav)

            mp3_name = f"{cat}.mp3"
            dst_web_mp3 = os.path.join(WEB_SOUNDS_DIR, profile_id, mp3_name)
            convert_to_mp3(cached_src, dst_web_mp3)

    print("All soundpack assets prepared and converted successfully.")

if __name__ == "__main__":
    main()
