// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_domain_notification_names_keys(_ r: Recorder) {
    typealias S = AVAudioSession
    let names: [String: NSNotification.Name] = [
        "availableInputsChange": S.availableInputsChangeNotification, "interruption": S.interruptionNotification,
        "mediaServicesWereLost": S.mediaServicesWereLostNotification, "mediaServicesWereReset": S.mediaServicesWereResetNotification,
        "microphoneInjectionCapabilitiesChange": S.microphoneInjectionCapabilitiesChangeNotification,
        "outputMuteStateChange": S.outputMuteStateChangeNotification,
        "renderingCapabilitiesChange": S.renderingCapabilitiesChangeNotification, "renderingModeChange": S.renderingModeChangeNotification,
        "routeChange": S.routeChangeNotification, "silenceSecondaryAudioHint": S.silenceSecondaryAudioHintNotification,
        "spatialPlaybackCapabilitiesChanged": S.spatialPlaybackCapabilitiesChangedNotification,
        "userIntentToUnmuteOutput": S.userIntentToUnmuteOutputNotification]
    r.record("names", names.mapValues { $0.rawValue })
    r.record("keys", [
        "interruptionType": AVAudioSessionInterruptionTypeKey, "interruptionOption": AVAudioSessionInterruptionOptionKey,
        "interruptionReason": AVAudioSessionInterruptionReasonKey, "wasSuspended": AVAudioSessionInterruptionWasSuspendedKey,
        "routeChangeReason": AVAudioSessionRouteChangeReasonKey, "previousRoute": AVAudioSessionRouteChangePreviousRouteKey,
        "silenceHintType": AVAudioSessionSilenceSecondaryAudioHintTypeKey, "spatialAudioEnabled": AVAudioSessionSpatialAudioEnabledKey,
        "newRenderingMode": AVAudioSessionRenderingModeNewRenderingModeKey,
        "microphoneInjectionAvailable": AVAudioSessionMicrophoneInjectionIsAvailableKey, "muteState": S.muteStateKey])
}
