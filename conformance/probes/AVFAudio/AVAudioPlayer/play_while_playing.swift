// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

private func wav(seconds: Double, rate: Int = 8000, channels: Int = 1, bits: Int = 16, float: Bool = false,
                 amplitude: Double = 0.5, hz: Double = 500) -> Data {
    let frames = Int((seconds * Double(rate)).rounded())
    let width = bits / 8
    var data = Data()
    func put(_ value: UInt64, _ count: Int) {
        for i in 0..<count { data.append(UInt8(truncatingIfNeeded: value >> (8 * i))) }
    }
    let payload = frames * channels * width
    data.append(contentsOf: Array("RIFF".utf8)); put(UInt64(36 + payload), 4)
    data.append(contentsOf: Array("WAVEfmt ".utf8)); put(16, 4)
    put(float ? 3 : 1, 2); put(UInt64(channels), 2); put(UInt64(rate), 4)
    put(UInt64(rate * channels * width), 4); put(UInt64(channels * width), 2); put(UInt64(bits), 2)
    data.append(contentsOf: Array("data".utf8)); put(UInt64(payload), 4)
    for i in 0..<frames {
        let x = amplitude * sin(2 * Double.pi * hz * Double(i) / Double(rate))
        for _ in 0..<channels {
            if float && bits == 32 { put(UInt64(Float(x).bitPattern), 4) }
            else if float { put(x.bitPattern, 8) }
            else if bits == 8 { put(UInt64(128 + Int((x * 127).rounded())), 1) }
            else {
                let full = Double((Int64(1) << (bits - 1)) - 1)
                put(UInt64(bitPattern: Int64((x * full).rounded())), width)
            }
        }
    }
    return data
}

@MainActor
func probe_AVFAudio_AVAudioPlayer_play_while_playing(_ r: Recorder) {
    let player = try! AVAudioPlayer(data: wav(seconds: 0.9))
    player.play()
    let later = try! AVAudioPlayer(data: wav(seconds: 0.9))
    let past = try! AVAudioPlayer(data: wav(seconds: 0.9))
    later.play()
    past.play()
    ProbeRunLoop.run(for: 0.3)
    let before = player.currentTime
    r.record("answer", player.play())
    r.record("playing", player.isPlaying)
    r.record("keptPosition", player.currentTime >= before - 0.05)
    r.record("restarted", player.currentTime < 0.05)
    func again(_ label: String, _ other: AVAudioPlayer, _ offset: Double) -> Double {
        let before = other.currentTime
        r.record(label + "_answer", other.play(atTime: other.deviceCurrentTime + offset))
        r.record(label + "_playing", other.isPlaying)
        r.record(label + "_rewound", other.currentTime < 0.05)
        r.record(label + "_kept", other.currentTime >= before - 0.05)
        return other.currentTime
    }
    let laterTime = again("atLater", later, 0.4)
    let pastTime = again("atPast", past, -1)
    ProbeRunLoop.run(for: 0.2)
    r.record("atLater_advancedAfter", later.currentTime - laterTime > 0.08)
    r.record("atPast_advancedAfter", past.currentTime - pastTime > 0.08)
    later.stop()
    past.stop()
    player.stop()
}
