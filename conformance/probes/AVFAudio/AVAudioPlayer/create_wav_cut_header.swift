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

private func outcome(_ make: () throws -> AVAudioPlayer) -> [String: Any] {
    do {
        let player = try make()
        return ["created": true, "duration": player.duration, "channels": player.numberOfChannels]
    } catch {
        let failure = error as NSError
        return ["created": false, "domain": failure.domain, "code": failure.code]
    }
}

private func describe(_ format: AVAudioFormat) -> [String: Any] {
    ["channels": format.channelCount, "rate": format.sampleRate, "common": format.commonFormat.rawValue,
     "interleaved": format.isInterleaved, "standard": format.isStandard]
}

private func clean(_ settings: [String: Any]) -> [String: Any] {
    settings.mapValues { value -> Any in
        if let bytes = value as? Data { return "data:\(bytes.count)" }
        return value
    }
}

@MainActor
func probe_AVFAudio_AVAudioPlayer_create_wav_cut_header(_ r: Recorder) {
    let whole = wav(seconds: 0.25)
    r.record("twelve", outcome { try AVAudioPlayer(data: whole.prefix(12)) })
    r.record("thirty", outcome { try AVAudioPlayer(data: whole.prefix(30)) })
    for length in [20, 24, 27] {
        r.record("formatCutAt\(length)", outcome { try AVAudioPlayer(data: whole.prefix(length)) })
    }

    func riff(_ bytes: Data) -> Data {
        var copy = Data(bytes)
        let size = UInt32(copy.count - 8)
        for i in 0..<4 { copy[4 + i] = UInt8(truncatingIfNeeded: size >> (8 * i)) }
        return copy
    }
    func patched(_ offset: Int, _ count: Int) -> Data {
        var copy = Data(whole)
        for i in offset..<(offset + count) { copy[i] = 0 }
        return copy
    }
    r.record("formatWithoutData", outcome { try AVAudioPlayer(data: riff(whole.prefix(36))) })
    r.record("formatChunkHeaderCut", outcome { try AVAudioPlayer(data: whole.prefix(16)) })
    r.record("noChannels", outcome { try AVAudioPlayer(data: patched(22, 2)) })
    r.record("noRate", outcome { try AVAudioPlayer(data: patched(24, 4)) })
    if let player = try? AVAudioPlayer(data: whole.prefix(30)) {
        r.record("thirty_format", describe(player.format))
        r.record("thirty_settings", clean(player.settings))
        r.record("thirty_formatSettings", clean(player.format.settings))
        r.record("thirty_prepare", player.prepareToPlay())
        r.record("thirty_play", player.play())
        r.record("thirty_playing", player.isPlaying)
        player.stop()
    }
}
