// SPDX-License-Identifier: Apache-2.0
import Dispatch
import ProbeKit

func probe_Dispatch_FirstAppInventory_compile_DispatchQueue_asyncAfter_workItem(_ r: Recorder) {
    let _: (DispatchQueue, DispatchTime, DispatchWorkItem) -> Void = { queue, deadline, item in
        queue.asyncAfter(deadline: deadline, execute: item)
    }
    r.record("compiles", true)
}
