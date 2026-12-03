// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSCondition_wait(_ r: Recorder) {
    let f: (NSCondition) -> () -> Void = NSCondition.wait
    _ = f
    r.record("compiled", true)
}
