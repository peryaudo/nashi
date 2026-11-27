// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryMap(_:) takes an escaping closure that can throw and returns Publishers.TryMap over the receiver.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_Publisher_try_map(_ r: Recorder) {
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
        let publisher: Publishers.TryMap<PassthroughSubject<Int, Oops>, String> = upstream.tryMap { x in if x < 0 { throw Oops.boom }; return "n\(x)" }
        _ = publisher
    }
    r.record("compiles", true)
}
