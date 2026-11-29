// SPDX-License-Identifier: Apache-2.0
// Compile probe: AsyncPublisher.init(_:) takes the publisher as one unlabeled argument.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_AsyncPublisher_init(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let make: (Just<Int>) -> AsyncPublisher<Just<Int>> = AsyncPublisher<Just<Int>>.init
    _ = make
    r.record("compiles", true)
}
