// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_compile_session_methods(_ r: Recorder) {
    func check(_ s: AVAudioSession, _ source: AVAudioSessionDataSourceDescription, _ port: AVAudioSessionPortDescription) throws {
        let _: AVAudioSession = AVAudioSession.sharedInstance()
        try s.overrideOutputAudioPort(AVAudioSession.PortOverride.speaker)
        s.prepareRouteSelectionForPlayback(completionHandler: { (_: Bool, _: AVAudioSession.RouteSelection) in })
        try s.setActive(true)
        try s.setActive(false, options: AVAudioSession.SetActiveOptions.notifyOthersOnDeactivation)
        try s.setAggregatedIOPreference(AVAudioSession.IOType.aggregated)
        try s.setAllowHapticsAndSystemSoundsDuringRecording(true)
        try s.setCategory(AVAudioSession.Category.playback)
        try s.setCategory(AVAudioSession.Category.playback, options: [])
        try s.setCategory(AVAudioSession.Category.playback, mode: AVAudioSession.Mode.default)
        try s.setCategory(AVAudioSession.Category.playback, mode: AVAudioSession.Mode.default, options: [])
        try s.setCategory(AVAudioSession.Category.playback, mode: AVAudioSession.Mode.default, policy: AVAudioSession.RouteSharingPolicy.default)
        try s.setCategory(AVAudioSession.Category.playback, mode: AVAudioSession.Mode.default, policy: AVAudioSession.RouteSharingPolicy.default, options: [])
        try s.setInputDataSource(source)
        try s.setInputDataSource(nil)
        try s.setInputGain(Float(0.5))
        try s.setMode(AVAudioSession.Mode.default)
        try s.setOutputDataSource(source)
        try s.setOutputDataSource(nil)
        try s.setOutputMuted(true)
        try s.setPreferredInput(port)
        try s.setPreferredInput(nil)
        try s.setPreferredInputNumberOfChannels(1)
        try s.setPreferredInputOrientation(AVAudioSession.StereoOrientation.portrait)
        try s.setPreferredIOBufferDuration(TimeInterval(0.01))
        try s.setPreferredMicrophoneInjectionMode(AVAudioSession.MicrophoneInjectionMode.spokenAudio)
        try s.setPreferredOutputNumberOfChannels(2)
        try s.setPreferredSampleRate(Double(44100))
        try s.setPrefersEchoCancelledInput(true)
        try s.setPrefersInterruptionOnRouteDisconnect(true)
        try s.setPrefersNoInterruptionsFromSystemAlerts(true)
        try s.setSupportsMultichannelContent(true)
    }
    func later(_ s: AVAudioSession) async {
        let _: (Bool, AVAudioSession.RouteSelection) = await s.prepareRouteSelectionForPlayback()
    }
    r.record("compiles", true)
}
