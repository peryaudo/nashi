// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.HandleEvents.Output is the output of the upstream (memo item K3).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_HandleEvents_Output(_ r: Recorder) {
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
    let value: Publishers.HandleEvents<Just<Int>>.Output = 7
    let int: Int = value
    let type: String.Type = Publishers.HandleEvents<PassthroughSubject<String, TheError>>.Output.self
    _ = (int, type)
    r.record("compiles", true)
}
