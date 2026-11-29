// SPDX-License-Identifier: Apache-2.0
// Compile probe: breakpoint takes three optional closures that return Bool and returns Publishers.Breakpoint<Self> (memo item K8).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_Publisher_breakpoint(_ r: Recorder) {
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
    let operation: (((any Subscription) -> Bool)?, ((Int) -> Bool)?, ((Subscribers.Completion<Never>) -> Bool)?) -> Publishers.Breakpoint<Just<Int>> = publisher.breakpoint(receiveSubscription:receiveOutput:receiveCompletion:)
    _ = operation
    r.record("compiles", true)
}
