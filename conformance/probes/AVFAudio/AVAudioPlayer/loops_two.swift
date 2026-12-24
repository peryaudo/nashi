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

private final class Clock: NSObject, AVAudioPlayerDelegate {
    var at: Double?
    var flags: [Bool] = []
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        at = Date().timeIntervalSinceReferenceDate
        flags.append(flag)
    }
}

@MainActor
func probe_AVFAudio_AVAudioPlayer_loops_two(_ r: Recorder) {
    let length = 0.12
    let counts = [0, 1, 2, 3, 5]
    let bytes = wav(seconds: length)
    let clocks = counts.map { _ in Clock() }
    let players = counts.indices.map { index -> AVAudioPlayer in
        let player = try! AVAudioPlayer(data: bytes)
        player.delegate = clocks[index]
        player.numberOfLoops = counts[index]
        player.prepareToPlay()
        return player
    }
    let twice = players[2]
    r.record("loops", twice.numberOfLoops)
    for player in players { player.play() }
    ProbeRunLoop.run(for: 0.17)
    r.record("playingInSecondPass", twice.isPlaying)
    r.record("restarted", twice.currentTime < 0.1)
    r.record("duration", twice.duration)
    r.record("callsInSecondPass", clocks[2].flags.count)
    ProbeRunLoop.run(until: { clocks.allSatisfy { $0.at != nil } }, timeout: 0.7)
    r.record("playingLate", twice.isPlaying)
    r.record("flags", clocks[2].flags)
    for (index, count) in counts.enumerated() {
        r.record("calls_\(count)", clocks[index].flags.count)
        // Passes beyond the one of the player with no loops, from the arrival times.
        var extra: Int?
        if let first = clocks[0].at, let own = clocks[index].at {
            extra = Int(((own - first) / length).rounded())
        }
        r.record("extraPasses_\(count)", extra)
    }
    for player in players { player.stop() }
}
