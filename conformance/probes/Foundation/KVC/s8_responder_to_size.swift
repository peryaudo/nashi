// SPDX-License-Identifier: Apache-2.0
// S8: a CGSize setter given an object that is no NSValue but answers sizeValue.
import Foundation
import ProbeKit

private final class Source: NSObject {
    var reads = 0

    @objc var sizeValue: CGSize {
        reads += 1
        return CGSize(width: 3, height: 4)
    }
}

private final class Holder: NSObject {
    @objc var v: CGSize = CGSize(width: 7, height: 9)
}

func probe_Foundation_KVC_s8_responder_to_size(_ r: Recorder) {
    let source = Source()
    let o = Holder()
    o.setValue(source, forKey: "v")
    r.record("asked", source.reads > 0)
    r.record("width", Double(o.v.width))
    r.record("height", Double(o.v.height))
}
