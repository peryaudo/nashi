// SPDX-License-Identifier: Apache-2.0
// hash of length-7 paths varying one interior or endpoint index at a time, and with negative values.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_hash_interior_long_paths(_ r: Recorder) {
    r.record("onePosition", (0..<7).map { p -> Int in
        var a = [Int](repeating: 0, count: 7); a[p] = 5
        return NSIndexPath(indexes: a, length: 7).hash
    })
    r.record("largePosition", (0..<7).map { p -> Int in
        var a = [Int](repeating: 0, count: 7); a[p] = 100000
        return NSIndexPath(indexes: a, length: 7).hash
    })
    r.record("negativePosition", (0..<7).map { p -> Int in
        var a = [Int](repeating: 0, count: 7); a[p] = -1
        return NSIndexPath(indexes: a, length: 7).hash
    })
    r.record("length8Ones", NSIndexPath(indexes: [Int](repeating: 1, count: 8), length: 8).hash)
}
