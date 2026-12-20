// SPDX-License-Identifier: Apache-2.0
import Dispatch
import ProbeKit

func probe_Dispatch_FirstAppInventory_compile_DispatchQueue_asyncAfter_closure(_ r: Recorder) {
    let _: (DispatchQueue, DispatchTime) -> Void = { queue, deadline in
        queue.asyncAfter(deadline: deadline) { }
    }
    let _: (DispatchQueue, DispatchTime, DispatchQoS, DispatchWorkItemFlags, @escaping @Sendable () -> Void) -> Void = {
        queue, deadline, qos, flags, work in
        queue.asyncAfter(deadline: deadline, qos: qos, flags: flags, execute: work)
    }
    r.record("compiles", true)
}
