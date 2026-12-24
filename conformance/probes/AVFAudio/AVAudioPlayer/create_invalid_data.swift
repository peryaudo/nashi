// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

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
func probe_AVFAudio_AVAudioPlayer_create_invalid_data(_ r: Recorder) {
    r.record("empty", outcome { try AVAudioPlayer(data: Data()) })
    r.record("text", outcome { try AVAudioPlayer(data: Data(String(repeating: "not audio at all. ", count: 40).utf8)) })
}
