// SPDX-License-Identifier: Apache-2.0
// S8: an NSRange setter given an NSString of another form.
import Foundation
import ProbeKit

private final class RangeHolder: NSObject {
    @objc var v: NSRange = NSRange(location: 2, length: 5)
}

func probe_Foundation_KVC_s8_string_to_range_other(_ r: Recorder) {
    let o = RangeHolder()
    o.setValue("location=11 length=13" as NSString, forKey: "v")
    r.record("location", o.v.location)
    r.record("length", o.v.length)
}
