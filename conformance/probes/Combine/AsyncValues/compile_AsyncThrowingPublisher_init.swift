// SPDX-License-Identifier: Apache-2.0
// Compile probe: AsyncThrowingPublisher.init(_:) takes the publisher as one unlabeled argument.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_AsyncThrowingPublisher_init(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let make: (PassthroughSubject<Int, TheError>) -> AsyncThrowingPublisher<PassthroughSubject<Int, TheError>> = AsyncThrowingPublisher<PassthroughSubject<Int, TheError>>.init
    _ = make
    r.record("compiles", true)
}
