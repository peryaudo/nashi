// SPDX-License-Identifier: Apache-2.0
// Compile probe: the initializer of Publishers.Print takes the upstream, a prefix, and an optional stream that may be left out (memo item K6).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_Print_init(_ r: Recorder) {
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
    let stream = Stream()
    let make: (Just<Int>, String, (any TextOutputStream)?) -> Publishers.Print<Just<Int>> = Publishers.Print<Just<Int>>.init(upstream:prefix:to:)
    let without = Publishers.Print(upstream: Just(7), prefix: "P")
    let with = Publishers.Print(upstream: Just(7), prefix: "P", to: stream)
    _ = (make, without, with)
    r.record("compiles", true)
}
