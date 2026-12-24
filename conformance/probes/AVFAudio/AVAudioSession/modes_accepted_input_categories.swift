// SPDX-License-Identifier: Apache-2.0
// D6, U6.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_modes_accepted_input_categories(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
    defer {
        try? s.setActive(false)
        try? s.setCategory(.soloAmbient, mode: .default, policy: .default, options: [])
    }
    typealias M = AVAudioSession.Mode
    let modes: [M] = [.default, .voiceChat, .videoChat, .gameChat, .videoRecording, .measurement, .moviePlayback,
                      .spokenAudio, .voicePrompt, .dualRoute, .shortFormVideo]
    func matrix(_ category: AVAudioSession.Category) {
        var rows: [String: String] = [:]
        for mode in modes {
            try? s.setCategory(.soloAmbient, mode: .default, options: [])
            do {
                try s.setCategory(category, mode: mode)
                rows[mode.rawValue] = "ok \(s.category.rawValue) \(s.mode.rawValue) \(s.categoryOptions.rawValue)"
            } catch {
                let e = error as NSError
                rows[mode.rawValue] = "error \(e.domain) \(e.code) kept \(s.category.rawValue) \(s.mode.rawValue)"
            }
        }
        r.record(category.rawValue, rows)
    }
    matrix(.record)
    matrix(.playAndRecord)
    matrix(.multiRoute)
}
