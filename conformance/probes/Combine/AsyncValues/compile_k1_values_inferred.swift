// SPDX-License-Identifier: Apache-2.0
// Compile probe: values with no type written: Just(7).values is an AsyncPublisher<Just<Int>> and values of a subject that can fail an AsyncThrowingPublisher of it (memo item K1).
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_k1_values_inferred(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let plain = Just(7).values
    let typed: AsyncPublisher<Just<Int>> = plain
    let subject = PassthroughSubject<Int, TheError>()
    let failing = subject.values
    let typedFailing: AsyncThrowingPublisher<PassthroughSubject<Int, TheError>> = failing
    _ = (typed, typedFailing)
    r.record("compiles", true)
}
