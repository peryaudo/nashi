// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSCondition_wait_until_other(_ r: Recorder) {
    let condition = NSCondition()
    let f: (Date) -> Bool = condition.wait(until:)
    _ = f
    r.record("compiled", true)
}
