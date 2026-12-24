// SPDX-License-Identifier: Apache-2.0
// D10, U13.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_flag_setters_inactive(_ r: Recorder) {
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
    func flag(_ key: String, _ set: (Bool) throws -> Void, _ get: () -> Bool) {
        let initial = get()
        var rows: [[String: Any]] = []
        for value in [!initial, initial] {
            var row = attempt { try set(value) }
            row["asked"] = value
            row["read"] = get()
            rows.append(row)
        }
        r.record(key, rows)
    }
    flag("haptics", { try s.setAllowHapticsAndSystemSoundsDuringRecording($0) }, { s.allowHapticsAndSystemSoundsDuringRecording })
    flag("multichannel", { try s.setSupportsMultichannelContent($0) }, { s.supportsMultichannelContent })
    flag("system_alerts", { try s.setPrefersNoInterruptionsFromSystemAlerts($0) }, { s.prefersNoInterruptionsFromSystemAlerts })
    flag("route_disconnect", { try s.setPrefersInterruptionOnRouteDisconnect($0) }, { s.prefersInterruptionOnRouteDisconnect })
    flag("echo", { try s.setPrefersEchoCancelledInput($0) }, { s.prefersEchoCancelledInput })
    flag("mute", { try s.setOutputMuted($0) }, { s.isOutputMuted })
}
