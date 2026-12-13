// SPDX-License-Identifier: Apache-2.0
// identity of equal paths of middle lengths, other inputs.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_identity_middle_other_inputs(_ r: Recorder) {
    for (label, values) in [("six", [31, 2, 17, 4, 9, 12]), ("eight", [3, 3, 3, 3, 3, 3, 3, 3])] {
        let x = NSIndexPath(indexes: values, length: values.count)
        let y = NSIndexPath(indexes: values, length: values.count)
        withExtendedLifetime((x, y)) {
            r.record(label, x === y)
        }
    }
}
