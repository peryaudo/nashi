// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_gain_edges_before_and_during_use(_ r: Recorder) {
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
    let gain = s.inputGain
    defer { try? s.setInputGain(gain) }
    try? s.setCategory(.record)
    for (key, value) in [("idle_quarter", Float(0.25)), ("idle_over", 1.5)] {
        var row = attempt { try s.setInputGain(value) }
        row["gain"] = Double(s.inputGain)
        r.record(key, row)
    }
    r.record("activate", attempt { try s.setActive(true) })
    for (key, value) in [("silent", Float(0)), ("full", 1), ("slightly_over", 1.01)] {
        var row = attempt { try s.setInputGain(value) }
        row["gain"] = Double(s.inputGain)
        r.record(key, row)
    }
}
