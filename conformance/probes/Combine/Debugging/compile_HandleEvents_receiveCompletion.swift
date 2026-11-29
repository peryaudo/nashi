// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.HandleEvents.receiveCompletion is a settable property of an optional closure type (memo item K5).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_HandleEvents_receiveCompletion(_ r: Recorder) {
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
    let read: ((Subscribers.Completion<Never>) -> Void)? = publisher.receiveCompletion
    publisher.receiveCompletion = { _ in }
    publisher.receiveCompletion = nil
    let path: WritableKeyPath<Publishers.HandleEvents<Just<Int>>, ((Subscribers.Completion<Never>) -> Void)?> = \.receiveCompletion
    _ = (read, path)
    r.record("compiles", true)
}
