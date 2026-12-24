// SPDX-License-Identifier: Apache-2.0
// D20, U13.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_output_override(_ r: Recorder) {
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
    func types() -> [String: [String]] {
        let r = s.currentRoute
        return ["in": r.inputs.map { $0.portType.rawValue }, "out": r.outputs.map { $0.portType.rawValue }]
    }
    try? s.setCategory(.playback)
    r.record("playback_speaker", attempt { try s.overrideOutputAudioPort(.speaker) })
    r.record("playback_none", attempt { try s.overrideOutputAudioPort(.none) })
    try? s.setCategory(.playAndRecord)
    r.record("inactive_speaker", attempt { try s.overrideOutputAudioPort(.speaker) })
    r.record("activate", attempt { try s.setActive(true) })
    r.record("active_speaker", attempt { try s.overrideOutputAudioPort(.speaker) })
    r.record("overridden", types())
    // The bit of farFieldInput is left out: it comes from what ran earlier in the process (a_fresh_route follows it).
    r.record("options", Int(s.categoryOptions.rawValue & ~AVAudioSession.CategoryOptions.farFieldInput.rawValue))
    r.record("active_none", attempt { try s.overrideOutputAudioPort(.none) })
    r.record("restored", types())
}
