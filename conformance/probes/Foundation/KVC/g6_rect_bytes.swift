// SPDX-License-Identifier: Apache-2.0
// G8: the encoding and contents of a CGRect boxed by a KVC getter.
import Foundation
import ProbeKit

private final class RectHolder: NSObject {
    @objc var rect: CGRect = CGRect(x: -5.5, y: 2.25, width: 13.75, height: 9.5)
}

func probe_Foundation_KVC_g6_rect_bytes(_ r: Recorder) {
    let o = RectHolder()
    let result = o.value(forKey: "rect")
    r.record("is_value", result is NSValue)
    guard let value = result as? NSValue else { return }
    r.record("objc_type", String(cString: value.objCType))
    var rect = CGRect.zero
    value.getValue(&rect, size: MemoryLayout<CGRect>.size)
    r.record("x", Double(rect.origin.x))
    r.record("y", Double(rect.origin.y))
    r.record("width", Double(rect.size.width))
    r.record("height", Double(rect.size.height))
}
