// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_Unit_weekdayOrdinal(_ r: Recorder) {
    let v: NSCalendar.Unit = .weekdayOrdinal
    _ = v
    r.record("compiled", true)
}
