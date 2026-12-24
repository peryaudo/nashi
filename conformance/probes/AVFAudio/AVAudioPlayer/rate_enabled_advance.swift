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
func probe_AVFAudio_AVAudioPlayer_rate_enabled_advance(_ r: Recorder) {
    let rates: [(String, Float)] = [("one", 1), ("double", 2), ("half", 0.5), ("quarter", 0.25), ("oneAndHalf", 1.5),
                                    ("four", 4), ("zero", 0), ("negative", -1)]
    let bytes = wav(seconds: 3)
    var players: [String: AVAudioPlayer] = [:]
    for (label, rate) in rates {
        let player = try! AVAudioPlayer(data: bytes)
        player.enableRate = true
        player.rate = rate
        player.prepareToPlay()
        player.currentTime = 0.8
        players[label] = player
    }
    for (label, _) in rates { r.record(label + "_answer", players[label]!.play()) }
    ProbeRunLoop.run(for: 0.15)
    let first = players.mapValues { $0.currentTime }
    ProbeRunLoop.run(for: 0.3)
    let gained = players.mapValues { $0.currentTime }.merging(first) { $0 - $1 }
    for label in ["double", "half"] {
        let value = gained[label]!
        r.record(label, ["fast": value > 0.45, "normal": value > 0.22 && value <= 0.45, "slow": value > 0.08 && value <= 0.22])
    }
    func band(_ ratio: Double) -> String {
        let edges: [(Double, String)] = [(-0.1, "backward"), (0.1, "still"), (0.37, "quarter"), (0.75, "half"),
                                         (1.25, "one"), (1.75, "oneAndHalf"), (3, "double"), (5, "fourfold")]
        return edges.first { ratio < $0.0 }?.1 ?? "more"
    }
    for (label, _) in rates {
        let player = players[label]!
        r.record(label + "_readBack", player.rate)
        r.record(label + "_playing", player.isPlaying)
        if label != "one" { r.record(label + "_speed", band(gained[label]! / gained["one"]!)) }
    }
    for player in players.values { player.stop() }
}
