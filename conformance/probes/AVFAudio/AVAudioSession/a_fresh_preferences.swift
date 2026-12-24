// SPDX-License-Identifier: Apache-2.0
// U2, D10: preferences and flags before the app sets anything.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_a_fresh_preferences(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
    r.record("sample_rate", s.preferredSampleRate)
    r.record("io_buffer_duration", s.preferredIOBufferDuration)
    r.record("input_channels", s.preferredInputNumberOfChannels)
    r.record("output_channels", s.preferredOutputNumberOfChannels)
    r.record("has_preferred_input", s.preferredInput != nil)
    r.record("input_orientation", [s.preferredInputOrientation.rawValue, s.inputOrientation.rawValue])
    r.record("microphone_injection_mode", s.preferredMicrophoneInjectionMode.rawValue)
    r.record("prompt_style", Int(s.promptStyle.rawValue))
    r.record("no_system_alert_interruptions", s.prefersNoInterruptionsFromSystemAlerts)
    r.record("echo_cancelled_input", [s.prefersEchoCancelledInput, s.isEchoCancelledInputEnabled])
    r.record("interruption_on_route_disconnect", s.prefersInterruptionOnRouteDisconnect)
    r.record("haptics_during_recording", s.allowHapticsAndSystemSoundsDuringRecording)
    r.record("multichannel_content", s.supportsMultichannelContent)
    r.record("output_muted", s.isOutputMuted)
    r.record("record_permission", Int(s.recordPermission.rawValue))
}
