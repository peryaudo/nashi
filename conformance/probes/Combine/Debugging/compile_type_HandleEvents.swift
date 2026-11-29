// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.HandleEvents is a generic structure over a publisher Upstream.
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_type_HandleEvents(_ r: Recorder) {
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
    let just: Publishers.HandleEvents<Just<Int>>.Type = Publishers.HandleEvents<Just<Int>>.self
    let subject: Publishers.HandleEvents<PassthroughSubject<Int, TheError>>.Type = Publishers.HandleEvents<PassthroughSubject<Int, TheError>>.self
    _ = (just, subject)
    r.record("compiles", true)
}
