// SPDX-License-Identifier: Apache-2.0
// G12: description of a Data of 100 bytes bridged with as, against the plain object.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// n bytes, the byte at index i being i modulo 256.
private func mod256(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0) } }

func probe_Foundation_ValueClasses_g12_bridged_description_100(_ r: Recorder) {
    let b = Data(mod256(100)) as NSData
    r.record("equal_to_plain", b.description == nsd(mod256(100)).description)
    r.record("description", b.description)
}
