// SPDX-License-Identifier: Apache-2.0
// G8: value(forKey:) of an NSRange property is an NSValue.
import Foundation
import ProbeKit

private final class RectHolder: NSObject {
    @objc var r: NSRange = NSRange(location: 1, length: 3)
}

func probe_Foundation_KVC_g6_rect(_ r: Recorder) {
    let o = RectHolder()
    let v = o.value(forKey: "r")
    r.record("is_nil", v == nil)
    r.record("is_value", v is NSValue)
    r.record("is_number", v is NSNumber)
}
