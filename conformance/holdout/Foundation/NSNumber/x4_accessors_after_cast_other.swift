// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_x4_accessors_after_cast_other(_ r: Recorder) {
    let d: Double = -7.5
    let i: Int = 70000
    let b: Bool = false
    r.record("intValue", [String((d as NSNumber).intValue), String(NSNumber(value: d).intValue)])
    r.record("int16Value", [String((i as NSNumber).int16Value), String(NSNumber(value: i).int16Value)])
    r.record("stringValue", [(b as NSNumber).stringValue, NSNumber(value: b).stringValue])
}
