// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Breakpoint.receiveOutput is a read-only property of an optional closure type that returns Bool (memo item K8).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_Breakpoint_receiveOutput(_ r: Recorder) {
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
    let publisher = Just(7).breakpoint()
    let read: ((Int) -> Bool)? = publisher.receiveOutput
    let path: KeyPath<Publishers.Breakpoint<Just<Int>>, ((Int) -> Bool)?> = \.receiveOutput
    _ = (read, path)
    r.record("compiles", true)
}
