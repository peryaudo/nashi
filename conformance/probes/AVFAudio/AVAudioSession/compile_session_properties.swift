// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_compile_session_properties(_ r: Recorder) {
    func check(_ s: AVAudioSession) {
        let _: Bool = s.allowHapticsAndSystemSoundsDuringRecording
        let _: [AVAudioSession.Category] = s.availableCategories
        let _: [AVAudioSessionPortDescription]? = s.availableInputs
        let _: [AVAudioSession.Mode] = s.availableModes
        let _: AVAudioSession.Category = s.category
        let _: AVAudioSession.CategoryOptions = s.categoryOptions
        let _: AVAudioSessionRouteDescription = s.currentRoute
        let _: AVAudioSessionDataSourceDescription? = s.inputDataSource
        let _: [AVAudioSessionDataSourceDescription]? = s.inputDataSources
        let _: Float = s.inputGain
        let _: TimeInterval = s.inputLatency
        let _: Int = s.inputNumberOfChannels
        let _: AVAudioSession.StereoOrientation = s.inputOrientation
        let _: TimeInterval = s.ioBufferDuration
        let _: Bool = s.isEchoCancelledInputAvailable
        let _: Bool = s.isEchoCancelledInputEnabled
        let _: Bool = s.isInputAvailable
        let _: Bool = s.isInputGainSettable
        let _: Bool = s.isMicrophoneInjectionAvailable
        let _: Bool = s.isOtherAudioPlaying
        let _: Bool = s.isOutputMuted
        let _: Int = s.maximumInputNumberOfChannels
        let _: Int = s.maximumOutputNumberOfChannels
        let _: AVAudioSession.Mode = s.mode
        let _: AVAudioSessionDataSourceDescription? = s.outputDataSource
        let _: [AVAudioSessionDataSourceDescription]? = s.outputDataSources
        let _: TimeInterval = s.outputLatency
        let _: Int = s.outputNumberOfChannels
        let _: Float = s.outputVolume
        let _: AVAudioSessionPortDescription? = s.preferredInput
        let _: Int = s.preferredInputNumberOfChannels
        let _: AVAudioSession.StereoOrientation = s.preferredInputOrientation
        let _: TimeInterval = s.preferredIOBufferDuration
        let _: AVAudioSession.MicrophoneInjectionMode = s.preferredMicrophoneInjectionMode
        let _: Int = s.preferredOutputNumberOfChannels
        let _: Double = s.preferredSampleRate
        let _: Bool = s.prefersEchoCancelledInput
        let _: Bool = s.prefersInterruptionOnRouteDisconnect
        let _: Bool = s.prefersNoInterruptionsFromSystemAlerts
        let _: AVAudioSession.PromptStyle = s.promptStyle
        let _: AVAudioSession.RenderingMode = s.renderingMode
        let _: AVAudioSession.RouteSharingPolicy = s.routeSharingPolicy
        let _: Double = s.sampleRate
        let _: Bool = s.secondaryAudioShouldBeSilencedHint
        let _: [AVAudioChannelLayout] = s.supportedOutputChannelLayouts
        let _: Bool = s.supportsMultichannelContent
    }
    r.record("compiles", true)
}
