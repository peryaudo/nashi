// SPDX-License-Identifier: Apache-2.0
// D19, U13.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_preferred_rate_and_buffer(_ r: Recorder) {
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
    let rate = s.preferredSampleRate
    let duration = s.preferredIOBufferDuration
    defer {
        try? s.setPreferredSampleRate(rate)
        try? s.setPreferredIOBufferDuration(duration)
    }
    try? s.setCategory(.playback)
    for (key, value) in [("usual", 44100.0), ("huge", 1_000_000.0), ("negative", -1.0), ("zero", 0.0)] {
        var row = attempt { try s.setPreferredSampleRate(value) }
        row["preferred"] = s.preferredSampleRate
        row["actual"] = s.sampleRate
        r.record("rate_" + key, row)
    }
    for (key, value) in [("usual", 0.01), ("huge", 10.0), ("negative", -1.0), ("zero", 0.0)] {
        var row = attempt { try s.setPreferredIOBufferDuration(value) }
        row["preferred"] = s.preferredIOBufferDuration
        row["actual"] = s.ioBufferDuration
        r.record("duration_" + key, row)
    }
    r.record("set_before_activation", attempt { try s.setPreferredSampleRate(22050) })
    r.record("activate", attempt { try s.setActive(true) })
    r.record("rate_active", [s.preferredSampleRate, s.sampleRate])
    r.record("duration_set_active", attempt { try s.setPreferredIOBufferDuration(0.02) })
    r.record("duration_active", [s.preferredIOBufferDuration, s.ioBufferDuration])
    r.record("deactivate", attempt { try s.setActive(false) })
    r.record("kept", [s.preferredSampleRate, s.preferredIOBufferDuration])
}
