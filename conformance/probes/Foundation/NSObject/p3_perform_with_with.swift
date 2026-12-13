// SPDX-License-Identifier: Apache-2.0
// P3: perform(_:with:with:) returns the second argument.
import Foundation
import ProbeKit

private final class Sub: NSObject {
    @objc func pair(_ a: Any, _ b: Any) -> Any { b }
    @objc func isNil(_ x: Any?) -> NSNumber { NSNumber(value: x == nil) }
}

func probe_Foundation_NSObject_p3_perform_with_with(_ r: Recorder) {
    let o = Sub()
    let first = NSObject()
    let second = NSObject()
    let back = o.perform(#selector(Sub.pair(_:_:)), with: first, with: second)?.takeUnretainedValue()
    r.record("second", back === second)
    r.record("not_first", back !== first)
}
