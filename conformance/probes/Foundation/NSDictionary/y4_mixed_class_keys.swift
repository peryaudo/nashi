// SPDX-License-Identifier: Apache-2.0
// Y4: keys of mixed classes (a string, a number, a date) in one dictionary: the count and each value read back.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_y4_mixed_class_keys(_ r: Recorder) {
    let date = NSDate(timeIntervalSinceReferenceDate: 0)
    let d = NSDictionary(objects: [str("string"), str("number"), str("date")], forKeys: [str("1"), num(1), date])
    r.record("count", d.count)
    r.record("string", d.object(forKey: str("1")) as? String)
    r.record("number", d.object(forKey: num(1)) as? String)
    r.record("date", d.object(forKey: NSDate(timeIntervalSinceReferenceDate: 0)) as? String)
}
