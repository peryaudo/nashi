// SPDX-License-Identifier: Apache-2.0
// Unspecified (U42): how large first and last indexes combine in the hash where their shifted bits overlap.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_hash_endpoint_overlap(_ r: Recorder) {
    func hash(_ first: Int, _ last: Int, _ length: Int) -> Int {
        var values = [Int](repeating: 0, count: length)
        values[0] = first
        values[length - 1] = last
        return NSIndexPath(indexes: values, length: length).hash
    }
    let pairs: [(String, Int, Int)] = [
        ("sameBit", 1 << 28, 1),
        ("twoBits", 3 << 28, 1),
        ("minusOne", -1, -1),
        ("max", Int.max, Int.max),
        ("farApart", 1 << 40, 1 << 10),
    ]
    for length in [2, 3, 7] {
        for (label, first, last) in pairs {
            r.record("\(label).\(length)", [hash(first, 0, length), hash(0, last, length), hash(first, last, length)])
        }
    }
}
