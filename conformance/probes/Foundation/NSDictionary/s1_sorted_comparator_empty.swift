// SPDX-License-Identifier: Apache-2.0
// S1: keysSortedByValue(comparator:) on an empty dictionary: the count of the result.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

func probe_Foundation_NSDictionary_s1_sorted_comparator_empty(_ r: Recorder) {
    let d = NSDictionary()
    let keys = d.keysSortedByValue(comparator: { a, b in (int(a) ?? 0) < (int(b) ?? 0) ? .orderedAscending : ((int(a) ?? 0) > (int(b) ?? 0) ? .orderedDescending : .orderedSame) })
    r.record("count", keys.count)
}
