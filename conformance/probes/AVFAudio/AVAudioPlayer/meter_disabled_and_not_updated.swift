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
func probe_AVFAudio_AVAudioPlayer_meter_disabled_and_not_updated(_ r: Recorder) {
    let player = try! AVAudioPlayer(data: wav(seconds: 0.9))
    func tone(split: Double, _ before: Double, _ after: Double, seconds: Double = 1) -> AVAudioPlayer {
        let made = try! AVAudioPlayer(data: shaped(seconds: seconds) {
            ($0 < split ? before : after) * sin(2 * Double.pi * 500 * $0)
        })
        made.isMeteringEnabled = true
        return made
    }
    // Levels in bands of 3 dB, so that the moment of a read need not be exact.
    func bands(_ each: AVAudioPlayer) -> [Float] {
        each.updateMeters()
        return [(each.averagePower(forChannel: 0) / 3).rounded(), (each.peakPower(forChannel: 0) / 3).rounded()]
    }
    let falling = tone(split: 0.2, 0.8, 0.1)
    let readOnce = tone(split: 0.2, 0.8, 0.1)
    let rising = tone(split: 0.2, 0.1, 0.8)
    let looped = tone(split: 0.25, 0.1, 0.8, seconds: 0.4)
    looped.numberOfLoops = -1
    let all = [falling, readOnce, rising, looped]
    player.play()
    for each in all { each.play() }
    func wait(_ position: Double) {
        ProbeRunLoop.run(until: { falling.currentTime >= position }, timeout: 0.5)
    }
    func read(_ label: String) {
        r.record("falling_" + label, bands(falling))
        r.record("rising_" + label, bands(rising))
        r.record("looped_" + label, bands(looped))
    }
    wait(0.1)
    read("100ms")
    wait(0.2)
    player.updateMeters()
    r.record("offAverage", player.averagePower(forChannel: 0))
    r.record("offPeak", player.peakPower(forChannel: 0))
    player.isMeteringEnabled = true
    r.record("enabled", player.isMeteringEnabled)
    r.record("beforeUpdateAverage", player.averagePower(forChannel: 0))
    r.record("beforeUpdatePeak", player.peakPower(forChannel: 0))
    for milliseconds in [230, 270, 330, 430, 500, 600, 750, 900] {
        wait(Double(milliseconds) / 1000)
        if milliseconds == 430 { r.record("justAfterRestart", looped.currentTime < 0.1) }
        read("\(milliseconds)ms")
    }
    r.record("readOnlyAtEnd", bands(readOnce))
    for each in all { each.stop() }
    player.stop()
}
