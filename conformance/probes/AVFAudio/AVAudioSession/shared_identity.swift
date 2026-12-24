// SPDX-License-Identifier: Apache-2.0
// U3, U11.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_shared_identity(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
    let other = AVAudioSession.sharedInstance()
    r.record("identical", s === other)
    r.record("equal", s == other)
    let first = s.currentRoute
    let second = s.currentRoute
    r.record("route_identical", first === second)
    r.record("route_equal", first == second)
    r.record("route_hash_equal", first.hashValue == second.hashValue)
    r.record("port_identical", zip(first.outputs, second.outputs).map { $0 === $1 })
    r.record("port_equal", zip(first.outputs, second.outputs).map { $0 == $1 })
}
