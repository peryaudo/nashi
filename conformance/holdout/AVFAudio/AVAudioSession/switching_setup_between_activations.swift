// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_switching_setup_between_activations(_ r: Recorder) {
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
    // The bit of farFieldInput is left out: it comes from what ran earlier in the process (a_fresh_route follows it).
    func state() -> [String: Any] {
        ["category": s.category.rawValue, "mode": s.mode.rawValue,
         "options": Int(s.categoryOptions.rawValue & ~AVAudioSession.CategoryOptions.farFieldInput.rawValue), "policy": Int(s.routeSharingPolicy.rawValue)]
    }
    func types() -> [String: [String]] {
        let r = s.currentRoute
        return ["in": r.inputs.map { $0.portType.rawValue }, "out": r.outputs.map { $0.portType.rawValue }]
    }
    try? s.setCategory(.soloAmbient)
    r.record("first", attempt { try s.setActive(true) })
    r.record("switch", attempt { try s.setCategory(.record, mode: .measurement) })
    r.record("second", attempt { try s.setActive(true) })
    r.record("state", state())
    r.record("types", types())
    r.record("stop", attempt { try s.setActive(false, options: .notifyOthersOnDeactivation) })
    r.record("state_after_stop", state())
    r.record("types_after_stop", types())
}
