// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.HandleEvents.receive(subscriber:) accepts a subscriber of the upstream's output and failure.
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_HandleEvents_receive_subscriber(_ r: Recorder) {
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
    let attach: (Publishers.HandleEvents<PassthroughSubject<Int, TheError>>, AnySubscriber<Int, TheError>) -> Void = { publisher, subscriber in
        publisher.receive(subscriber: subscriber)
    }
    _ = attach
    r.record("compiles", true)
}
