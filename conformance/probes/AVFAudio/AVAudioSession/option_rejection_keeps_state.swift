// SPDX-License-Identifier: Apache-2.0
// U5.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_option_rejection_keeps_state(_ r: Recorder) {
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
    try? s.setCategory(.playAndRecord, mode: .videoRecording, options: [.duckOthers])
    r.record("before", state())
    r.record("options_setter", attempt { try s.setCategory(.playback, options: [.defaultToSpeaker]) })
    r.record("after_options_setter", state())
    r.record("mode_setter", attempt { try s.setCategory(.soloAmbient, mode: .moviePlayback, options: [.mixWithOthers]) })
    r.record("after_mode_setter", state())
}
