// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_option_set_algebra(_ r: Recorder) {
    typealias O = AVAudioSession.CategoryOptions
    var set: O = [.mixWithOthers, .defaultToSpeaker]
    r.record("raw", Int(set.rawValue))
    r.record("contains", [set.contains(.mixWithOthers), set.contains(.duckOthers), set.isSuperset(of: [.defaultToSpeaker])])
    set.remove(.mixWithOthers)
    set.insert(.duckOthers)
    r.record("changed", Int(set.rawValue))
    r.record("unknown_bits_kept", Int(O(rawValue: 0x1000_0000).rawValue))
    r.record("empty", [O().isEmpty, O(rawValue: 0) == []])
    r.record("interruption_options", Int(AVAudioSession.InterruptionOptions(rawValue: 5).rawValue))
    r.record("active_options", AVAudioSession.SetActiveOptions([.notifyOthersOnDeactivation]).contains(.notifyOthersOnDeactivation))
    r.record("activation_options", Int(AVAudioSessionActivationOptions(rawValue: 6).rawValue))
    r.record("deactivation_options", Int(AVAudioSessionDeactivationOptions(rawValue: 9).rawValue))
}
