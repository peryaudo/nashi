// SPDX-License-Identifier: Apache-2.0
// E1: base64EncodedString() of 48 bytes (no line ending without an option).
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// n bytes, the byte at index i being i modulo 256.
private func mod256(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0) } }

func probe_Foundation_ValueClasses_e1_encode_48(_ r: Recorder) {
    r.record("text", nsd(mod256(48)).base64EncodedString())
}
