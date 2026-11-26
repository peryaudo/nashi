// SPDX-License-Identifier: Apache-2.0
// Compile probe: the enumeration Subscribers.Completion, generic over an Error, with exactly two cases.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_type_Completion(_ r: Recorder) {
    struct Plain: Error {}
    func name(_ completion: Subscribers.Completion<Plain>) -> String {
        switch completion {
        case .finished: return "finished"
        case .failure: return "failure"
        }
    }
    _ = name
    r.record("compiles", true)
}
