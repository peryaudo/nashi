// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_round_trip(_ r: Recorder) {
    let original = "na\u{EF}ve \u{1F600} e\u{301}"
    var results: [String: Bool] = [:]
    let encodings: [(String, String.Encoding)] = [("utf8", .utf8), ("utf16", .utf16), ("utf16BigEndian", .utf16BigEndian), ("utf32", .utf32)]
    for (name, encoding) in encodings {
        let data = original.data(using: encoding)
        let back = data.flatMap { String(data: $0, encoding: encoding) }
        results[name] = back.map { Array($0.unicodeScalars) == Array(original.unicodeScalars) } ?? false
    }
    r.record("sameScalars", results)
}
