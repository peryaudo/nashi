// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.HandleEvents.receiveRequest is a settable property of an optional closure type (memo item K5).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_HandleEvents_receiveRequest(_ r: Recorder) {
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
    let read: ((Subscribers.Demand) -> Void)? = publisher.receiveRequest
    publisher.receiveRequest = { _ in }
    publisher.receiveRequest = nil
    let path: WritableKeyPath<Publishers.HandleEvents<Just<Int>>, ((Subscribers.Demand) -> Void)?> = \.receiveRequest
    _ = (read, path)
    r.record("compiles", true)
}
