// SPDX-License-Identifier: Apache-2.0
// Unspecified (U35): whether separately made equal paths of three or more nodes are one object.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_identity_long_paths(_ r: Recorder) {
    func run(_ label: String, _ values: [Int]) {
        let x = NSIndexPath(indexes: values, length: values.count)
        let y = NSIndexPath(indexes: values, length: values.count)
        withExtendedLifetime((x, y)) {
            r.record(label, x === y)
        }
    }
    run("three", [1, 2, 3])
    run("four", [4, 3, 2, 1])
    run("ten", Array(0..<10))
    run("hundred", Array(0..<100))
}
