// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Breakpoint.upstream is a read-only property of the upstream's type (memo items K5, K8).
import Combine
import ProbeKit

func probe_Combine_Debugging_compile_Breakpoint_upstream(_ r: Recorder) {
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
    let upstream: Just<Int> = publisher.upstream
    let path: KeyPath<Publishers.Breakpoint<Just<Int>>, Just<Int>> = \.upstream
    _ = (upstream, path)
    r.record("compiles", true)
}
