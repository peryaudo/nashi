// SPDX-License-Identifier: Apache-2.0
// D11, U10.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_activation_options_passed(_ r: Recorder) {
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
    func state() -> [String: Any] {
        ["category": s.category.rawValue, "mode": s.mode.rawValue,
         "options": Int(s.categoryOptions.rawValue), "policy": Int(s.routeSharingPolicy.rawValue)]
    }
    r.record("deactivate_never_activated", attempt { try s.setActive(false) })
    r.record("notify_never_activated", attempt { try s.setActive(false, options: .notifyOthersOnDeactivation) })
    r.record("notify_on_activation", attempt { try s.setActive(true, options: .notifyOthersOnDeactivation) })
    r.record("unknown_bits", attempt { try s.setActive(true, options: AVAudioSession.SetActiveOptions(rawValue: 1 << 7)) })
    r.record("notify_on_deactivation", attempt { try s.setActive(false, options: .notifyOthersOnDeactivation) })
}
