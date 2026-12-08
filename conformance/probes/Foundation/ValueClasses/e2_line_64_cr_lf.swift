// SPDX-License-Identifier: Apache-2.0
// E2: base64EncodedString(options: [.lineLength64Characters, .endLineWithCarriageReturn, .endLineWithLineFeed]) of 100 bytes, CR and LF shown as marks.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// n bytes, the byte at index i being i modulo 256.
private func mod256(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0) } }

/// A text with CR shown as <CR> and LF as <LF>.
private func marked(_ s: String) -> String {
    s.replacingOccurrences(of: "\r", with: "<CR>").replacingOccurrences(of: "\n", with: "<LF>")
}

func probe_Foundation_ValueClasses_e2_line_64_cr_lf(_ r: Recorder) {
    r.record("text", marked(nsd(mod256(100)).base64EncodedString(options: [.lineLength64Characters, .endLineWithCarriageReturn, .endLineWithLineFeed])))
}
