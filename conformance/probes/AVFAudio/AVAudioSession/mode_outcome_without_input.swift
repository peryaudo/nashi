// SPDX-License-Identifier: Apache-2.0
// D6, U6.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_mode_outcome_without_input(_ r: Recorder) {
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
    typealias M = AVAudioSession.Mode
    let modes: [M] = [.voiceChat, .videoChat, .gameChat, .videoRecording, .measurement, .moviePlayback,
                      .spokenAudio, .voicePrompt, .dualRoute, .shortFormVideo]
    for category in [.ambient, .soloAmbient, .playback] as [AVAudioSession.Category] {
        var rows: [String: String] = [:]
        for mode in modes {
            try? s.setCategory(.soloAmbient, mode: .default, options: [])
            do {
                try s.setCategory(category, mode: mode)
                rows[mode.rawValue] = "ok \(s.mode.rawValue)"
            } catch {
                rows[mode.rawValue] = "error \((error as NSError).code)"
            }
        }
        r.record(category.rawValue, rows)
    }
}
