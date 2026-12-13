// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_setWeek(_ r: Recorder) {
    let f: (NSDateComponents) -> (Int) -> Void = NSDateComponents.setWeek(_:)
    _ = f
    r.record("compiled", true)
}
