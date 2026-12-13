// SPDX-License-Identifier: Apache-2.0
// S8: a CGRect setter given an object that is no NSValue but answers rectValue.
import Foundation
import ProbeKit

private final class Source: NSObject {
    var reads = 0

    @objc var rectValue: CGRect {
        reads += 1
        return CGRect(x: 1, y: 2, width: 3, height: 4)
    }
}

private final class Holder: NSObject {
    @objc var v: CGRect = CGRect(x: 7, y: 9, width: 11, height: 13)
}

func probe_Foundation_KVC_s8_responder_to_rect(_ r: Recorder) {
    let source = Source()
    let o = Holder()
    o.setValue(source, forKey: "v")
    r.record("asked", source.reads > 0)
    r.record("x", Double(o.v.origin.x))
    r.record("y", Double(o.v.origin.y))
    r.record("width", Double(o.v.size.width))
    r.record("height", Double(o.v.size.height))
}
