// SPDX-License-Identifier: Apache-2.0
// E8: the deprecated base64Encoding() against base64EncodedString().
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// n bytes, the byte at index i being i modulo 256.
private func mod256(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0) } }

func probe_Foundation_ValueClasses_e8_base64_encoding_equal(_ r: Recorder) {
    let d = nsd(mod256(100))
    r.record("equal", d.base64Encoding() == d.base64EncodedString())
    r.record("text", d.base64Encoding())
}
