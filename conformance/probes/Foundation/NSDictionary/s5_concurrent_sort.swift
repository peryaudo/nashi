// SPDX-License-Identifier: Apache-2.0
// S5: keysSortedByValue(options: .concurrent, usingComparator:) on 50 entries of distinct values: the keys in order.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_s5_concurrent_sort(_ r: Recorder) {
    let names = (0..<50).map { String(format: "k%02d", $0) }
    let d = NSDictionary(objects: names.indices.map { num(49 - $0) }, forKeys: names.map { str($0) })
    let keys = d.keysSortedByValue(options: .concurrent, usingComparator: { a, b in (int(a) ?? 0) < (int(b) ?? 0) ? .orderedAscending : ((int(a) ?? 0) > (int(b) ?? 0) ? .orderedDescending : .orderedSame) })
    r.record("keys", keys.map { ($0 as? String) ?? "?" })
}
