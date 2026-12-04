// SPDX-License-Identifier: Apache-2.0
// C2: init(objects:forKeys:) with NSNumber keys of an integer and the equal double: the count, the value, which key object is kept.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_c2_number_keys_int_double_other(_ r: Recorder) {
    let first = NSNumber(value: 2)
    let second = NSNumber(value: 2.0)
    let d = NSDictionary(objects: [str("x"), str("y")], forKeys: [first, second])
    r.record("count", d.count)
    r.record("value", d.object(forKey: NSNumber(value: 2)) as? String)
    let kept = d.allKeys.first.map { $0 as AnyObject }
    r.record("kept_is_first", kept.map { $0 === first } ?? false)
    r.record("kept_is_second", kept.map { $0 === second } ?? false)
    r.record("first_is_second", first === second)
}
