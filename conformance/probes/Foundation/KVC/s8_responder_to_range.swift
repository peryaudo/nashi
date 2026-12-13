// SPDX-License-Identifier: Apache-2.0
// S8: a NSRange setter given an object that is no NSValue but answers rangeValue.
import Foundation
import ProbeKit

private final class Source: NSObject {
    var reads = 0

    @objc var rangeValue: NSRange {
        reads += 1
        return NSRange(location: 3, length: 4)
    }
}

private final class Holder: NSObject {
    @objc var v: NSRange = NSRange(location: 7, length: 9)
}

func probe_Foundation_KVC_s8_responder_to_range(_ r: Recorder) {
    let source = Source()
    let o = Holder()
    o.setValue(source, forKey: "v")
    r.record("asked", source.reads > 0)
    r.record("location", o.v.location)
    r.record("length", o.v.length)
}
