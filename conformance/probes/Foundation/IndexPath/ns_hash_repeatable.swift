// SPDX-License-Identifier: Apache-2.0
// hash is the same across repeated reads and across equal objects built differently.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_hash_repeatable(_ r: Recorder) {
    let a = NSIndexPath(indexes: [3, 1, 4], length: 3)
    let b = NSIndexPath(index: 3).adding(1).adding(4)
    r.record("repeat", (0..<3).map { _ in a.hash })
    r.record("equalObjects", a == b)
    r.record("equalHash", a.hash == b.hash)
    r.record("value", a.hash)
}
