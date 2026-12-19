// SPDX-License-Identifier: Apache-2.0
import Dispatch
import ProbeKit

@MainActor
func probe_Dispatch_FirstAppInventory_compile_ownership_member_DispatchQueue_main(_ r: Recorder) {
    let reference = { Dispatch.DispatchQueue.main }
    _ = reference
    r.record("compiles", true)
}
