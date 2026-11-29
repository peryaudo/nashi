// SPDX-License-Identifier: Apache-2.0
// Compile probe: AsyncPublisher.makeAsyncIterator() takes no arguments, is not mutating, and returns the nested Iterator.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_AsyncPublisher_makeAsyncIterator(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let make: (AsyncPublisher<Just<Int>>) -> () -> AsyncPublisher<Just<Int>>.Iterator = AsyncPublisher<Just<Int>>.makeAsyncIterator
    _ = make
    r.record("compiles", true)
}
