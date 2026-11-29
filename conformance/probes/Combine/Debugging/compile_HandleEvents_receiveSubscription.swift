// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.HandleEvents.receiveSubscription is a settable property of an optional closure type (memo item K5).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_HandleEvents_receiveSubscription(_ r: Recorder) {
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
    var publisher = Just(7).handleEvents()
    let read: ((any Subscription) -> Void)? = publisher.receiveSubscription
    publisher.receiveSubscription = { _ in }
    publisher.receiveSubscription = nil
    let path: WritableKeyPath<Publishers.HandleEvents<Just<Int>>, ((any Subscription) -> Void)?> = \.receiveSubscription
    _ = (read, path)
    r.record("compiles", true)
}
