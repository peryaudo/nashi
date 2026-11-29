// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.HandleEvents conforms to Publisher with the output and failure of its upstream.
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_conformance_HandleEvents_Publisher(_ r: Recorder) {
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
    func check<P: Publisher>(_: P) -> Bool where P.Output == Int, P.Failure == Never {
        return true
    }
    func checkType<P: Publisher>(_: P.Type) -> Bool where P.Output == Int, P.Failure == TheError {
        return true
    }
    r.record("compiles", check(Just(7).handleEvents()))
    r.record("compiles with a failure", checkType(Publishers.HandleEvents<PassthroughSubject<Int, TheError>>.self))
}
