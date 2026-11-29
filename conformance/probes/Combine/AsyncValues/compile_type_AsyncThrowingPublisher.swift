// SPDX-License-Identifier: Apache-2.0
// Compile probe: AsyncThrowingPublisher is a generic structure over one publisher parameter.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_type_AsyncThrowingPublisher(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let type: AsyncThrowingPublisher<PassthroughSubject<Int, TheError>>.Type = AsyncThrowingPublisher<PassthroughSubject<Int, TheError>>.self
    _ = type
    r.record("compiles", true)
}
