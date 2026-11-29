// SPDX-License-Identifier: Apache-2.0
// Compile probe: AsyncPublisher is a generic structure over one publisher parameter.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_type_AsyncPublisher(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let type: AsyncPublisher<Just<Int>>.Type = AsyncPublisher<Just<Int>>.self
    _ = type
    r.record("compiles", true)
}
