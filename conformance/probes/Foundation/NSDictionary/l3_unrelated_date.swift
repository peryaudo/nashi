// SPDX-License-Identifier: Apache-2.0
// L3: object(forKey:) with a key of an unrelated class (NSDate): nil or not. May end the process.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_l3_unrelated_date(_ r: Recorder) {
    let d = NSDictionary(objects: [num(1), num(2)], forKeys: [str("a"), num(3)])
    let v = d.object(forKey: NSDate(timeIntervalSinceReferenceDate: 0))
    r.record("is_nil", v == nil)
}
