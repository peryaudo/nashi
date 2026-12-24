// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_unusual_rate_and_duration_requests(_ r: Recorder) {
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
    let rate = s.preferredSampleRate
    let duration = s.preferredIOBufferDuration
    defer {
        try? s.setPreferredSampleRate(rate)
        try? s.setPreferredIOBufferDuration(duration)
    }
    try? s.setCategory(.playAndRecord)
    r.record("activate", attempt { try s.setActive(true) })
    for (key, value) in [("low", 8000.0), ("odd", 12345.0), ("studio", 96000.0), ("tiny", 1.0)] {
        var row = attempt { try s.setPreferredSampleRate(value) }
        row["preferred"] = s.preferredSampleRate
        row["actual"] = s.sampleRate
        r.record("rate_" + key, row)
    }
    for (key, value) in [("short", 0.001), ("medium", 0.05), ("second", 1.0)] {
        var row = attempt { try s.setPreferredIOBufferDuration(value) }
        row["preferred"] = s.preferredIOBufferDuration
        row["actual"] = s.ioBufferDuration
        r.record("duration_" + key, row)
    }
}
