// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_domain_category_mode_strings(_ r: Recorder) {
    typealias C = AVAudioSession.Category
    typealias M = AVAudioSession.Mode
    let categories: [C] = [.ambient, .soloAmbient, .playback, .record, .playAndRecord, .multiRoute, .audioProcessing]
    r.record("categories", categories.map { $0.rawValue })
    let modes: [M] = [.default, .voiceChat, .videoChat, .gameChat, .videoRecording, .measurement, .moviePlayback,
                      .spokenAudio, .voicePrompt, .dualRoute, .shortFormVideo]
    r.record("modes", modes.map { $0.rawValue })
    let custom = C(rawValue: C.playback.rawValue)
    r.record("same_string_equals", custom == .playback && custom.hashValue == C.playback.hashValue)
    r.record("custom_mode_keeps_string", M(rawValue: "Probe Mode").rawValue)
}
