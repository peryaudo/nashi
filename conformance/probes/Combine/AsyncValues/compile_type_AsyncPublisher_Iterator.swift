// SPDX-License-Identifier: Apache-2.0
// Compile probe: AsyncPublisher.Iterator is a nested structure with no generic parameters of its own.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_type_AsyncPublisher_Iterator(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let type: AsyncPublisher<Just<Int>>.Iterator.Type = AsyncPublisher<Just<Int>>.Iterator.self
    _ = type
    r.record("compiles", true)
}
