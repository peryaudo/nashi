// SPDX-License-Identifier: Apache-2.0
// D14, U13.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_input_gain_range(_ r: Recorder) {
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
    try? s.setCategory(.playAndRecord)
    r.record("activate", attempt { try s.setActive(true) })
    r.record("settable", s.isInputGainSettable)
    for (key, value) in [("half", Float(0.5)), ("above", 2), ("below", -1)] {
        var row = attempt { try s.setInputGain(value) }
        row["gain"] = Double(s.inputGain)
        r.record(key, row)
    }
}
