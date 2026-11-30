// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_x4_accessors_after_cast(_ r: Recorder) {
    let d: Double = 3.99
    let i: Int = 300
    let b: Bool = true
    r.record("intValue", [String((d as NSNumber).intValue), String(NSNumber(value: d).intValue)])
    r.record("int8Value", [String((i as NSNumber).int8Value), String(NSNumber(value: i).int8Value)])
    r.record("stringValue", [(b as NSNumber).stringValue, NSNumber(value: b).stringValue])
}
