// SPDX-License-Identifier: Apache-2.0
// Compile probe: the initializer of Publishers.HandleEvents takes the upstream and five optional closures in order (memo item K4).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_HandleEvents_init(_ r: Recorder) {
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
    let make: (Just<Int>, ((any Subscription) -> Void)?, ((Int) -> Void)?, ((Subscribers.Completion<Never>) -> Void)?, (() -> Void)?, ((Subscribers.Demand) -> Void)?) -> Publishers.HandleEvents<Just<Int>> = Publishers.HandleEvents<Just<Int>>.init(upstream:receiveSubscription:receiveOutput:receiveCompletion:receiveCancel:receiveRequest:)
    _ = make
    r.record("compiles", true)
}
