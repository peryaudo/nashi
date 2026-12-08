// SPDX-License-Identifier: Apache-2.0
// G7: subdata(with:) of an NSMutableData whose length is then set to 0: the Data's bytes.
import Foundation
import ProbeKit

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes of a Data value as integers.
private func ints(_ d: Data) -> [Int] { d.map { Int($0) } }

func probe_Foundation_ValueClasses_g7_subdata_of_mutable_then_changed_other(_ r: Recorder) {
    let m = nsm([4, 4, 2])
    let s = m.subdata(with: NSRange(location: 1, length: 2))
    m.length = 0
    r.record("bytes", ints(s))
}
