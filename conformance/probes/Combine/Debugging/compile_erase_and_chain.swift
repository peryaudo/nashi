// SPDX-License-Identifier: Apache-2.0
// Compile probe: each of the three structures erases to AnyPublisher of the upstream's types, and the four operators chain in any order (memo item K9).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_erase_and_chain(_ r: Recorder) {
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
    let subject = PassthroughSubject<Int, TheError>()
    let handled: AnyPublisher<Int, TheError> = subject.handleEvents().eraseToAnyPublisher()
    let printed: AnyPublisher<Int, TheError> = subject.print().eraseToAnyPublisher()
    let checked: AnyPublisher<Int, TheError> = subject.breakpoint().eraseToAnyPublisher()
    let forward = subject.handleEvents().print().breakpoint().breakpointOnError()
    let backward = subject.breakpointOnError().breakpoint().print().handleEvents()
    let mixed = subject.print().breakpointOnError().handleEvents().breakpoint()
    _ = (handled, printed, checked, forward, backward, mixed)
    r.record("compiles", true)
}
