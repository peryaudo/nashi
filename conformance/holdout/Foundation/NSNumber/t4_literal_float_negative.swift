// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t4_literal_float_negative(_ r: Recorder) {
    let assigned: NSNumber = -0.75
    let direct = NSNumber(floatLiteral: -0.75)
    let typed = NSNumber(value: Double(-0.75))
    r.record("assignedObjCType", String(cString: assigned.objCType))
    r.record("directObjCType", String(cString: direct.objCType))
    r.record("typedObjCType", String(cString: typed.objCType))
    r.record("assignedString", assigned.stringValue)
    r.record("directString", direct.stringValue)
    r.record("typedString", typed.stringValue)
    r.record("assignedEqualsTyped", assigned.isEqual(to: typed))
}
