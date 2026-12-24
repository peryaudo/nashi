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

private final class Log: NSObject, AVAudioPlayerDelegate {
    var flags: [Bool] = []
    var errors = 0
    var onMain: [Bool] = []
    var states: [[String: Any]] = []

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        flags.append(flag)
        onMain.append(Thread.isMainThread)
        states.append(["playing": player.isPlaying, "atZero": player.currentTime == 0,
                       "atLength": abs(player.currentTime - player.duration) < 0.000001])
    }

    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: (any Error)?) {
        errors += 1
    }
}

@MainActor
func probe_AVFAudio_AVAudioPlayer_end_while_default_mode_idle(_ r: Recorder) {
    let log = Log()
    let player = try! AVAudioPlayer(data: wav(seconds: 0.15))
    player.delegate = log
    player.play()
    let mode = RunLoop.Mode("example.nashi.private")
    let timer = Timer(timeInterval: 0.02, repeats: true) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    let limit = Date(timeIntervalSinceNow: 0.5)
    while Date() < limit { _ = RunLoop.current.run(mode: mode, before: limit) }
    timer.invalidate()
    r.record("duringPrivateMode", log.flags.count)
    r.record("playingThen", player.isPlaying)
    ProbeRunLoop.run(for: 0.2)
    r.record("afterDefaultMode", log.flags.count)
}
