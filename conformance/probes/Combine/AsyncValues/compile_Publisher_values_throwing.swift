// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.values of any publisher is a read-only property of type AsyncThrowingPublisher<Self>.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_Publisher_values_throwing(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    func read(_ publisher: PassthroughSubject<Int, TheError>) -> AsyncThrowingPublisher<PassthroughSubject<Int, TheError>> {
        return publisher.values
    }
    _ = read
    r.record("compiles", true)
}
