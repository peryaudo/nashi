// SPDX-License-Identifier: Apache-2.0
// U12, U14: what a run without a sound device answers.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_a_fresh_hardware(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
    func hardware() -> [String: Any] {
        ["outputVolume": Double(s.outputVolume), "sampleRate": s.sampleRate, "ioBufferDuration": s.ioBufferDuration,
         "inputLatency": s.inputLatency, "outputLatency": s.outputLatency,
         "inputChannels": s.inputNumberOfChannels, "outputChannels": s.outputNumberOfChannels,
         "maximumInputChannels": s.maximumInputNumberOfChannels, "maximumOutputChannels": s.maximumOutputNumberOfChannels,
         "inputGain": Double(s.inputGain), "inputGainSettable": s.isInputGainSettable, "inputAvailable": s.isInputAvailable,
         "otherAudioPlaying": s.isOtherAudioPlaying, "secondaryShouldBeSilenced": s.secondaryAudioShouldBeSilencedHint,
         "renderingMode": s.renderingMode.rawValue, "channelLayouts": s.supportedOutputChannelLayouts.count,
         "echoCancelledInputAvailable": s.isEchoCancelledInputAvailable,
         "microphoneInjectionAvailable": s.isMicrophoneInjectionAvailable]
    }
    r.record("values", hardware())
}
