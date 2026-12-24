# SPDX-License-Identifier: Apache-2.0
"""`nashi run --audio device` against a sound device that is a pipe: ALSA's file plugin over its
null device, which this test reads at the pace of the samples. No sound hardware or server is used."""
import array
import json
import os
from pathlib import Path
import subprocess
import tempfile
import threading
import time
import unittest


HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
HANG_LIMIT = 300
FRAME = 8               # two 32-bit floats
RATE = 48000


class Sink(threading.Thread):
    """Reads the device's frames, no faster than a device would play them."""

    def __init__(self, path):
        super().__init__(daemon=True)
        self.path, self.data, self.done = path, bytearray(), False

    def run(self):
        while not self.done:
            with open(self.path, "rb", buffering=0) as pipe:        # waits for the writer
                start, read = time.monotonic(), 0
                while True:
                    block = pipe.read(4096)
                    if not block:
                        break
                    self.data += block
                    read += len(block)
                    ahead = read / (FRAME * RATE) - (time.monotonic() - start)
                    if ahead > 0:
                        time.sleep(ahead)

    def stop(self):
        self.done = True
        try:        # lets a waiting open return
            os.close(os.open(self.path, os.O_WRONLY | os.O_NONBLOCK))
        except OSError:
            pass
        self.join(HANG_LIMIT)


def sounds(samples):
    """The stretches of frames that are not silence, split at gaps longer than 0.1 s."""
    found = []
    for i in range(len(samples) // 2):
        if samples[2 * i] or samples[2 * i + 1]:
            if found and i - found[-1][1] < RATE // 10:
                found[-1][1] = i + 1
            else:
                found.append([i, i + 1])
    return found


class AudioDeviceTests(unittest.TestCase):
    def test_samples_reach_the_device_with_volume_pan_and_rate(self):
        with tempfile.TemporaryDirectory(prefix="nashi-audio-") as scratch:
            scratch = Path(scratch)
            executable = scratch / "audio-app"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "5",
                 *flags["swiftc_flags"], str(HERE / "AudioDeviceApp.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)

            pipe = scratch / "device"
            os.mkfifo(pipe)
            config = scratch / "asound.conf"
            config.write_text(
                'pcm.!default { type plug slave { pcm "sink" format FLOAT_LE rate %d channels 2 } }\n'
                'pcm.sink { type file slave.pcm "silent" file "%s" format "raw" }\n'
                'pcm.silent { type null }\n' % (RATE, pipe))
            # A PulseAudio server that is not there leaves ALSA.
            env = dict(os.environ, ALSA_CONFIG_PATH=str(config), PULSE_SERVER="unix:" + str(scratch / "none"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=env,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("install", "audio-app", executable)
            sink = Sink(pipe)
            sink.start()
            try:
                command("run", "audio-app", "--audio", "device", "--wait")
            finally:
                sink.stop()
            samples = array.array("f", bytes(sink.data[:len(sink.data) // FRAME * FRAME]))

        heard = sounds(samples)
        self.assertEqual(len(heard), 2, heard)
        start, end = heard[0]
        # One second, played once through: no change while playing rewound or cut it.
        self.assertAlmostEqual((end - start) / RATE, 1.0, delta=0.01)
        left, right = samples[2 * start:2 * end:2], samples[2 * start + 1:2 * end:2]
        # Pan -0.5 halves the right side.
        for l, r in zip(left, right):
            self.assertAlmostEqual(r, l / 2, delta=1e-4)
        # The level rises with every frame, so dividing out the volume gives the clip back.
        changes = [i for i in range(1, len(left)) if left[i] < left[i - 1]]
        self.assertEqual(len(changes), 1, changes[:10])
        change = changes[0]
        self.assertTrue(0.4 < change / RATE < 0.85, change / RATE)
        for i in range(0, len(left), 97):
            volume = 0.5 if i < change else 0.25
            self.assertAlmostEqual(left[i], (0.25 + 0.5 * i / RATE) * volume, delta=1e-3, msg=i)
        # Twice the rate: half as long, the tone's 480 Hz kept.
        start, end = heard[1]
        self.assertAlmostEqual((end - start) / RATE, 0.4, delta=0.03)
        tone = samples[2 * start:2 * end:2]
        middle = tone[RATE // 10:RATE // 5]
        cycles = sum(1 for a, b in zip(middle, middle[1:]) if a < 0 <= b)
        self.assertAlmostEqual(cycles, 48, delta=3)


if __name__ == "__main__":
    unittest.main()
