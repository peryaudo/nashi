// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_long_form_combined_with_input(_ r: Recorder) {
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
    typealias P = AVAudioSession.RouteSharingPolicy
    r.record("record_audio", attempt { try s.setCategory(.playAndRecord, mode: .default, policy: .longFormAudio, options: []) })
    r.record("after_record", state())
    r.record("spoken", attempt { try s.setCategory(.playback, mode: .spokenAudio, policy: .longFormAudio, options: []) })
    r.record("after_spoken", state())
    r.record("then_plain", attempt { try s.setCategory(.playback) })
    r.record("after_plain", state())
    r.record("video_category", attempt { try s.setCategory(.soloAmbient, mode: .default, policy: .longFormVideo, options: []) })
    r.record("after_video", state())
}
