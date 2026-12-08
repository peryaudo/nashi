// SPDX-License-Identifier: Apache-2.0
// G12: description of an NSData of 40 bytes, byte i being 255 - i.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_g12_description_40_other(_ r: Recorder) {
    r.record("description", nsd((0..<40).map { UInt8(255 - $0) }).description)
}
