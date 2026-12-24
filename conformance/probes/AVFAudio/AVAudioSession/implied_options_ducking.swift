// SPDX-License-Identifier: Apache-2.0
// U4, U7.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_implied_options_ducking(_ r: Recorder) {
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
    typealias O = AVAudioSession.CategoryOptions
    for (key, option) in [("duck", O.duckOthers), ("spoken", .interruptSpokenAudioAndMixWithOthers), ("mix", .mixWithOthers)] {
        var row = attempt { try s.setCategory(.playback, options: option) }
        row["state"] = state()
        row["next"] = attempt { try s.setCategory(.playAndRecord) }
        row["after"] = state()
        r.record(key, row)
    }
}
