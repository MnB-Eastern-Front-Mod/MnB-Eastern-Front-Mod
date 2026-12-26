#!/usr/bin/env python3
"""
Batch convert all .m4a files in a folder to .wav
Output goes into a sibling folder (same parent directory).
"""

import shutil
import subprocess
from pathlib import Path

# ========== CONFIG ==========
INPUT_DIR  = Path("m4a")   # ← change this
OUTPUT_DIR = INPUT_DIR.parent / "wav"    # sibling folder
# ============================

OUTPUT_DIR.mkdir(exist_ok=True)

m4a_files = list(INPUT_DIR.glob("*.m4a")) + list(INPUT_DIR.glob("*.M4A"))

if not m4a_files:
    print(f"No .m4a files found in {INPUT_DIR}")
    exit(1)

ffmpeg = shutil.which("ffmpeg")
if ffmpeg is None:
    print("FFmpeg was not found. Install FFmpeg and make sure it is available on PATH.")
    exit(1)

print(f"Found {len(m4a_files)} file(s). Converting...\n")

for src in m4a_files:
    dst = OUTPUT_DIR / (src.stem + ".wav")

    # Skip if already exists (remove this check if you want to overwrite)
    if dst.exists():
        print(f"⏭  Skipping (already exists): {dst.name}")
        continue

    cmd = [
        ffmpeg,
        "-n",               # don't overwrite
        "-i", str(src),
        "-acodec", "pcm_s16le",   # standard 16-bit PCM WAV
        "-ar", "44100",           # sample rate (change if you need 48k, 16k, etc.)
        "-ac", "2",               # stereo (use 1 for mono)
        str(dst)
    ]

    print(f"Converting: {src.name} → {dst.name}")
    result = subprocess.run(cmd, capture_output=True, text=True)

    if result.returncode == 0:
        print(f"  ✓ Done")
    else:
        print(f"  ✗ Failed")
        print(result.stderr[-500:] if result.stderr else "No error output")

print(f"\nFinished. WAVs are in: {OUTPUT_DIR}")