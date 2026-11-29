// SPDX-License-Identifier: Apache-2.0
// Compile probe: AsyncPublisher.Iterator.next() is mutating and async, does not throw, and returns an optional output.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_AsyncPublisher_Iterator_next(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    func call(_ iterator: inout AsyncPublisher<Just<Int>>.Iterator) async -> Int? {
        return await iterator.next()
    }
    _ = call
    r.record("compiles", true)
}
