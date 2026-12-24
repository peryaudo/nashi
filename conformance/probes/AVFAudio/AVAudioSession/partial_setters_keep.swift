// SPDX-License-Identifier: Apache-2.0
// U7, D8.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_partial_setters_keep(_ r: Recorder) {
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
    try? s.setCategory(.playAndRecord, mode: .spokenAudio, policy: .default, options: [.defaultToSpeaker, .mixWithOthers])
    r.record("full", state())
    r.record("options_only", attempt { try s.setCategory(.playAndRecord, options: [.duckOthers]) })
    r.record("after_options_only", state())
    r.record("category_only", attempt { try s.setCategory(.playback) })
    r.record("after_category_only", state())
    r.record("back", attempt { try s.setCategory(.playAndRecord) })
    r.record("after_back", state())
}
