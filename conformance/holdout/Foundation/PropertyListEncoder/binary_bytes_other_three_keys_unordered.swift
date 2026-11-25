// SPDX-License-Identifier: Apache-2.0
// Binary: the bytes for three other keys written in an order that is neither ascending nor descending.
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

private struct AnyKey: CodingKey {
    var stringValue: String
    var intValue: Int?
    init(_ string: String, _ int: Int? = nil) {
        stringValue = string
        intValue = int
    }
    init?(stringValue: String) { self.init(stringValue) }
    init?(intValue: Int) { self.init(String(intValue), intValue) }
}

// Writes the given names as keys, each with its index as the value.
private struct Named: Encodable {
    var names: [String]
    func encode(to encoder: any Encoder) throws {
        var c = encoder.container(keyedBy: AnyKey.self)
        for (i, name) in names.enumerated() {
            try c.encode(i, forKey: AnyKey(name))
        }
    }
}

func probe_Foundation_PropertyListEncoder_binary_bytes_other_three_keys_unordered(_ r: Recorder) {
    let e = make(.binary)
    noteBytes(r) { try e.encode(Named(names: ["n", "y", "b"])) }
}
