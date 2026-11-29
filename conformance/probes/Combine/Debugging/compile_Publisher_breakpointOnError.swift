// SPDX-License-Identifier: Apache-2.0
// Compile probe: breakpointOnError takes no argument and returns Publishers.Breakpoint<Self>, also for a publisher that cannot fail (memo item K8).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_Publisher_breakpointOnError(_ r: Recorder) {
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
    let operation: () -> Publishers.Breakpoint<Just<Int>> = Just(7).breakpointOnError
    let value: Publishers.Breakpoint<Just<Int>> = Just(7).breakpointOnError()
    let failing: Publishers.Breakpoint<PassthroughSubject<Int, TheError>> = PassthroughSubject<Int, TheError>().breakpointOnError()
    _ = (operation, value, failing)
    r.record("compiles", true)
}
