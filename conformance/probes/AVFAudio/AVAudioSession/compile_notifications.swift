// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_compile_notifications(_ r: Recorder) {
    let _: String = AVAudioSessionInterruptionOptionKey
    let _: String = AVAudioSessionInterruptionReasonKey
    let _: String = AVAudioSessionInterruptionTypeKey
    let _: String = AVAudioSessionMicrophoneInjectionIsAvailableKey
    let _: String = AVAudioSessionRenderingModeNewRenderingModeKey
    let _: String = AVAudioSessionRouteChangePreviousRouteKey
    let _: String = AVAudioSessionRouteChangeReasonKey
    let _: String = AVAudioSessionSilenceSecondaryAudioHintTypeKey
    let _: String = AVAudioSessionSpatialAudioEnabledKey
    r.record("compiles", true)
}
