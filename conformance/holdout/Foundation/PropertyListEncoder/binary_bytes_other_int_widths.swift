// SPDX-License-Identifier: Apache-2.0
// Binary: the bytes for integers on both sides of the limits of one, two, and four bytes.
import Foundation
import ProbeKit

private func noteBytes(_ r: Recorder, _ body: () throws -> Data) {
    var bytes: String? = nil
    var kind = "none"
    do {
        let digits = Array("0123456789abcdef")
        var s = ""
        for b in try body() {
            s.append(digits[Int(b >> 4)])
            s.append(digits[Int(b & 15)])
        }
        bytes = s
    } catch is EncodingError {
        kind = "encodingError"
    } catch {
        kind = "other"
    }
    r.record("bytes", bytes)
    r.record("error", kind)
}

private func make(_ format: PropertyListSerialization.PropertyListFormat) -> PropertyListEncoder {
    let e = PropertyListEncoder()
    e.outputFormat = format
    return e
}

func probe_Foundation_PropertyListEncoder_binary_bytes_other_int_widths(_ r: Recorder) {
    let e = make(.binary)
    noteBytes(r) { try e.encode([254, 257, 65534, 65537, 4294967294, 4294967297]) }
}
