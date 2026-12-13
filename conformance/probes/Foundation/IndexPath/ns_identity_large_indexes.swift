// SPDX-License-Identifier: Apache-2.0
// Unspecified (U35): whether equal paths with indexes around and above 8192 are one object.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_identity_large_indexes(_ r: Recorder) {
    func run(_ label: String, _ values: [Int]) {
        let x = NSIndexPath(indexes: values, length: values.count)
        let y = NSIndexPath(indexes: values, length: values.count)
        withExtendedLifetime((x, y)) {
            r.record(label, x === y)
        }
    }
    run("below", [8191])
    run("single", [8192])
    run("first", [8192, 1])
    run("last", [1, 8192])
    run("both", [8192, 8192])
    run("threeLarge", [1048576, 1048576, 1048576])
    run("wide", [4294967296])
}
