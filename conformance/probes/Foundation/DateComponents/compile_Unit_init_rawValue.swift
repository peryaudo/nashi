// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_Unit_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSCalendar.Unit = NSCalendar.Unit.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
