// SPDX-License-Identifier: Apache-2.0
// B5: an empty NSData held as Any cast with as? Data.
import Foundation
import ProbeKit

/// The bytes of a Data value as integers.
private func ints(_ d: Data) -> [Int] { d.map { Int($0) } }

func probe_Foundation_ValueClasses_b5_nsdata_any_as_data_other(_ r: Recorder) {
    let o: Any = NSData()
    r.record("bytes", (o as? Data).map { ints($0) })
}
