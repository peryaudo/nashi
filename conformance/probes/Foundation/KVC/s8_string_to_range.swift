// SPDX-License-Identifier: Apache-2.0
// S8: a NSRange setter given the NSString "{3, 4}".
import Foundation
import ProbeKit

private final class NSRangeHolder: NSObject {
    @objc var v: NSRange = NSRange(location: 7, length: 9)
}

func probe_Foundation_KVC_s8_string_to_range(_ r: Recorder) {
    let o = NSRangeHolder()
    o.setValue("{3, 4}" as NSString, forKey: "v")
    r.record("location", o.v.location)
    r.record("length", o.v.length)
}
