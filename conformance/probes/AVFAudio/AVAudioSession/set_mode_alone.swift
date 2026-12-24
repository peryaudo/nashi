// SPDX-License-Identifier: Apache-2.0
// U6, U7.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_set_mode_alone(_ r: Recorder) {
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
    r.record("solo_movie", attempt { try s.setMode(.moviePlayback) })
    r.record("solo_state", state())
    try? s.setCategory(.playback, mode: .default, options: [.mixWithOthers])
    r.record("playback_movie", attempt { try s.setMode(.moviePlayback) })
    r.record("playback_state", state())
    r.record("playback_voice_chat", attempt { try s.setMode(.voiceChat) })
    r.record("kept_state", state())
}
