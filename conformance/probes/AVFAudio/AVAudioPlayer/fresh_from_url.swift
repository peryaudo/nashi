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

private func withFile(_ name: String, _ data: Data, _ body: (URL) -> Void) {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: root, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: root) }
    let url = root.appendingPathComponent(name)
    try! data.write(to: url)
    body(url)
}

@MainActor
func probe_AVFAudio_AVAudioPlayer_fresh_from_url(_ r: Recorder) {
    withFile("tone.wav", wav(seconds: 0.25)) { url in
        let player = try! AVAudioPlayer(contentsOf: url)
        r.record("volume", player.volume)
        r.record("pan", player.pan)
        r.record("rate", player.rate)
        r.record("enableRate", player.enableRate)
        r.record("loops", player.numberOfLoops)
        r.record("time", player.currentTime)
        r.record("playing", player.isPlaying)
        r.record("hasDelegate", player.delegate != nil)
        r.record("metering", player.isMeteringEnabled)
        r.record("deviceTimeIsZero", player.deviceCurrentTime == 0)
        r.record("sameURL", player.url == url)
        r.record("urlName", player.url?.lastPathComponent)
        r.record("hasData", player.data != nil)
    }
}
