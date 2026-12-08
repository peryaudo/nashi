// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_ascii_table_path_first_segment(_ r: Recorder) {
    // Element i is the encoded component for the ASCII character with code i; "(nil)" marks a nil getter.
    var encoded: [String] = []
    for code in 0..<128 {
        let ch = String(Character(Unicode.Scalar(UInt8(code))))
        var c = URLComponents()
        c.path = "a" + ch + "b"
        encoded.append(c.percentEncodedPath)
    }
    r.record("encoded", encoded)
}
