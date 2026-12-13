// SPDX-License-Identifier: Apache-2.0
// Unspecified (U46): whether separately made equal paths of five through nine small indexes are one object.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_identity_middle_lengths(_ r: Recorder) {
    for length in 5...9 {
        for (label, values) in [("ascending", Array(1...length)), ("zeros", [Int](repeating: 0, count: length))] {
            let x = NSIndexPath(indexes: values, length: length)
            let y = NSIndexPath(indexes: values, length: length)
            withExtendedLifetime((x, y)) {
                r.record("\(label).\(length)", x === y)
            }
        }
    }
}
