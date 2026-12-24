// SPDX-License-Identifier: Apache-2.0
// D2, U2: the configuration before the app sets anything.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_a_fresh_configuration(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
    func state() -> [String: Any] {
        ["category": s.category.rawValue, "mode": s.mode.rawValue,
         "options": Int(s.categoryOptions.rawValue), "policy": Int(s.routeSharingPolicy.rawValue)]
    }
    r.record("state", state())
}
