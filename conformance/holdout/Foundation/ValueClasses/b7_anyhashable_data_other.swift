// SPDX-License-Identifier: Apache-2.0
// B7: AnyHashable of an NSMutableData against AnyHashable of a Data of equal bytes.
import Foundation
import ProbeKit

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_b7_anyhashable_data_other(_ r: Recorder) {
    let a = AnyHashable(nsm([4]))
    let b = AnyHashable(Data([4]))
    r.record("equal", a == b)
    r.record("set_count", Set([a, b]).count)
}
