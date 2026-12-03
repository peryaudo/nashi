// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSCondition_wait_until(_ r: Recorder) {
    let f: (NSCondition) -> (Date) -> Bool = NSCondition.wait(until:)
    _ = f
    r.record("compiled", true)
}
