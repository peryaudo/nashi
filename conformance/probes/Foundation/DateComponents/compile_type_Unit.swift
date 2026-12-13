// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_type_Unit(_ r: Recorder) {
    let v: NSCalendar.Unit.Type = NSCalendar.Unit.self
    _ = v
    r.record("compiled", true)
}
