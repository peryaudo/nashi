// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_k1_literal_overload_boolean(_ r: Recorder) {
    let untyped = NSNumber(value: true)
    let typed = NSNumber(value: Bool(true))
    r.record("untypedObjCType", String(cString: untyped.objCType))
    r.record("typedObjCType", String(cString: typed.objCType))
    r.record("untypedString", untyped.stringValue)
    r.record("typedString", typed.stringValue)
}
