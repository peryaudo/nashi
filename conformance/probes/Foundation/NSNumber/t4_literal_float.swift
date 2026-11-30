// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t4_literal_float(_ r: Recorder) {
    let assigned: NSNumber = 5.5
    let direct = NSNumber(floatLiteral: 5.5)
    let typed = NSNumber(value: Double(5.5))
    r.record("assignedObjCType", String(cString: assigned.objCType))
    r.record("directObjCType", String(cString: direct.objCType))
    r.record("typedObjCType", String(cString: typed.objCType))
    r.record("assignedString", assigned.stringValue)
    r.record("directString", direct.stringValue)
    r.record("typedString", typed.stringValue)
    r.record("assignedEqualsTyped", assigned.isEqual(to: typed))
}
