// SPDX-License-Identifier: Apache-2.0
// Compile probe: AsyncPublisher.Element names the publisher's output.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_AsyncPublisher_Element(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let element: AsyncPublisher<Just<Int>>.Element = 7
    let value: Int = element
    _ = value
    r.record("compiles", true)
}
