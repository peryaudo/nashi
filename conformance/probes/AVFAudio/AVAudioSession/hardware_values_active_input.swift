// SPDX-License-Identifier: Apache-2.0
// D5, D18, U12.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_hardware_values_active_input(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
    defer {
        try? s.setActive(false)
        try? s.setCategory(.soloAmbient, mode: .default, policy: .default, options: [])
    }
    func attempt(_ body: () throws -> Void) -> [String: Any] {
        do {
            try body()
            return ["ok": true]
        } catch {
            let e = error as NSError
            return ["ok": false, "domain": e.domain, "code": e.code, "userInfoKeys": e.userInfo.keys.sorted()]
        }
    }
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
    try? s.setCategory(.playAndRecord)
    r.record("activate", attempt { try s.setActive(true) })
    r.record("values", hardware())
    r.record("available_modes", s.availableModes.map { $0.rawValue })
    r.record("available_categories", s.availableCategories.map { $0.rawValue })
}
