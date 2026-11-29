// SPDX-License-Identifier: Apache-2.0
// Compile probe: print builds with no argument, with a prefix, with a stream, and with both (memo item K6).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_print_forms(_ r: Recorder) {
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
    let stream = Stream()
    let none: Publishers.Print<Just<Int>> = publisher.print()
    let prefix: Publishers.Print<Just<Int>> = publisher.print("P")
    let toStream: Publishers.Print<Just<Int>> = publisher.print(to: stream)
    let both: Publishers.Print<Just<Int>> = publisher.print("P", to: stream)
    _ = (none, prefix, toStream, both)
    r.record("compiles", true)
}
