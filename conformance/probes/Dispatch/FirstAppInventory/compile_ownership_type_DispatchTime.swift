// SPDX-License-Identifier: Apache-2.0
import Dispatch
import ProbeKit

@MainActor
func probe_Dispatch_FirstAppInventory_compile_ownership_type_DispatchTime(_ r: Recorder) {
    _ = Dispatch.DispatchTime.self
    r.record("compiles", true)
}
