// SPDX-License-Identifier: Apache-2.0
// S8: a CGSize setter given the CGSize encoding with field names added.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v: CGSize = CGSize(width: 2, height: 3)
}

func probe_Foundation_KVC_s8_named_size_value_to_size(_ r: Recorder) {
    let o = Holder()
    var size = CGSize(width: 1.5, height: -2)
    let boxed = NSValue(bytes: &size, objCType: "{CGSize=\"width\"d\"height\"d}")
    o.setValue(boxed, forKey: "v")
    r.record("width", Double(o.v.width))
    r.record("height", Double(o.v.height))
}
