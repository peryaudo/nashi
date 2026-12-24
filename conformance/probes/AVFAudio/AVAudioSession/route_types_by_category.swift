// SPDX-License-Identifier: Apache-2.0
// D15, U11: inactive.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_route_types_by_category(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
    defer {
        try? s.setActive(false)
        try? s.setCategory(.soloAmbient, mode: .default, policy: .default, options: [])
    }
    func types() -> [String: [String]] {
        let r = s.currentRoute
        return ["in": r.inputs.map { $0.portType.rawValue }, "out": r.outputs.map { $0.portType.rawValue }]
    }
    typealias C = AVAudioSession.Category
    let categories: [C] = [.ambient, .playback, .record, .playAndRecord, .multiRoute]
    for c in categories {
        try? s.setCategory(c, mode: .default, options: [])
        r.record(c.rawValue, types())
    }
}
