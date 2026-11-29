// SPDX-License-Identifier: Apache-2.0
// Compile probe: AsyncThrowingPublisher.Iterator conforms to AsyncIteratorProtocol with the publisher's output as its element.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_conformance_AsyncThrowingPublisher_Iterator_AsyncIteratorProtocol(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    func check<I: AsyncIteratorProtocol>(_: I.Type) -> Bool where I.Element == Int {
        return true
    }
    r.record("compiles", check(AsyncThrowingPublisher<PassthroughSubject<Int, TheError>>.Iterator.self))
}
