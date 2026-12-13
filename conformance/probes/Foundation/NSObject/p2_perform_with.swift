// SPDX-License-Identifier: Apache-2.0
// P2: perform(_:with:) passes an object and returns an object.
import Foundation
import ProbeKit

private final class Sub: NSObject {
    @objc func echo(_ x: Any) -> Any { x }
}

func probe_Foundation_NSObject_p2_perform_with(_ r: Recorder) {
    let o = Sub()
    let n = NSObject()
    let back = o.perform(#selector(Sub.echo(_:)), with: n)?.takeUnretainedValue()
    r.record("same_object", back === n)
    let s = o.perform(#selector(Sub.echo(_:)), with: "s")?.takeUnretainedValue()
    r.record("string_value", s as? String)
}
