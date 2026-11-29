// SPDX-License-Identifier: Apache-2.0
// Compile probe: Deferred has init(createPublisher:) taking an escaping closure without parameters that returns the publisher (memo item K3).
import Combine
import ProbeKit

func probe_Combine_Future_compile_Deferred_init(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let make: (@escaping () -> Just<Int>) -> Deferred<Just<Int>> = Deferred<Just<Int>>.init(createPublisher:)
    _ = make
    r.record("compiles", true)
}
