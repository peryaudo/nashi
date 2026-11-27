// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MapError.init(upstream:_:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_MapError_init_map(_ r: Recorder) {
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
        let publisher = Publishers.MapError<PassthroughSubject<Int, Oops>, Other>(upstream: upstream, { e in e == .boom ? Other.fromBoom : Other.fromBang })
        _ = publisher
    }
    r.record("compiles", true)
}
