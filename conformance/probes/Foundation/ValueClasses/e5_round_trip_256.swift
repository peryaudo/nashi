// SPDX-License-Identifier: Apache-2.0
// E5: the Base64 text of 256 bytes decoded by both forms: the bytes come back.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// n bytes, the byte at index i being i modulo 256.
private func mod256(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0) } }

func probe_Foundation_ValueClasses_e5_round_trip_256(_ r: Recorder) {
    let src = nsd(mod256(256))
    let text = src.base64EncodedString()
    r.record("string_form", NSData(base64Encoded: text, options: []).map { $0.isEqual(src) })
    r.record("data_form", NSData(base64Encoded: Data(text.utf8), options: []).map { $0.isEqual(src) })
}
