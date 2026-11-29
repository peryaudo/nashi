// SPDX-License-Identifier: Apache-2.0
// Compile probe: the two initializers with one unlabeled argument and the types they give (memo item K4).
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_k4_inits(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let plain: AsyncPublisher<Just<Int>> = AsyncPublisher(Just(7))
    let throwing: AsyncThrowingPublisher<Just<Int>> = AsyncThrowingPublisher(Just(7))
    let failing: AsyncThrowingPublisher<PassthroughSubject<Int, TheError>> = AsyncThrowingPublisher(PassthroughSubject<Int, TheError>())
    _ = (plain, throwing, failing)
    r.record("compiles", true)
}
