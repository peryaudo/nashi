// SPDX-License-Identifier: Apache-2.0
// Compile probe: AsyncThrowingPublisher.Iterator is a nested structure with no generic parameters of its own.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_type_AsyncThrowingPublisher_Iterator(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let type: AsyncThrowingPublisher<PassthroughSubject<Int, TheError>>.Iterator.Type = AsyncThrowingPublisher<PassthroughSubject<Int, TheError>>.Iterator.self
    _ = type
    r.record("compiles", true)
}
