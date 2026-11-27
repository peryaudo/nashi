// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.replaceNil(with:) exists where the output is an optional and returns Publishers.Map to the wrapped type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_Publisher_replace_nil(_ r: Recorder) {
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
    func use(_ upstream: PassthroughSubject<Int?, Oops>) {
        let publisher: Publishers.Map<PassthroughSubject<Int?, Oops>, Int> = upstream.replaceNil(with: 0)
        _ = publisher
    }
    r.record("compiles", true)
}
