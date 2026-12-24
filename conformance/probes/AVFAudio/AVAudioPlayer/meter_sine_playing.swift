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

private func shaped(seconds: Double, channels: Int = 1, sample: (Double) -> Double) -> Data {
    var data = wav(seconds: seconds, channels: channels, amplitude: 0)
    let frames = (data.count - 44) / (2 * channels)
    for i in 0..<frames {
        let value = UInt16(bitPattern: Int16((sample(Double(i) / 8000) * 32767).rounded()))
        for channel in 0..<channels {
            let at = 44 + (i * channels + channel) * 2
            data[at] = UInt8(truncatingIfNeeded: value)
            data[at + 1] = UInt8(truncatingIfNeeded: value >> 8)
        }
    }
    return data
}

@MainActor
func probe_AVFAudio_AVAudioPlayer_meter_sine_playing(_ r: Recorder) {
    func meter(_ bytes: Data) -> AVAudioPlayer {
        let player = try! AVAudioPlayer(data: bytes)
        player.isMeteringEnabled = true
        return player
    }
    func levels(_ player: AVAudioPlayer, _ channel: Int = 0) -> [Float] {
        player.updateMeters()
        return [player.averagePower(forChannel: channel).rounded(), player.peakPower(forChannel: channel).rounded()]
    }
    let player = meter(wav(seconds: 0.9))
    let square = meter(shaped(seconds: 0.9) { Int($0 * 1000) % 2 == 0 ? 0.5 : -0.5 })
    let constant = meter(shaped(seconds: 0.9) { _ in 0.25 })
    let stepped = meter(shaped(seconds: 0.9) { ($0 < 0.4 ? 0.8 : 0.1) * sin(2 * Double.pi * 500 * $0) })
    let halved = meter(wav(seconds: 0.9))
    halved.volume = 0.5
    let panned = meter(wav(seconds: 0.9, channels: 2))
    panned.pan = -1
    let all = [player, square, constant, stepped, halved, panned]
    for each in all { each.play() }
    ProbeRunLoop.run(for: 0.3)
    let sine = levels(player)
    r.record("average", sine[0])
    r.record("peak", sine[1])
    r.record("square", levels(square))
    r.record("constant", levels(constant))
    r.record("steppedLoud", levels(stepped))
    r.record("halfVolume", levels(halved))
    r.record("pannedLeft", levels(panned, 0))
    r.record("pannedRight", levels(panned, 1))
    ProbeRunLoop.run(for: 0.16)
    let soon = levels(stepped)
    r.record("averageHeldSoonAfterStep", soon[0] > -15)
    r.record("peakHeldSoonAfterStep", soon[1] > -15)
    ProbeRunLoop.run(for: 0.3)
    let late = levels(stepped)
    r.record("steppedLateAverageBand", (late[0] / 6).rounded())
    r.record("steppedLatePeakBand", (late[1] / 6).rounded())
    for each in all { each.stop() }
}
