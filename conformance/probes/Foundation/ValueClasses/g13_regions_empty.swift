// SPDX-License-Identifier: Apache-2.0
// G13: regions of an empty NSData: count and bytes of each.
import Foundation
import ProbeKit

/// The bytes of a Data value as integers.
private func ints(_ d: Data) -> [Int] { d.map { Int($0) } }

func probe_Foundation_ValueClasses_g13_regions_empty(_ r: Recorder) {
    let o: NSData = NSData()
    r.record("regions_count", o.regions.count)
    r.record("regions", o.regions.map { ints($0) })
}
