// SPDX-License-Identifier: Apache-2.0
// G13: regions of an NSMutableData built by two appends: count and bytes of each.
import Foundation
import ProbeKit

/// The bytes of a Data value as integers.
private func ints(_ d: Data) -> [Int] { d.map { Int($0) } }

func probe_Foundation_ValueClasses_g13_regions_5_other(_ r: Recorder) {
    let m = NSMutableData()
    m.append([1, 2] as [UInt8], length: 2)
    m.append([3] as [UInt8], length: 1)
    let o: NSData = m
    r.record("regions_count", o.regions.count)
    r.record("regions", o.regions.map { ints($0) })
}
