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
func probe_AVFAudio_AVAudioPlayer_rejects_plain_letters_input(_ r: Recorder) {
    r.record("result", outcome { try AVAudioPlayer(data: Data("qwertyuiop asdfghjkl".utf8)) })
    r.record("zeros", outcome { try AVAudioPlayer(data: Data(count: 4096)) })
}
