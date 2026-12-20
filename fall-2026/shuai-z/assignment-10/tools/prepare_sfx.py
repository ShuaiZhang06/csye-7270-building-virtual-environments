"""Make the game file for the one new sound of Assignment 10, SFX-HEAL.

The method is Assignment 2's (../assignment-2/design/tools/prepare_sfx.py):
cut the accepted take to the start and end below (the start is where the
sound becomes audible, so it plays on the frame Rudy drinks), fade in and out,
mix to mono, normalize the peak to -1 dBFS, and write 16-bit WAV at the take's
sample rate into game/systems/audio/sfx/. The take has no XMP chunk, so none is
copied. It writes only the files in CUTS, never one of Assignment 2's six.

The cut points were chosen from a 10 ms loudness envelope of the take.

Usage, from assignment-10/:
  python3 -I tools/prepare_sfx.py           write the game file
  python3 -I tools/prepare_sfx.py --check   rebuild it in memory and compare
                                            it with the game file, byte for byte
"""

import hashlib
import io
import sys
import wave
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "game" / "systems" / "audio" / "sfx"

PEAK_DBFS = -1.0

# ID: (accepted take, start ms, end ms, fade-in ms, fade-out ms)
CUTS = {
    # Before 60 ms the take is more than 31 dB under its peak (at 97 ms), so
    # the peak comes 37 ms after the touch. From 680 ms it stays about 40 dB or more under
    # its loudest 10 ms, and from 870 ms more than 60 dB under it.
    "SFX-HEAL": ("generated/raw/SFX-HEAL-03.wav", 60, 880, 5, 200),
}

ASSIGNMENT_2 = {"SFX-JUMP", "SFX-STOMP", "SFX-HURT", "SFX-PORTAL", "SFX-SLASH", "SFX-PICKUP"}


def read(path: Path) -> tuple[np.ndarray, int]:
    with wave.open(str(path)) as w:
        assert w.getsampwidth() == 2, f"{path.name}: expected 16-bit PCM"
        rate = w.getframerate()
        data = np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16)
        data = data.reshape(-1, w.getnchannels()).astype(np.float64) / 32768.0
    return data.mean(axis=1), rate


def prepare(take: str, start_ms: int, end_ms: int, fade_in_ms: int, fade_out_ms: int) -> tuple[np.ndarray, int]:
    mono, rate = read(ROOT / take)
    clip = mono[rate * start_ms // 1000 : rate * end_ms // 1000].copy()
    fade_in = rate * fade_in_ms // 1000
    fade_out = rate * fade_out_ms // 1000
    clip[:fade_in] *= np.linspace(0.0, 1.0, fade_in)
    clip[-fade_out:] *= np.linspace(1.0, 0.0, fade_out)
    clip *= 10 ** (PEAK_DBFS / 20) / np.abs(clip).max()
    return clip, rate


def encode(mono: np.ndarray, rate: int) -> bytes:
    pcm = np.round(np.clip(mono, -1.0, 1.0) * 32767.0).astype(np.int16)
    buf = io.BytesIO()
    with wave.open(buf, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(pcm.tobytes())
    return buf.getvalue()


def loudest_100ms(mono: np.ndarray, rate: int) -> float:
    win = rate // 10
    best = max(np.sqrt(np.mean(mono[i : i + win] ** 2)) for i in range(0, len(mono) - win + 1, rate // 100))
    return 20 * np.log10(best)


def main() -> int:
    check = sys.argv[1:] == ["--check"]
    assert sys.argv[1:] in ([], ["--check"]), __doc__
    assert not ASSIGNMENT_2 & CUTS.keys(), "refusing to write one of Assignment 2's sounds"
    failed = 0
    for sound_id, cut in CUTS.items():
        clip, rate = prepare(*cut)
        data = encode(clip, rate)
        path = OUT / f"{sound_id}.wav"
        digest = hashlib.sha256(data).hexdigest()
        line = (f"{sound_id}.wav  {len(clip) / rate * 1000:.0f} ms, mono, {rate} Hz, 16-bit, "
                f"peak {20 * np.log10(np.abs(clip).max()):.2f} dBFS, loudest 100 ms {loudest_100ms(clip, rate):.1f} dBFS RMS, "
                f"from {cut[0]} {cut[1]}-{cut[2]} ms, sha256 {digest}")
        if check:
            same = path.is_file() and path.read_bytes() == data
            failed += not same
            print(("same    " if same else "DIFFERS ") + line)
        else:
            path.write_bytes(data)
            print("wrote   " + line)
    if check:
        print("check: PASS" if not failed else f"check: FAIL ({failed})")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
