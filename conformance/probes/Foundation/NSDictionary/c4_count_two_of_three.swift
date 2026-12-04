// SPDX-License-Identifier: Apache-2.0
// C4: init(objects:forKeys:count:) with arrays of three and count 2: the count and the keys, sorted.
import Foundation
import ProbeKit

/// The keys of a dictionary that are strings, sorted.
private func sortedKeys(_ d: NSDictionary) -> [String] {
    d.allKeys.compactMap { $0 as? String }.sorted()
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_c4_count_two_of_three(_ r: Recorder) {
    let objects: [AnyObject] = [num(1), num(2), num(3)]
    let keys: [any NSCopying] = [str("a"), str("b"), str("c")]
    let d = objects.withUnsafeBufferPointer { o in
        keys.withUnsafeBufferPointer { k in
            NSDictionary(objects: o.baseAddress, forKeys: k.baseAddress, count: 2)
        }
    }
    r.record("count", d.count)
    r.record("keys", sortedKeys(d))
}
