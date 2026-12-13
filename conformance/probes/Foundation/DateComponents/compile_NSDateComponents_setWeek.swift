// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_setWeek(_ r: Recorder) {
    let f: (NSDateComponents) -> Void = { $0.weekOfMonth = 2 }
    _ = f
    r.record("compiled", true)
}
