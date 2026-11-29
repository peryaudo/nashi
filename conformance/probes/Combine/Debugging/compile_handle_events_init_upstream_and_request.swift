// SPDX-License-Identifier: Apache-2.0
// Compile probe: the initializer of Publishers.HandleEvents builds with upstream and receiveRequest only, and what the other properties hold (memo item K4).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_handle_events_init_upstream_and_request(_ r: Recorder) {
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
    let publisher = Publishers.HandleEvents(upstream: Just(7), receiveRequest: { _ in })
    r.record("receiveSubscription present", publisher.receiveSubscription != nil)
    r.record("receiveOutput present", publisher.receiveOutput != nil)
    r.record("receiveCompletion present", publisher.receiveCompletion != nil)
    r.record("receiveCancel present", publisher.receiveCancel != nil)
    r.record("receiveRequest present", publisher.receiveRequest != nil)
}
