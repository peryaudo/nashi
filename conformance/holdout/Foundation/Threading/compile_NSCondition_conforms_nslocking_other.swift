// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSCondition_conforms_nslocking_other(_ r: Recorder) {
    let lock: any NSLocking = NSCondition()
    _ = lock
    r.record("compiled", true)
}
