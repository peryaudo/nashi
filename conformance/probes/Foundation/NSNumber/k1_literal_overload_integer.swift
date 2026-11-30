// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_k1_literal_overload_integer(_ r: Recorder) {
    let untyped = NSNumber(value: 5)
    let typed = NSNumber(value: Int(5))
    r.record("untypedObjCType", String(cString: untyped.objCType))
    r.record("typedObjCType", String(cString: typed.objCType))
    r.record("untypedString", untyped.stringValue)
    r.record("typedString", typed.stringValue)
}
