// SPDX-License-Identifier: Apache-2.0
// E4: base64EncodedData(options: .lineLength64Characters) against the UTF-8 bytes of the string of the same option.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// n bytes, the byte at index i being i modulo 256.
private func mod256(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0) } }

func probe_Foundation_ValueClasses_e4_data_line_64(_ r: Recorder) {
    let d = nsd(mod256(100))
    let data = d.base64EncodedData(options: .lineLength64Characters)
    r.record("equal", data == Data(d.base64EncodedString(options: .lineLength64Characters).utf8))
    r.record("count", data.count)
}
