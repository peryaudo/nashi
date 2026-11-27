// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.map(_:_:) takes two key paths of the output and returns Publishers.MapKeyPath2 over the receiver.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_Publisher_map_key_path2(_ r: Recorder) {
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
        let publisher: Publishers.MapKeyPath2<PassthroughSubject<Roll, Oops>, Int, String> = upstream.map(\.die, \.name)
        _ = publisher
    }
    r.record("compiles", true)
}
