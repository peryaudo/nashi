// SPDX-License-Identifier: Apache-2.0
// S2: keysSortedByValue(options: .stable, usingComparator:) on 9 entries of 3 distinct values: whether equal values keep the order of allKeys.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_s2_stable_other(_ r: Recorder) {
    let names = (0..<9).map { "k\($0)" }
    let d = NSDictionary(objects: names.indices.map { num($0 % 3) }, forKeys: names.map { str($0) })
    let sorted = d.keysSortedByValue(options: .stable, usingComparator: { a, b in (int(a) ?? 0) < (int(b) ?? 0) ? .orderedAscending : ((int(a) ?? 0) > (int(b) ?? 0) ? .orderedDescending : .orderedSame) }).map { ($0 as? String) ?? "?" }
    let all = d.allKeys.map { ($0 as? String) ?? "?" }
    var kept = true
    for g in 0..<3 {
        let inSorted = sorted.filter { int(d.object(forKey: str($0))) == g }
        let inAll = all.filter { int(d.object(forKey: str($0))) == g }
        kept = kept && inSorted == inAll
    }
    r.record("count", sorted.count)
    r.record("kept", kept)
}
