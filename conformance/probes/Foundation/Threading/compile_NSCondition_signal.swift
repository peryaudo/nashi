// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSCondition_signal(_ r: Recorder) {
    let f: (NSCondition) -> () -> Void = NSCondition.signal
    _ = f
    r.record("compiled", true)
}
