// SPDX-License-Identifier: Apache-2.0
// Compile probe: cancel() takes nothing and returns nothing.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Cancellable_cancel(_ r: Recorder) {
    func call(_ cancellable: any Cancellable) {
        let result: Void = cancellable.cancel()
        _ = result
    }
    r.record("compiles", true)
}
