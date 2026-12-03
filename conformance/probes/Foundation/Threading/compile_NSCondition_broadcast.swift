// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSCondition_broadcast(_ r: Recorder) {
    let f: (NSCondition) -> () -> Void = NSCondition.broadcast
    _ = f
    r.record("compiled", true)
}
