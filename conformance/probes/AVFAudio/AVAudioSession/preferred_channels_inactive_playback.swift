// SPDX-License-Identifier: Apache-2.0
// D13, D14, U13.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_preferred_channels_inactive_playback(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
    defer {
        try? s.setActive(false)
        try? s.setCategory(.soloAmbient, mode: .default, policy: .default, options: [])
    }
    func attempt(_ body: () throws -> Void) -> [String: Any] {
        do {
            try body()
            return ["ok": true]
        } catch {
            let e = error as NSError
            return ["ok": false, "domain": e.domain, "code": e.code, "userInfoKeys": e.userInfo.keys.sorted()]
        }
    }
    let input = s.preferredInputNumberOfChannels
    let output = s.preferredOutputNumberOfChannels
    defer {
        try? s.setPreferredInputNumberOfChannels(input)
        try? s.setPreferredOutputNumberOfChannels(output)
    }
    func outputs(_ key: String, _ n: Int) {
        var row = attempt { try s.setPreferredOutputNumberOfChannels(n) }
        row["preferred"] = s.preferredOutputNumberOfChannels
        row["actual"] = s.outputNumberOfChannels
        r.record("output_" + key, row)
    }
    func inputs(_ key: String, _ n: Int) {
        var row = attempt { try s.setPreferredInputNumberOfChannels(n) }
        row["preferred"] = s.preferredInputNumberOfChannels
        row["actual"] = s.inputNumberOfChannels
        r.record("input_" + key, row)
    }
    try? s.setCategory(.playback)
    outputs("two", 2)
    outputs("above", 99)
    inputs("one", 1)
}
