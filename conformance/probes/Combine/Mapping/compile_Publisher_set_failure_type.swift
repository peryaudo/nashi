// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.setFailureType(to:) exists where the failure is Never and returns Publishers.SetFailureType over the receiver.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_Publisher_set_failure_type(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    enum Other: Error, Equatable {
        case fromBoom
        case fromBang
    }
    struct Roll {
        let die: Int
        let name: String
        let up: Bool
    }
    func use(_ upstream: PassthroughSubject<Int, Never>) {
        let publisher: Publishers.SetFailureType<PassthroughSubject<Int, Never>, Oops> = upstream.setFailureType(to: Oops.self)
        _ = publisher
    }
    r.record("compiles", true)
}
