// SPDX-License-Identifier: Apache-2.0
// D11, D12, U10.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_activation_input(_ r: Recorder) {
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
    func cycle(_ category: AVAudioSession.Category) {
        try? s.setCategory(category, mode: .default, options: [])
        r.record(category.rawValue, [
            "activate": attempt { try s.setActive(true) },
            "activate_again": attempt { try s.setActive(true) },
            "state": state(),
            "deactivate": attempt { try s.setActive(false) },
            "deactivate_again": attempt { try s.setActive(false) }])
    }
    cycle(.playAndRecord)
    cycle(.record)
}
