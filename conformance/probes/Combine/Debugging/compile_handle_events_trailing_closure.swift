// SPDX-License-Identifier: Apache-2.0
// Compile probe: which parameter one trailing closure of handleEvents binds to, read through the five properties (memo item K2).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_handle_events_trailing_closure(_ r: Recorder) {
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
    var calls = 0
    let publisher = Just(7).handleEvents { _ in calls += 1 }
    r.record("receiveSubscription present", publisher.receiveSubscription != nil)
    r.record("receiveOutput present", publisher.receiveOutput != nil)
    r.record("receiveCompletion present", publisher.receiveCompletion != nil)
    r.record("receiveCancel present", publisher.receiveCancel != nil)
    r.record("receiveRequest present", publisher.receiveRequest != nil)
    var received: [Int] = []
    let cancellable = publisher.sink { received.append($0) }
    r.record("closure calls", calls)
    r.record("received", received)
    withExtendedLifetime(cancellable) {}
}
