// SPDX-License-Identifier: Apache-2.0
import Combine
import ProbeKit

@MainActor
func probe_Combine_FirstAppInventory_compile_ownership_type_ObservableObject(_ r: Recorder) {
    _ = (any Combine.ObservableObject).self
    r.record("compiles", true)
}
