// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.scan(_:_:) takes an initial result and an escaping closure and returns Publishers.Scan over the receiver.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_Publisher_scan(_ r: Recorder) {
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
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Scan<PassthroughSubject<Int, Oops>, String> = upstream.scan("s") { acc, x in acc + "\(x)" }
        _ = publisher
    }
    r.record("compiles", true)
}
