// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_Unit_year(_ r: Recorder) {
    let v: NSCalendar.Unit = .year
    _ = v
    r.record("compiled", true)
}
