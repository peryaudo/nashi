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

private func bareMP3() -> Data {
    Data(base64Encoded: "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")!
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

private func outcome(_ make: () throws -> AVAudioPlayer) -> [String: Any] {
    do {
        let player = try make()
        return ["created": true, "duration": player.duration, "channels": player.numberOfChannels]
    } catch {
        let failure = error as NSError
        return ["created": false, "domain": failure.domain, "code": failure.code]
    }
}

@MainActor
func probe_AVFAudio_AVAudioPlayer_hint_misleading_extension(_ r: Recorder) {
    withFile("wave.mp3", wav(seconds: 0.25)) { url in
        r.record("waveNamedMP3", outcome { try AVAudioPlayer(contentsOf: url) })
    }
    withFile("layer.wav", bareMP3()) { url in
        r.record("mp3NamedWave", outcome { try AVAudioPlayer(contentsOf: url) })
    }
    withFile("plain", wav(seconds: 0.25)) { url in
        r.record("noExtension", outcome { try AVAudioPlayer(contentsOf: url) })
    }
}
