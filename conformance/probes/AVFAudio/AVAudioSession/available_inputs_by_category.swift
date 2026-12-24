// SPDX-License-Identifier: Apache-2.0
// D16, U12.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_available_inputs_by_category(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
    defer {
        try? s.setActive(false)
        try? s.setCategory(.soloAmbient, mode: .default, policy: .default, options: [])
    }
    typealias C = AVAudioSession.Category
    let categories: [C] = [.ambient, .playback, .record, .playAndRecord]
    for c in categories {
        try? s.setCategory(c, mode: .default, options: [])
        r.record(c.rawValue, [
            "inputs": (s.availableInputs.map { $0.map { $0.portType.rawValue } }) as Any,
            "inputAvailable": s.isInputAvailable,
            "inputChannels": s.inputNumberOfChannels,
            "modes": s.availableModes.map { $0.rawValue }])
    }
}
