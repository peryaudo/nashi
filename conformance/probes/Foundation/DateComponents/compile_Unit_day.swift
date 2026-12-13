// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_Unit_day(_ r: Recorder) {
    let v: NSCalendar.Unit = .day
    _ = v
    r.record("compiled", true)
}
