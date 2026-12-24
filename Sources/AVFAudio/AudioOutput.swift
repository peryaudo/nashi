// SPDX-License-Identifier: Apache-2.0

// The sound device, which only a run started with `nashi run --audio device` opens (ADR-0313).
import Foundation
internal import CNashiAudio
internal import NashiRuntime

enum AudioOutput {
    static let isWanted: Bool = {
        switch ProcessInfo.processInfo.environment["NASHI_AUDIO"] {
        case nil, "off": return false
        case "device": return true
        case let other?: nashiUnimplemented("NASHI_AUDIO=\(other)")
        }
    }()

    private static let opened: Void = {
        let result = nashi_audio_output_open(0)
        if result != 0 { nashiUnimplemented("AVAudioPlayer: no sound device could be opened (miniaudio \(result))") }
    }()

    static func set(_ voice: NashiAudioVoice?, for key: UInt64) {
        guard isWanted else { return }
        if var voice {
            _ = opened
            nashi_audio_output_set(key, &voice)
        } else {
            nashi_audio_output_set(key, nil)
        }
    }
}
