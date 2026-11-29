// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.HandleEvents.upstream is a read-only property of the upstream's type (memo items K5, K8).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_HandleEvents_upstream(_ r: Recorder) {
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
    let publisher = Just(7).handleEvents()
    let upstream: Just<Int> = publisher.upstream
    let path: KeyPath<Publishers.HandleEvents<Just<Int>>, Just<Int>> = \.upstream
    _ = (upstream, path)
    r.record("compiles", true)
}
