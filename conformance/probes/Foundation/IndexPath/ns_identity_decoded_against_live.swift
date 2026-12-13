// SPDX-License-Identifier: Apache-2.0
// Unspecified (U36): whether a decoded path is the same object as the live path it was archived from.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_identity_decoded_against_live(_ r: Recorder) {
    func run(_ label: String, _ values: [Int]) {
        let original = NSIndexPath(indexes: values, length: values.count)
        let data = try! NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let back = try! NSKeyedUnarchiver.unarchivedObject(ofClass: NSIndexPath.self, from: data)!
        withExtendedLifetime((original, back)) {
            r.record(label + ".same", back === original)
            r.record(label + ".equal", back.isEqual(original))
        }
    }
    run("empty", [])
    run("single", [5])
    run("two", [1, 2])
    run("three", [1, 2, 3])
    run("large", [8192, 8192, 8192])
    run("negative", [-1, Int.min])
}
