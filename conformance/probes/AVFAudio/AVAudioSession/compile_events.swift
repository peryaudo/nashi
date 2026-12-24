// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_compile_events(_ r: Recorder) {
    let _: AVAudioInteger = Int(0)
    let _: NSNotification.Name = AVAudioSession.availableInputsChangeNotification
    let _: NSNotification.Name = AVAudioSession.interruptionNotification
    let _: NSNotification.Name = AVAudioSession.mediaServicesWereLostNotification
    let _: NSNotification.Name = AVAudioSession.mediaServicesWereResetNotification
    let _: NSNotification.Name = AVAudioSession.microphoneInjectionCapabilitiesChangeNotification
    let _: NSNotification.Name = AVAudioSession.outputMuteStateChangeNotification
    let _: NSNotification.Name = AVAudioSession.renderingCapabilitiesChangeNotification
    let _: NSNotification.Name = AVAudioSession.renderingModeChangeNotification
    let _: NSNotification.Name = AVAudioSession.routeChangeNotification
    let _: NSNotification.Name = AVAudioSession.silenceSecondaryAudioHintNotification
    let _: NSNotification.Name = AVAudioSession.spatialPlaybackCapabilitiesChangedNotification
    let _: NSNotification.Name = AVAudioSession.userIntentToUnmuteOutputNotification
    let _: String = AVAudioSession.muteStateKey
    let _: (UInt) -> AVAudioSession.InterruptionReason? = AVAudioSession.InterruptionReason.init(rawValue:)
    let _: KeyPath<AVAudioSession.InterruptionReason, UInt> = \AVAudioSession.InterruptionReason.rawValue
    let _: AVAudioSession.InterruptionReason = AVAudioSession.InterruptionReason.builtInMicMuted
    let _: AVAudioSession.InterruptionReason = AVAudioSession.InterruptionReason.default
    let _: AVAudioSession.InterruptionReason = AVAudioSession.InterruptionReason.routeDisconnected
    let _: (Int) -> AVAudioSession.MicrophoneInjectionMode? = AVAudioSession.MicrophoneInjectionMode.init(rawValue:)
    let _: KeyPath<AVAudioSession.MicrophoneInjectionMode, Int> = \AVAudioSession.MicrophoneInjectionMode.rawValue
    let _: AVAudioSession.MicrophoneInjectionMode = AVAudioSession.MicrophoneInjectionMode.none
    let _: AVAudioSession.MicrophoneInjectionMode = AVAudioSession.MicrophoneInjectionMode.spokenAudio
    let _: (UInt) -> AVAudioSession.PromptStyle? = AVAudioSession.PromptStyle.init(rawValue:)
    let _: KeyPath<AVAudioSession.PromptStyle, UInt> = \AVAudioSession.PromptStyle.rawValue
    let _: AVAudioSession.PromptStyle = AVAudioSession.PromptStyle.none
    let _: AVAudioSession.PromptStyle = AVAudioSession.PromptStyle.normal
    let _: AVAudioSession.PromptStyle = AVAudioSession.PromptStyle.short
    let _: (UInt) -> AVAudioSession.RecordPermission? = AVAudioSession.RecordPermission.init(rawValue:)
    let _: KeyPath<AVAudioSession.RecordPermission, UInt> = \AVAudioSession.RecordPermission.rawValue
    let _: (Int) -> AVAudioSession.RenderingMode? = AVAudioSession.RenderingMode.init(rawValue:)
    let _: KeyPath<AVAudioSession.RenderingMode, Int> = \AVAudioSession.RenderingMode.rawValue
    let _: AVAudioSession.RenderingMode = AVAudioSession.RenderingMode.dolbyAtmos
    let _: AVAudioSession.RenderingMode = AVAudioSession.RenderingMode.dolbyAudio
    let _: AVAudioSession.RenderingMode = AVAudioSession.RenderingMode.monoStereo
    let _: AVAudioSession.RenderingMode = AVAudioSession.RenderingMode.notApplicable
    let _: AVAudioSession.RenderingMode = AVAudioSession.RenderingMode.spatialAudio
    let _: AVAudioSession.RenderingMode = AVAudioSession.RenderingMode.surround
    let _: (UInt) -> AVAudioSession.RouteChangeReason? = AVAudioSession.RouteChangeReason.init(rawValue:)
    let _: KeyPath<AVAudioSession.RouteChangeReason, UInt> = \AVAudioSession.RouteChangeReason.rawValue
    let _: AVAudioSession.RouteChangeReason = AVAudioSession.RouteChangeReason.categoryChange
    let _: AVAudioSession.RouteChangeReason = AVAudioSession.RouteChangeReason.newDeviceAvailable
    let _: AVAudioSession.RouteChangeReason = AVAudioSession.RouteChangeReason.noSuitableRouteForCategory
    let _: AVAudioSession.RouteChangeReason = AVAudioSession.RouteChangeReason.oldDeviceUnavailable
    let _: AVAudioSession.RouteChangeReason = AVAudioSession.RouteChangeReason.override
    let _: AVAudioSession.RouteChangeReason = AVAudioSession.RouteChangeReason.routeConfigurationChange
    let _: AVAudioSession.RouteChangeReason = AVAudioSession.RouteChangeReason.unknown
    let _: AVAudioSession.RouteChangeReason = AVAudioSession.RouteChangeReason.wakeFromSleep
    let _: (Int) -> AVAudioSession.RouteSelection? = AVAudioSession.RouteSelection.init(rawValue:)
    let _: KeyPath<AVAudioSession.RouteSelection, Int> = \AVAudioSession.RouteSelection.rawValue
    let _: AVAudioSession.RouteSelection = AVAudioSession.RouteSelection.external
    let _: AVAudioSession.RouteSelection = AVAudioSession.RouteSelection.local
    let _: AVAudioSession.RouteSelection = AVAudioSession.RouteSelection.none
    let _: (UInt) -> AVAudioSession.SilenceSecondaryAudioHintType? = AVAudioSession.SilenceSecondaryAudioHintType.init(rawValue:)
    let _: KeyPath<AVAudioSession.SilenceSecondaryAudioHintType, UInt> = \AVAudioSession.SilenceSecondaryAudioHintType.rawValue
    let _: AVAudioSession.SilenceSecondaryAudioHintType = AVAudioSession.SilenceSecondaryAudioHintType.begin
    let _: AVAudioSession.SilenceSecondaryAudioHintType = AVAudioSession.SilenceSecondaryAudioHintType.end
    let _: (AVAudioInteger) -> AVAudioSession.ErrorCode? = AVAudioSession.ErrorCode.init(rawValue:)
    let _: KeyPath<AVAudioSession.ErrorCode, AVAudioInteger> = \AVAudioSession.ErrorCode.rawValue
    let _: AVAudioSession.ErrorCode = AVAudioSession.ErrorCode.badParam
    let _: AVAudioSession.ErrorCode = AVAudioSession.ErrorCode.cannotInterruptOthers
    let _: AVAudioSession.ErrorCode = AVAudioSession.ErrorCode.cannotStartPlaying
    let _: AVAudioSession.ErrorCode = AVAudioSession.ErrorCode.cannotStartRecording
    let _: AVAudioSession.ErrorCode = AVAudioSession.ErrorCode.expiredSession
    let _: AVAudioSession.ErrorCode = AVAudioSession.ErrorCode.incompatibleCategory
    let _: AVAudioSession.ErrorCode = AVAudioSession.ErrorCode.insufficientPriority
    let _: AVAudioSession.ErrorCode = AVAudioSession.ErrorCode.isBusy
    let _: AVAudioSession.ErrorCode = AVAudioSession.ErrorCode.mediaServicesFailed
    let _: AVAudioSession.ErrorCode = AVAudioSession.ErrorCode.missingEntitlement
    let _: AVAudioSession.ErrorCode = AVAudioSession.ErrorCode.none
    let _: AVAudioSession.ErrorCode = AVAudioSession.ErrorCode.resourceNotAvailable
    let _: AVAudioSession.ErrorCode = AVAudioSession.ErrorCode.sessionNotActive
    let _: AVAudioSession.ErrorCode = AVAudioSession.ErrorCode.siriIsRecording
    let _: AVAudioSession.ErrorCode = AVAudioSession.ErrorCode.unspecified
    r.record("compiles", true)
}
