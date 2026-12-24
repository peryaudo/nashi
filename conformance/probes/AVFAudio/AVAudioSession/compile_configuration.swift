// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_compile_configuration(_ r: Recorder) {
    let _: (String) -> AVAudioSession.Category = AVAudioSession.Category.init(rawValue:)
    let _: KeyPath<AVAudioSession.Category, String> = \AVAudioSession.Category.rawValue
    let _: AVAudioSession.Category = AVAudioSession.Category.ambient
    let _: AVAudioSession.Category = AVAudioSession.Category.multiRoute
    let _: AVAudioSession.Category = AVAudioSession.Category.playAndRecord
    let _: AVAudioSession.Category = AVAudioSession.Category.playback
    let _: AVAudioSession.Category = AVAudioSession.Category.record
    let _: AVAudioSession.Category = AVAudioSession.Category.soloAmbient
    let _: (String) -> AVAudioSession.Mode = AVAudioSession.Mode.init(rawValue:)
    let _: KeyPath<AVAudioSession.Mode, String> = \AVAudioSession.Mode.rawValue
    let _: AVAudioSession.Mode = AVAudioSession.Mode.default
    let _: AVAudioSession.Mode = AVAudioSession.Mode.dualRoute
    let _: AVAudioSession.Mode = AVAudioSession.Mode.gameChat
    let _: AVAudioSession.Mode = AVAudioSession.Mode.measurement
    let _: AVAudioSession.Mode = AVAudioSession.Mode.moviePlayback
    let _: AVAudioSession.Mode = AVAudioSession.Mode.shortFormVideo
    let _: AVAudioSession.Mode = AVAudioSession.Mode.spokenAudio
    let _: AVAudioSession.Mode = AVAudioSession.Mode.videoChat
    let _: AVAudioSession.Mode = AVAudioSession.Mode.videoRecording
    let _: AVAudioSession.Mode = AVAudioSession.Mode.voiceChat
    let _: AVAudioSession.Mode = AVAudioSession.Mode.voicePrompt
    let _: (UInt) -> AVAudioSession.CategoryOptions = AVAudioSession.CategoryOptions.init(rawValue:)
    let _: KeyPath<AVAudioSession.CategoryOptions, UInt> = \AVAudioSession.CategoryOptions.rawValue
    let _: AVAudioSession.CategoryOptions = AVAudioSession.CategoryOptions.allowAirPlay
    let _: AVAudioSession.CategoryOptions = AVAudioSession.CategoryOptions.allowBluetoothA2DP
    let _: AVAudioSession.CategoryOptions = AVAudioSession.CategoryOptions.allowBluetoothHFP
    let _: AVAudioSession.CategoryOptions = AVAudioSession.CategoryOptions.bluetoothHighQualityRecording
    let _: AVAudioSession.CategoryOptions = AVAudioSession.CategoryOptions.defaultToSpeaker
    let _: AVAudioSession.CategoryOptions = AVAudioSession.CategoryOptions.duckOthers
    let _: AVAudioSession.CategoryOptions = AVAudioSession.CategoryOptions.farFieldInput
    let _: AVAudioSession.CategoryOptions = AVAudioSession.CategoryOptions.interruptSpokenAudioAndMixWithOthers
    let _: AVAudioSession.CategoryOptions = AVAudioSession.CategoryOptions.mixWithOthers
    let _: AVAudioSession.CategoryOptions = AVAudioSession.CategoryOptions.overrideMutedMicrophoneInterruption
    let _: (UInt) -> AVAudioSession.SetActiveOptions = AVAudioSession.SetActiveOptions.init(rawValue:)
    let _: KeyPath<AVAudioSession.SetActiveOptions, UInt> = \AVAudioSession.SetActiveOptions.rawValue
    let _: AVAudioSession.SetActiveOptions = AVAudioSession.SetActiveOptions.notifyOthersOnDeactivation
    let _: (UInt) -> AVAudioSession.IOType? = AVAudioSession.IOType.init(rawValue:)
    let _: KeyPath<AVAudioSession.IOType, UInt> = \AVAudioSession.IOType.rawValue
    let _: AVAudioSession.IOType = AVAudioSession.IOType.aggregated
    let _: AVAudioSession.IOType = AVAudioSession.IOType.notSpecified
    let _: (UInt) -> AVAudioSession.PortOverride? = AVAudioSession.PortOverride.init(rawValue:)
    let _: KeyPath<AVAudioSession.PortOverride, UInt> = \AVAudioSession.PortOverride.rawValue
    let _: AVAudioSession.PortOverride = AVAudioSession.PortOverride.none
    let _: AVAudioSession.PortOverride = AVAudioSession.PortOverride.speaker
    let _: (UInt) -> AVAudioSession.RouteSharingPolicy? = AVAudioSession.RouteSharingPolicy.init(rawValue:)
    let _: KeyPath<AVAudioSession.RouteSharingPolicy, UInt> = \AVAudioSession.RouteSharingPolicy.rawValue
    let _: AVAudioSession.RouteSharingPolicy = AVAudioSession.RouteSharingPolicy.default
    let _: AVAudioSession.RouteSharingPolicy = AVAudioSession.RouteSharingPolicy.independent
    let _: AVAudioSession.RouteSharingPolicy = AVAudioSession.RouteSharingPolicy.longFormAudio
    let _: AVAudioSession.RouteSharingPolicy = AVAudioSession.RouteSharingPolicy.longFormVideo
    r.record("compiles", true)
}
