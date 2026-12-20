// SPDX-License-Identifier: Apache-2.0
import Dispatch
import ProbeKit

func probe_Dispatch_FirstAppInventory_compile_DispatchQueue_main(_ r: Recorder) {
    let _: DispatchQueue = DispatchQueue.main
    r.record("compiles", true)
}
