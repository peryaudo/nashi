// SPDX-License-Identifier: Apache-2.0
// D17, U13.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_preferred_input_choice(_ r: Recorder) {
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
    defer { try? s.setPreferredInput(nil) }
    r.record("nil_fresh", attempt { try s.setPreferredInput(nil) })
    try? s.setCategory(.playAndRecord)
    r.record("activate", attempt { try s.setActive(true) })
    let first = s.availableInputs?.first
    r.record("has_input", first != nil)
    if let first {
        r.record("set", attempt { try s.setPreferredInput(first) })
        r.record("preferred_type", (s.preferredInput.map { $0.portType.rawValue }) as Any)
        r.record("equal_to_set", s.preferredInput == first)
        r.record("in_route", s.currentRoute.inputs.map { $0.uid == first.uid })
    }
    r.record("clear", attempt { try s.setPreferredInput(nil) })
    r.record("cleared", s.preferredInput == nil)
}
