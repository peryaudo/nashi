// SPDX-License-Identifier: Apache-2.0
// Interaction: isEqual(_:) and hash of an NSMutableData and an NSData with the same bytes, and of an NSData and a Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_is_equal_nsdata(_ r: Recorder) {
    let m = NSMutableData(bytes: [1, 2] as [UInt8], length: 2)
    m.append([3] as [UInt8], length: 1)
    let n = NSData(bytes: [1, 2, 3] as [UInt8], length: 3)
    withExtendedLifetime((m, n)) {
        r.record("mutableEqualsImmutable", m.isEqual(n))
        r.record("immutableEqualsMutable", n.isEqual(m))
        r.record("sameHash", m.hash == n.hash)
        r.record("immutableEqualsData", n.isEqual(Data([1, 2, 3])))
    }
}
