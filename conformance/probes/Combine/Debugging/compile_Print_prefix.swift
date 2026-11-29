// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Print.prefix is a read-only String property (memo item K7).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_Print_prefix(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    final class Stream: TextOutputStream {
        var pieces: [String] = []
        func write(_ string: String) {
            pieces.append(string)
        }
    }
    struct ValueStream: TextOutputStream {
        var pieces: [String] = []
        mutating func write(_ string: String) {
            pieces.append(string)
        }
    }
    let publisher = Just(7).print("P")
    let prefix: String = publisher.prefix
    let path: KeyPath<Publishers.Print<Just<Int>>, String> = \.prefix
    _ = (prefix, path)
    r.record("compiles", true)
}
