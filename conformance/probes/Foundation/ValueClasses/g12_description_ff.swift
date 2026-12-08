// SPDX-License-Identifier: Apache-2.0
// G12: description of the single byte 0xff.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_g12_description_ff(_ r: Recorder) {
    r.record("description", nsd([0xff]).description)
}
