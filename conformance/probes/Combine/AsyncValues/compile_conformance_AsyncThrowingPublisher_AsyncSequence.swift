// SPDX-License-Identifier: Apache-2.0
// Compile probe: AsyncThrowingPublisher conforms to AsyncSequence with the publisher's output as its element.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_conformance_AsyncThrowingPublisher_AsyncSequence(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    func check<S: AsyncSequence>(_: S.Type) -> Bool where S.Element == Int {
        return true
    }
    r.record("compiles", check(AsyncThrowingPublisher<PassthroughSubject<Int, TheError>>.self))
}
