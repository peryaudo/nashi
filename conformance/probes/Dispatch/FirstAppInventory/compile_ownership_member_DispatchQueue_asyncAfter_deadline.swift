// SPDX-License-Identifier: Apache-2.0
import Dispatch
import ProbeKit

@MainActor
func probe_Dispatch_FirstAppInventory_compile_ownership_member_DispatchQueue_asyncAfter_deadline(_ r: Recorder) {
    let reference = { (deadline: Dispatch.DispatchTime) in
        Dispatch.DispatchQueue.main.asyncAfter(deadline: deadline) {}
    }
    _ = reference
    r.record("compiles", true)
}
