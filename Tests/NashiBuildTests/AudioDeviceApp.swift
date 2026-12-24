// SPDX-License-Identifier: Apache-2.0
// Plays a constant level through AVAudioPlayer for test_audio.py: one WAV at volume 0.5 and pan
// -0.5 with a volume change while it plays, then, after a gap, one at twice the rate.
import AVFAudio
import Foundation

/// A mono 16-bit WAV at 48000 Hz. Each sample is its level plus a slow rise, so that a repeated or
/// skipped stretch of it shows.
func wave(seconds: Double, level: (Double) -> Double) -> Data {
    let frames = Int(seconds * 48000)
    var data = Data()
    func put(_ value: Int, _ count: Int) {
        for i in 0..<count { data.append(UInt8(truncatingIfNeeded: value >> (8 * i))) }
    }
    data.append(contentsOf: Array("RIFF".utf8)); put(36 + frames * 2, 4)
    data.append(contentsOf: Array("WAVEfmt ".utf8)); put(16, 4); put(1, 2); put(1, 2); put(48000, 4)
    put(96000, 4); put(2, 2); put(16, 2)
    data.append(contentsOf: Array("data".utf8)); put(frames * 2, 4)
    for i in 0..<frames { put(Int((level(Double(i) / 48000) * 32768).rounded()), 2) }
    return data
}

func spin(_ seconds: Double) {
    let end = Date(timeIntervalSinceNow: seconds)
    while Date() < end { _ = RunLoop.current.run(mode: .default, before: end) }
}

let first = try! AVAudioPlayer(data: wave(seconds: 1) { 0.25 + 0.5 * $0 })
first.volume = 0.5
first.pan = -0.5
precondition(first.play())
// Each of these leaves the device where it is.
spin(0.3)
first.pan = -0.5
precondition(first.play())
precondition(first.prepareToPlay())
spin(0.3)
first.volume = 0.25
spin(0.9)

let second = try! AVAudioPlayer(data: wave(seconds: 0.8) { 0.5 * sin(2 * Double.pi * 480 * $0) })
second.enableRate = true
second.rate = 2
precondition(second.play())
spin(0.9)
