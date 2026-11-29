// SPDX-License-Identifier: Apache-2.0
// Compile probe: Deferred.Output is the Output of the publisher it makes (memo item K3).
import Combine
import ProbeKit

func probe_Combine_Future_compile_Deferred_Output(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let value: Deferred<Just<Int>>.Output = 1
    let plain: Int = value
    let text: Deferred<Just<String>>.Output = "a"
    _ = (plain, text)
    r.record("compiles", true)
}
