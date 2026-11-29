// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Print.stream is a read-only property of the type (any TextOutputStream)? (memo item K7).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_Print_stream(_ r: Recorder) {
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
    let publisher = Just(7).print("P", to: Stream())
    let stream: (any TextOutputStream)? = publisher.stream
    let path: KeyPath<Publishers.Print<Just<Int>>, (any TextOutputStream)?> = \.stream
    _ = (stream, path)
    r.record("compiles", true)
}
