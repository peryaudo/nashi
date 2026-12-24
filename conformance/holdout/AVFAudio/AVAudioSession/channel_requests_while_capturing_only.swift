// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_channel_requests_while_capturing_only(_ r: Recorder) {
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
    try? s.setCategory(.record)
    r.record("inactive_two", attempt { try s.setPreferredInputNumberOfChannels(2) })
    r.record("activate", attempt { try s.setActive(true) })
    for (key, n) in [("most", s.maximumInputNumberOfChannels), ("over", s.maximumInputNumberOfChannels + 1), ("huge", Int(Int32.max))] {
        var row = attempt { try s.setPreferredInputNumberOfChannels(n) }
        row["asked"] = n
        row["preferred"] = s.preferredInputNumberOfChannels
        r.record(key, row)
    }
    var out = attempt { try s.setPreferredOutputNumberOfChannels(2) }
    out["preferred"] = s.preferredOutputNumberOfChannels
    r.record("output_two", out)
}
