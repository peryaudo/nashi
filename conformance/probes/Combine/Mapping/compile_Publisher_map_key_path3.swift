// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.map(_:_:_:) takes three key paths of the output and returns Publishers.MapKeyPath3 over the receiver.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_Publisher_map_key_path3(_ r: Recorder) {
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
    func use(_ upstream: PassthroughSubject<Roll, Oops>) {
        let publisher: Publishers.MapKeyPath3<PassthroughSubject<Roll, Oops>, Int, String, Bool> = upstream.map(\.die, \.name, \.up)
        _ = publisher
    }
    r.record("compiles", true)
}
