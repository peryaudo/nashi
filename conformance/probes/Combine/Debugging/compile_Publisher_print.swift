// SPDX-License-Identifier: Apache-2.0
// Compile probe: print takes a String and an optional TextOutputStream and returns Publishers.Print<Self> (memo item K6).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_Publisher_print(_ r: Recorder) {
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
    let publisher = Just(7)
    let operation: (String, (any TextOutputStream)?) -> Publishers.Print<Just<Int>> = publisher.print(_:to:)
    _ = operation
    r.record("compiles", true)
}
