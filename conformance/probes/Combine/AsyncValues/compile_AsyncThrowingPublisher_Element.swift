// SPDX-License-Identifier: Apache-2.0
// Compile probe: AsyncThrowingPublisher.Element names the publisher's output.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_AsyncThrowingPublisher_Element(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let element: AsyncThrowingPublisher<PassthroughSubject<Int, TheError>>.Element = 7
    let value: Int = element
    _ = value
    r.record("compiles", true)
}
