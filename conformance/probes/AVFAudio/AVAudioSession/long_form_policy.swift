// SPDX-License-Identifier: Apache-2.0
// D9, U9.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_long_form_policy(_ r: Recorder) {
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
    typealias C = AVAudioSession.Category
    typealias M = AVAudioSession.Mode
    typealias P = AVAudioSession.RouteSharingPolicy
    typealias O = AVAudioSession.CategoryOptions
    let rows: [(String, C, M, P, O)] = [
        ("audio", .playback, .default, .longFormAudio, []), ("video", .playback, .moviePlayback, .longFormVideo, []),
        ("ambient", .ambient, .default, .longFormAudio, []), ("options", .playback, .default, .longFormAudio, [.mixWithOthers]),
        ("measurement", .playback, .measurement, .longFormAudio, []), ("independent", .playback, .default, .independent, [])]
    for (name, category, mode, policy, options) in rows {
        try? s.setCategory(.soloAmbient, mode: .default, policy: .default, options: [])
        var row = attempt { try s.setCategory(category, mode: mode, policy: policy, options: options) }
        row["state"] = state()
        r.record(name, row)
    }
}
