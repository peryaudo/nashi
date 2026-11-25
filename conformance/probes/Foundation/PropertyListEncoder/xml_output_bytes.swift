// SPDX-License-Identifier: Apache-2.0
// XML: the bytes of the output for an empty array, from the first to the last.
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

func probe_Foundation_PropertyListEncoder_xml_output_bytes(_ r: Recorder) {
    let e = make(.xml)
    noteBytes(r) { try e.encode([Int]()) }
}
