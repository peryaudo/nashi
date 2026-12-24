// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_refused_mode_leaves_earlier_setup(_ r: Recorder) {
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
    try? s.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
    r.record("before", state())
    r.record("game", attempt { try s.setMode(.gameChat) })
    r.record("after_game", state())
    r.record("recording", attempt { try s.setCategory(.ambient, mode: .videoRecording) })
    r.record("after_recording", state())
    r.record("dual", attempt { try s.setCategory(.multiRoute, mode: .dualRoute, options: [.allowBluetoothHFP]) })
    r.record("after_dual", state())
}
