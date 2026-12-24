// SPDX-License-Identifier: Apache-2.0
// U8.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_custom_category_mode_rejected(_ r: Recorder) {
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
    try? s.setCategory(.playback, mode: .moviePlayback, options: [])
    r.record("category", attempt { try s.setCategory(AVAudioSession.Category(rawValue: "ProbeCategory")) })
    r.record("empty_category", attempt { try s.setCategory(AVAudioSession.Category(rawValue: "")) })
    r.record("mode", attempt { try s.setMode(AVAudioSession.Mode(rawValue: "ProbeMode")) })
    r.record("empty_mode", attempt { try s.setMode(AVAudioSession.Mode(rawValue: "")) })
    r.record("state", state())
}
