// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_ascii_table_query_item_value(_ r: Recorder) {
    // Element i is the encoded component for the ASCII character with code i; "(nil)" marks a nil getter.
    var encoded: [String] = []
    for code in 0..<128 {
        let ch = String(Character(Unicode.Scalar(UInt8(code))))
        var c = URLComponents()
        c.queryItems = [URLQueryItem(name: "n", value: "a" + ch + "b")]
        encoded.append(c.percentEncodedQuery ?? "(nil)")
    }
    r.record("encoded", encoded)
}
