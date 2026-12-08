// SPDX-License-Identifier: Apache-2.0
// G12: debugDescription of the 4-byte object, equal to description, and the text.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// n bytes, the byte at index i being i modulo 256.
private func mod256(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0) } }

func probe_Foundation_ValueClasses_g12_debug_description_4(_ r: Recorder) {
    let d = nsd(mod256(4))
    r.record("equal", d.debugDescription == d.description)
    r.record("debug_description", d.debugDescription)
}
