// SPDX-License-Identifier: Apache-2.0
// Compile probe: Element names Int, and Iterator and the inferred AsyncIterator name the same type, for both structures (memo item K5).
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_k5_aliases(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let element: AsyncPublisher<Just<Int>>.Element = 7
    let throwingElement: AsyncThrowingPublisher<Just<Int>>.Element = 7
    let values: (Int, Int) = (element, throwingElement)
    let iterator: AsyncPublisher<Just<Int>>.Iterator = Just(7).values.makeAsyncIterator()
    let same: AsyncPublisher<Just<Int>>.AsyncIterator = iterator
    let back: AsyncPublisher<Just<Int>>.Iterator = same
    let throwingIterator: AsyncThrowingPublisher<Just<Int>>.Iterator = AsyncThrowingPublisher(Just(7)).makeAsyncIterator()
    let throwingSame: AsyncThrowingPublisher<Just<Int>>.AsyncIterator = throwingIterator
    let throwingBack: AsyncThrowingPublisher<Just<Int>>.Iterator = throwingSame
    _ = (values, back, throwingBack)
    r.record("compiles", true)
}
