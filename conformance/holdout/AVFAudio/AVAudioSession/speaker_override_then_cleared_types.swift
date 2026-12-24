// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_speaker_override_then_cleared_types(_ r: Recorder) {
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
    try? s.setCategory(.playAndRecord, mode: .voiceChat, options: [])
    r.record("activate", attempt { try s.setActive(true) })
    r.record("before", types())
    r.record("force", attempt { try s.overrideOutputAudioPort(.speaker) })
    r.record("forced", types())
    r.record("switch", attempt { try s.setCategory(.playAndRecord, mode: .default, options: []) })
    r.record("after_switch", types())
}
