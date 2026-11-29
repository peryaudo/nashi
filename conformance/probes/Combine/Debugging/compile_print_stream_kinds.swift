// SPDX-License-Identifier: Apache-2.0
// Compile probe: the stream argument of print accepts a class instance, a structure instance, a String, and nil without a written conversion (memo item K7).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_print_stream_kinds(_ r: Recorder) {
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
    let text = ""
    let byClass = publisher.print("P", to: Stream())
    let byStructure = publisher.print("P", to: ValueStream())
    let byString = publisher.print("P", to: text)
    let byNil = publisher.print("P", to: nil)
    _ = (byClass, byStructure, byString, byNil)
    r.record("compiles", true)
}
