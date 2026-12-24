// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_lookalike_names_given_as_strings(_ r: Recorder) {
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
    try? s.setCategory(.playAndRecord, mode: .default, options: [])
    r.record("lowercase", attempt { try s.setCategory(AVAudioSession.Category(rawValue: "playback")) })
    r.record("same_text", attempt { try s.setCategory(AVAudioSession.Category(rawValue: AVAudioSession.Category.ambient.rawValue)) })
    r.record("mode_as_category", attempt { try s.setCategory(AVAudioSession.Category(rawValue: AVAudioSession.Mode.default.rawValue)) })
    r.record("category_as_mode", attempt { try s.setMode(AVAudioSession.Mode(rawValue: AVAudioSession.Category.record.rawValue)) })
    r.record("state", state())
}
