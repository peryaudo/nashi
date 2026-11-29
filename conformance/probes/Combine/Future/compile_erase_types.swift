// SPDX-License-Identifier: Apache-2.0
// Compile probe: eraseToAnyPublisher() of a Future and of a Deferred of a Future gives AnyPublisher<Int, TheError> (memo item K4).
import Combine
import ProbeKit

func probe_Combine_Future_compile_erase_types(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let future: (Future<Int, TheError>) -> AnyPublisher<Int, TheError> = { $0.eraseToAnyPublisher() }
    let deferred: (Deferred<Future<Int, TheError>>) -> AnyPublisher<Int, TheError> = { $0.eraseToAnyPublisher() }
    _ = (future, deferred)
    r.record("compiles", true)
}
