// SPDX-License-Identifier: Apache-2.0
// hash with a single index of 1 moved across positions of a length-4 path, and values at one position.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_hash_by_position(_ r: Recorder) {
    r.record("onePosition", (0..<4).map { p -> Int in
        var a = [0, 0, 0, 0]; a[p] = 1
        return NSIndexPath(indexes: a, length: 4).hash
    })
    r.record("firstValues", [0, 1, 2, 3, 7, 100, 1000].map { NSIndexPath(index: $0).hash })
    r.record("lastValues", [0, 1, 2, 3, 7, 100, 1000].map { NSIndexPath(indexes: [0, $0], length: 2).hash })
    r.record("swapped", [NSIndexPath(indexes: [1, 2], length: 2).hash, NSIndexPath(indexes: [2, 1], length: 2).hash])
}
