// SPDX-License-Identifier: Apache-2.0
// identity of separately made equal paths, other inputs.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_identity_other_inputs(_ r: Recorder) {
    func run(_ label: String, _ values: [Int]) {
        let x = NSIndexPath(indexes: values, length: values.count)
        let y = NSIndexPath(indexes: values, length: values.count)
        withExtendedLifetime((x, y)) {
            r.record(label, x === y)
        }
    }
    run("five", [9, 8, 7, 6, 5])
    run("large", [3, 100000])
    run("negative", [-7, 4, -9000])
}
