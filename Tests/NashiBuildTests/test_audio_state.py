# SPDX-License-Identifier: Apache-2.0
"""`nashi audio` on a running app: docs/spec/NashiHost/SessionRequests.md, "Audio"."""
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import tempfile
import unittest


HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
HANG_LIMIT = 600
MANIFEST = """// swift-tools-version: 6.0
// SPDX-License-Identifier: Apache-2.0
import PackageDescription
let package = Package(
    name: "MinimalApp",
    platforms: [.iOS(.v18)],
    targets: [.executableTarget(name: "MinimalApp")]
)
"""

# Its MP3 frames hold one spectral line (MPEG-1 layer III, the fixed-length quadruple table), 1152
# samples each at 44100 Hz; its WAV files are 16-bit mono at 8000 Hz.
PLAYING_APP = r"""import AVFoundation
import Glibc
import UIKit

func wav(_ seconds: Int) -> Data {
    var data = Data()
    func put(_ value: Int, _ bytes: Int) { for i in 0..<bytes { data.append(UInt8(truncatingIfNeeded: value >> (8 * i))) } }
    let size = seconds * 16000
    data += "RIFF".utf8; put(36 + size, 4); data += "WAVEfmt ".utf8
    put(16, 4); put(1, 2); put(1, 2); put(8000, 4); put(16000, 4); put(2, 2); put(16, 2)
    data += "data".utf8; put(size, 4)
    for i in 0..<(seconds * 8000) { put(i / 10 % 2 == 0 ? 8000 : -8000, 2) }
    return data
}

func mp3(_ frames: Int) -> Data {
    var bits = ""
    func put(_ value: Int, _ count: Int) {
        for i in stride(from: count - 1, through: 0, by: -1) { bits += value >> i & 1 == 1 ? "1" : "0" }
    }
    put(0, 18)
    for _ in 0..<2 {
        put(13, 12); put(0, 9); put(210, 8); put(0, 28); put(1, 1)
    }
    for _ in 0..<2 { bits += "1111111111100" }
    var frame: [UInt8] = [0xff, 0xfb, 0x90, 0xc4]
    var rest = Substring(bits)
    while !rest.isEmpty {
        let byte = rest.prefix(8)
        frame.append(UInt8(byte, radix: 2)! << (8 - byte.count))
        rest = rest.dropFirst(8)
    }
    frame += Array(repeating: 0, count: 417 - frame.count)
    return Data(Array([[UInt8]](repeating: frame, count: frames).joined()))
}

func file(_ name: String, _ data: Data) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try! data.write(to: url)
    return url
}

class Delegate: UIResponder, UIApplicationDelegate {
    var players: [String: AVAudioPlayer] = [:]

    func after(_ seconds: Double, _ body: @escaping @MainActor () -> Void) {
        let deadline = DispatchTime.now() + seconds
        usleep(50_000)
        DispatchQueue.main.asyncAfter(deadline: deadline) { MainActor.assumeIsolated(body) }
    }

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        after(10) {
            try! AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
            let music = try! AVAudioPlayer(contentsOf: file("music.mp3", mp3(100)))
            music.numberOfLoops = -1
            music.volume = 0.5
            let effect = try! AVAudioPlayer(contentsOf: file("effect.wav", wav(2)))
            let voice = try! AVAudioPlayer(data: wav(30))
            let faded = try! AVAudioPlayer(contentsOf: file("faded.wav", wav(30)))
            let dropped = try! AVAudioPlayer(contentsOf: file("dropped.wav", wav(30)))
            let idle = try! AVAudioPlayer(data: mp3(50))
            for player in [music, effect, voice, faded, dropped] { _ = player.play() }
            faded.setVolume(0.25, fadeDuration: 4)
            self.players = ["music": music, "effect": effect, "voice": voice, "faded": faded,
                            "dropped": dropped, "idle": idle]
        }
        after(12) {
            self.players["voice"]!.pause()
            self.players["dropped"] = nil
        }
        after(20) { try! AVAudioSession.sharedInstance().setActive(false) }
        return true
    }
}

UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
"""

SILENT_APP = """import UIKit

class Delegate: UIResponder, UIApplicationDelegate {}

UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
"""

UNTOUCHED = {"category": "AVAudioSessionCategorySoloAmbient", "mode": "AVAudioSessionModeDefault", "isActive": False}


class AudioStateTests(unittest.TestCase):
    def launch(self, scratch, source):
        package = Path(scratch) / "Minimal App"
        shutil.copytree(HERE / "MinimalApp", package)
        (package / "Package.swift").write_text(MANIFEST)
        (package / "Sources/MinimalApp/main.swift").write_text(source)

        def command(*arguments):
            result = subprocess.run([REPOSITORY / "nashi", *arguments], cwd=package,
                                    capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(result.returncode, 0, result.stderr)
            return result.stdout

        command("build")
        session = json.loads(command("run", "--json"))["session"]
        pid = int((package / ".nashi/sessions" / session / "pid").read_text())
        self.addCleanup(os.kill, pid, signal.SIGKILL)
        command("clock", "mode", "manual")
        return command

    def check(self, players, expected):
        self.assertEqual([player.get("file", "data") for player in players], [row[0] for row in expected])
        for player, (name, playing, time, duration, volume, loops, ended) in zip(players, expected):
            with self.subTest(name=name, time=time):
                self.assertEqual((player["isPlaying"], player["numberOfLoops"], player["reachedEnd"]),
                                 (playing, loops, ended))
                self.assertAlmostEqual(player["currentTime"], time, places=4)
                self.assertAlmostEqual(player["duration"], duration, places=4)
                self.assertAlmostEqual(player["volume"], volume, places=6)

    def test_players_and_session_follow_the_app(self):
        with tempfile.TemporaryDirectory(prefix="nashi-audio-state-") as scratch:
            command = self.launch(scratch, PLAYING_APP)
            read = lambda: json.loads(command("audio", "--json"))
            self.assertEqual(read(), {"session": UNTOUCHED, "players": []})
            music, long = 100 * 1152 / 44100, 50 * 1152 / 44100
            playing = {"category": "AVAudioSessionCategoryPlayback", "mode": "AVAudioSessionModeMoviePlayback",
                       "isActive": True}

            command("clock", "advance", "10")
            clock = command("clock")
            first = read()
            self.assertEqual(first["session"], playing)
            self.check(first["players"], [
                ("music.mp3", True, 0, music, 0.5, -1, False),
                ("effect.wav", True, 0, 2, 1, 0, False),
                ("data", True, 0, 30, 1, 0, False),
                ("faded.wav", True, 0, 30, 0.25, 0, False),
                ("dropped.wav", True, 0, 30, 1, 0, False),
                ("data", False, 0, long, 1, 0, False),
            ])
            self.assertEqual(read(), first)
            self.assertEqual(command("clock"), clock)

            command("clock", "advance", "1")
            self.assertAlmostEqual(read()["players"][1]["currentTime"], 1, places=4)

            command("clock", "advance", "2")
            later = read()
            self.check(later["players"], [
                ("music.mp3", True, 3 - music, music, 0.5, -1, False),
                ("effect.wav", False, 0, 2, 1, 0, True),
                ("data", False, 2, 30, 1, 0, False),
                ("faded.wav", True, 3, 30, 0.25, 0, False),
                ("data", False, 0, long, 1, 0, False),
            ])
            text = command("audio").splitlines()
            self.assertEqual(text[:2], ["session: category=AVAudioSessionCategoryPlayback "
                                        "mode=AVAudioSessionModeMoviePlayback isActive=true", "players: 5"])
            self.assertEqual(text[3], '  "effect.wav" isPlaying=false currentTime=0 duration=2 '
                                      "volume=1 numberOfLoops=0 reachedEnd=true")
            self.assertEqual(len(text), 7)

            command("clock", "advance", "8")
            self.assertEqual(read()["session"], dict(playing, isActive=False))
            command("lifecycle", "background")
            self.assertEqual(len(read()["players"]), 5)

    def test_an_app_without_a_player_lists_none(self):
        with tempfile.TemporaryDirectory(prefix="nashi-audio-state-") as scratch:
            command = self.launch(scratch, SILENT_APP)
            self.assertEqual(json.loads(command("audio", "--json")), {"session": UNTOUCHED, "players": []})
            self.assertEqual(command("audio").splitlines()[1:], ["players: 0"])


if __name__ == "__main__":
    unittest.main()
