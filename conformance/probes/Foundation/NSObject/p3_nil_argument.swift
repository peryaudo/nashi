// SPDX-License-Identifier: Apache-2.0
// P3: perform(_:with:) with a nil argument reaches the method as nil.
import Foundation
import ProbeKit

private final class Sub: NSObject {
    @objc func isNil(_ x: Any?) -> NSNumber { NSNumber(value: x == nil) }
}

func probe_Foundation_NSObject_p3_nil_argument(_ r: Recorder) {
    let o = Sub()
    let nilArg = o.perform(#selector(Sub.isNil(_:)), with: nil)?.takeUnretainedValue()
    r.record("nil_arg", (nilArg as? NSNumber)?.boolValue)
    let objArg = o.perform(#selector(Sub.isNil(_:)), with: NSObject())?.takeUnretainedValue()
    r.record("object_arg", (objArg as? NSNumber)?.boolValue)
}
