// SPDX-License-Identifier: Apache-2.0
// Unspecified (U35): whether equal paths with negative and extreme indexes are one object.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_identity_signed_extremes(_ r: Recorder) {
    func run(_ label: String, _ values: [Int]) {
        let x = NSIndexPath(indexes: values, length: values.count)
        let y = NSIndexPath(indexes: values, length: values.count)
        withExtendedLifetime((x, y)) {
            r.record(label, x === y)
        }
    }
    run("minusOne", [-1])
    run("negativePair", [-1, -2])
    run("min", [Int.min])
    run("max", [Int.max])
    run("minMax", [Int.min, Int.max])
    run("mixedThree", [1, -1, 1])
}
