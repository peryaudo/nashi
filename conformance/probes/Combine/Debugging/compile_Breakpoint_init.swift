// SPDX-License-Identifier: Apache-2.0
// Compile probe: the initializer of Publishers.Breakpoint takes the upstream and three optional closures, and builds with the upstream alone (memo item K8).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_Breakpoint_init(_ r: Recorder) {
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
    let make: (Just<Int>, ((any Subscription) -> Bool)?, ((Int) -> Bool)?, ((Subscribers.Completion<Never>) -> Bool)?) -> Publishers.Breakpoint<Just<Int>> = Publishers.Breakpoint<Just<Int>>.init(upstream:receiveSubscription:receiveOutput:receiveCompletion:)
    let alone = Publishers.Breakpoint(upstream: Just(7))
    _ = (make, alone)
    r.record("compiles", true)
}
