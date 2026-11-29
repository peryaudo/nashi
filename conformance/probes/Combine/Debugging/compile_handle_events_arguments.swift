// SPDX-License-Identifier: Apache-2.0
// Compile probe: handleEvents builds with no argument, with each of the five labels alone, and with all five, and gives Publishers.HandleEvents (memo item K1).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_handle_events_arguments(_ r: Recorder) {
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
    let none: Publishers.HandleEvents<Just<Int>> = publisher.handleEvents()
    let subscription: Publishers.HandleEvents<Just<Int>> = publisher.handleEvents(receiveSubscription: { _ in })
    let output: Publishers.HandleEvents<Just<Int>> = publisher.handleEvents(receiveOutput: { _ in })
    let completion: Publishers.HandleEvents<Just<Int>> = publisher.handleEvents(receiveCompletion: { _ in })
    let cancel: Publishers.HandleEvents<Just<Int>> = publisher.handleEvents(receiveCancel: {})
    let request: Publishers.HandleEvents<Just<Int>> = publisher.handleEvents(receiveRequest: { _ in })
    let all: Publishers.HandleEvents<Just<Int>> = publisher.handleEvents(
        receiveSubscription: { _ in },
        receiveOutput: { _ in },
        receiveCompletion: { _ in },
        receiveCancel: {},
        receiveRequest: { _ in }
    )
    _ = (none, subscription, output, completion, cancel, request, all)
    r.record("compiles", true)
}
