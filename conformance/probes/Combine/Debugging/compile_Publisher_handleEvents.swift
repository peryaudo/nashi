// SPDX-License-Identifier: Apache-2.0
// Compile probe: handleEvents takes five optional closures in order and returns Publishers.HandleEvents<Self> (memo item K1).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_Publisher_handleEvents(_ r: Recorder) {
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
    let operation: (((any Subscription) -> Void)?, ((Int) -> Void)?, ((Subscribers.Completion<Never>) -> Void)?, (() -> Void)?, ((Subscribers.Demand) -> Void)?) -> Publishers.HandleEvents<Just<Int>> = publisher.handleEvents(receiveSubscription:receiveOutput:receiveCompletion:receiveCancel:receiveRequest:)
    _ = operation
    r.record("compiles", true)
}
