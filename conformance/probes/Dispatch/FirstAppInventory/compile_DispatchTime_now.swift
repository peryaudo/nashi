// SPDX-License-Identifier: Apache-2.0
import Dispatch
import ProbeKit

func probe_Dispatch_FirstAppInventory_compile_DispatchTime_now(_ r: Recorder) {
    let _: () -> DispatchTime = { DispatchTime.now() }
    r.record("compiles", true)
}
