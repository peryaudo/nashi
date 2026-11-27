// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.map(_:) takes a key path of the output and returns Publishers.MapKeyPath over the receiver.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_Publisher_map_key_path(_ r: Recorder) {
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
        let publisher: Publishers.MapKeyPath<PassthroughSubject<Roll, Oops>, Int> = upstream.map(\.die)
        _ = publisher
    }
    r.record("compiles", true)
}
