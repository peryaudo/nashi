// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryScan(_:_:) takes an initial result and an escaping closure that can throw and returns Publishers.TryScan over the receiver.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_Publisher_try_scan(_ r: Recorder) {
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
        let publisher: Publishers.TryScan<PassthroughSubject<Int, Oops>, String> = upstream.tryScan("s") { acc, x in if x < 0 { throw Oops.boom }; return acc + "\(x)" }
        _ = publisher
    }
    r.record("compiles", true)
}
