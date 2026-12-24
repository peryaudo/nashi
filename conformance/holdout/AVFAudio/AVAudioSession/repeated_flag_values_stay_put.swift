// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_repeated_flag_values_stay_put(_ r: Recorder) {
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
    defer {
        try? s.setSupportsMultichannelContent(false)
        try? s.setPrefersInterruptionOnRouteDisconnect(true)
    }
    try? s.setCategory(.playback)
    r.record("activate", attempt { try s.setActive(true) })
    r.record("multi_first", attempt { try s.setSupportsMultichannelContent(true) })
    r.record("multi_second", attempt { try s.setSupportsMultichannelContent(true) })
    r.record("disconnect_first", attempt { try s.setPrefersInterruptionOnRouteDisconnect(false) })
    r.record("haptics", attempt { try s.setAllowHapticsAndSystemSoundsDuringRecording(false) })
    r.record("echo", attempt { try s.setPrefersEchoCancelledInput(false) })
    try? s.setActive(false)
    try? s.setCategory(.ambient)
    r.record("read", [s.supportsMultichannelContent, s.prefersInterruptionOnRouteDisconnect,
                      s.allowHapticsAndSystemSoundsDuringRecording, s.prefersEchoCancelledInput])
}
