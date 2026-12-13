// SPDX-License-Identifier: Apache-2.0
// S8: a CGSize setter given the NSString "{3, 4}".
import Foundation
import ProbeKit

private final class CGSizeHolder: NSObject {
    @objc var v: CGSize = CGSize(width: 7, height: 9)
}

func probe_Foundation_KVC_s8_string_to_size(_ r: Recorder) {
    let o = CGSizeHolder()
    o.setValue("{3, 4}" as NSString, forKey: "v")
    r.record("width", Double(o.v.width))
    r.record("height", Double(o.v.height))
}
