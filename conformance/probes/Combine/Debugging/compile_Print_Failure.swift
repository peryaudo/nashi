// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Print.Failure is the failure of the upstream, Never for Just (memo item K3).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_Print_Failure(_ r: Recorder) {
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
    let never: Never.Type = Publishers.Print<Just<Int>>.Failure.self
    let error: TheError.Type = Publishers.Print<PassthroughSubject<Int, TheError>>.Failure.self
    let value: Publishers.Print<PassthroughSubject<Int, TheError>>.Failure = .first
    _ = (never, error, value)
    r.record("compiles", true)
}
