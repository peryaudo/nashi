// SPDX-License-Identifier: Apache-2.0
// S8: a CGRect setter given the NSString "{{1, 2}, {3, 4}}".
import Foundation
import ProbeKit

private final class CGRectHolder: NSObject {
    @objc var v: CGRect = CGRect(x: 7, y: 9, width: 11, height: 13)
}

func probe_Foundation_KVC_s8_string_to_rect(_ r: Recorder) {
    let o = CGRectHolder()
    o.setValue("{{1, 2}, {3, 4}}" as NSString, forKey: "v")
    r.record("x", Double(o.v.origin.x))
    r.record("y", Double(o.v.origin.y))
    r.record("width", Double(o.v.size.width))
    r.record("height", Double(o.v.size.height))
}
