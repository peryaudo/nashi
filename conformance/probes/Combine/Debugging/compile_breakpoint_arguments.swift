// SPDX-License-Identifier: Apache-2.0
// Compile probe: breakpoint builds with no argument, with each of the three labels alone, and with all three (memo item K8).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_breakpoint_arguments(_ r: Recorder) {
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
    let none: Publishers.Breakpoint<Just<Int>> = publisher.breakpoint()
    let subscription: Publishers.Breakpoint<Just<Int>> = publisher.breakpoint(receiveSubscription: { _ in false })
    let output: Publishers.Breakpoint<Just<Int>> = publisher.breakpoint(receiveOutput: { _ in false })
    let completion: Publishers.Breakpoint<Just<Int>> = publisher.breakpoint(receiveCompletion: { _ in false })
    let all: Publishers.Breakpoint<Just<Int>> = publisher.breakpoint(
        receiveSubscription: { _ in false },
        receiveOutput: { _ in false },
        receiveCompletion: { _ in false }
    )
    _ = (none, subscription, output, completion, all)
    r.record("compiles", true)
}
