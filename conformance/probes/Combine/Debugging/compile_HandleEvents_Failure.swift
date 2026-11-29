// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.HandleEvents.Failure is the failure of the upstream, Never for Just (memo item K3).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_HandleEvents_Failure(_ r: Recorder) {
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
    let never: Never.Type = Publishers.HandleEvents<Just<Int>>.Failure.self
    let error: TheError.Type = Publishers.HandleEvents<PassthroughSubject<Int, TheError>>.Failure.self
    let value: Publishers.HandleEvents<PassthroughSubject<Int, TheError>>.Failure = .first
    _ = (never, error, value)
    r.record("compiles", true)
}
