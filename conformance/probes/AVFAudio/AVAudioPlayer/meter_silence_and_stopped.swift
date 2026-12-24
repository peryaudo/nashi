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
func probe_AVFAudio_AVAudioPlayer_meter_silence_and_stopped(_ r: Recorder) {
    let player = try! AVAudioPlayer(data: wav(seconds: 0.9, channels: 2, amplitude: 0))
    player.isMeteringEnabled = true
    player.updateMeters()
    r.record("stoppedAverage", player.averagePower(forChannel: 0))
    r.record("stoppedPeak", player.peakPower(forChannel: 0))
    player.play()
    let held = try! AVAudioPlayer(data: wav(seconds: 0.9))
    held.isMeteringEnabled = true
    held.play()
    let unmetered = try! AVAudioPlayer(data: wav(seconds: 0.9))
    unmetered.play()
    ProbeRunLoop.run(for: 0.3)
    unmetered.updateMeters()
    r.record("offAverage", unmetered.averagePower(forChannel: 0))
    r.record("offPeak", unmetered.peakPower(forChannel: 0))
    unmetered.isMeteringEnabled = true
    r.record("enabled", unmetered.isMeteringEnabled)
    r.record("beforeUpdateAverage", unmetered.averagePower(forChannel: 0))
    r.record("beforeUpdatePeak", unmetered.peakPower(forChannel: 0))
    unmetered.stop()
    player.updateMeters()
    r.record("leftAverage", player.averagePower(forChannel: 0))
    r.record("rightPeak", player.peakPower(forChannel: 1))
    held.pause()
    held.updateMeters()
    r.record("pausedAtOnce", [held.averagePower(forChannel: 0).rounded(), held.peakPower(forChannel: 0).rounded()])
    ProbeRunLoop.run(for: 0.3)
    held.updateMeters()
    r.record("pausedLater", [held.averagePower(forChannel: 0).rounded(), held.peakPower(forChannel: 0).rounded()])
    held.stop()
    player.stop()
}
