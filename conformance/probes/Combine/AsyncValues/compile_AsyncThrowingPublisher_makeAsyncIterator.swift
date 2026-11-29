// SPDX-License-Identifier: Apache-2.0
// Compile probe: AsyncThrowingPublisher.makeAsyncIterator() takes no arguments, is not mutating, and returns the nested Iterator.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_AsyncThrowingPublisher_makeAsyncIterator(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let make: (AsyncThrowingPublisher<PassthroughSubject<Int, TheError>>) -> () -> AsyncThrowingPublisher<PassthroughSubject<Int, TheError>>.Iterator = AsyncThrowingPublisher<PassthroughSubject<Int, TheError>>.makeAsyncIterator
    _ = make
    r.record("compiles", true)
}
