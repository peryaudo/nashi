// SPDX-License-Identifier: Apache-2.0
// G8: value(forKey:) of a CGRect property is an NSValue.
import Foundation
import ProbeKit

private final class RectHolder: NSObject {
    @objc var r: CGRect = CGRect(x: 1, y: 2, width: 3, height: 4)
}

func probe_Foundation_KVC_g6_rect(_ r: Recorder) {
    let o = RectHolder()
    let v = o.value(forKey: "r")
    r.record("is_nil", v == nil)
    r.record("is_value", v is NSValue)
    r.record("is_number", v is NSNumber)
}
