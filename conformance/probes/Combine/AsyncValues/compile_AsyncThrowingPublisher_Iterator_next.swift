// SPDX-License-Identifier: Apache-2.0
// Compile probe: AsyncThrowingPublisher.Iterator.next() is mutating, async, and throwing, and returns an optional output.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_AsyncThrowingPublisher_Iterator_next(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    func call(_ iterator: inout AsyncThrowingPublisher<PassthroughSubject<Int, TheError>>.Iterator) async throws -> Int? {
        return try await iterator.next()
    }
    _ = call
    r.record("compiles", true)
}
