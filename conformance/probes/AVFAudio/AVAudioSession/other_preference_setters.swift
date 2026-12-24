// SPDX-License-Identifier: Apache-2.0
// U13.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_other_preference_setters(_ r: Recorder) {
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
    let orientation = s.preferredInputOrientation
    let injection = s.preferredMicrophoneInjectionMode
    defer {
        try? s.setPreferredInputOrientation(orientation)
        try? s.setPreferredMicrophoneInjectionMode(injection)
        try? s.setAggregatedIOPreference(.notSpecified)
    }
    r.record("aggregated", attempt { try s.setAggregatedIOPreference(.aggregated) })
    var row = attempt { try s.setPreferredInputOrientation(.landscapeLeft) }
    row["preferred"] = s.preferredInputOrientation.rawValue
    row["actual"] = s.inputOrientation.rawValue
    r.record("orientation", row)
    var mode = attempt { try s.setPreferredMicrophoneInjectionMode(.spokenAudio) }
    mode["preferred"] = s.preferredMicrophoneInjectionMode.rawValue
    r.record("injection", mode)
}
