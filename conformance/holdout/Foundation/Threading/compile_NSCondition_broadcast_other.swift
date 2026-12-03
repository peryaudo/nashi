// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSCondition_broadcast_other(_ r: Recorder) {
    let condition = NSCondition()
    let f: () -> Void = condition.broadcast
    _ = f
    r.record("compiled", true)
}
