// SPDX-License-Identifier: Apache-2.0
import Dispatch
import ProbeKit

@MainActor
func probe_Dispatch_FirstAppInventory_compile_ownership_member_DispatchTime_now(_ r: Recorder) {
    let reference = { Dispatch.DispatchTime.now() }
    _ = reference
    r.record("compiles", true)
}
