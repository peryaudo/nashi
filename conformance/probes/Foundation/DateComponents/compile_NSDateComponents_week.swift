// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_week(_ r: Recorder) {
    let f: (NSDateComponents) -> () -> Int = NSDateComponents.week
    _ = f
    r.record("compiled", true)
}
